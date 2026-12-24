//! A session for files on the controlled machine. RustDesk's connection passes most of the
//! work to its connection manager; both are one task here. What the manager does is RustDesk's
//! own code, and so is reading and writing files (`fs`). `Files::receive` is written from
//! `Connection::on_message`, without logs and audits.
#![allow(dead_code)]
use crate::{config::Config, fs, log, message::*, ResultType, Stream};
use anyhow::bail;
use protobuf::Message as _;
use std::path::{Component, Path, PathBuf};
use tokio::{sync::mpsc::UnboundedSender, task::spawn_blocking};

/// What the manager tells the connection.
pub enum Data {
    RawMessage(Vec<u8>),
    ReadJobInitResult { id: i32, file_num: i32, include_hidden: bool, conn_id: i32, result: Result<Vec<u8>, String> },
    AllFilesResult { id: i32, conn_id: i32, path: String, result: Result<Vec<u8>, String> },
}

macro_rules! allow_err {
    ($e:expr) => {
        drop($e)
    };
}

use fs::{is_write_need_confirmation, new_send_confirm, serialize_transfer_job, DigestCheckResult};
use fs::{get_string, TransferJob};

mod ipc {
    pub use super::FS;
}
use bytes::Bytes;

fn check_file_count_limit(count: usize) -> Result<(), String> {
    match count {
        0..=10_000 => Ok(()),
        _ => Err(format!("file transfer rejected: too many files ({count} files exceeds limit of 10000)")),
    }
}

include!(concat!(env!("OUT_DIR"), "/manager.rs"));

pub struct Files {
    version: String,
    read_jobs: Vec<TransferJob>,
    write_jobs: Vec<TransferJob>,
    tx: UnboundedSender<Data>,
}

impl Files {
    pub fn new(lr: &LoginRequest, tx: UnboundedSender<Data>) -> Self {
        Self { version: lr.version.clone(), read_jobs: vec![], write_jobs: vec![], tx }
    }

    /// Answers a login with the folder it names, or the home folder.
    pub async fn open(&mut self, wanted: &FileTransfer) -> ResultType<()> {
        let exists = !wanted.dir.is_empty() && Path::new(&wanted.dir).is_dir();
        let dir = if exists { wanted.dir.clone() } else { String::new() };
        self.manage(FS::ReadDir { dir, include_hidden: wanted.show_hidden }).await
    }

    pub fn is_reading(&self) -> bool {
        !self.read_jobs.is_empty()
    }

    /// Sends the next block, like the connection's `file_timer`.
    pub async fn read(&mut self, s: &mut Stream) -> ResultType<()> {
        fs::handle_read_jobs(&mut self.read_jobs, s).await.map(|_| ())
    }

    async fn manage(&mut self, action: FS) -> ResultType<()> {
        // Not in RustDesk: a mistake in a test must not reach other files.
        let path = match &action {
            FS::ReadEmptyDirs { dir: path, .. }
            | FS::ReadDir { dir: path, .. }
            | FS::RemoveDir { path, .. }
            | FS::RemoveFile { path, .. }
            | FS::CreateDir { path, .. }
            | FS::NewWrite { path, .. }
            | FS::Rename { path, .. } => path.as_str(),
            _ => "",
        };
        check(path)?;
        handle_fs(action, &mut self.write_jobs, &mut self.read_jobs, &self.tx, None, 0).await;
        Ok(())
    }

    pub async fn receive(&mut self, s: &mut Stream, union: message::Union) -> ResultType<()> {
        // Files are compared before they are replaced from this version on.
        let detects = fs::can_enable_overwrite_detection(crate::get_version_number(&self.version));
        match union {
            message::Union::FileAction(action) => match action.union {
                Some(file_action::Union::ReadEmptyDirs(rd)) => {
                    self.manage(FS::ReadEmptyDirs { dir: rd.path, include_hidden: rd.include_hidden }).await?
                }
                Some(file_action::Union::ReadDir(rd)) => {
                    self.manage(FS::ReadDir { dir: rd.path, include_hidden: rd.include_hidden }).await?
                }
                Some(file_action::Union::AllFiles(f)) => {
                    check(&f.path)?;
                    let answer = match fs::get_recursive_files(&f.path, f.include_hidden) {
                        Err(err) => fs::new_error(f.id, err, -1),
                        Ok(files) => match check_file_count_limit(files.len()) {
                            Err(err) => fs::new_error(f.id, err, -1),
                            Ok(()) => fs::new_dir(f.id, f.path, files),
                        },
                    };
                    s.send(&answer).await?;
                }
                Some(file_action::Union::Send(r)) => {
                    check(&r.path)?;
                    let source = fs::DataSource::FilePath(PathBuf::from(&r.path));
                    let kind = fs::JobType::from_proto(r.file_type);
                    let job = TransferJob::new_read(
                        r.id, kind, "".to_string(), source, r.file_num, r.include_hidden, false, detects,
                    );
                    match job {
                        Err(err) => s.send(&fs::new_error(r.id, err, 0)).await?,
                        Ok(job) if check_file_count_limit(job.files().len()).is_err() => {
                            s.send(&fs::new_error(r.id, "too many files", -1)).await?
                        }
                        Ok(mut job) => {
                            s.send(&fs::new_dir(r.id, r.path, job.files().to_owned())).await?;
                            job.is_remote = true;
                            job.skip_unreadable = r.skip_unreadable;
                            self.read_jobs.push(job);
                        }
                    }
                }
                Some(file_action::Union::Receive(r)) => {
                    self.manage(FS::NewWrite {
                        path: r.path,
                        id: r.id,
                        file_num: r.file_num,
                        files: r.files.into_iter().map(|f| (f.name, f.modified_time)).collect(),
                        overwrite_detection: detects,
                        total_size: r.total_size,
                        conn_id: 0,
                    })
                    .await?
                }
                Some(file_action::Union::RemoveDir(d)) => {
                    self.manage(FS::RemoveDir { path: d.path, id: d.id, recursive: d.recursive }).await?
                }
                Some(file_action::Union::RemoveFile(f)) => {
                    self.manage(FS::RemoveFile { path: f.path, id: f.id, file_num: f.file_num }).await?
                }
                Some(file_action::Union::Create(c)) => self.manage(FS::CreateDir { path: c.path, id: c.id }).await?,
                Some(file_action::Union::Rename(r)) => {
                    self.manage(FS::Rename { id: r.id, path: r.path, new_name: r.new_name }).await?
                }
                Some(file_action::Union::Cancel(c)) => {
                    self.manage(FS::CancelWrite { id: c.id }).await?;
                    self.manage(FS::CancelRead { id: c.id, conn_id: 0 }).await?;
                    fs::remove_job(c.id, &mut self.read_jobs);
                }
                Some(file_action::Union::SendConfirm(r)) => match fs::get_job(r.id, &mut self.read_jobs) {
                    Some(job) => {
                        job.confirm(&r).await;
                    }
                    None => self.manage(FS::SendConfirm(r.write_to_bytes()?)).await?,
                },
                _ => {}
            },
            message::Union::FileResponse(response) => match response.union {
                Some(file_response::Union::Block(b)) => {
                    self.manage(FS::WriteBlock {
                        id: b.id,
                        file_num: b.file_num,
                        data: b.data,
                        compressed: b.compressed,
                    })
                    .await?
                }
                Some(file_response::Union::Done(d)) => {
                    self.manage(FS::WriteDone { id: d.id, file_num: d.file_num }).await?
                }
                Some(file_response::Union::Digest(d)) => {
                    self.manage(FS::CheckDigest {
                        id: d.id,
                        file_num: d.file_num,
                        file_size: d.file_size,
                        last_modified: d.last_modified,
                        is_upload: true,
                        is_resume: d.is_resume,
                    })
                    .await?
                }
                Some(file_response::Union::Error(e)) => {
                    self.manage(FS::WriteError { id: e.id, file_num: e.file_num, err: e.error }).await?
                }
                _ => {}
            },
            _ => {}
        }
        Ok(())
    }
}

/// Refuses paths outside the test's folder. An empty one means that folder itself.
fn check(path: &str) -> ResultType<()> {
    let path = Path::new(path);
    let plain = !path.components().any(|part| matches!(part, Component::ParentDir));
    if !path.as_os_str().is_empty() && !(plain && path.starts_with(Config::get_home())) {
        bail!("{} is outside of the test's folder", path.display());
    }
    Ok(())
}
