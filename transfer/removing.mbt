///|
/// Requests to remove files that may be unanswered at once.
const REMOVE_WINDOW : Int32 = 32

///|
/// Removes a folder at the host: its files one by one, then what is left.
priv struct RemoveJob {
  tally : Tally
  path : String
  host : System
  here : System
  mut listed : Bool
  mut next : Int32
  mut answered : Int32
  mut removing_folder : Bool
  mut over : Bool
}

///|
fn RemoveJob::RemoveJob(
  id~ : Int32,
  path~ : String,
  host~ : System,
  here~ : System,
) -> RemoveJob {
  {
    tally: Tally(id),
    path,
    host,
    here,
    listed: false,
    next: 0,
    answered: 0,
    removing_folder: false,
    over: false,
  }
}

///|
fn RemoveJob::on_list(
  self : RemoveJob,
  files : Array[Entry],
  ctx : Context,
) -> Unit {
  guard !self.listed else { return }
  let id = self.tally.id
  if self.tally.start(files, ctx.limits) is Some(reason) {
    return self.fail(reason, ctx)
  }
  self.listed = true
  let single = files is [{ name: "", .. }]
  if !single {
    for file in files {
      // Only the names of its own rules: these files stay at the host.
      let _ = split_name(file.name, peer=self.host, here=self.here) catch {
        _ => return self.fail("refused the name \{file.name.escape()}", ctx)
      }
    }
  }
  ctx.emit(Started(id~, files=files.length(), bytes=self.tally.total))
  self.go_on(ctx)
}

///|
fn RemoveJob::go_on(self : RemoveJob, ctx : Context) -> Unit {
  let id = self.tally.id
  let files = self.tally.files
  while self.next < files.length() && self.next - self.answered < REMOVE_WINDOW {
    let path = join_path(self.path, files[self.next].name, system=self.host)
    ctx.act(RemoveFile(@proto.FileRemoveFile(id, path, self.next)))
    self.next += 1
  }
  guard self.answered == files.length() else { return }
  if files is [{ name: "", .. }] {
    self.finish(ctx)
  } else {
    self.removing_folder = true
    ctx.act(RemoveDir(@proto.FileRemoveDir(id, self.path, true)))
  }
}

///|
/// The host did one action, or says why not.
fn RemoveJob::on_answer(
  self : RemoveJob,
  file : Int32,
  reason : String?,
  ctx : Context,
) -> Unit {
  if self.removing_folder || !self.listed {
    match reason {
      Some(reason) => {
        ctx.emit(Failed(id=self.tally.id, reason=shorten(reason)))
        self.over = true
      }
      None if self.listed => self.finish(ctx)
      None => ()
    }
    return
  }
  // It answers in order, so any other number is wrong.
  guard file == self.answered && file < self.next else { return }
  match reason {
    Some(reason) => self.tally.file_failed(file, shorten(reason), ctx)
    None => self.tally.file_done(file, ctx)
  }
  self.answered += 1
  self.go_on(ctx)
}

///|
fn RemoveJob::finish(self : RemoveJob, ctx : Context) -> Unit {
  ctx.emit(Finished(id=self.tally.id, self.tally.totals()))
  self.over = true
}

///|
fn RemoveJob::fail(self : RemoveJob, reason : String, ctx : Context) -> Unit {
  ctx.emit(Failed(id=self.tally.id, reason~))
  self.over = true
}
