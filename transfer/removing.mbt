///|
/// Requests to remove files that may be unanswered at once.
const REMOVE_WINDOW : Int32 = 32

///|
/// Something in a folder that the user agreed to remove.
#derive(Eq, Debug)
pub(all) struct Doomed {
  /// As it was listed.
  entry : Entry
  /// What is in it, if it is a folder: those of `Counted`.
  files : Array[Entry]
}

///|
const CHANGED : String = "it has changed since the question"

///|
priv enum Step {
  /// Compare what is in the folder with what the user agreed to.
  Look(Doomed)
  /// By its number in the tally.
  File(Int32)
  /// A folder without files, or on Windows a link to a folder.
  Folder(Int32, Doomed)
}

///|
priv enum RemoveState {
  /// Looks whether the things are still what they were.
  Checking
  Working
  /// Waits for the files in a folder.
  Looking(Doomed)
  /// Waits until a folder is removed.
  Emptying(Int32, Doomed)
  /// Looks which folders are gone: RustDesk does not say when one stays.
  Verifying
}

///|
/// Removes things in one folder at the host: a folder's files one by one, then
/// what is left of it.
///
/// Nothing is removed that the user was not asked about. A folder with new files
/// stays as it is, and so does what is no longer of the same kind. A link must
/// never be taken for a folder: RustDesk would go through it.
priv struct RemoveJob {
  /// The files in the folders and, after them, the things themselves.
  tally : Tally
  folder : String
  items : Array[Doomed]
  host : System
  steps : @deque.Deque[Step]
  /// Files that somebody else has removed since.
  gone : Map[String, Unit]
  /// Numbers of the files whose answers are missing, in order.
  sent : @deque.Deque[Int32]
  /// Folders the host says it has removed.
  emptied : Array[(Int32, Doomed)]
  /// Whether a file of the current folder stays.
  mut kept : Bool
  mut state : RemoveState
  mut over : Bool
}

///|
fn RemoveJob::RemoveJob(
  id~ : Int32,
  folder~ : String,
  host~ : System,
  items : Array[Doomed],
) -> RemoveJob {
  {
    tally: Tally(id),
    folder,
    items,
    host,
    steps: Deque([]),
    gone: Map([]),
    sent: Deque([]),
    emptied: [],
    kept: false,
    state: Checking,
    over: false,
  }
}

///|
/// Says that one of the things stays as it is.
fn RemoveJob::keep(
  self : RemoveJob,
  item : Doomed,
  reason : String,
  ctx : Context,
) -> Unit {
  self.tally.failed += 1
  self.tally.skipped += item.files.length()
  let name = item.entry.name
  ctx.emit(FileFailed(id=self.tally.id, file=-1, name~, reason~))
}

///|
/// Takes the folder that the things are in, first before anything is removed and
/// then after.
fn RemoveJob::on_folder(
  self : RemoveJob,
  listed : Result[Array[Entry], String],
  ctx : Context,
) -> Unit {
  let kinds : Map[String, Kind] = Map([])
  match listed {
    Ok(entries) =>
      for entry in entries {
        kinds[entry.name] = entry.kind
      }
    Err(reason) => return self.fail(reason, ctx)
  }
  if self.state is Verifying {
    for folder in self.emptied {
      let (file, item) = folder
      if kinds.contains(item.entry.name) {
        self.tally.file_failed(file, "some of it is still there", ctx)
      } else {
        self.tally.file_done(file, ctx)
      }
    }
    return self.finish(ctx)
  }
  guard self.state is Checking else { return }
  let files = []
  for item in self.items {
    let entry = item.entry
    match kinds.get(entry.name) {
      None => {
        self.keep(item, "it is not there any more", ctx)
        continue
      }
      Some(kind) if kind != entry.kind => {
        self.keep(item, CHANGED, ctx)
        continue
      }
      _ => ()
    }
    if entry.kind is Folder {
      self.steps.push_back(Look(item))
      for file in item.files {
        self.steps.push_back(File(files.length()))
        files.push({ ..file, name: "\{entry.name}/\{file.name}", })
      }
      self.steps.push_back(Folder(files.length(), item))
    } else if entry.kind is FolderLink && self.host is Windows {
      self.steps.push_back(Folder(files.length(), item))
    } else {
      self.steps.push_back(File(files.length()))
    }
    files.push(entry)
  }
  if self.tally.start(files, ctx.limits) is Some(reason) {
    return self.fail(reason, ctx)
  }
  ctx.emit(
    Started(id=self.tally.id, files=files.length(), bytes=self.tally.total),
  )
  self.state = Working
  self.go_on(ctx)
}

///|
fn RemoveJob::path(self : RemoveJob, name : String) -> String {
  join_path(self.folder, name, system=self.host)
}

///|
/// Sends what can be sent now.
fn RemoveJob::go_on(self : RemoveJob, ctx : Context) -> Unit {
  let id = self.tally.id
  while self.state is Working {
    // Only files need not wait for the answers to earlier ones.
    if self.sent.length() >= REMOVE_WINDOW ||
      (self.sent.length() > 0 && !(self.steps.front() is Some(File(_)))) {
      return
    }
    match self.steps.pop_front() {
      Some(Look(item)) => {
        self.state = Looking(item)
        let path = self.path(item.entry.name)
        ctx.act(AllFiles(@proto.ReadAllFiles(id, path, true)))
      }
      Some(File(file)) => {
        let name = self.tally.name(file)
        if self.gone.contains(name) {
          self.tally.file_skipped(file, ctx)
          continue
        }
        self.sent.push_back(file)
        ctx.act(RemoveFile(@proto.FileRemoveFile(id, self.path(name), file)))
      }
      Some(Folder(file, item)) => {
        if self.kept && item.entry.kind is Folder {
          self.tally.file_failed(file, "some of it is still there", ctx)
          continue
        }
        self.state = Emptying(file, item)
        let path = self.path(item.entry.name)
        // Of a link only the link goes, which is not recursive.
        let recursive = item.entry.kind is Folder
        ctx.act(RemoveDir(@proto.FileRemoveDir(id, path, recursive)))
      }
      None =>
        if self.emptied.is_empty() {
          self.finish(ctx)
          return
        } else {
          self.state = Verifying
        }
    }
  }
}

///|
/// Takes the files that are in a folder now.
fn RemoveJob::on_files(
  self : RemoveJob,
  files : Array[Entry],
  ctx : Context,
) -> Unit {
  guard self.state is Looking(item) else { return }
  self.state = Working
  let now = Map([ for file in files => (file.name, ()) ])
  let known = Map([ for file in item.files => (file.name, ()) ])
  if files.iter().any(file => !known.contains(file.name)) {
    self.skip_folder(item, CHANGED, ctx)
  } else {
    self.kept = false
    for file in item.files {
      if !now.contains(file.name) {
        self.gone["\{item.entry.name}/\{file.name}"] = ()
      }
    }
  }
  self.go_on(ctx)
}

///|
/// Leaves a folder as it is, whose steps come next.
fn RemoveJob::skip_folder(
  self : RemoveJob,
  item : Doomed,
  reason : String,
  ctx : Context,
) -> Unit {
  while self.steps.pop_front() is Some(File(file)) {
    self.tally.skipped += 1
    self.tally.pass(file)
  }
  self.tally.failed += 1
  let name = item.entry.name
  ctx.emit(FileFailed(id=self.tally.id, file=-1, name~, reason~))
}

///|
/// The host did one action, or says why not.
fn RemoveJob::on_answer(
  self : RemoveJob,
  file : Int32,
  reason : String?,
  ctx : Context,
) -> Unit {
  let reason = reason.map(shorten)
  match self.state {
    Working => {
      guard self.sent.front() is Some(expected) else { return }
      if file != expected {
        // It answers in order. An error for no file in particular is for all.
        if reason is Some(reason) {
          self.fail(reason, ctx)
        }
        return
      }
      self.sent.pop_front() |> ignore
      match reason {
        Some(reason) => {
          self.kept = true
          self.tally.file_failed(file, reason, ctx)
        }
        None => self.tally.file_done(file, ctx)
      }
    }
    Looking(item) => {
      guard reason is Some(reason) else { return }
      self.state = Working
      self.skip_folder(item, reason, ctx)
    }
    Emptying(number, item) => {
      self.state = Working
      match reason {
        Some(reason) => self.tally.file_failed(number, reason, ctx)
        None => self.emptied.push((number, item))
      }
    }
    Checking | Verifying => return
  }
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

///|
/// Checks the name of something that exists on `system`, to remove it or to give
/// it another name there. Unlike `split_name` it takes unfinished files, and on
/// Unix names with a backslash.
fn split_existing(
  name : String,
  system : System,
) -> Array[String] raise TransferError {
  let parts = []
  for part in unify(name, system).split("/") {
    check_existing(part, system is Windows)
    parts.push(part.to_owned())
  }
  if parts.length() > MAX_DEPTH {
    raise bad_name(name[:name.length().min(100)], "too many folders")
  }
  parts
}
