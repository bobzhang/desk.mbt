///|
/// File transfer from the host's side, for a viewer that has logged in for it.
/// It is used like `Viewer`.
struct Host {
  jobs : Jobs
  ctx : Context
  viewer_version : Int64
  viewer : System
  here : System
  /// If given, nothing outside of this folder can be reached.
  root : (String, Array[String])?
  /// The viewer can send files and look around, and no more.
  one_way : Bool
  /// The folder whose files were asked for last, and the number of that. Our
  /// viewers remove the files under the same number.
  mut emptying : (Int32, String)?
}

///|
/// `viewer_version` and `viewer_platform` are those of `LoginRequest`.
/// `one_way` is RustDesk's option of that name. Give the host the first listing
/// with `open_folder`.
pub fn Host::Host(
  viewer_version~ : String,
  viewer_platform~ : String,
  here~ : System,
  compress~ : (BytesView) -> Bytes,
  decompress~ : (BytesView, Int32) -> Bytes raise,
  root? : String,
  one_way~ : Bool = false,
  limits~ : Limits = Limits(files=10_000),
) -> Host raise TransferError {
  let ctx = Context(viewer=false, compress~, decompress~, limits~)
  let root = match root {
    None => None
    Some(path) => Some(split_absolute(path, here))
  }
  {
    jobs: Jobs(ctx),
    ctx,
    viewer_version: @session.version_number(viewer_version),
    viewer: System::parse(viewer_platform),
    here,
    root,
    one_way,
    emptying: None,
  }
}

///|
/// A path the viewer named, split where symbolic links are allowed before and
/// forbidden after. The last `own` components are forbidden to be links. With
/// `existing` they are only removed or renamed; see `split_existing`.
fn Host::place(
  self : Host,
  path : String,
  own~ : Int32,
  existing~ : Bool = false,
) -> Place raise TransferError {
  let (start, parts) = split_absolute(path, self.here)
  let free = match self.root {
    None => parts.length() - own
    Some((root_start, root)) => {
      if start != root_start ||
        parts.length() < root.length() + own ||
        parts[:root.length()] != root[:] {
        raise BadPath("Permission denied")
      }
      root.length()
    }
  }
  if free < 0 {
    raise BadPath("\{path.escape()}: not a file or folder")
  }
  for part in parts[free:] {
    if existing {
      check_existing(part, self.here is Windows)
    } else {
      check_part(part, self.here is Windows)
    }
  }
  let folder = start + parts[:free].join("/")
  { folder, parts: parts[free:].to_owned(), }
}

///|
/// The place of a file to remove. If the viewer is emptying a folder, no link may
/// have come up on the way from there to the file.
fn Host::doomed_place(
  self : Host,
  id : Int32,
  path : String,
) -> Place raise TransferError {
  let own = if self.emptying is Some((number, folder)) &&
    number == id &&
    path.strip_prefix(folder + "/") is Some(rest) {
    let (_, parts) = split_absolute("/\{rest}", Unix)
    parts.length() + 1
  } else {
    1
  }
  self.place(path, own~, existing=true)
}

///|
fn explain(error : Error) -> String {
  match error {
    BadName(reason) | BadPath(reason) => reason
    _ => "Permission denied"
  }
}

///|
/// Lists a folder for the viewer, or the user's home folder if `path` is empty.
/// Do this after the login with the folder of `LoginRequest.file_transfer`,
/// which may not exist; the home folder is listed then.
pub fn Host::open_folder(self : Host, path : String, hidden~ : Bool) -> Unit {
  self.list_folder(path, hidden, true)
}

///|
fn Host::list_folder(
  self : Host,
  path : String,
  hidden : Bool,
  first : Bool,
) -> Unit {
  let ctx = self.ctx
  let place = try {
    if path == "" {
      match self.root {
        Some((start, parts)) =>
          Some({ folder: start + parts.join("/"), parts: [], })
        None => Some({ folder: "", parts: [], })
      }
    } else {
      Some(self.place(path, own=0))
    }
  } catch {
    _ if first => None
    error => {
      ctx.send_error(0, explain(error), -1)
      return
    }
  }
  guard place is Some(place) else { return self.list_folder("", hidden, false) }
  self.jobs.add_task(ListFolder(place, hidden~), reply => {
    match reply {
      Folder(path=listed, entries~) =>
        ctx.respond(
          Dir(
            @proto.FileDirectory(
              0,
              // RustDesk waits for the path it asked for.
              if path == "" {
                listed
              } else {
                path
              },
              entries.map(entry => entry.to_proto()),
            ),
          ),
        )
      Failed(_) if first && path != "" => self.list_folder("", hidden, false)
      Failed(reason) => ctx.send_error(0, reason, -1)
      _ => ctx.send_error(0, "wrong reply", -1)
    }
  })
}

///|
/// Takes a message of the viewer. Other messages than those about files are
/// ignored.
pub fn Host::receive(self : Host, message : @proto.Message) -> Array[Event] {
  match message.union {
    FileAction(action) => self.on_action(action.union)
    FileResponse(response) => self.on_response(response.union)
    _ => return []
  }
  self.jobs.forget_finished()
  self.ctx.take_events()
}

///|
fn Host::refuse(
  self : Host,
  action : @proto.FileAction_Union,
  reason : String,
) -> Unit {
  // A viewer that removes many files has to know which one stays.
  let file = if action is RemoveFile({ file_num, .. }) { file_num } else { -1 }
  self.ctx.send_error(action_id(action), reason, file)
  self.ctx.emit(Refused(reason))
}

///|
fn Host::on_action(self : Host, action : @proto.FileAction_Union) -> Unit {
  let ctx = self.ctx
  if action
    is (Send(_)
    | Receive(_)
    | Create(_)
    | RemoveDir(_)
    | RemoveFile(_)
    | Rename(_)
    | AllFiles(_)
    | ReadDir(_)
    | ReadEmptyDirs(_)) &&
    self.jobs.is_full() {
    return self.refuse(action, "too many transfers")
  }
  if self.one_way &&
    action is (Send(_) | Create(_) | RemoveDir(_) | RemoveFile(_) | Rename(_)) {
    return self.refuse(action, "one-way-file-transfer-tip")
  }
  try {
    match action {
      ReadDir(request) =>
        self.list_folder(request.path, request.include_hidden, false)
      ReadEmptyDirs(request) => {
        let place = self.place(request.path, own=0)
        let limit = ctx.limits.files
        self.jobs.add_task(
          ListTree(
            place,
            hidden=request.include_hidden,
            special=false,
            follow=true,
            limit~,
          ),
          reply => {
            // RustDesk says nothing when it fails.
            guard reply is Tree(folders~, ..) else { return }
            let folders = folders.map(folder => {
              let path = join_path(request.path, folder, system=self.here)
              @proto.FileDirectory(0, path, [])
            })
            ctx.respond(
              EmptyDirs(@proto.ReadEmptyDirsResponse(request.path, folders)),
            )
          },
        )
      }
      AllFiles(request) => {
        // Viewers ask this to remove them all, so nothing behind a link counts.
        let place = self.place(request.path, own=0)
        self.emptying = Some((request.id, request.path))
        let limit = ctx.limits.files
        self.jobs.add_task(
          ListTree(
            place,
            hidden=request.include_hidden,
            special=true,
            follow=false,
            limit~,
          ),
          reply => {
            match reply {
              Tree(files~, ..) => {
                let files = files.map(file => file.to_proto())
                ctx.respond(
                  Dir(@proto.FileDirectory(request.id, request.path, files)),
                )
              }
              Failed(reason) => ctx.send_error(request.id, reason, -1)
              _ => ctx.send_error(request.id, "wrong reply", -1)
            }
          },
        )
      }
      Create({ id, path, }) =>
        self.run(id, 0, CreateFolder(self.place(path, own=1)))
      RemoveFile({ id, path, file_num, }) =>
        self.run(id, file_num, RemoveFile(self.doomed_place(id, path)))
      RemoveDir({ id, path, recursive, }) =>
        self.run(
          id,
          0,
          RemoveFolder(self.place(path, own=1, existing=true), recursive~),
        )
      Rename({ id, path, new_name, }) => {
        check_part(new_name, self.here is Windows)
        let place = self.place(path, own=1, existing=true)
        self.run(id, 0, Rename(place, name=new_name))
      }
      Send(request) => self.on_send(request)
      Receive(request) => self.on_receive(request)
      Cancel({ id, }) =>
        if self.jobs.find(id) is Some(job) {
          job.stop(discard=true)
          ctx.emit(Failed(id~, reason="cancelled by the viewer"))
        }
      SendConfirm(confirm) =>
        match self.jobs.find(confirm.id) {
          Some(Sending(job)) => job.on_confirm(confirm, ctx)
          Some(Receiving(job)) => job.push(Confirm(confirm), ctx)
          _ => ()
        }
      NotSet => ()
    }
  } catch {
    error => self.refuse(action, explain(error))
  }
}

///|
fn action_id(action : @proto.FileAction_Union) -> Int32 {
  match action {
    Send({ id, .. })
    | Receive({ id, .. })
    | Create({ id, .. })
    | RemoveDir({ id, .. })
    | RemoveFile({ id, .. })
    | AllFiles({ id, .. })
    | Cancel({ id, })
    | SendConfirm({ id, .. })
    | Rename({ id, .. }) => id
    ReadDir(_) | ReadEmptyDirs(_) | NotSet => 0
  }
}

///|
fn Host::run(
  self : Host,
  id : Int32,
  file : Int32,
  operation : Operation,
) -> Unit {
  let ctx = self.ctx
  self.jobs.add_task(operation, reply => {
    match reply {
      Finished => ctx.respond(Done(@proto.FileTransferDone(id, file)))
      Failed(reason) => ctx.send_error(id, reason, file)
      _ => ctx.send_error(id, "wrong reply", file)
    }
  })
}

///|
fn Host::check_new(self : Host, id : Int32) -> Unit raise TransferError {
  if id <= 0 || self.jobs.find(id) is Some(_) {
    raise BadPath("the number of this transfer is in use")
  }
  if self.viewer_version < @session.version_number(ASKS_FROM) {
    raise BadPath("this version of the viewer replaces files without asking")
  }
}

///|
fn Host::on_send(
  self : Host,
  request : @proto.FileTransferSendRequest,
) -> Unit raise TransferError {
  if !(request.file_type is Generic) {
    raise BadPath("there is nothing to print")
  }
  self.check_new(request.id)
  let job = SendJob(
    id=request.id,
    slot=self.jobs.new_slot(),
    source=self.place(request.path, own=0),
    target=request.path,
    hidden=request.include_hidden,
    resuming=false,
    skip_unreadable=request.skip_unreadable,
    overwrite=None,
    first=request.file_num,
  )
  self.jobs.all.push(Sending(job))
}

///|
fn Host::on_receive(
  self : Host,
  request : @proto.FileTransferReceiveRequest,
) -> Unit raise TransferError {
  self.check_new(request.id)
  let job = ReceiveJob(
    id=request.id,
    slot=self.jobs.new_slot(),
    target=self.place(request.path, own=1),
    source="",
    peer=self.viewer,
    here=self.here,
    hidden=true,
    resuming=false,
    continues=true,
    overwrite=None,
  )
  self.jobs.all.push(Receiving(job))
  let files = request.files.map(entry => Entry::from_proto(entry))
  job.on_list(files, request.file_num, self.ctx)
}

///|
fn Host::on_response(self : Host, response : @proto.FileResponse_Union) -> Unit {
  let (id, message) : (Int32, Incoming) = match response {
    Digest(digest) => (digest.id, Digest(digest))
    Block(block) => (block.id, Block(block))
    Done(done) => (done.id, Done(done.file_num))
    Error(error) => (error.id, Error(error.error))
    Dir(_) | EmptyDirs(_) | NotSet => return
  }
  if self.jobs.receiving(id) is Some(job) {
    job.push(message, self.ctx)
  }
}

///|
/// Ends a transfer from this side and tells the viewer.
pub fn Host::cancel(self : Host, id : Int32, reason : String) -> Unit {
  guard self.jobs.find(id) is Some(job) else { return }
  self.ctx.send_error(id, reason, -1)
  job.stop(discard=true)
  self.jobs.forget_finished()
}

///|
/// Like `Viewer::stop`.
pub fn Host::stop(self : Host) -> Unit {
  self.jobs.stop()
}

///|
/// Like `Viewer::take_outgoing`.
pub fn Host::take_outgoing(self : Host) -> Array[@proto.Message] {
  let messages = self.ctx.messages
  self.ctx.messages = []
  messages
}

///|
/// Like `Viewer::next_operation`.
pub fn Host::next_operation(
  self : Host,
  read~ : Bool = true,
) -> (Int32, Operation)? {
  self.jobs.next(read)
}

///|
/// Like `Viewer::complete`.
pub fn Host::complete(
  self : Host,
  operation : Int32,
  reply : Reply,
) -> Array[Event] {
  self.jobs.complete(operation, reply)
  self.ctx.take_events()
}

///|
/// Like `Viewer::progress`.
pub fn Host::progress(self : Host, now~ : Int64) -> Array[Progress] {
  self.jobs.progress(now)
}

///|
/// Like `Viewer::is_idle`.
pub fn Host::is_idle(self : Host) -> Bool {
  self.jobs.is_idle()
}
