//! A viewer that copies files from and to a machine of ours. Reading, writing, comparing and
//! resuming is RustDesk's own code (`fs`); what goes between is written from RustDesk's client
//! (`Remote::handle_msg_from_ui` and `handle_msg_from_peer`), without its windows and logs.
//!
//! `visit files <password> <folder>;<step>;<step>...` on standard input starts it, and each step
//! is answered with a line that begins with `visit`. Words in a step are separated by commas:
//!
//! - `list,<path>`
//! - `up,<from>,<to>,<how>` and `down,<from>,<to>,<how>`. `how` is `ask` where no file is there
//!   yet, `replace` or `keep` for files that are, `resume` to go on and keep them, or `cut` to
//!   leave without a word after 12 blocks.
//! - `create,<path>`, `rename,<path>,<name>`, `remove,<folder>` and `unlink,<file>`
use crate::{
    fs::{self, new_send_confirm, DigestCheckResult, TransferJob},
    message::*,
    visitor::sha256,
    world::{receive, send, tell},
    ResultType, Stream,
};
use anyhow::{anyhow, bail};
use file_transfer_send_confirm_request::Union as Answer;
use std::path::PathBuf;

const CUT_AFTER: usize = 12;

struct Copier<'a> {
    s: &'a mut Stream,
    version: i64,
    read_jobs: Vec<TransferJob>,
    write_jobs: Vec<TransferJob>,
    last_id: i32,
    /// Of files, sent or received.
    blocks: usize,
    /// Files that were there already.
    asked: usize,
}

/// How something ended.
type Outcome = Result<(), String>;

pub async fn session(s: &mut Stream, id: &str, password: &str, task: &str) -> ResultType<()> {
    let mut steps = task.split(';');
    let folder = steps.next().unwrap_or("");
    let version = loop {
        match receive(s).await?.union {
            Some(message::Union::Hash(hash)) => {
                let hashed = sha256(&[password.as_bytes(), hash.salt.as_bytes()]);
                let mut request = LoginRequest {
                    username: id.into(),
                    password: sha256(&[&hashed, hash.challenge.as_bytes()]).into(),
                    my_id: "987654321".into(),
                    my_name: "copier".into(),
                    my_platform: "Linux".into(),
                    session_id: 8,
                    version: "1.5.5".into(),
                    ..Default::default()
                };
                request.set_file_transfer(FileTransfer { dir: folder.into(), show_hidden: true, ..Default::default() });
                send(s, |m| m.set_login_request(request)).await?;
            }
            Some(message::Union::LoginResponse(response)) => match response.union {
                Some(login_response::Union::PeerInfo(info)) => {
                    tell(&format!("visit login {} displays", info.displays.len()));
                    break crate::get_version_number(&info.version);
                }
                Some(login_response::Union::Error(error)) => {
                    tell(&format!("visit refused {error}"));
                    return Ok(());
                }
                _ => bail!("empty login response"),
            },
            Some(message::Union::TestDelay(probe)) if !probe.from_client => {
                send(s, |m| m.set_test_delay(probe)).await?;
            }
            _ => {}
        }
    };
    let mut copier =
        Copier { s, version, read_jobs: vec![], write_jobs: vec![], last_id: 0, blocks: 0, asked: 0 };
    copier.listing().await?;
    for step in steps {
        let words: Vec<_> = step.split(',').collect();
        match words[..] {
            ["list", path] => {
                let request = ReadDir { path: path.into(), include_hidden: true, ..Default::default() };
                copier.act(|a| a.set_read_dir(request)).await?;
                copier.listing().await?;
            }
            [way @ ("up" | "down"), from, to, how] => {
                (copier.blocks, copier.asked) = (0, 0);
                let outcome = copier.copy(way == "up", from, to, how).await?;
                let Some(outcome) = outcome else {
                    tell("visit cut");
                    return Ok(());
                };
                let (blocks, asked) = (copier.blocks, copier.asked);
                tell(&match outcome {
                    Ok(()) => format!("visit copied {blocks} {asked}"),
                    Err(error) => format!("visit failed {error}"),
                });
            }
            ["create", path] => {
                let id = copier.next_id();
                copier.act(|a| a.set_create(FileDirCreate { id, path: path.into(), ..Default::default() })).await?;
                copier.report(id).await?;
            }
            ["rename", path, name] => {
                let id = copier.next_id();
                let request = FileRename { id, path: path.into(), new_name: name.into(), ..Default::default() };
                copier.act(|a| a.set_rename(request)).await?;
                copier.report(id).await?;
            }
            ["unlink", path] => {
                let id = copier.next_id();
                let request = FileRemoveFile { id, path: path.into(), file_num: 0, ..Default::default() };
                copier.act(|a| a.set_remove_file(request)).await?;
                copier.report(id).await?;
            }
            ["remove", path] => {
                let outcome = copier.remove(path).await?;
                tell(&match outcome {
                    Ok(()) => "visit did".to_owned(),
                    Err(error) => format!("visit failed {error}"),
                });
            }
            _ => bail!("bad step {step}"),
        }
    }
    let mut misc = Misc::new();
    misc.set_close_reason("".into());
    send(copier.s, |m| m.set_misc(misc)).await
}

impl Copier<'_> {
    fn next_id(&mut self) -> i32 {
        self.last_id += 1;
        self.last_id
    }

    async fn act(&mut self, fill: impl FnOnce(&mut FileAction)) -> ResultType<()> {
        let mut action = FileAction::new();
        fill(&mut action);
        send(self.s, |m| m.set_file_action(action)).await
    }

    /// The next answer of the machine about files. Goes on sending files meanwhile.
    async fn next(&mut self) -> ResultType<message::Union> {
        loop {
            tokio::select! {
                msg = receive(self.s) => match msg?.union {
                    Some(message::Union::TestDelay(probe)) if !probe.from_client => {
                        send(self.s, |m| m.set_test_delay(probe)).await?;
                    }
                    Some(message::Union::Misc(misc)) if misc.has_close_reason() => {
                        bail!("the machine ended it: {}", misc.close_reason())
                    }
                    Some(union @ (message::Union::FileAction(_) | message::Union::FileResponse(_))) => return Ok(union),
                    _ => {}
                },
                _ = tokio::time::sleep(std::time::Duration::from_micros(100)), if !self.read_jobs.is_empty() => {
                    let before = self.read_jobs[0].transferred();
                    fs::handle_read_jobs(&mut self.read_jobs, self.s).await?;
                    if self.read_jobs.first().is_some_and(|job| job.transferred() != before) {
                        self.blocks += 1;
                    }
                    if self.blocks >= CUT_AFTER {
                        // Lets `copy` look whether to stop here.
                        return Ok(message::Union::FileAction(FileAction::new()));
                    }
                }
            }
        }
    }

    async fn listing(&mut self) -> ResultType<()> {
        let message::Union::FileResponse(response) = self.next().await? else { bail!("no listing") };
        match response.union {
            Some(file_response::Union::Dir(dir)) => {
                fs::download::validate_listing(&dir.entries, false)?;
                let mut names: Vec<_> = dir.entries.iter().map(|entry| entry.name.as_str()).collect();
                names.sort();
                tell(&format!("visit folder {} {}", dir.path, names.join(",")));
            }
            Some(file_response::Union::Error(error)) => tell(&format!("visit failed {}", error.error)),
            other => bail!("unexpected {other:?}"),
        }
        Ok(())
    }

    /// The end of an action that is no transfer.
    async fn outcome(&mut self, id: i32) -> ResultType<Outcome> {
        let message::Union::FileResponse(response) = self.next().await? else { bail!("no answer") };
        match response.union {
            Some(file_response::Union::Done(done)) if done.id == id => Ok(Ok(())),
            Some(file_response::Union::Error(error)) if error.id == id => Ok(Err(error.error)),
            other => bail!("unexpected {other:?}"),
        }
    }

    async fn report(&mut self, id: i32) -> ResultType<()> {
        tell(&match self.outcome(id).await? {
            Ok(()) => "visit did".to_owned(),
            Err(error) => format!("visit failed {error}"),
        });
        Ok(())
    }

    /// First each file in the folder, and then the empty folders.
    async fn remove(&mut self, path: &str) -> ResultType<Outcome> {
        let id = self.next_id();
        let request = ReadAllFiles { id, path: path.into(), include_hidden: true, ..Default::default() };
        self.act(|a| a.set_all_files(request)).await?;
        let message::Union::FileResponse(response) = self.next().await? else { bail!("no list") };
        let files = match response.union {
            Some(file_response::Union::Dir(dir)) if dir.id == id => dir.entries,
            Some(file_response::Union::Error(error)) => return Ok(Err(error.error)),
            other => bail!("unexpected {other:?}"),
        };
        for (i, file) in files.iter().enumerate() {
            let path = format!("{path}/{}", file.name);
            let request = FileRemoveFile { id, path, file_num: i as i32, ..Default::default() };
            self.act(|a| a.set_remove_file(request)).await?;
            if let Err(error) = self.outcome(id).await? {
                return Ok(Err(error));
            }
        }
        let request = FileRemoveDir { id, path: path.into(), recursive: true, ..Default::default() };
        self.act(|a| a.set_remove_dir(request)).await?;
        self.outcome(id).await
    }

    /// `None` if it was cut.
    async fn copy(&mut self, up: bool, from: &str, to: &str, how: &str) -> ResultType<Option<Outcome>> {
        let id = self.next_id();
        let detects = fs::can_enable_overwrite_detection(self.version);
        let kind = fs::JobType::Generic;
        let strategy = match how {
            "replace" => Some(true),
            // A user who goes on keeps what is whole. A partial file is not a matter of this.
            "keep" | "resume" => Some(false),
            _ => None,
        };
        if up {
            let source = fs::DataSource::FilePath(PathBuf::from(from));
            let mut job = TransferJob::new_read(id, kind, to.into(), source, 0, true, false, detects)?;
            job.is_resume = how == "resume";
            job.set_overwrite_strategy(strategy);
            let request = fs::new_receive(id, to.into(), 0, job.files().clone(), job.total_size());
            self.read_jobs.push(job);
            self.s.send(&request).await?;
        } else {
            fs::download::validate_download_name(from, false)?;
            let target = fs::DataSource::FilePath(PathBuf::from(to));
            let mut job = TransferJob::new_write(id, kind, from.into(), target, 0, true, true, detects);
            job.is_resume = how == "resume";
            job.set_overwrite_strategy(strategy);
            self.write_jobs.push(job);
            let mut request = fs::new_send(id, kind, from.into(), 0, true);
            request.mut_file_action().mut_send().skip_unreadable = true;
            self.s.send(&request).await?;
        }
        loop {
            if how == "cut" && self.blocks >= CUT_AFTER {
                return Ok(None);
            }
            match self.next().await? {
                message::Union::FileAction(action) => {
                    if let Some(file_action::Union::SendConfirm(confirm)) = action.union {
                        if let Some(job) = fs::get_job(confirm.id, &mut self.read_jobs) {
                            job.confirm(&confirm).await;
                        }
                    }
                }
                message::Union::FileResponse(response) => match response.union {
                    Some(file_response::Union::Dir(dir)) => {
                        let job = fs::get_job(dir.id, &mut self.write_jobs).ok_or_else(|| anyhow!("no job"))?;
                        job.set_files(dir.entries)?;
                        job.set_finished_size_on_resume();
                    }
                    Some(file_response::Union::Digest(digest)) => self.on_digest(digest).await?,
                    Some(file_response::Union::Block(block)) => {
                        self.blocks += !block.data.is_empty() as usize;
                        let job = fs::get_job(block.id, &mut self.write_jobs).ok_or_else(|| anyhow!("no job"))?;
                        job.write(block).await?;
                    }
                    Some(file_response::Union::Done(done)) => {
                        let mut error = None;
                        if let Some(job) = fs::remove_job(done.id, &mut self.write_jobs) {
                            error = job.finish_download().err().map(|e| e.to_string()).or_else(|| job.job_error());
                        }
                        return Ok(Some(error.map_or(Ok(()), Err)));
                    }
                    Some(file_response::Union::Error(error)) => {
                        fs::remove_job(error.id, &mut self.write_jobs);
                        fs::remove_job(error.id, &mut self.read_jobs);
                        return Ok(Some(Err(error.error)));
                    }
                    other => bail!("unexpected {other:?}"),
                },
                other => bail!("unexpected {other:?}"),
            }
        }
    }

    /// A file is there already, here or at the machine, or the machine offers one.
    async fn on_digest(&mut self, digest: FileTransferDigest) -> ResultType<()> {
        let (jobs, found) = if digest.is_upload {
            (&mut self.read_jobs, DigestCheckResult::NeedConfirm(digest.clone()))
        } else {
            let job = fs::get_job(digest.id, &mut self.write_jobs).ok_or_else(|| anyhow!("no job"))?;
            job.set_digest(digest.file_size, digest.last_modified);
            // `is_support_file_transfer_resume_num`.
            let resumes = self.version >= crate::get_version_number("1.4.2");
            let found = job.download_digest(resumes, &digest)?;
            (&mut self.write_jobs, found)
        };
        let job = fs::get_job(digest.id, jobs).ok_or_else(|| anyhow!("no job"))?;
        let mut confirms = true;
        let union = match found {
            DigestCheckResult::IsSame => Answer::Skip(true),
            DigestCheckResult::NoSuchFile => {
                confirms = false;
                Answer::OffsetBlk(0)
            }
            DigestCheckResult::NeedConfirm(found) => {
                if found.is_identical && job.is_resume && found.transferred_size > 0 {
                    Answer::OffsetBlk(found.transferred_size as _)
                } else {
                    self.asked += 1;
                    match job.default_overwrite_strategy() {
                        Some(true) => Answer::OffsetBlk(0),
                        Some(false) => Answer::Skip(true),
                        // Where RustDesk asks its user.
                        None => bail!("{} is there already", digest.file_num),
                    }
                }
            }
        };
        let answer = FileTransferSendConfirmRequest {
            id: digest.id,
            file_num: digest.file_num,
            union: Some(union),
            ..Default::default()
        };
        if confirms {
            job.confirm(&answer).await;
        }
        self.s.send(&new_send_confirm(answer)).await
    }
}
