///|
/// Bytes from the viewer that may wait for the disk. After that `wait_for_room`
/// waits, and the viewer notices the delay.
const MAX_ARRIVED : Int32 = 8 << 20

///|
/// No more is read from files while this many bytes wait for the network.
const READ_AHEAD : Int32 = 256 << 10

///|
/// Nor is anything else done for a viewer that asks and does not take the
/// answers.
const MAX_UNSENT : Int32 = 4 << 20

///|
/// Files of this machine that one viewer can have open. A Mac allows a program
/// 256, and all viewers share them.
const MAX_ACTIVE : Int32 = 16

///|
/// Files in one transfer, RustDesk's default when it has a limit.
const MAX_FILES : Int32 = 10_000

///|
/// Serves the files of this machine to one viewer that logged in for them.
///
/// Make one for each connection, call `run` in a task of its own, and:
///
/// - `update` after everything that may have changed the session, such as
///   `@hosting.Host::receive`, `accept`, `tick` and `close`;
/// - `wait_for_room` before receiving from the viewer again;
/// - `sent` whenever nothing is left of what `take_outgoing` gave.
///
/// It does nothing in an ordinary session.
struct FileServer {
  host : @hosting.Host
  on_output : () -> Unit
  root : String?
  disk : @disk.Disk
  arrived : @deque.Deque[@proto.Message]
  mut arrived_bytes : Int32
  /// What the connection has not taken yet.
  mut unsent : Int32
  /// Something changed for `run`.
  wake : @async.Cond
  /// There is room for more from the viewer.
  room : @async.Cond
  /// `run` has returned.
  mut over : Bool
}

///|
/// `on_output` is called when `host` has something to send. `home` is shown to a
/// viewer that names no folder; without it that is the user's own. If `root` is
/// given, nothing outside of that folder can be reached; it is an absolute path
/// without symbolic links.
pub fn FileServer::FileServer(
  host : @hosting.Host,
  on_output~ : () -> Unit,
  home? : String,
  root? : String,
) -> FileServer raise @transfer.TransferError {
  // Only to refuse a bad root now instead of at the login.
  new_transfer("", "", root) |> ignore
  {
    host,
    on_output,
    root,
    disk: @disk.Disk(home?),
    arrived: Deque([]),
    arrived_bytes: 0,
    unsent: 0,
    wake: @async.Cond(),
    room: @async.Cond(),
    over: false,
  }
}

///|
fn new_transfer(
  version : String,
  platform : String,
  root : String?,
) -> @transfer.Host raise @transfer.TransferError {
  @transfer.Host(
    viewer_version=version,
    viewer_platform=platform,
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
    root?,
    limits=@transfer.Limits(files=MAX_FILES, active=MAX_ACTIVE),
  )
}

///|
/// Takes what the viewer sent and notices a login and the end.
pub fn FileServer::update(self : FileServer) -> Unit {
  for message in self.host.take_files() {
    if !self.over {
      self.arrived_bytes += size_of(message)
      self.arrived.push_back(message)
    }
  }
  self.wake.broadcast()
}

///|
/// Everything is with the network.
pub fn FileServer::sent(self : FileServer) -> Unit {
  self.unsent = 0
  self.wake.broadcast()
}

///|
/// Returns when the viewer may send more: the disk has kept up, or the session is
/// over.
pub async fn FileServer::wait_for_room(self : FileServer) -> Unit {
  while !self.over && self.arrived_bytes > MAX_ARRIVED {
    self.room.wait()
  }
}

///|
/// Works until the session ends, which also happens when the permission is taken
/// away. No operation begins after that but closing files; an unfinished one
/// stays under its temporary name, to be continued. It raises only if the task is
/// cancelled, which is safe at any time.
pub async fn FileServer::run(self : FileServer) -> Unit {
  defer {
    self.over = true
    self.disk.close()
    self.arrived.clear()
    self.arrived_bytes = 0
    self.room.broadcast()
  }
  while !self.host.is_logged_in() {
    if self.host.is_closed() {
      return
    }
    self.wake.wait()
  }
  guard self.host.file_login() is Some(login) &&
    self.host.caller() is Some(caller) else {
    return
  }
  let transfer = new_transfer(caller.version, caller.platform, self.root)
  transfer.open_folder(login.folder, hidden=login.hidden)
  while !self.host.is_closed() {
    // Nothing can change between the last look and the wait.
    if !self.step(transfer) && !self.host.is_closed() {
      self.wake.wait()
    }
  }
  transfer.stop()
  while transfer.next_operation() is Some((number, operation)) {
    transfer.complete(number, self.disk.run(operation)) |> ignore
  }
}

///|
/// Does one thing for the viewer, or returns false if there is none to do now.
async fn FileServer::step(self : FileServer, transfer : @transfer.Host) -> Bool {
  self.send(transfer)
  guard self.unsent < MAX_UNSENT else { return false }
  // First what the viewer sent: more of it would wait in memory for the disk.
  if transfer.next_operation(read=false) is Some((number, operation)) {
    self.carry_out(transfer, number, operation)
    return true
  }
  let mut moved = false
  if self.arrived.pop_front() is Some(message) {
    self.arrived_bytes -= size_of(message)
    self.room.broadcast()
    transfer.receive(message) |> ignore
    self.send(transfer)
    moved = true
  }
  // Then one block, so that an upload does not hold up a download.
  if self.unsent < READ_AHEAD &&
    transfer.next_operation() is Some((number, operation)) {
    self.carry_out(transfer, number, operation)
    moved = true
  }
  moved
}

///|
async fn FileServer::carry_out(
  self : FileServer,
  transfer : @transfer.Host,
  number : Int32,
  operation : @transfer.Operation,
) -> Unit {
  transfer.complete(number, self.disk.run(operation)) |> ignore
}

///|
fn FileServer::send(self : FileServer, transfer : @transfer.Host) -> Unit {
  let messages = transfer.take_outgoing()
  guard !messages.is_empty() else { return }
  for message in messages {
    self.unsent += size_of(message)
    self.host.send_file(message, now=@async.now())
  }
  (self.on_output)()
}

///|
/// About how much memory a message takes.
fn size_of(message : @proto.Message) -> Int32 {
  let entries = match message.union {
    FileResponse({ union: Block({ data, .. }), }) => return data.length() + 100
    FileResponse({ union: Dir({ entries, .. }), }) => entries
    FileAction({ union: Receive({ files, .. }), }) => files
    FileResponse({ union: EmptyDirs({ empty_dirs, .. }), }) =>
      return empty_dirs.length() * 200 + 100
    _ => return 100
  }
  let mut size = 100
  for entry in entries {
    size += entry.name.length() + 50
  }
  size
}
