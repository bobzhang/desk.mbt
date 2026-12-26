///|
fn respond(union : @proto.FileResponse_Union) -> @proto.Message {
  @proto.Message(union=FileResponse(@proto.FileResponse(union~)))
}

///|
fn act(union : @proto.FileAction_Union) -> @proto.Message {
  @proto.Message(union=FileAction(@proto.FileAction(union~)))
}

///|
fn listed(name : String, size : UInt64) -> @proto.FileEntry {
  @proto.FileEntry(File, name, false, size, 1)
}

///|
fn dir(id : Int32, files : Array[@proto.FileEntry]) -> @proto.Message {
  respond(Dir(@proto.FileDirectory(id, "/d", files)))
}

///|
fn digest(
  id : Int32,
  file : Int32,
  size : UInt64,
  resuming~ : Bool = false,
) -> @proto.Message {
  respond(
    Digest(
      @proto.FileTransferDigest(id, file, 1, size, false, false, 0, resuming),
    ),
  )
}

///|
fn block(
  id : Int32,
  file : Int32,
  data : Bytes,
  compressed~ : Bool = false,
) -> @proto.Message {
  respond(Block(@proto.FileTransferBlock(id, file, data, compressed, 0)))
}

///|
fn done(id : Int32) -> @proto.Message {
  respond(Done(@proto.FileTransferDone(id, 0)))
}

///|
/// A download from a host whose messages the test makes up.
priv struct Victim {
  viewer : @transfer.Viewer
  disk : Disk
  events : Array[@transfer.Event]
  sent : Array[@proto.FileAction_Union]
  id : Int32
}

///|
fn victim(
  files : ArrayView[(String, Bytes, UInt64)],
  viewer~ : @transfer.Viewer = new_viewer(),
  resuming~ : Bool = false,
) -> Victim raise {
  let disk = Disk(files)
  let id = viewer.download("/d", into="/home", resuming~)
  let victim = { viewer, disk, events: [], sent: [], id, }
  victim.settle()
  victim.sent.clear()
  victim
}

///|
fn Victim::settle(self : Victim) -> Unit {
  while self.viewer.next_operation() is Some((id, operation)) {
    self.events.append(self.viewer.complete(id, self.disk.run(operation)))
  }
  for message in self.viewer.take_outgoing() {
    if message.union is FileAction(action) &&
      !(action.union is ReadEmptyDirs(_)) {
      self.sent.push(action.union)
    }
  }
}

///|
fn Victim::receive(self : Victim, message : @proto.Message) -> Unit {
  self.events.append(self.viewer.receive(message))
  self.settle()
}

///|
/// Checks that the download was given up and left nothing behind.
fn Victim::check_ended(self : Victim) -> Unit raise {
  guard self.events.last() is Some(Failed(..)) else {
    fail("not refused: \{Repr(self.events.last())}")
  }
  assert_true(self.sent.contains(Cancel(@proto.FileTransferCancel(self.id))))
  assert_true(self.viewer.is_idle())
  assert_true(self.disk.open.is_empty())
  assert_eq(self.disk.unfinished(), [])
}

///|
test "bad names in a list of files" {
  for name in ["../x", "/x", "a/../../x", "a\u{0}", "..\\x", "", "."] {
    let victim = victim([])
    victim.receive(dir(victim.id, [listed("good", 1), listed(name, 1)]))
    victim.check_ended()
    assert_eq(victim.disk.folders.length(), 1)
  }
  // Reserved for our own unfinished files.
  let own = @transfer.partial_name("a", size=1, modified=1)
  let victim = victim([])
  victim.receive(dir(victim.id, [listed(own, 1)]))
  victim.check_ended()
}

///|
test "the listed path cannot name the download" {
  for path in ["/d/..", "/", "/a\\b"] {
    assert_true(
      try new_viewer().download(path, into="/home") catch {
        BadName(_) => true
        _ => false
      } noraise {
        _ => false
      },
    )
  }
  assert_true(
    try new_viewer(version="1.1.9").download("/a", into="/home") catch {
      PeerTooOld => true
      _ => false
    } noraise {
      _ => false
    },
  )
}

///|
test "impossible lists" {
  let huge = victim([])
  huge.receive(
    dir(huge.id, [listed("a", 0x7fff_ffff_ffff_ffff), listed("b", 1)]),
  )
  huge.check_ended()
  let many = victim([], viewer=new_viewer(limits=@transfer.Limits(files=2)))
  many.receive(dir(many.id, Array::makei(3, i => listed("\{i}", 1))))
  many.check_ended()
  let twice = victim([])
  twice.receive(dir(twice.id, [listed("a", 1)]))
  twice.receive(dir(twice.id, [listed("b", 1)]))
  twice.check_ended()
}

///|
test "messages out of order" {
  let early : Array[(Int32) -> @proto.Message] = [
    id => block(id, 0, b"x"),
    id => digest(id, 0, 1),
    id => done(id),
  ]
  for message in early {
    let victim = victim([])
    victim.receive(message(victim.id))
    victim.check_ended()
  }
  let wrong : Array[Array[(Int32) -> @proto.Message]] = [
    // Blocks of a file we were not asked about.
    [id => block(id, 0, b"x")],
    [id => digest(id, 0, 1), id => block(id, 1, b"x")],
    [id => digest(id, 0, 1), id => block(id, -1, b"x")],
    [id => digest(id, 2, 1)],
    [id => digest(id, -1, 1)],
    [id => digest(id, @int.MAX_VALUE, 1)],
    [id => digest(id, 0, 0xffff_ffff_ffff_ffff)],
    // Back to a file that is done.
    [
      id => digest(id, 0, 1),
      id => block(id, 0, b"x"),
      id => block(id, 0, b""),
      id => digest(id, 0, 1),
    ],
    [
      id => digest(id, 0, 1),
      id => block(id, 0, b"x"),
      id => block(id, 0, b""),
      id => block(id, 0, b"x"),
    ],
  ]
  for messages in wrong {
    let victim = victim([])
    victim.receive(dir(victim.id, [listed("a", 1), listed("b", 1)]))
    for message in messages {
      victim.receive(message(victim.id))
    }
    victim.check_ended()
  }
}

///|
test "blocks while the user is asked" {
  let victim = victim([("/home/d/a", b"mine", 5)])
  victim.receive(dir(victim.id, [listed("a", 1)]))
  victim.receive(digest(victim.id, 0, 1))
  assert_eq(conflicts(victim.events).length(), 1)
  let data = Bytes::make(1024 * 1024, 7)
  for _ in 0..<70 {
    victim.receive(block(victim.id, 0, data))
  }
  victim.check_ended()
  assert_eq(victim.disk.get("/home/d/a"), Some(b"mine"))
}

///|
test "damaged and oversized blocks" {
  let blocks : Array[(Bytes, Bool)] = [
    (b"not zstd", true),
    // Would become 16 MiB.
    (b"\xA5\x00\xFF\xFF\xFF", true),
    (Bytes::make(1024 * 1024 + 1, 0), false),
  ]
  for data in blocks {
    let victim = victim([])
    victim.receive(dir(victim.id, [listed("a", 100_000_000)]))
    victim.receive(digest(victim.id, 0, 100_000_000))
    victim.receive(block(victim.id, 0, data.0, compressed=data.1))
    victim.check_ended()
  }
}

///|
test "more or less data than announced" {
  let more = victim([])
  more.receive(dir(more.id, [listed("a", 3), listed("b", 0), listed("c", 9)]))
  more.receive(digest(more.id, 0, 3))
  more.receive(block(more.id, 0, b"12"))
  more.receive(block(more.id, 0, b"345"))
  more.receive(block(more.id, 0, b"6"))
  more.receive(block(more.id, 0, b""))
  assert_eq(more.disk.get("/home/d/a"), Some(b"123"))
  more.receive(digest(more.id, 2, 9))
  more.receive(block(more.id, 2, b"1234"))
  more.receive(block(more.id, 2, b""))
  more.receive(done(more.id))
  assert_eq(failed_names(more.events), ["b", "c"])
  assert_eq(
    more.events.last(),
    Some(Finished(id=more.id, { done: 1, skipped: 0, failed: 2, })),
  )
  assert_eq(more.disk.files.length(), 1)
  let empty = victim([])
  empty.receive(dir(empty.id, [listed("b", 0)]))
  empty.receive(digest(empty.id, 0, 0))
  empty.receive(block(empty.id, 0, b"x"))
  empty.check_ended()
}

///|
test "a transfer that nobody asked for" {
  let viewer = new_viewer()
  for
    message in [
      dir(7, [listed("a", 1)]),
      digest(7, 0, 1),
      block(7, 0, b"x"),
      done(7),
      respond(Error(@proto.FileTransferError(7, "x", 0, false))),
      respond(Error(@proto.FileTransferError(7, "x", 0, true))),
      respond(
        EmptyDirs(
          @proto.ReadEmptyDirsResponse("/d", [
            @proto.FileDirectory(0, "/d/x", []),
          ]),
        ),
      ),
    ] {
    assert_eq(viewer.receive(message), [])
  }
  for
    action in [
      @proto.FileAction_Union::Send(
        @proto.FileTransferSendRequest(1, "/etc/passwd", true, 0, Generic, true),
      ),
      Receive(
        @proto.FileTransferReceiveRequest(1, "/home/x", [listed("", 1)], 0, 1),
      ),
      ReadDir(@proto.ReadDir("/", true)),
      RemoveFile(@proto.FileRemoveFile(1, "/home/x", 0)),
      Create(@proto.FileDirCreate(1, "/x")),
    ] {
    assert_true(viewer.receive(act(action)) is [Refused(_)])
  }
  assert_eq(viewer.take_outgoing(), [])
  assert_true(viewer.next_operation() is None)
  assert_true(viewer.is_idle())
}

///|
test "bad listings" {
  let names = ["../outside", "/outside", ".", "..", "", "dir/file", "a\u{0}"]
  for name in names {
    let viewer = new_viewer()
    assert_true(viewer.receive(dir(0, [listed(name, 0)])) is [ListingFailed(_)])
    // Only one was asked for.
    assert_eq(viewer.receive(dir(0, [])), [])
  }
  let windows = new_viewer(platform="Windows")
  let drive = @proto.FileEntry(DirDrive, "C:", false, 0, 0)
  assert_true(
    windows.receive(dir(0, [listed("report.txt", 0), drive]))
    is [Folder(entries=[_, { kind: Drive, .. }], ..)],
  )
  for name in ["C:", "C:\\x", "a\\b"] {
    windows.list_folder("/")
    assert_true(
      windows.receive(dir(0, [listed(name, 0)])) is [ListingFailed(_)],
    )
  }
}

///|
test "empty folders outside of the download" {
  for path in ["/other", "/dx", "/d/../x", "/d//x", "/d/a\\b", "x"] {
    let victim = victim([])
    victim.receive(dir(victim.id, []))
    victim.receive(
      respond(
        EmptyDirs(
          @proto.ReadEmptyDirsResponse("/d", [
            @proto.FileDirectory(0, "/d/fine", []),
            @proto.FileDirectory(0, path, []),
          ]),
        ),
      ),
    )
    assert_true(victim.events.last() is Some(FolderFailed(..)))
    assert_true(!victim.disk.folders.contains("/home/d/fine/"))
  }
}

///|
test "links that are already in the target" {
  for link in ["/home/d", "/home/d/a", "/home/d/a/b"] {
    let victim = victim([])
    victim.disk.links[link] = ()
    victim.receive(dir(victim.id, [listed("a/b", 1)]))
    victim.receive(digest(victim.id, 0, 1))
    victim.receive(block(victim.id, 0, b"x"))
    assert_true(victim.viewer.is_idle())
    assert_true(victim.disk.files.is_empty())
  }
}

///|
/// An upload to a host whose messages the test makes up.
fn uploading() -> Victim raise {
  let viewer = new_viewer()
  let disk = Disk([("/f/a", b"12345", 1), ("/f/b", b"12345", 1)])
  let id = viewer.upload("/f", target="/up")
  let victim = { viewer, disk, events: [], sent: [], id, }
  victim.settle()
  victim
}

///|
fn confirm(
  id : Int32,
  file : Int32,
  union : @proto.FileTransferSendConfirmRequest_Union,
) -> @proto.Message {
  act(SendConfirm(@proto.FileTransferSendConfirmRequest(id, file, union~)))
}

///|
test "a host that asks for wrong parts of an upload" {
  let far = uploading()
  far.receive(confirm(far.id, 0, OffsetBlk(6)))
  assert_true(far.events.last() is Some(Failed(..)))
  assert_true(far.viewer.is_idle() && far.disk.open.is_empty())
  let other = uploading()
  other.receive(confirm(other.id, 1, OffsetBlk(0)))
  other.receive(confirm(other.id + 1, 0, OffsetBlk(0)))
  other.receive(confirm(other.id, 0, NotSet))
  assert_eq(other.events.length(), 1)
  other.receive(confirm(other.id, 0, OffsetBlk(5)))
  assert_eq(other.events.last(), Some(FileDone(id=other.id, file=0, name="a")))
  let early = uploading()
  early.receive(done(early.id))
  assert_true(early.events.last() is Some(Failed(..)))
}

///|
/// What the host answers and does with one message.
fn ask(
  host : @transfer.Host,
  disk : Disk,
  action : @proto.FileAction_Union,
) -> Array[@proto.FileResponse_Union] raise {
  let _ = host.receive(recode(act(action)))
  drain(host, disk)
}

///|
fn drain(
  host : @transfer.Host,
  disk : Disk,
) -> Array[@proto.FileResponse_Union] {
  while host.next_operation() is Some((id, operation)) {
    let _ = host.complete(id, disk.run(operation))
  }
  host
  .take_outgoing()
  .filter_map(message => {
    match message.union {
      FileResponse(response) => Some(response.union)
      _ => None
    }
  })
}

///|
fn receive_request(
  id : Int32,
  path : String,
  files : Array[@proto.FileEntry],
) -> @proto.FileAction_Union {
  Receive(@proto.FileTransferReceiveRequest(id, path, files, 0, 0))
}

///|
test "paths a host does not take" {
  for
    path in [
      "", "a", "../a", "/a/../b", "/a/./b", "/a\u{0}", "C:\\a", "\\\\server\\share",
      "/",
    ] {
    let host = new_host()
    let disk = Disk([("/a", b"a", 1)])
    let requests : Array[@proto.FileAction_Union] = [
      receive_request(1, path, [listed("", 1)]),
      Create(@proto.FileDirCreate(1, path)),
      RemoveFile(@proto.FileRemoveFile(1, path, 0)),
      RemoveDir(@proto.FileRemoveDir(1, path, true)),
      Rename(@proto.FileRename(1, path, "b")),
    ]
    for request in requests {
      assert_true(ask(host, disk, request) is [Error({ id: 1, .. })])
    }
    assert_eq(disk.files.length(), 1)
  }
  let host = new_host()
  let disk = Disk([("/a", b"a", 1)])
  for name in ["", "../b", "/b", "b\u{0}", "x/y", ".."] {
    assert_true(
      ask(host, disk, Rename(@proto.FileRename(1, "/a", name)))
      is [Error({ id: 1, .. })],
    )
  }
  assert_true(
    ask(host, disk, Rename(@proto.FileRename(1, "/a", "b"))) is [Done(_)],
  )
  assert_eq(disk.get("/b"), Some(b"a"))
}

///|
test "a host with a root" {
  let host = new_host(root="/home/share")
  let disk = Disk([("/home/share/in", b"in", 1), ("/home/shared", b"out", 1)])
  disk.links["/home/share/link"] = ()
  for
    path in [
      "/home/shared", "/home", "/", "/home/share/../shared", "/home/share/link/x",
      "/home/share/link",
    ] {
    let requests : Array[@proto.FileAction_Union] = [
      Send(@proto.FileTransferSendRequest(1, path, true, 0, Generic, true)),
      AllFiles(@proto.ReadAllFiles(1, path, true)),
      receive_request(1, path, [listed("", 1)]),
      RemoveFile(@proto.FileRemoveFile(1, path, 0)),
      Rename(@proto.FileRename(1, path, "b")),
    ]
    for request in requests {
      let answer = ask(host, disk, request)
      // An upload is refused when its first file is announced.
      let answer = if answer.is_empty() {
        let _ = host.receive(digest(1, 0, 1))
        drain(host, disk)
      } else {
        answer
      }
      guard answer is [Error(_)] else {
        fail("\{path}: \{Repr(request)} -> \{Repr(answer)}")
      }
    }
  }
  assert_true(host.is_idle())
  assert_eq(disk.files.length(), 2)
  host.open_folder("", hidden=false)
  assert_true(
    drain(host, disk)
    is [Dir({ path: "/home/share", entries: [{ name: "in", .. }], .. })],
  )
  assert_true(
    ask(host, disk, RemoveDir(@proto.FileRemoveDir(1, "/home/share", true)))
    is [Error(_)],
  )
}

///|
test "an upload that does not wait for the answer" {
  let host = new_host()
  let disk = Disk([("/up", b"mine", 5)])
  assert_eq(ask(host, disk, receive_request(1, "/up", [listed("", 1)])), [])
  let _ = host.receive(block(1, 0, b"x"))
  assert_true(drain(host, disk) is [Error({ id: 1, .. })])
  assert_eq(ask(host, disk, receive_request(1, "/up", [listed("", 1)])), [])
  let _ = host.receive(digest(1, 0, 1))
  assert_true(
    drain(host, disk)
    is [Digest({ is_upload: true, is_identical: false, file_size: 4, .. })],
  )
  let _ = host.receive(block(1, 0, b"x"))
  assert_true(drain(host, disk) is [Error({ id: 1, .. })])
  assert_eq(disk.get("/up"), Some(b"mine"))
  assert_true(host.is_idle())
}

///|
test "an upload that continues what is not here" {
  let host = new_host()
  let disk = Disk([("/up", b"mine", 5)])
  let _ = ask(host, disk, receive_request(1, "/up", [listed("", 9)]))
  let _ = host.receive(digest(1, 0, 9, resuming=true))
  let _ = drain(host, disk)
  let events = host.receive(confirm(1, 0, OffsetBlk(4)))
  assert_eq(events, [
    Failed(id=1, reason="the peer continues a file that is not here"),
  ])
  assert_true(drain(host, disk) is [Error({ id: 1, .. })])
  assert_eq(disk.files.length(), 1)
}

///|
test "requests a host refuses" {
  let host = new_host(limits=@transfer.Limits(jobs=2))
  let disk = Disk([("/a", noise(1000), 1)])
  fn send(id, printer) -> @proto.FileAction_Union {
    let kind : @proto.FileTransferSendRequest_FileType = if printer {
      Printer
    } else {
      Generic
    }
    Send(@proto.FileTransferSendRequest(id, "/a", true, 0, kind, true))
  }

  assert_true(ask(host, disk, send(0, false)) is [Error(_)])
  assert_true(ask(host, disk, send(1, true)) is [Error(_)])
  assert_true(ask(host, disk, send(1, false)) is [Dir(_), Digest(_)])
  // The same number again.
  assert_true(ask(host, disk, send(1, false)) is [Error(_)])
  assert_true(ask(host, disk, send(2, false)) is [Dir(_), Digest(_)])
  assert_true(ask(host, disk, send(3, false)) is [Error(_)])
  let old = new_host(version="1.1.9")
  assert_true(ask(old, disk, send(1, false)) is [Error(_)])
  let start = new_host()
  for first in [-1, 2] {
    assert_true(
      ask(
        start,
        disk,
        Send(
          @proto.FileTransferSendRequest(1, "/a", true, first, Generic, true),
        ),
      )
      is [Error(_)],
    )
  }
  let one_way = new_host(one_way=true)
  assert_true(ask(one_way, disk, send(1, false)) is [Error(_)])
  assert_true(
    ask(one_way, disk, RemoveFile(@proto.FileRemoveFile(1, "/a", 0)))
    is [Error(_)],
  )
  assert_true(
    ask(one_way, disk, ReadDir(@proto.ReadDir("/home", false))) is [Error(_)],
  )
  assert_eq(ask(one_way, disk, receive_request(1, "/b", [listed("", 1)])), [])
}

///|
/// Answers a download of a file far larger than memory.
test "sizes over 4 GiB" {
  let size = 6_000_000_000UL
  let viewer = new_viewer()
  let id = viewer.download("/big", into="/home", resuming=true)
  let _ = viewer.receive(dir(id, [listed("", size)]))
  let _ = viewer.receive(digest(id, 0, size))
  let partial = @transfer.partial_name("big", size~, modified=1)
  let place : @transfer.Place = { folder: "/home", parts: ["big"], }
  assert_eq(viewer.next_operation(), Some((1, Inspect(place, partial~))))
  // The wire has 32 bits for the offset.
  let _ = viewer.complete(1, Found(existing=None, partial=Some(5_000_000_000)))
  let offset = 0xffff_ffffUL
  assert_eq(
    viewer.next_operation(),
    Some((1, OpenTarget(slot=1, place, partial~, offset~))),
  )
  let _ = viewer.take_outgoing()
  let _ = viewer.complete(1, Finished)
  assert_eq(viewer.take_outgoing(), [confirm(id, 0, OffsetBlk(0xffff_ffff))])
  let _ = viewer.receive(block(id, 0, b"1234567"))
  assert_true(
    viewer.next_operation()
    is Some((1, WriteTarget(slot=1, offset=0xffff_ffff, ..))),
  )
  let _ = viewer.complete(1, Finished)
  let progress = viewer.progress(now=0)[0]
  assert_eq(progress.bytes, offset + 7)
  assert_eq(progress.total, size)
  assert_eq(progress.transferred, 7)
  viewer.stop()
  assert_eq(viewer.next_operation(), Some((1, Close(slot=1, discard=false))))
  let _ = viewer.complete(1, Finished)
  assert_true(viewer.is_idle())
}

///|
test "an upload over 4 GiB" {
  let size = 6_000_000_000UL
  let viewer = new_viewer()
  let id = viewer.upload("/big", target="/up/big", resuming=true)
  let source : @transfer.Place = { folder: "/big", parts: [], }
  let _ = viewer.next_operation()
  let file = { ..entry("", File, 0, 1), size, }
  let _ = viewer.complete(1, Tree(files=[file], folders=[], unreadable=[]))
  assert_eq(viewer.next_operation(), Some((1, OpenSource(slot=1, source))))
  let _ = viewer.complete(1, Opened({ size, modified: 1, }))
  let _ = viewer.take_outgoing()
  let _ = viewer.receive(
    respond(
      Digest(
        @proto.FileTransferDigest(
          id, 0, 1, size, true, true, 5_000_000_000, false,
        ),
      ),
    ),
  )
  assert_eq(viewer.take_outgoing(), [confirm(id, 0, OffsetBlk(0xffff_ffff))])
  assert_eq(
    viewer.next_operation(),
    Some((1, ReadSource(slot=1, offset=0xffff_ffff, length=131072))),
  )
}

///|
/// A RustDesk host takes an offset only for the file it is at, and would put
/// the rest of any other file at its start.
test "no offsets for a file the host is not at" {
  let viewer = new_viewer()
  let disk = Disk([("/f/a", b"12345", 1), ("/f/b", b"12345", 1)])
  let id = viewer.upload("/f", target="/up", resuming=true)
  let victim = { viewer, disk, events: [], sent: [], id, }
  victim.settle()
  let have = file => {
    respond(
      Digest(@proto.FileTransferDigest(id, file, 1, 5, true, true, 3, false)),
    )
  }
  victim.receive(have(0))
  assert_true(
    victim.sent.last() is Some(SendConfirm({ union: OffsetBlk(3), .. })),
  )
  victim.receive(have(1))
  assert_true(
    victim.sent.last() is Some(SendConfirm({ union: OffsetBlk(0), .. })),
  )
}

///|
priv struct Dice {
  mut state : UInt32
}

///|
fn Dice::roll(self : Dice, sides : Int32) -> Int32 {
  self.state = self.state * 1664525 + 1013904223
  ((self.state >> 8) % sides.reinterpret_as_uint()).reinterpret_as_int()
}

///|
fn[T] Dice::pick(self : Dice, all : ArrayView[T]) -> T {
  all[self.roll(all.length())]
}

///|
fn random_message(dice : Dice) -> @proto.Message {
  let id = if dice.roll(4) == 0 { dice.roll(4) } else { 1 }
  let file = dice.roll(4) - 1
  let size = dice.pick([0UL, 1, 3, 3, 3, 200_000, 0xffff_ffff_ffff_ffff])
  let name = dice.pick(["", "a", "b", "x/y", "../../evil", "/evil", "a/z", "d"])
  let path = dice.pick(["/d", "/home/d", "/evil/../d", "", "d", "/home/d/a"])
  let files = Array::makei(dice.roll(4), i => {
    listed(if dice.roll(12) == 0 { name } else { "f\{i}" }, size.min(9))
  })
  match dice.roll(18) {
    0 | 1 => dir(id, files)
    2 | 3 | 4 => digest(id, file, size, resuming=dice.roll(2) == 0)
    5 | 6 | 7 =>
      block(
        id,
        file,
        dice.pick([b"", b"x", b"abc", b"\xA5\x01\x00\x00\x05"]),
        compressed=dice.roll(4) == 0,
      )
    8 => done(id)
    9 =>
      respond(Error(@proto.FileTransferError(id, "e", file, dice.roll(2) == 0)))
    10 =>
      respond(
        EmptyDirs(
          @proto.ReadEmptyDirsResponse("/d", [
            @proto.FileDirectory(0, "/d/" + name, []),
          ]),
        ),
      )
    11 | 12 =>
      confirm(
        id,
        file,
        dice.pick([Skip(true), Skip(false), OffsetBlk(0), OffsetBlk(2)]),
      )
    13 | 14 =>
      act(
        Receive(@proto.FileTransferReceiveRequest(id, path, files, file, size)),
      )
    15 =>
      act(
        Send(
          @proto.FileTransferSendRequest(id, path, true, file, Generic, true),
        ),
      )
    16 => act(Cancel(@proto.FileTransferCancel(id)))
    _ =>
      respond(
        Digest(
          @proto.FileTransferDigest(id, file, 1, size, true, true, 2, false),
        ),
      )
  }
}

///|
fn folder_entry(name : String) -> @transfer.Entry {
  entry(name, Folder, 0, 0)
}

///|
/// The answer to a look at a folder.
fn shown(path : String, entries : Array[@proto.FileEntry]) -> @proto.Message {
  respond(Dir(@proto.FileDirectory(0, path, entries)))
}

///|
/// What the viewer asks of a host whose messages the test makes up.
fn asks(viewer : @transfer.Viewer) -> Array[@proto.FileAction_Union] {
  viewer
  .take_outgoing()
  .filter_map(message => {
    if message.union is FileAction(action) {
      Some(action.union)
    } else {
      None
    }
  })
}

///|
/// A viewer that has got its first listing.
fn settled(platform~ : String = "Linux") -> @transfer.Viewer {
  let viewer = new_viewer(platform~)
  viewer.receive(shown("/", [])) |> ignore
  viewer
}

///|
fn folder_named(name : String) -> @proto.FileEntry {
  @proto.FileEntry(Dir, name, false, 0, 1)
}

///|
test "names that must not be removed or renamed" {
  for platform in ["Linux", "Windows"] {
    let viewer = settled(platform~)
    let refused = (action : () -> Int32 raise) => {
      let id = action() catch { _ => 0 }
      assert_eq(id, 0)
    }
    for name in ["", ".", "..", "/", "a/b", "../x", "/x", "a\u{0}"] {
      let one = entry(name, File, 1, 1)
      refused(() => viewer.remove("/d", [{ entry: one, files: [], }]))
      refused(() => viewer.rename("/d", one, "x"))
      refused(() => viewer.rename("/d", entry("x", File, 1, 1), name))
    }
    for name in ["", "..", "../x", "/x", "a/../../x", "a//b", "a\u{0}"] {
      refused(() => {
        viewer.remove("/d", [
          { entry: folder_entry("x"), files: [entry(name, File, 1, 1)], },
        ])
      })
    }
    refused(() => viewer.remove("", []))
    refused(() => {
      viewer.remove("/", [{ entry: entry("C:", Drive, 0, 0), files: [], }])
    })
    refused(() => viewer.rename("/d", entry("x", File, 1, 1), "x"))
    assert_eq(asks(viewer), [])
  }
  let viewer = settled(platform="Windows")
  for name in ["a:b", "..\\x", "NUL", "x."] {
    let id = viewer.remove("C:\\d", [
      { entry: entry(name, File, 1, 1), files: [], },
    ]) catch {
      _ => 0
    }
    assert_eq(id, 0)
  }
}

///|
test "bad names in the list of what a folder holds" {
  for name in ["../x", "/x", "a/../../x", "a\u{0}", "", "."] {
    let viewer = settled()
    let id = viewer.list_files("/d")
    let events = viewer.receive(dir(id, [listed("good", 1), listed(name, 1)]))
    assert_true(events is [Failed(..)])
  }
}

///|
test "a link that took the place of a folder is not gone through" {
  let viewer = settled()
  let doomed : @transfer.Doomed = {
    entry: folder_entry("d"),
    files: [entry("a", File, 1, 1)],
  }
  let id = viewer.remove("/x", [doomed])
  assert_true(asks(viewer) is [ReadDir({ path: "/x", include_hidden: true, })])
  let link = @proto.FileEntry(DirLink, "d", false, 0, 1)
  let events = viewer.receive(shown("/x", [link]))
  assert_eq(failed_names(events), ["d"])
  assert_eq(
    events.last(),
    Some(Finished(id~, { done: 0, skipped: 1, failed: 1, })),
  )
  assert_eq(asks(viewer), [])
}

///|
test "links are removed themselves" {
  let link = entry("l", FolderLink, 0, 0)
  let listing = shown("/x", [@proto.FileEntry(DirLink, "l", false, 0, 1)])
  for platform in ["Linux", "Windows"] {
    let viewer = settled(platform~)
    viewer.remove("/x", [{ entry: link, files: [], }]) |> ignore
    asks(viewer) |> ignore
    viewer.receive(listing) |> ignore
    match asks(viewer) {
      [RemoveFile({ path: "/x/l", .. })] => assert_eq(platform, "Linux")
      // Windows removes them like empty folders.
      [RemoveDir({ path: "/x\\l", recursive: false, .. })] =>
        assert_eq(platform, "Windows")
      other => fail("\{Repr(other)}")
    }
  }
}

///|
test "the listing of another folder is not taken" {
  let viewer = settled()
  let id = viewer.remove("/x", [{ entry: entry("a", File, 1, 1), files: [], }])
  let rename = viewer.rename("/x", entry("a", File, 1, 1), "b")
  asks(viewer) |> ignore
  for id in [id, rename] {
    let events = viewer.receive(shown("/y", [listed("a", 1)]))
    assert_true(events is [Failed(id=other, ..)] && other == id)
  }
  assert_eq(asks(viewer), [])
}

///|
/// Like RustDesk, which says that a folder is removed when it is not.
test "a folder that stays though the host says otherwise" {
  let viewer = settled()
  let id = viewer.remove("/x", [{ entry: folder_entry("d"), files: [], }])
  viewer.receive(shown("/x", [folder_named("d")])) |> ignore
  viewer.receive(dir(id, [])) |> ignore
  assert_true(
    asks(viewer) is [.., RemoveDir({ path: "/x/d", recursive: true, .. })],
  )
  assert_eq(viewer.receive(done(id)), [])
  assert_true(asks(viewer) is [ReadDir({ path: "/x", .. })])
  let events = viewer.receive(shown("/x", [folder_named("d")]))
  assert_eq(events, [
    FileFailed(id~, file=0, name="d", reason="some of it is still there"),
    Finished(id~, { done: 0, skipped: 0, failed: 1, }),
  ])
  assert_true(viewer.is_idle())
}

///|
test "a removal refused as a whole ends" {
  let viewer = settled()
  let entries = ["a", "b", "c"].map(name => entry(name, File, 1, 1))
  let id = viewer.remove(
    "/x",
    entries.map(entry => @transfer.Doomed::{ entry, files: [], }),
  )
  let listing = ["a", "b", "c"].map(name => listed(name, 1))
  viewer.receive(shown("/x", listing)) |> ignore
  // RustDesk's option for one direction only answers for file 0 each time.
  let tip = "one-way-file-transfer-tip"
  let error = respond(Error(@proto.FileTransferError(id, tip, 0, false)))
  assert_true(viewer.receive(error) is [FileFailed(name="a", ..)])
  assert_eq(viewer.receive(error), [Failed(id~, reason=tip)])
  assert_eq(viewer.receive(error), [])
  assert_true(viewer.is_idle())
}

///|
/// A RustDesk host would replace what has the name.
test "renaming looks first whether the name is free" {
  let start = platform => {
    let viewer = settled(platform~)
    let id = viewer.rename("/x", entry("a", File, 1, 1), "é")
    viewer.receive(shown("/x", [listed("a", 1)])) |> ignore
    asks(viewer) |> ignore
    (viewer, id)
  }
  let error = text => {
    respond(Error(@proto.FileTransferError(0, text, -1, false)))
  }
  let answers = [
    (error("No such file or directory (os error 2)"), None),
    (error("Not a directory (os error 20)"), Some("the name is taken")),
    (shown("/x/é", []), Some("the name is taken")),
    // Nobody knows, so nothing happens.
    (
      error("Permission denied (os error 13)"),
      Some("Permission denied (os error 13)"),
    ),
  ]
  for answer in answers {
    let (message, reason) = answer
    let (viewer, id) = start("Linux")
    let events = viewer.receive(message)
    match reason {
      None => {
        assert_eq(events, [])
        assert_true(
          asks(viewer) is [Rename({ path: "/x/a", new_name: "é", .. })],
        )
        assert_eq(viewer.receive(done(id)), [Completed(id~)])
      }
      Some(reason) => {
        assert_eq(events, [Failed(id~, reason~)])
        assert_eq(asks(viewer), [])
      }
    }
  }
}

///|
test "a host removes and renames leftovers, but makes none" {
  let part = "a.0123456789abcdef.part"
  let host = new_host()
  let disk = Disk([
    ("/d/\{part}", b"", 1),
    ("/d/a\\b", b"", 1),
    ("/d/c", b"", 1),
  ])
  let remove = path => {
    ask(host, disk, RemoveFile(@proto.FileRemoveFile(1, path, 7)))
  }
  let rename = (path, name) => {
    ask(host, disk, Rename(@proto.FileRename(1, path, name)))
  }
  assert_true(rename("/d/c", part) is [Error(_)])
  assert_true(rename("/d/c", "x\\y") is [Error(_)])
  assert_true(remove("/d/\{part}") is [Done({ file_num: 7, .. })])
  assert_true(rename("/d/a\\b", "ab") is [Done(_)])
  // Its number tells the viewer what stays.
  assert_true(remove("/d/../c") is [Error({ file_num: 7, .. })])
  assert_eq(disk.files.keys().to_array(), ["/d/c", "/d/ab"])
}

///|
test "a host does not empty what is behind a link that came up since" {
  let host = new_host()
  let disk = Disk([("/d/sub/a", b"", 1), ("/d/b", b"", 1)])
  let remove = (id, path) => {
    ask(host, disk, RemoveFile(@proto.FileRemoveFile(id, path, 0)))
  }
  ask(host, disk, AllFiles(@proto.ReadAllFiles(1, "/d", true))) |> ignore
  disk.links["/d/sub"] = ()
  assert_true(remove(1, "/d/sub/a") is [Error(_)])
  assert_true(remove(1, "/d/b") is [Done(_)])
  // Someone who looks into the linked folder itself may remove files there.
  assert_true(remove(2, "/d/sub/a") is [Done(_)])
}

///|
test "random messages never reach other files" {
  let dice = { state: 7, }
  let mut written = 0
  for _ in 0..<3000 {
    let start : Array[(String, Bytes, UInt64)] = [
      ("/evil", b"safe", 3),
      ("/home/other", b"safe", 3),
      ("/home/d/f1", b"old", 1),
    ]
    let here = Disk(start)
    let there = Disk(start)
    let viewer = new_viewer()
    let host = new_host(root="/home/d")
    let _ = viewer.download("/d", into="/home", resuming=dice.roll(2) == 0)
    let _ = viewer.upload("/home/d", target="/up")
    let _ = viewer.remove("/", [
      { entry: folder_entry("d"), files: [entry("f1", File, 3, 1)], },
    ])
    let _ = viewer.rename("/", entry("a", File, 3, 1), "b")
    let _ = viewer.list_files("/d")
    if dice.roll(2) == 0 {
      let files = Array::makei(3, i => listed("f\{i}", 3))
      let _ = viewer.receive(dir(1, files))
      let _ = host.receive(act(receive_request(1, "/home/d", files)))
    }
    for _ in 0..<40 {
      let message = random_message(dice)
      for event in viewer.receive(message) {
        if event is Conflict({ id, file, .. }) {
          let _ = viewer.answer(id, file, overwrite=dice.roll(2) == 0) catch {
            _ => []
          }
        }
      }
      let _ = host.receive(message)
      if dice.roll(3) > 0 {
        let events = []
        while viewer.next_operation() is Some((id, operation)) {
          events.append(viewer.complete(id, here.run(operation)))
        }
        while host.next_operation() is Some((id, operation)) {
          events.append(host.complete(id, there.run(operation)))
        }
        for event in events {
          if event is FileDone(..) {
            written += 1
          }
        }
      }
    }
    viewer.stop()
    host.stop()
    while viewer.next_operation() is Some((id, operation)) {
      let _ = viewer.complete(id, here.run(operation))
    }
    while host.next_operation() is Some((id, operation)) {
      let _ = host.complete(id, there.run(operation))
    }
    assert_true(viewer.is_idle() && host.is_idle())
    for disk in [here, there] {
      assert_true(disk.open.is_empty())
      assert_eq(disk.files.get("/evil"), Some((b"safe", 3)))
      assert_eq(disk.files.get("/home/other"), Some((b"safe", 3)))
      for path, _ in disk.files {
        assert_true(
          path.has_prefix("/home/d/") ||
          path is ("/evil" | "/home/other" | "/home/d"),
        )
      }
    }
  }
  // It gets far enough to write files.
  assert_true(written > 100, msg="\{written}")
}

///|
test "more transfers than are carried out at once" {
  let host = new_host(limits=@transfer.Limits(active=2))
  let disk = Disk([("/a", b"aaaa", 1), ("/b", b"bbbb", 1), ("/c", b"cccc", 1)])
  let send = (id, path) => {
    ask(
      host,
      disk,
      Send(@proto.FileTransferSendRequest(id, path, true, 0, Generic, true)),
    )
  }
  assert_true(send(1, "/a") is [Dir(_), Digest(_)])
  // Uploads wait before they are answered, so the viewer sends nothing yet.
  assert_eq(ask(host, disk, receive_request(2, "/up", [listed("", 1)])), [])
  assert_eq(ask(host, disk, receive_request(3, "/up3", [listed("", 1)])), [])
  let _ = host.receive(digest(3, 0, 1))
  assert_eq(drain(host, disk), [])
  assert_eq(send(4, "/b"), [])
  // Another one than the oldest must not get ahead of it for good.
  let _ = host.receive(digest(2, 0, 1))
  assert_true(drain(host, disk) is [])
  assert_eq(disk.open.length(), 2)
  let _ = host.receive(block(2, 0, b"x"))
  let _ = host.receive(done(2))
  let _ = drain(host, disk)
  assert_eq(disk.get("/up"), Some(b"x"))
  assert_eq(disk.open.length(), 2)
  let _ = host.receive(block(3, 0, b"y"))
  let _ = host.receive(done(3))
  let answers = drain(host, disk)
  assert_true(answers is [.., Dir({ id: 4, .. }), Digest({ id: 4, .. })])
  assert_eq(disk.get("/up3"), Some(b"y"))
  // One that waits can be cancelled, and one that does not wait for its answer
  // ends at once.
  assert_eq(ask(host, disk, receive_request(5, "/up5", [listed("", 1)])), [])
  assert_eq(ask(host, disk, receive_request(6, "/up6", [listed("", 1)])), [])
  let _ = host.receive(digest(5, 0, 1))
  let _ = host.receive(digest(6, 0, 1))
  let _ = host.receive(block(6, 0, b"z"))
  assert_true(drain(host, disk) is [Error({ id: 6, .. })])
  for id in [5, 1, 4] {
    let _ = ask(host, disk, Cancel(@proto.FileTransferCancel(id)))
  }
  assert_true(host.is_idle())
  assert_true(disk.open.is_empty())
}
