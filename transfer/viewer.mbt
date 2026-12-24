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
  /// Listings the host owes us.
  mut listings : Int32
  /// Downloaded folders whose empty folders the host will list.
  folders : Array[EmptyFolders]
  /// Ids of actions that have one answer.
  actions : Map[Int32, Unit]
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
    listings: 1,
    folders: [],
    actions: Map([]),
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
  self.listings += 1
  self.ctx.act(ReadDir(@proto.ReadDir(path, hidden)))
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
/// `Failed`, like `remove_file` and `rename`.
pub fn Viewer::create_folder(
  self : Viewer,
  path : String,
) -> Int32 raise TransferError {
  check_path(path)
  self.act(id => Create(@proto.FileDirCreate(id, path)))
}

///|
pub fn Viewer::remove_file(
  self : Viewer,
  path : String,
) -> Int32 raise TransferError {
  check_path(path)
  self.act(id => RemoveFile(@proto.FileRemoveFile(id, path, 0)))
}

///|
pub fn Viewer::rename(
  self : Viewer,
  path : String,
  name : String,
) -> Int32 raise TransferError {
  check_path(path)
  check_part(name, self.peer is Windows)
  self.act(id => Rename(@proto.FileRename(id, path, name)))
}

///|
/// Removes a folder at the host with everything in it. Ends with `Finished` or
/// `Failed`; there is a `FileFailed` for each file that stays.
pub fn Viewer::remove_folder(
  self : Viewer,
  path : String,
) -> Int32 raise TransferError {
  check_path(path)
  let id = self.ctx.new_id()
  self.jobs.all.push(
    Removing(RemoveJob(id~, path~, host=self.peer, here=self.here)),
  )
  self.ctx.act(AllFiles(@proto.ReadAllFiles(id, path, true)))
  id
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
        Some(Removing(job)) => job.on_answer(done.file_num, None, ctx)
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
    Some(Removing(job)) => job.on_answer(error.file_num, Some(error.error), ctx)
    None =>
      if self.actions.contains(error.id) {
        self.actions.remove(error.id)
        ctx.emit(Failed(id=error.id, reason~))
      } else if ctx.folders.get(error.id) is Some(path) {
        ctx.folders.remove(error.id)
        ctx.emit(FolderFailed(path~, reason~))
      } else if error.id == 0 && self.listings > 0 {
        self.listings -= 1
        ctx.emit(ListingFailed(reason))
      }
  }
}

///|
fn Viewer::on_folder(self : Viewer, folder : @proto.FileDirectory) -> Unit {
  let ctx = self.ctx
  let entries = folder.entries.map(entry => Entry::from_proto(entry))
  if folder.id <= 0 {
    guard self.listings > 0 else { return }
    self.listings -= 1
    match check_listing(entries, self.peer, ctx.limits) {
      None => ctx.emit(Folder(path=folder.path, entries~))
      Some(reason) => ctx.emit(ListingFailed(reason))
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
    Some(Removing(job)) => job.on_list(entries, ctx)
    _ => ()
  }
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
