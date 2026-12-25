///|
/// Bytes of a file in one message we accept. RustDesk sends 128 KiB.
const MAX_BLOCK : Int32 = 1024 * 1024

///|
/// Bytes that may wait for the disk before the transfer is ended.
const MAX_WAITING : Int32 = 64 * 1024 * 1024

///|
/// Messages of the peer, kept in order while an operation is under way.
priv enum Incoming {
  Digest(@proto.FileTransferDigest)
  Block(@proto.FileTransferBlock)
  Unreadable(Int32, String)
  Confirm(@proto.FileTransferSendConfirmRequest)
  Done(Int32)
  Error(String)
}

///|
priv enum ReceiveState {
  /// The host lists what it will send.
  WaitingForList
  CreatingFolder
  Between
  Inspecting
  /// The user, or the viewer, decides about the current file.
  Asking
  Opening
  Receiving
  Writing(BytesView)
  Committing
  /// The current file is not kept.
  Dropping(discard~ : Bool)
  Closing
  Gone
}

///|
/// Writes files here that the peer reads: a download of the viewer, or a host
/// that takes an upload.
priv struct ReceiveJob {
  tally : Tally
  slot : Int32
  target : Place
  /// The path at the peer.
  source : String
  peer : System
  here : System
  hidden : Bool
  /// Whether this goes on with an earlier transfer. An upload says so per file.
  mut resuming : Bool
  /// Whether the sender can start in the middle of a file.
  continues : Bool
  mut overwrite : Bool?
  mut names : Array[Array[String]]
  inbox : @deque.Deque[Incoming]
  mut waiting : Int32
  mut state : ReceiveState
  mut busy : Bool
  mut open : Bool
  mut over : Bool
  mut discard : Bool
  /// The current file, or the next one.
  mut file : Int32
  mut stat : Stat
  mut offset : UInt64
  /// How much of the unfinished file can be continued.
  mut partial : UInt64
  mut replace : Bool
  /// Whether the peer waits for our decision.
  mut unanswered : Bool
}

///|
fn ReceiveJob::ReceiveJob(
  id~ : Int32,
  slot~ : Int32,
  target~ : Place,
  source~ : String,
  peer~ : System,
  here~ : System,
  hidden~ : Bool,
  resuming~ : Bool,
  continues~ : Bool,
  overwrite~ : Bool?,
) -> ReceiveJob {
  {
    tally: Tally(id),
    slot,
    target,
    source,
    peer,
    here,
    hidden,
    resuming,
    continues,
    overwrite,
    names: [],
    inbox: @deque.Deque([]),
    waiting: 0,
    state: WaitingForList,
    busy: false,
    open: false,
    over: false,
    discard: false,
    file: 0,
    stat: { size: 0, modified: 0, },
    offset: 0,
    partial: 0,
    replace: false,
    unanswered: false,
  }
}

///|
fn ReceiveJob::place(self : ReceiveJob) -> Place {
  self.target.under(self.names[self.file])
}

///|
fn ReceiveJob::partial_name(self : ReceiveJob) -> String {
  partial_name(
    self.place().parts.last().unwrap_or(""),
    size=self.stat.size,
    modified=self.stat.modified,
  )
}

///|
fn ReceiveJob::wish(self : ReceiveJob) -> Operation? {
  if self.busy {
    return None
  }
  let slot = self.slot
  match self.state {
    CreatingFolder => Some(CreateFolder(self.target))
    Inspecting => Some(Inspect(self.place(), partial=self.partial_name()))
    Opening =>
      Some(
        OpenTarget(
          slot~,
          self.place(),
          partial=self.partial_name(),
          offset=self.offset,
        ),
      )
    Writing(data) => Some(WriteTarget(slot~, offset=self.offset, data~))
    Committing =>
      Some(Commit(slot~, modified=self.stat.modified, replace=self.replace))
    Dropping(discard~) => Some(Close(slot~, discard~))
    Closing => Some(Close(slot~, discard=self.discard))
    WaitingForList | Between | Asking | Receiving | Gone => None
  }
}

///|
/// Takes the list of files. All names must be good.
fn ReceiveJob::on_list(
  self : ReceiveJob,
  files : Array[Entry],
  first : Int32,
  ctx : Context,
) -> Unit {
  // Changing the list later could change what the user agreed to.
  guard self.state is WaitingForList else {
    return self.fail("a second list of files", ctx)
  }
  if self.tally.start(files, ctx.limits) is Some(reason) {
    return self.fail(reason, ctx)
  }
  if first < 0 || first > files.length() {
    return self.fail("no such file", ctx)
  }
  let single = files is [{ name: "", .. }]
  try {
    self.names = if single {
      [[]]
    } else {
      files.map(file => split_name(file.name, peer=self.peer, here=self.here))
    }
  } catch {
    BadName(reason) => return self.fail("refused the name \{reason}", ctx)
    _ => return self.fail("refused a name", ctx)
  }
  for file in files[:first] {
    self.tally.before += file.size
  }
  self.file = first
  let id = self.tally.id
  ctx.emit(Started(id~, files=files.length(), bytes=self.tally.total))
  self.state = if ctx.viewer && !single { CreatingFolder } else { Between }
  self.pump(ctx)
}

///|
fn ReceiveJob::push(
  self : ReceiveJob,
  message : Incoming,
  ctx : Context,
) -> Unit {
  if self.over {
    return
  }
  match message {
    // It has no answer yet, and may have to wait for one.
    Block(_) if !ctx.viewer && self.state is Inspecting =>
      return self.fail("the peer sent what it was not asked for", ctx)
    Block(block) => self.waiting += block.data.length()
    // Nothing else would get past an open question.
    Error(reason) if self.state is Asking => return self.on_error(reason, ctx)
    _ => ()
  }
  if self.waiting > MAX_WAITING || self.inbox.length() > 100_000 {
    return self.fail("the peer sends more than it may", ctx)
  }
  self.inbox.push_back(message)
  self.pump(ctx)
}

///|
fn ReceiveJob::pump(self : ReceiveJob, ctx : Context) -> Unit {
  while !self.over {
    match self.state {
      WaitingForList | Between | Receiving => ()
      Asking if !ctx.viewer => ()
      _ => break
    }
    guard self.inbox.pop_front() is Some(message) else { break }
    if message is Block(block) {
      self.waiting -= block.data.length()
    }
    self.handle(message, ctx)
  }
}

///|
fn ReceiveJob::handle(
  self : ReceiveJob,
  message : Incoming,
  ctx : Context,
) -> Unit {
  match (self.state, message) {
    (Receiving, Block(block)) => self.on_block(block, ctx)
    // The peer could not read on. What we have can be continued later.
    (Receiving, Error(reason)) if self.offset < self.stat.size =>
      self.on_error(reason, ctx)
    // A file also ends where the next one starts.
    (Receiving, Digest(_) | Unreadable(_) | Done(_) | Error(_)) => {
      self.inbox.push_front(message)
      self.end_file(ctx)
    }
    (Between, Digest(digest)) => self.on_digest(digest, ctx)
    (Between, Unreadable(file, reason)) =>
      if self.move_to(file, ctx) {
        self.tally.file_failed(file, shorten(reason), ctx)
        self.file += 1
      } else {
        self.fail("a wrong file number", ctx)
      }
    (Between, Done(file)) => {
      self.leave_out(self.tally.files.length(), ctx)
      if !ctx.viewer {
        ctx.respond(Done(@proto.FileTransferDone(self.tally.id, file)))
      }
      self.finish(ctx)
    }
    (_, Error(reason)) => self.on_error(reason, ctx)
    (Asking, Confirm(confirm)) => self.on_confirm(confirm, ctx)
    // RustDesk's viewer repeats what we said ourselves.
    (_, Confirm(_)) => ()
    _ => self.fail("the peer sent what it was not asked for", ctx)
  }
}

///|
fn ReceiveJob::on_error(
  self : ReceiveJob,
  reason : String,
  ctx : Context,
) -> Unit {
  if !ctx.viewer {
    ctx.send_error(self.tally.id, reason, self.file)
  }
  if self.tally.files.length() > 0 && self.file == self.tally.files.length() {
    // Such as "skipped", when the only file was.
    self.finish(ctx)
  } else {
    ctx.emit(Failed(id=self.tally.id, reason=shorten(reason)))
    self.stop(discard=false)
  }
}

///|
/// Goes forward to `file`. Those in between were not sent.
fn ReceiveJob::move_to(self : ReceiveJob, file : Int32, ctx : Context) -> Bool {
  guard file >= self.file && file < self.tally.files.length() else {
    return false
  }
  self.leave_out(file, ctx)
  true
}

///|
fn ReceiveJob::leave_out(self : ReceiveJob, end : Int32, ctx : Context) -> Unit {
  while self.file < end {
    self.tally.file_failed(self.file, "the peer did not send it", ctx)
    self.file += 1
  }
}

///|
fn ReceiveJob::on_digest(
  self : ReceiveJob,
  digest : @proto.FileTransferDigest,
  ctx : Context,
) -> Unit {
  guard self.move_to(digest.file_num, ctx) else {
    return self.fail("a wrong file number", ctx)
  }
  if digest.file_size > MAX_SIZE {
    return self.fail("impossible size", ctx)
  }
  self.stat = { size: digest.file_size, modified: digest.last_modified, }
  if !ctx.viewer {
    self.resuming = digest.is_resume
  }
  self.offset = 0
  self.partial = 0
  self.replace = false
  self.unanswered = true
  self.state = Inspecting
}

///|
fn ReceiveJob::reply(self : ReceiveJob, reply : Reply, ctx : Context) -> Unit {
  self.busy = false
  match (self.state, reply) {
    (Opening, Finished) => self.open = true
    (Committing, Finished) | (Dropping(_) | Closing, _) => self.open = false
    _ => ()
  }
  if self.over {
    self.state = if self.open { Closing } else { Gone }
    return
  }
  match (self.state, reply) {
    (CreatingFolder, Finished) => self.state = Between
    (Inspecting, Found(existing~, partial~)) =>
      self.on_found(existing, partial, ctx)
    (Inspecting | Opening, Failed(reason)) => self.refuse_file(reason, ctx)
    (Opening, Finished) => {
      if self.unanswered {
        ctx.confirm(self.tally.id, self.file, OffsetBlk(self.offset.to_uint()))
        self.unanswered = false
      }
      self.state = Receiving
    }
    (Writing(data), Finished) => {
      self.offset += data.length().to_uint64()
      self.state = Receiving
    }
    (Committing, Finished) => {
      self.tally.file_done(self.file, ctx)
      self.file += 1
      self.state = Between
    }
    (Committing, Failed(reason)) =>
      // It is complete, so it is kept under its temporary name.
      self.drop_file(reason, discard=false, ctx)
    (Dropping(_), _) => {
      self.file += 1
      self.state = Between
    }
    (_, Failed(reason)) => self.fail(reason, ctx)
    _ => self.fail("wrong reply", ctx)
  }
  self.pump(ctx)
}

///|
fn ReceiveJob::on_found(
  self : ReceiveJob,
  existing : Stat?,
  partial : UInt64?,
  ctx : Context,
) -> Unit {
  if self.resuming &&
    self.continues &&
    partial is Some(have) &&
    have <= self.stat.size {
    self.partial = resume_offset(have).to_uint64()
  }
  match existing {
    None if ctx.viewer || self.partial == 0 => {
      self.offset = self.partial
      self.state = Opening
    }
    None => self.ask_viewer(self.stat, identical=true, ctx)
    Some(stat) => {
      let identical = stat == self.stat && stat.modified != 0
      if !ctx.viewer {
        // The viewer cannot see both, and continuing would replace the file
        // without a question.
        self.partial = 0
        self.ask_viewer(stat, identical~, ctx)
      } else if identical && self.resuming {
        self.skip(ctx)
      } else {
        match self.overwrite {
          Some(overwrite) => self.answer(overwrite, ctx)
          None => {
            self.state = Asking
            ctx.emit(
              Conflict({
                id: self.tally.id,
                file: self.file,
                name: self.tally.name(self.file),
                upload: false,
                source: self.stat,
                existing: stat,
                identical,
              }),
            )
          }
        }
      }
    }
  }
}

///|
fn ReceiveJob::ask_viewer(
  self : ReceiveJob,
  stat : Stat,
  identical~ : Bool,
  ctx : Context,
) -> Unit {
  self.unanswered = false
  self.state = Asking
  ctx.respond(
    Digest(
      @proto.FileTransferDigest(
        self.tally.id,
        self.file,
        stat.modified,
        stat.size,
        true,
        identical,
        self.partial,
        false,
      ),
    ),
  )
}

///|
/// The viewer decides about an upload.
fn ReceiveJob::on_confirm(
  self : ReceiveJob,
  confirm : @proto.FileTransferSendConfirmRequest,
  ctx : Context,
) -> Unit {
  guard confirm.file_num == self.file else { return }
  match confirm.union {
    Skip(true) => {
      self.tally.file_skipped(self.file, ctx)
      self.file += 1
      self.state = Between
    }
    Skip(false) => self.accept(0)
    OffsetBlk(offset) =>
      if offset.to_uint64() <= self.partial {
        self.accept(offset.to_uint64())
      } else {
        self.fail("the peer continues a file that is not here", ctx)
      }
    NotSet => ()
  }
}

///|
/// Both ways to get here have asked before replacing a file.
fn ReceiveJob::accept(self : ReceiveJob, offset : UInt64) -> Unit {
  self.offset = offset
  // Without an existing file, one that appears in the meantime is kept.
  self.replace = self.partial == 0
  self.state = Opening
}

///|
/// The user decides about a download.
fn ReceiveJob::answer(
  self : ReceiveJob,
  overwrite : Bool,
  ctx : Context,
) -> Unit {
  if overwrite {
    self.offset = self.partial
    self.replace = true
    self.state = Opening
  } else {
    self.skip(ctx)
  }
}

///|
fn ReceiveJob::skip(self : ReceiveJob, ctx : Context) -> Unit {
  ctx.confirm(self.tally.id, self.file, Skip(true))
  self.tally.file_skipped(self.file, ctx)
  self.file += 1
  self.state = Between
}

///|
/// The current file cannot be written here. A download goes on without it.
fn ReceiveJob::refuse_file(
  self : ReceiveJob,
  reason : String,
  ctx : Context,
) -> Unit {
  if !ctx.viewer {
    return self.fail(reason, ctx)
  }
  ctx.confirm(self.tally.id, self.file, Skip(true))
  self.tally.file_failed(self.file, reason, ctx)
  self.file += 1
  self.state = Between
}

///|
fn ReceiveJob::on_block(
  self : ReceiveJob,
  block : @proto.FileTransferBlock,
  ctx : Context,
) -> Unit {
  if block.file_num != self.file {
    return self.fail("a wrong file number", ctx)
  }
  if block.data.length() == 0 {
    return self.end_file(ctx)
  }
  let data = if block.compressed {
    (ctx.decompress)(block.data, MAX_BLOCK) catch {
      _ => return self.fail("a damaged block", ctx)
    }
  } else {
    block.data
  }
  if data.length() > MAX_BLOCK {
    return self.fail("a block that is too large", ctx)
  }
  self.tally.transferred += block.data.length().to_uint64()
  let left = self.stat.size - self.offset
  if left == 0 && self.stat.size == 0 && data.length() > 0 {
    return self.fail(
      "\{self.tally.name(self.file)} is larger than the peer said",
      ctx,
    )
  }
  // A file that grew in the meantime is kept as long as it was.
  let length = if left < data.length().to_uint64() {
    left.to_int()
  } else {
    data.length()
  }
  if length > 0 {
    self.state = Writing(data[:length])
  }
}

///|
fn ReceiveJob::end_file(self : ReceiveJob, ctx : Context) -> Unit {
  if self.offset == self.stat.size {
    self.state = Committing
  } else {
    self.drop_file("it ended early", discard=true, ctx)
  }
}

///|
/// Gives up the open file. An upload ends, as the viewer could not tell which
/// file is missing.
fn ReceiveJob::drop_file(
  self : ReceiveJob,
  reason : String,
  discard~ : Bool,
  ctx : Context,
) -> Unit {
  if ctx.viewer {
    self.tally.file_failed(self.file, reason, ctx)
    self.state = Dropping(discard~)
  } else {
    self.fail(reason, ctx, discard~)
  }
}

///|
fn ReceiveJob::finish(self : ReceiveJob, ctx : Context) -> Unit {
  ctx.emit(Finished(id=self.tally.id, self.tally.totals()))
  self.stop(discard=false)
}

///|
/// Ends the transfer and tells the peer.
fn ReceiveJob::fail(
  self : ReceiveJob,
  reason : String,
  ctx : Context,
  discard~ : Bool = true,
) -> Unit {
  let id = self.tally.id
  if ctx.viewer {
    ctx.act(Cancel(@proto.FileTransferCancel(id)))
  } else {
    ctx.send_error(id, reason, self.file)
  }
  ctx.emit(Failed(id~, reason~))
  self.stop(discard~)
}

///|
/// Ends the transfer here. The unfinished file is kept unless `discard`.
fn ReceiveJob::stop(self : ReceiveJob, discard~ : Bool) -> Unit {
  self.over = true
  self.discard = discard
  self.inbox.clear()
  if !self.busy {
    self.state = if self.open { Closing } else { Gone }
  }
}
