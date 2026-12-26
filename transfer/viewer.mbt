///|
/// File transfer from the viewer's side.
///
/// It does no I/O. After every call, send what `take_outgoing` returns, in
/// order, and carry out what `next_operation` returns until that is `None`.
/// Do so before giving it more messages: they wait in memory for the disk.
struct Viewer {
  jobs : Jobs
  ctx : Context
  peer_version : Int64
  peer : System
  here : System
  /// What to do with the listings the host owes us, in order: only the path in
  /// them tells one from another.
  listings : @deque.Deque[Asked]
  /// Downloaded folders whose empty folders the host will list.
  folders : Array[EmptyFolders]
  /// Ids of actions that have one answer.
  actions : Map[Int32, Unit]
  /// Ids of folders whose files are to be listed.
  counts : Map[Int32, Unit]
}

///|
/// A listing on its way.
priv enum Asked {
  Shown
  /// Asked for by ourselves, to look before something changes.
  Checked(String, (Result[Array[Entry], String]) -> Unit)
}

///|
priv struct EmptyFolders {
  id : Int32
  source : String
  target : Place
}

///|
/// The version from which a RustDesk host asks before replacing files.
const ASKS_FROM : String = "1.1.10"

///|
const LISTS_EMPTY_FOLDERS_FROM : String = "1.3.3"

///|
const RESUMES_FROM : String = "1.4.2"

///|
/// Older hosts put an earlier unfinished file in the place of one left out.
const ALLOWS_GAPS_FROM : String = "1.5.6"

///|
/// What `LoginRequest.union` carries for a session that transfers files. The
/// host answers the login with a listing of `folder`, or of the user's home
/// folder if that is empty or missing, so pass it on to a `Viewer`.
pub fn login_request(
  folder~ : String = "",
  hidden~ : Bool = false,
) -> @proto.LoginRequest_Union {
  FileTransfer(@proto.FileTransfer(folder, hidden))
}

///|
/// `peer_version` and `peer_platform` are those of `PeerInfo`.
///
/// `compress` makes a zstd frame. `decompress` must fail when the result would
/// be longer than `limit`.
pub fn Viewer::Viewer(
  peer_version~ : String,
  peer_platform~ : String,
  here~ : System,
  compress~ : (BytesView) -> Bytes,
  decompress~ : (BytesView, Int32) -> Bytes raise,
  limits~ : Limits = Limits(),
) -> Viewer {
  let ctx = Context(viewer=true, compress~, decompress~, limits~)
  {
    jobs: Jobs(ctx),
    ctx,
    peer_version: @session.version_number(peer_version),
    peer: System::parse(peer_platform),
    here,
    // The one after the login.
    listings: Deque([Shown]),
    folders: [],
    actions: Map([]),
    counts: Map([]),
  }
}

///|
fn Viewer::peer_is_from(self : Viewer, version : String) -> Bool {
  self.peer_version >= @session.version_number(version)
}

///|
/// Whether unfinished downloads can be continued.
pub fn Viewer::can_resume(self : Viewer) -> Bool {
  self.peer_is_from(RESUMES_FROM)
}

///|
fn check_path(path : String) -> Unit raise TransferError {
  if path == "" || path.contains_char('\u{0}') {
    raise BadPath(path.escape())
  }
}

///|
/// Asks for a listing. An empty `path` means the user's home folder.
pub fn Viewer::list_folder(
  self : Viewer,
  path : String,
  hidden~ : Bool = false,
) -> Unit {
  self.listings.push_back(Shown)
  self.ctx.act(ReadDir(@proto.ReadDir(path, hidden)))
}

///|
/// Looks into a folder, hidden files included, without showing it.
fn Viewer::check_folder(
  self : Viewer,
  path : String,
  done : (Result[Array[Entry], String]) -> Unit,
) -> Unit {
  self.listings.push_back(Checked(path, done))
  self.ctx.act(ReadDir(@proto.ReadDir(path, true)))
}

///|
fn Viewer::act(
  self : Viewer,
  action : (Int32) -> @proto.FileAction_Union,
) -> Int32 {
  let id = self.ctx.new_id()
  self.actions[id] = ()
  self.ctx.act(action(id))
  id
}

///|
/// Creates a folder at the host, with those above it. Ends with `Completed` or
/// `Failed`.
pub fn Viewer::create_folder(
  self : Viewer,
  path : String,
) -> Int32 raise TransferError {
  check_path(path)
  self.act(id => Create(@proto.FileDirCreate(id, path)))
}

///|
/// Gives something in `folder` at the host another name, unless that is taken.
/// Ends with `Completed` or `Failed`.
///
/// RustDesk's hosts replace what has the name already, except on Android, so this
/// looks first. Something that takes the name in the moment after that is lost.
pub fn Viewer::rename(
  self : Viewer,
  folder : String,
  entry : Entry,
  name : String,
) -> Int32 raise TransferError {
  check_path(folder)
  check_existing(entry.name, self.peer is Windows)
  check_part(name, self.peer is Windows)
  if name == entry.name {
    raise bad_name(name, "is the name it has")
  }
  let id = self.ctx.new_id()
  let fail = reason => self.ctx.emit(Failed(id~, reason~))
  let path = join_path(folder, entry.name, system=self.peer)
  let go = () => {
    self.actions[id] = ()
    self.ctx.act(Rename(@proto.FileRename(id, path, name)))
  }
  self.check_folder(folder, listed => {
    let entries = match listed {
      Ok(entries) => entries
      Err(reason) => return fail(reason)
    }
    let found = entries.iter().find_first(other => other.name == entry.name)
    guard found is Some({ kind, .. }) else {
      return fail("it is not there any more")
    }
    if kind != entry.kind {
      return fail("it has changed since it was listed")
    }
    // Many disks ignore case.
    let lower = name.to_lower()
    if entries
      .iter()
      .any(other => other.name != entry.name && other.name.to_lower() == lower) {
      return fail(TAKEN)
    }
    if self.peer is Windows || entry.name.to_lower() == lower {
      return go()
    }
    // A Mac also takes different spellings of "é" for the same name. Only the
    // disk itself knows.
    self.check_folder(join_path(folder, name, system=self.peer), probed => {
      match probed {
        Err(reason) if is_missing(reason) => go()
        Err(reason) if reason.contains("os error 20)") => fail(TAKEN)
        Err(reason) if reason == "not a folder" => fail(TAKEN)
        Ok(_) => fail(TAKEN)
        Err(reason) => fail(reason)
      }
    })
  })
  id
}

///|
const TAKEN : String = "the name is taken"

///|
/// Whether a host says that nothing is there: RustDesk on Unix, or ours.
fn is_missing(reason : String) -> Bool {
  reason.contains("(os error 2)") || reason == "no such file or folder"
}

///|
/// Asks for all files below a folder at the host, to tell the user what removing
/// it means. Ends with `Counted` or `Failed`.
pub fn Viewer::list_files(
  self : Viewer,
  path : String,
) -> Int32 raise TransferError {
  check_path(path)
  let id = self.ctx.new_id()
  self.counts[id] = ()
  self.ctx.act(AllFiles(@proto.ReadAllFiles(id, path, true)))
  id
}

///|
/// Removes things in `folder` at the host for good. Links go, but never what is
/// behind them. Ask the user first, with the files of folders from `list_files`:
/// a folder that has got others since stays as it is.
///
/// Ends with `Finished`, or with `Failed` if the rest was given up. There is a
/// `FileFailed` for each file or folder that stays.
pub fn Viewer::remove(
  self : Viewer,
  folder : String,
  items : Array[Doomed],
) -> Int32 raise TransferError {
  check_path(folder)
  for item in items {
    check_existing(item.entry.name, self.peer is Windows)
    if item.entry.kind is Drive {
      raise bad_name(item.entry.name, "is a drive")
    }
    for file in item.files {
      split_existing(file.name, self.peer) |> ignore
    }
  }
  let id = self.ctx.new_id()
  let job = RemoveJob(id~, folder~, host=self.peer, items)
  self.jobs.all.push(Removing(job))
  self.look_for(job)
  id
}

///|
/// Lets a removal see the folder it works in.
fn Viewer::look_for(self : Viewer, job : RemoveJob) -> Unit {
  self.check_folder(job.folder, listed => {
    if !job.over {
      job.on_folder(listed, self.ctx)
    }
  })
}

///|
/// Takes something from the host for a removal.
fn Viewer::tell_removal(
  self : Viewer,
  job : RemoveJob,
  tell : () -> Unit,
) -> Unit {
  let before = job.state is Verifying
  tell()
  if job.state is Verifying && !before {
    self.look_for(job)
  }
}

///|
/// Fetches the file or folder `path` into the folder `into`, under `name` or
/// the name it has at the host.
///
/// With `resume`, unfinished files are continued if the host can, and files of
/// the same size and time are taken as done. `overwrite` decides about other
/// files that are already here; without it there is a `Conflict` for each.
pub fn Viewer::download(
  self : Viewer,
  path : String,
  into~ : String,
  name? : String,
  hidden~ : Bool = true,
  resuming~ : Bool = false,
  overwrite? : Bool,
) -> Int32 raise TransferError {
  if !self.peer_is_from(ASKS_FROM) {
    raise PeerTooOld
  }
  check_path(path)
  check_path(into)
  let name = match name {
    Some(name) => {
      check_part(name, self.here is Windows)
      name
    }
    None => last_name(path, peer=self.peer, here=self.here)
  }
  let id = self.ctx.new_id()
  let job = ReceiveJob(
    id~,
    slot=self.jobs.new_slot(),
    target={ folder: into, parts: [name], },
    source=path,
    peer=self.peer,
    here=self.here,
    hidden~,
    resuming~,
    continues=self.can_resume(),
    overwrite~,
  )
  self.jobs.all.push(Receiving(job))
  self.ctx.act(
    Send(@proto.FileTransferSendRequest(id, path, hidden, 0, Generic, true)),
  )
  id
}

///|
/// Sends the file or folder `path` to the host, where it becomes `target`: a
/// full path, usually `join_path` of a folder and a name. The options are those
/// of `download`.
pub fn Viewer::upload(
  self : Viewer,
  path : String,
  target~ : String,
  hidden~ : Bool = true,
  resuming~ : Bool = false,
  overwrite? : Bool,
) -> Int32 raise TransferError {
  if !self.peer_is_from(ASKS_FROM) {
    raise PeerTooOld
  }
  check_path(path)
  check_path(target)
  let id = self.ctx.new_id()
  let job = SendJob(
    id~,
    slot=self.jobs.new_slot(),
    source={ folder: path, parts: [], },
    target~,
    hidden~,
    resuming~,
    skip_unreadable=self.peer_is_from(ALLOWS_GAPS_FROM) && !resuming,
    overwrite~,
    first=0,
  )
  self.jobs.all.push(Sending(job))
  id
}

///|
/// Decides about the file of a `Conflict`. With `remember`, the same goes for
/// the rest of this transfer.
pub fn Viewer::answer(
  self : Viewer,
  id : Int32,
  file : Int32,
  overwrite~ : Bool,
  remember~ : Bool = false,
) -> Array[Event] raise TransferError {
  match self.jobs.find(id) {
    Some(Sending({ state: Asking, .. } as job)) if job.file == file => {
      if remember {
        job.overwrite = Some(overwrite)
      }
      job.answer(overwrite, self.ctx)
    }
    Some(Receiving({ state: Asking, .. } as job)) if job.file == file => {
      if remember {
        job.overwrite = Some(overwrite)
      }
      job.answer(overwrite, self.ctx)
      job.pump(self.ctx)
    }
    _ => raise NotAsked
  }
  self.take_events()
}

///|
/// Ends a transfer or the removal of a folder, without an event. The unfinished
/// file is removed, complete ones stay.
pub fn Viewer::cancel(self : Viewer, id : Int32) -> Unit {
  self.counts.remove(id)
  guard self.jobs.find(id) is Some(job) else { return }
  self.ctx.act(Cancel(@proto.FileTransferCancel(id)))
  self.folders.retain(folder => folder.id != id)
  job.stop(discard=true)
  self.jobs.forget_finished()
}

///|
/// A transfer that failed does not get its empty folders either.
fn Viewer::take_events(self : Viewer) -> Array[Event] {
  self.jobs.forget_finished()
  let events = self.ctx.take_events()
  for event in events {
    if event is Failed(id~, ..) {
      self.folders.retain(folder => folder.id != id)
    }
  }
  events
}

///|
/// Call this when the connection ends, then carry out the operations that are
/// left. Unfinished files stay, for a new `Viewer` to `resume`.
pub fn Viewer::stop(self : Viewer) -> Unit {
  self.folders.clear()
  self.actions.clear()
  self.counts.clear()
  self.listings.clear()
  self.jobs.stop()
}

///|
/// Takes a message of the host. Other messages than those about files are
/// ignored, as are answers to transfers that are over.
pub fn Viewer::receive(self : Viewer, message : @proto.Message) -> Array[Event] {
  match message.union {
    FileResponse(response) => self.on_response(response.union)
    FileAction(action) =>
      match action.union {
        SendConfirm(confirm) =>
          if self.jobs.sending(confirm.id) is Some(job) {
            job.on_confirm(confirm, self.ctx)
          }
        NotSet => ()
        _ =>
          self.ctx.emit(Refused("the host asked for something with our files"))
      }
    _ => return []
  }
  self.take_events()
}

///|
fn Viewer::on_response(
  self : Viewer,
  response : @proto.FileResponse_Union,
) -> Unit {
  let ctx = self.ctx
  match response {
    Dir(folder) => self.on_folder(folder)
    EmptyDirs(folders) => self.on_empty_folders(folders)
    Digest({ is_upload: true, .. } as digest) =>
      if self.jobs.sending(digest.id) is Some(job) {
        job.on_existing(digest, ctx)
      }
    Digest(digest) => self.give(digest.id, Digest(digest))
    Block(block) => self.give(block.id, Block(block))
    Done(done) =>
      match self.jobs.find(done.id) {
        Some(Receiving(job)) => job.push(Done(done.file_num), ctx)
        Some(Sending(job)) => job.on_done(ctx)
        Some(Removing(job)) =>
          self.tell_removal(job, () => job.on_answer(done.file_num, None, ctx))
        None => {
          if self.actions.contains(done.id) {
            self.actions.remove(done.id)
            ctx.emit(Completed(id=done.id))
          }
          ctx.folders.remove(done.id)
        }
      }
    Error({ skipped: true, .. } as error) =>
      self.give(error.id, Unreadable(error.file_num, error.error))
    Error(error) => self.on_error(error)
    NotSet => ()
  }
}

///|
fn Viewer::give(self : Viewer, id : Int32, message : Incoming) -> Unit {
  if self.jobs.receiving(id) is Some(job) {
    job.push(message, self.ctx)
  }
}

///|
fn Viewer::on_error(self : Viewer, error : @proto.FileTransferError) -> Unit {
  let ctx = self.ctx
  let reason = shorten(error.error)
  match self.jobs.find(error.id) {
    Some(Receiving(job)) => job.push(Error(error.error), ctx)
    Some(Sending(job)) => {
      ctx.emit(Failed(id=error.id, reason~))
      job.stop()
    }
    Some(Removing(job)) =>
      self.tell_removal(job, () => {
        job.on_answer(error.file_num, Some(error.error), ctx)
      })
    None =>
      if self.actions.contains(error.id) || self.counts.contains(error.id) {
        self.actions.remove(error.id)
        self.counts.remove(error.id)
        ctx.emit(Failed(id=error.id, reason~))
      } else if ctx.folders.get(error.id) is Some(path) {
        ctx.folders.remove(error.id)
        ctx.emit(FolderFailed(path~, reason~))
      } else if error.id == 0 {
        match self.listings.pop_front() {
          Some(Shown) => ctx.emit(ListingFailed(reason))
          Some(Checked(_, done)) => done(Err(reason))
          None => ()
        }
      }
  }
}

///|
fn Viewer::on_folder(self : Viewer, folder : @proto.FileDirectory) -> Unit {
  let ctx = self.ctx
  let entries = folder.entries.map(entry => Entry::from_proto(entry))
  if folder.id <= 0 {
    let wrong = check_listing(entries, self.peer, ctx.limits)
    match (self.listings.pop_front(), wrong) {
      (Some(Shown), None) => ctx.emit(Folder(path=folder.path, entries~))
      (Some(Shown), Some(reason)) => ctx.emit(ListingFailed(reason))
      (Some(Checked(_, done)), Some(reason)) => done(Err(reason))
      (Some(Checked(path, done)), None) =>
        done(
          if path == folder.path {
            Ok(entries)
          } else {
            Err("the machine listed another folder")
          },
        )
      (None, _) => ()
    }
    return
  }
  if self.counts.contains(folder.id) {
    self.counts.remove(folder.id)
    let id = folder.id
    match check_files(entries, self.peer, ctx.limits) {
      None => ctx.emit(Counted(id~, files=entries))
      Some(reason) => ctx.emit(Failed(id~, reason~))
    }
    return
  }
  match self.jobs.find(folder.id) {
    Some(Receiving(job)) => {
      job.on_list(entries, 0, ctx)
      if job.state is CreatingFolder &&
        self.peer_is_from(LISTS_EMPTY_FOLDERS_FROM) {
        self.folders.push({
          id: folder.id,
          source: job.source,
          target: job.target,
        })
        ctx.act(ReadEmptyDirs(@proto.ReadEmptyDirs(job.source, job.hidden)))
      }
    }
    Some(Removing(job)) =>
      self.tell_removal(job, () => job.on_files(entries, ctx))
    _ => ()
  }
}

///|
/// Checks the names of all files below a folder, of which removing makes paths at
/// the host.
fn check_files(files : Array[Entry], peer : System, limits : Limits) -> String? {
  if files.length() > limits.files {
    return Some("too many files: \{files.length()}")
  }
  for file in files {
    let _ = split_existing(file.name, peer) catch {
      _ if file.name == "" => return Some("not a folder")
      _ => return Some("refused the name \{shorten(file.name.escape())}")
    }
  }
  None
}

///|
/// Names in a listing are shown and appended to paths at the host.
fn check_listing(
  entries : Array[Entry],
  peer : System,
  limits : Limits,
) -> String? {
  if entries.length() > limits.files {
    return Some("too many entries: \{entries.length()}")
  }
  for entry in entries {
    let name = entry.name
    let good = match name {
      "" | "." | ".." => false
      ['a'..<='z' | 'A'..<='Z', ':'] if entry.kind is Drive => true
      ['a'..<='z' | 'A'..<='Z', ':', ..] if peer is Windows => false
      _ =>
        !name.contains_char('/') &&
        !name.contains_char('\u{0}') &&
        !(peer is Windows && name.contains_char('\\'))
    }
    if !good {
      return Some("refused the name \{shorten(name.escape())}")
    }
  }
  None
}

///|
fn Viewer::on_empty_folders(
  self : Viewer,
  response : @proto.ReadEmptyDirsResponse,
) -> Unit {
  guard self.folders.search_by(entry => entry.source == response.path)
    is Some(index) else {
    return
  }
  let { source, target, .. } = self.folders.remove(index)
  let ctx = self.ctx
  if response.empty_dirs.length() > ctx.limits.files {
    ctx.emit(FolderFailed(path=source, reason="too many empty folders"))
    return
  }
  let root = unify(source, self.peer).trim_end(chars="/").to_owned()
  let places = []
  for folder in response.empty_dirs {
    let path = unify(folder.path, self.peer).trim_end(chars="/").to_owned()
    if path == root {
      continue
    }
    guard path.strip_prefix(root + "/") is Some(rest) else {
      ctx.emit(FolderFailed(path=folder.path, reason="outside of \{source}"))
      return
    }
    let parts = split_name(rest.to_owned(), peer=self.peer, here=self.here) catch {
      _ => {
        ctx.emit(FolderFailed(path=folder.path, reason="refused the name"))
        return
      }
    }
    places.push((folder.path, target.under(parts)))
  }
  for place in places {
    let (path, place) = place
    self.jobs.add_task(CreateFolder(place), reply => {
      if reply is Failed(reason) {
        ctx.emit(FolderFailed(path~, reason~))
      }
    })
  }
}

///|
/// The messages to send since the last call.
pub fn Viewer::take_outgoing(self : Viewer) -> Array[@proto.Message] {
  let messages = self.ctx.messages
  self.ctx.messages = []
  messages
}

///|
/// The next thing to do with files, and the number to give to `complete` with
/// its result. Several can be under way at once.
///
/// Uploads read only while this is called with `read`: leave it out while
/// earlier messages wait for the network.
pub fn Viewer::next_operation(
  self : Viewer,
  read~ : Bool = true,
) -> (Int32, Operation)? {
  self.jobs.next(read)
}

///|
pub fn Viewer::complete(
  self : Viewer,
  operation : Int32,
  reply : Reply,
) -> Array[Event] {
  self.jobs.complete(operation, reply)
  self.take_events()
}

///|
/// Transfers and removals under way. `now` is any clock in milliseconds; call
/// this about once a second.
pub fn Viewer::progress(self : Viewer, now~ : Int64) -> Array[Progress] {
  self.jobs.progress(now)
}

///|
/// Whether no transfer or removal is left and all files are closed.
pub fn Viewer::is_idle(self : Viewer) -> Bool {
  self.jobs.is_idle()
}
