///|
/// What the peer's data may cost. More is refused.
pub(all) struct Limits {
  /// Files in one transfer, or entries in one listing.
  files : Int32
  /// Transfers and other actions at once.
  jobs : Int32
  /// Transfers that are carried out at once, the oldest first. The others wait,
  /// so that they hold neither lists nor open files.
  active : Int32
}

///|
pub fn Limits::Limits(
  files~ : Int32 = 100_000,
  jobs~ : Int32 = 10_000,
  active~ : Int32 = @int.MAX_VALUE,
) -> Limits {
  { files, jobs, active, }
}

///|
/// Files of one transfer by how they ended.
#derive(Eq, Debug)
pub(all) struct Totals {
  done : Int32
  skipped : Int32
  failed : Int32
}

///|
/// A file that is already there. Answer with `Viewer::answer`.
#derive(Eq, Debug)
pub(all) struct Conflict {
  id : Int32
  file : Int32
  name : String
  /// True if the file at the peer would be replaced.
  upload : Bool
  source : Stat
  existing : Stat
  /// Size and time are the same.
  identical : Bool
}

///|
#derive(Eq, Debug)
pub(all) enum Event {
  /// The answer to `list_folder`, or the first listing after the login.
  Folder(path~ : String, entries~ : Array[Entry])
  ListingFailed(String)
  /// The files of a transfer are known.
  Started(id~ : Int32, files~ : Int32, bytes~ : UInt64)
  Conflict(Conflict)
  FileDone(id~ : Int32, file~ : Int32, name~ : String)
  FileSkipped(id~ : Int32, file~ : Int32, name~ : String)
  /// This file is left out, or stays when removing. The rest goes on. `file` is
  /// -1 for a folder that was not touched.
  FileFailed(id~ : Int32, file~ : Int32, name~ : String, reason~ : String)
  /// An empty folder could not be created, or a folder in an upload not be
  /// listed. Its transfer goes on.
  FolderFailed(path~ : String, reason~ : String)
  /// The transfer is over. Some of its files may have failed.
  Finished(id~ : Int32, Totals)
  /// The transfer or action ended early.
  Failed(id~ : Int32, reason~ : String)
  /// The answer to `list_files`: what is below a folder, without links.
  Counted(id~ : Int32, files~ : Array[Entry])
  /// Creating or renaming is done.
  Completed(id~ : Int32)
  /// The peer asked for something we do not allow.
  Refused(String)
}

///|
#derive(Eq, Debug)
pub(all) struct Progress {
  id : Int32
  /// The file being transferred, counted from 0.
  file : Int32
  name : String
  files : Int32
  /// Bytes dealt with, including those of skipped files and those an earlier
  /// transfer left here.
  bytes : UInt64
  total : UInt64
  /// Bytes sent or received, compressed.
  transferred : UInt64
  /// Of `transferred`, in bytes per second.
  speed : UInt64
}

///|
/// Longer texts from the peer are cut.
const MAX_REASON : Int32 = 500

///|
fn shorten(text : String) -> String {
  let short = StringBuilder()
  let mut count = 0
  for c in text {
    if count == MAX_REASON {
      break
    }
    short.write_char(c)
    count += 1
  }
  short.to_string()
}

///|
/// What the jobs of one side share.
priv struct Context {
  /// The viewer decides what is replaced. The host asks.
  viewer : Bool
  compress : (BytesView) -> Bytes
  decompress : (BytesView, Int32) -> Bytes raise
  limits : Limits
  mut messages : Array[@proto.Message]
  mut events : Array[Event]
  mut last_id : Int32
  /// Empty folders asked of the host, by the id of the action.
  folders : Map[Int32, String]
}

///|
fn Context::Context(
  viewer~ : Bool,
  compress~ : (BytesView) -> Bytes,
  decompress~ : (BytesView, Int32) -> Bytes raise,
  limits~ : Limits,
) -> Context {
  {
    viewer,
    compress,
    decompress,
    limits,
    messages: [],
    events: [],
    last_id: 0,
    folders: Map([]),
  }
}

///|
/// Ids are positive: hosts answer for id 0 when a listing fails.
fn Context::new_id(self : Context) -> Int32 {
  self.last_id = if self.last_id == @int.MAX_VALUE {
    1
  } else {
    self.last_id + 1
  }
  self.last_id
}

///|
fn Context::act(self : Context, union : @proto.FileAction_Union) -> Unit {
  self.messages.push(
    @proto.Message(union=FileAction(@proto.FileAction(union~))),
  )
}

///|
fn Context::respond(self : Context, union : @proto.FileResponse_Union) -> Unit {
  self.messages.push(
    @proto.Message(union=FileResponse(@proto.FileResponse(union~))),
  )
}

///|
fn Context::send_error(
  self : Context,
  id : Int32,
  reason : String,
  file : Int32,
  skipped~ : Bool = false,
) -> Unit {
  self.respond(Error(@proto.FileTransferError(id, reason, file, skipped)))
}

///|
fn Context::confirm(
  self : Context,
  id : Int32,
  file : Int32,
  union : @proto.FileTransferSendConfirmRequest_Union,
) -> Unit {
  self.act(SendConfirm(@proto.FileTransferSendConfirmRequest(id, file, union~)))
}

///|
fn Context::emit(self : Context, event : Event) -> Unit {
  self.events.push(event)
}

///|
fn Context::take_events(self : Context) -> Array[Event] {
  let events = self.events
  self.events = []
  events
}

///|
/// The files of one transfer and how far it is.
priv struct Tally {
  id : Int32
  mut files : Array[Entry]
  mut total : UInt64
  /// Sizes of the files dealt with.
  mut before : UInt64
  mut transferred : UInt64
  mut done : Int32
  mut skipped : Int32
  mut failed : Int32
  mut measured : (Int64, UInt64)?
  mut speed : UInt64
}

///|
fn Tally::Tally(id : Int32) -> Tally {
  {
    id,
    files: [],
    total: 0,
    before: 0,
    transferred: 0,
    done: 0,
    skipped: 0,
    failed: 0,
    measured: None,
    speed: 0,
  }
}

///|
/// Sizes and offsets are signed in most systems.
const MAX_SIZE : UInt64 = 0x7fff_ffff_ffff_ffff

///|
/// Takes the list of files, or says what is wrong with it.
fn Tally::start(self : Tally, files : Array[Entry], limits : Limits) -> String? {
  if files.length() > limits.files {
    return Some("too many files: \{files.length()}, at most \{limits.files}")
  }
  let mut total = 0UL
  for file in files {
    if file.size > MAX_SIZE - total {
      return Some("impossible sizes")
    }
    total += file.size
  }
  self.files = files
  self.total = total
  None
}

///|
fn Tally::name(self : Tally, file : Int32) -> String {
  match self.files.get(file) {
    Some(entry) => entry.name
    None => ""
  }
}

///|
fn Tally::pass(self : Tally, file : Int32) -> Unit {
  self.before += self.files[file].size
}

///|
fn Tally::file_done(self : Tally, file : Int32, ctx : Context) -> Unit {
  self.done += 1
  self.pass(file)
  ctx.emit(FileDone(id=self.id, file~, name=self.name(file)))
}

///|
fn Tally::file_skipped(self : Tally, file : Int32, ctx : Context) -> Unit {
  self.skipped += 1
  self.pass(file)
  ctx.emit(FileSkipped(id=self.id, file~, name=self.name(file)))
}

///|
fn Tally::file_failed(
  self : Tally,
  file : Int32,
  reason : String,
  ctx : Context,
) -> Unit {
  self.failed += 1
  self.pass(file)
  ctx.emit(FileFailed(id=self.id, file~, name=self.name(file), reason~))
}

///|
fn Tally::totals(self : Tally) -> Totals {
  { done: self.done, skipped: self.skipped, failed: self.failed, }
}

///|
/// `now` is in milliseconds. The speed is that of the last second or longer.
fn Tally::progress(
  self : Tally,
  file : Int32,
  offset : UInt64,
  now : Int64,
) -> Progress {
  match self.measured {
    None => self.measured = Some((now, self.transferred))
    Some((then, transferred)) if now - then >= 1000 => {
      let bytes = (self.transferred - transferred).to_double()
      self.speed = (bytes * 1000 / (now - then).to_double()).to_uint64()
      self.measured = Some((now, self.transferred))
    }
    _ => ()
  }
  {
    id: self.id,
    file,
    name: self.name(file),
    files: self.files.length(),
    bytes: self.before + offset,
    total: self.total,
    transferred: self.transferred,
    speed: self.speed,
  }
}
