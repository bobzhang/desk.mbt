///|
/// Bytes of a file in one message before compression, as in RustDesk.
const BLOCK_SIZE : Int32 = 128 * 1024

///|
priv enum SendState {
  Listing
  Opening
  /// The peer has our digest and looks for a file of that name.
  Waiting
  /// The user is asked.
  Asking
  Reading
  ClosingFile
  /// The host confirms that it has everything.
  Finishing
  Closing
  Gone
}

///|
/// Reads files here for the peer: an upload of the viewer, or a host sending.
priv struct SendJob {
  tally : Tally
  slot : Int32
  source : Place
  /// Where the host puts an upload.
  target : String
  hidden : Bool
  resuming : Bool
  /// Unreadable files in a folder are left out instead of ending the transfer.
  skip_unreadable : Bool
  mut overwrite : Bool?
  mut state : SendState
  mut busy : Bool
  mut open : Bool
  mut over : Bool
  mut file : Int32
  mut stat : Stat
  mut offset : UInt64
  /// The file a RustDesk host is at. It takes an offset only for that one.
  mut host_file : Int32
}

///|
fn SendJob::SendJob(
  id~ : Int32,
  slot~ : Int32,
  source~ : Place,
  target~ : String,
  hidden~ : Bool,
  resuming~ : Bool,
  skip_unreadable~ : Bool,
  overwrite~ : Bool?,
  first~ : Int32,
) -> SendJob {
  {
    tally: Tally(id),
    slot,
    source,
    target,
    hidden,
    resuming,
    skip_unreadable,
    overwrite,
    state: Listing,
    busy: false,
    open: false,
    over: false,
    file: first,
    stat: { size: 0, modified: 0, },
    offset: 0,
    host_file: first,
  }
}

///|
fn SendJob::wish(self : SendJob, limits : Limits) -> Operation? {
  if self.busy {
    return None
  }
  let slot = self.slot
  match self.state {
    Listing =>
      Some(
        ListTree(
          self.source,
          hidden=self.hidden,
          special=false,
          follow=true,
          limit=limits.files,
        ),
      )
    Opening => {
      let name = self.tally.name(self.file)
      let parts = if name == "" {
        []
      } else {
        name.split("/").map(part => part.to_owned()).to_array()
      }
      Some(OpenSource(slot~, self.source.under(parts)))
    }
    Reading => {
      let left = self.stat.size - self.offset
      // Files such as those in /proc have content and claim to be empty.
      let length = if self.stat.size == 0 || left > BLOCK_SIZE.to_uint64() {
        BLOCK_SIZE
      } else {
        left.to_int()
      }
      Some(ReadSource(slot~, offset=self.offset, length~))
    }
    ClosingFile | Closing => Some(Close(slot~, discard=false))
    Waiting | Asking | Finishing | Gone => None
  }
}

///|
fn SendJob::reply(self : SendJob, reply : Reply, ctx : Context) -> Unit {
  self.busy = false
  match (self.state, reply) {
    (Opening, Opened(_)) => self.open = true
    (ClosingFile | Closing, _) => self.open = false
    _ => ()
  }
  if self.over {
    self.state = if self.open { Closing } else { Gone }
    return
  }
  match (self.state, reply) {
    (Listing, Tree(files~, folders~, unreadable~)) => {
      // The protocol has no message for these.
      for folder in unreadable {
        ctx.emit(FolderFailed(path=folder.0, reason=folder.1))
      }
      self.on_list(files, folders, ctx)
    }
    (Opening, Opened(stat)) => {
      if stat.size > MAX_SIZE {
        return self.fail("impossible size", ctx)
      }
      self.stat = stat
      self.offset = 0
      self.state = Waiting
      ctx.respond(
        Digest(
          @proto.FileTransferDigest(
            self.tally.id,
            self.file,
            stat.modified,
            stat.size,
            false,
            false,
            0,
            self.resuming,
          ),
        ),
      )
    }
    (Opening, Failed(reason)) => self.on_unreadable(reason, ctx)
    (Reading, Data(data)) => self.on_data(data, ctx)
    (ClosingFile, _) => {
      self.file += 1
      self.open_next(ctx)
    }
    (_, Failed(reason)) => self.fail(reason, ctx)
    _ => self.fail("wrong reply", ctx)
  }
}

///|
fn SendJob::on_list(
  self : SendJob,
  files : Array[Entry],
  folders : Array[String],
  ctx : Context,
) -> Unit {
  if self.tally.start(files, ctx.limits) is Some(reason) {
    return self.fail(reason, ctx)
  }
  if self.file < 0 || self.file > files.length() {
    return self.fail("no such file", ctx)
  }
  for file in files[:self.file] {
    self.tally.before += file.size
  }
  let id = self.tally.id
  let entries = files.map(file => file.to_proto())
  if ctx.viewer {
    for folder in folders {
      let id = ctx.new_id()
      // The target is written with the separators of the host, which all take
      // `/` as well.
      let path = if folder == "" {
        self.target
      } else {
        "\{self.target}/\{folder}"
      }
      ctx.folders[id] = path
      ctx.act(Create(@proto.FileDirCreate(id, path)))
    }
    ctx.act(
      Receive(
        @proto.FileTransferReceiveRequest(
          id,
          self.target,
          entries,
          self.file,
          self.tally.total,
        ),
      ),
    )
  } else {
    ctx.respond(Dir(@proto.FileDirectory(id, self.target, entries)))
  }
  ctx.emit(Started(id~, files=files.length(), bytes=self.tally.total))
  self.open_next(ctx)
}

///|
fn SendJob::is_single(self : SendJob) -> Bool {
  self.tally.files.length() == 1 && self.tally.files[0].name == ""
}

///|
fn SendJob::open_next(self : SendJob, ctx : Context) -> Unit {
  if self.file < self.tally.files.length() {
    self.state = Opening
    return
  }
  let id = self.tally.id
  // RustDesk reports the only file of a transfer being skipped as this error.
  if self.tally.files.length() == 1 && self.tally.skipped == 1 {
    ctx.send_error(id, "skipped", self.file)
    self.finish(ctx)
    return
  }
  ctx.respond(Done(@proto.FileTransferDone(id, self.file)))
  if ctx.viewer {
    self.state = Finishing
  } else {
    self.finish(ctx)
  }
}

///|
fn SendJob::finish(self : SendJob, ctx : Context) -> Unit {
  ctx.emit(Finished(id=self.tally.id, self.tally.totals()))
  self.stop()
}

///|
fn SendJob::on_unreadable(
  self : SendJob,
  reason : String,
  ctx : Context,
) -> Unit {
  if !self.skip_unreadable || self.is_single() {
    return self.fail(reason, ctx)
  }
  if !ctx.viewer {
    ctx.send_error(self.tally.id, reason, self.file, skipped=true)
  }
  self.tally.file_failed(self.file, reason, ctx)
  self.file += 1
  self.open_next(ctx)
}

///|
fn SendJob::on_data(self : SendJob, data : Bytes, ctx : Context) -> Unit {
  if data.length() > BLOCK_SIZE {
    return self.fail("wrong reply", ctx)
  }
  self.offset += data.length().to_uint64()
  if data.length() > 0 {
    let (sent, compressed) = if is_compressed(self.name()) {
      (data, false)
    } else {
      let small = (ctx.compress)(data)
      // Nothing at all means that it failed.
      if small.length() > 0 && small.length() < data.length() {
        (small, true)
      } else {
        (data, false)
      }
    }
    self.send_block(sent, compressed, ctx)
  }
  // A file that grows is sent up to the size we announced.
  if data.length() == 0 || (self.stat.size > 0 && self.offset >= self.stat.size) {
    self.end_file(ctx)
  }
}

///|
fn SendJob::send_block(
  self : SendJob,
  data : Bytes,
  compressed : Bool,
  ctx : Context,
) -> Unit {
  self.host_file = self.file
  self.tally.transferred += data.length().to_uint64()
  ctx.respond(
    Block(
      @proto.FileTransferBlock(self.tally.id, self.file, data, compressed, 0),
    ),
  )
}

///|
/// An empty block ends a file.
fn SendJob::end_file(self : SendJob, ctx : Context) -> Unit {
  self.send_block(b"", false, ctx)
  self.tally.file_done(self.file, ctx)
  self.state = ClosingFile
}

///|
/// The name that tells the type of the current file.
fn SendJob::name(self : SendJob) -> String {
  if self.is_single() {
    self.source.parts.last().unwrap_or(self.source.folder)
  } else {
    self.tally.name(self.file)
  }
}

///|
/// The peer wants the file or not.
fn SendJob::on_confirm(
  self : SendJob,
  confirm : @proto.FileTransferSendConfirmRequest,
  ctx : Context,
) -> Unit {
  guard self.state is Waiting && confirm.file_num == self.file else { return }
  match confirm.union {
    Skip(true) => self.skip(ctx)
    Skip(false) => self.send_from(0, ctx)
    OffsetBlk(offset) => self.send_from(offset.to_uint64(), ctx)
    NotSet => ()
  }
}

///|
fn SendJob::skip(self : SendJob, ctx : Context) -> Unit {
  if self.host_file == self.file {
    self.host_file += 1
  }
  self.tally.file_skipped(self.file, ctx)
  self.state = ClosingFile
}

///|
fn SendJob::send_from(self : SendJob, offset : UInt64, ctx : Context) -> Unit {
  if offset > self.stat.size {
    return self.fail("the peer asked for more than there is", ctx)
  }
  self.offset = offset
  if offset > 0 && offset == self.stat.size {
    self.end_file(ctx)
  } else {
    self.state = Reading
  }
}

///|
/// An upload would replace a file, or can go on with an unfinished one.
fn SendJob::on_existing(
  self : SendJob,
  digest : @proto.FileTransferDigest,
  ctx : Context,
) -> Unit {
  guard ctx.viewer && self.state is Waiting && digest.file_num == self.file else {
    return
  }
  if self.resuming && digest.is_identical {
    let have = digest.transferred_size
    if have == 0 {
      return self.answer(false, ctx)
    }
    if self.host_file == self.file && have <= self.stat.size {
      let offset = resume_offset(have)
      ctx.confirm(self.tally.id, self.file, OffsetBlk(offset))
      return self.send_from(offset.to_uint64(), ctx)
    }
    return self.answer(true, ctx)
  }
  match self.overwrite {
    Some(overwrite) => self.answer(overwrite, ctx)
    None => {
      self.state = Asking
      ctx.emit(
        Conflict({
          id: self.tally.id,
          file: self.file,
          name: self.tally.name(self.file),
          upload: true,
          source: self.stat,
          existing: { size: digest.file_size, modified: digest.last_modified, },
          identical: digest.is_identical,
        }),
      )
    }
  }
}

///|
fn SendJob::answer(self : SendJob, overwrite : Bool, ctx : Context) -> Unit {
  if overwrite {
    ctx.confirm(self.tally.id, self.file, OffsetBlk(0))
    self.send_from(0, ctx)
  } else {
    ctx.confirm(self.tally.id, self.file, Skip(true))
    self.skip(ctx)
  }
}

///|
fn SendJob::on_done(self : SendJob, ctx : Context) -> Unit {
  if self.state is Finishing {
    self.finish(ctx)
  } else {
    self.fail("the peer ended the transfer early", ctx)
  }
}

///|
/// Ends the transfer and tells the peer.
fn SendJob::fail(self : SendJob, reason : String, ctx : Context) -> Unit {
  ctx.send_error(self.tally.id, reason, self.file)
  ctx.emit(Failed(id=self.tally.id, reason~))
  self.stop()
}

///|
/// Ends the transfer here. The peer knows or is told by the caller.
fn SendJob::stop(self : SendJob) -> Unit {
  self.over = true
  if !self.busy {
    self.state = if self.open { Closing } else { Gone }
  }
}

///|
/// Offsets on the wire have 32 bits. Further ones are cut to the last that
/// fits, and the rest is sent again.
fn resume_offset(have : UInt64) -> UInt32 {
  have.min(0xffff_ffff).to_uint()
}

///|
/// Files that zstd cannot make smaller, by RustDesk's list.
fn is_compressed(name : String) -> Bool {
  guard name.rev_after(".") is Some(extension) else { return false }
  extension.to_lower()
  is ("xz" | "gz" | "zip" | "7z" | "rar" | "bz2" | "tgz" | "png" | "jpg")
}
