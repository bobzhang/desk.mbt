// What would happen to this machine if the server had a mistake? Requests here
// that create, write, rename or remove name only paths in the temporary folder of
// their test. `Folder::here` in it stands for all that is outside.

///|
/// A machine whose viewer is this test: it logs in and then sends and takes what
/// it likes, when it likes.
priv struct Stranger {
  machine : Machine
  task : @async.Task[Unit]
}

///|
fn stranger(
  group : @async.TaskGroup,
  home : String,
  files~ : Bool = true,
  permitted~ : Bool = true,
  root? : String,
) -> Stranger raise {
  let machine = new_machine(home, permitted~, root?)
  let task = group.spawn(no_wait=true, () => machine.server.run())
  let session = @session.Viewer(
    @session.Config(
      purpose=if files { Files(folder="", hidden=false) } else { Desktop },
      peer_id="123456789",
      my_id="987654321",
      my_name="Stranger",
      platform="Linux",
      session_id=0,
      password="s3cret",
    ),
  )
  for message in machine.host.take_outgoing() {
    session.receive(message) |> ignore
  }
  for message in session.take_outgoing() {
    machine.host.receive(message, now=@async.now()) |> ignore
  }
  machine.server.update()
  { machine, task, }
}

///|
fn Stranger::send(self : Stranger, union : @proto.Message_Union) -> Unit raise {
  let message = @proto.encode(@proto.Message(union~))
  self.machine.host.receive(message, now=@async.now()) |> ignore
  self.machine.server.update()
}

///|
fn Stranger::act(
  self : Stranger,
  union : @proto.FileAction_Union,
) -> Unit raise {
  self.send(FileAction(@proto.FileAction(union~)))
}

///|
fn Stranger::respond(
  self : Stranger,
  union : @proto.FileResponse_Union,
) -> Unit raise {
  self.send(FileResponse(@proto.FileResponse(union~)))
}

///|
/// What the machine has said about files so far.
fn Stranger::take(self : Stranger) -> Array[@proto.Message_Union] raise {
  let answers = self.machine.host
    .take_outgoing()
    .map(bytes => (@proto.decode(bytes) : @proto.Message).union)
  self.machine.server.sent()
  answers.filter(union => union is (FileResponse(_) | FileAction(_)))
}

///|
/// The next things the machine says about files.
async fn Stranger::next(self : Stranger) -> Array[@proto.Message_Union] {
  for ;; {
    let answers = self.take()
    if !answers.is_empty() {
      return answers
    }
    @async.sleep(1)
  }
}

///|
/// Asks for something the machine must answer with an error and nothing else.
async fn Stranger::refused(
  self : Stranger,
  action : @proto.FileAction_Union,
) -> Unit {
  self.act(action)
  let answers = self.next()
  guard answers is [FileResponse({ union: Error(_), })] else {
    fail("not refused: \{Repr(action)}")
  }
}

///|
/// Checks that nothing is left to be said about what was asked before.
async fn Stranger::is_quiet(self : Stranger) -> Unit {
  self.act(download(4711, "no path"))
  guard self.next() is [FileResponse({ union: Error({ id: 4711, .. }), })] else {
    fail("not quiet")
  }
}

///|
fn entry(name : String, size : UInt64) -> @proto.FileEntry {
  @proto.FileEntry(File, name, false, size, 1)
}

///|
fn upload(
  id : Int32,
  path : String,
  files : Array[@proto.FileEntry],
) -> @proto.FileAction_Union {
  Receive(@proto.FileTransferReceiveRequest(id, path, files, 0, 0))
}

///|
fn download(id : Int32, path : String) -> @proto.FileAction_Union {
  Send(@proto.FileTransferSendRequest(id, path, true, 0, Generic, true))
}

///|
fn accept(id : Int32) -> @proto.FileAction_Union {
  SendConfirm(@proto.FileTransferSendConfirmRequest(id, 0, union=OffsetBlk(0)))
}

///|
fn digest(id : Int32, file : Int32, size : UInt64) -> @proto.FileResponse_Union {
  Digest(@proto.FileTransferDigest(id, file, 1, size, false, false, 0, false))
}

///|
fn block(id : Int32, file : Int32, data : Bytes) -> @proto.FileResponse_Union {
  Block(@proto.FileTransferBlock(id, file, data, false, 0))
}

///|
/// Runs `body` with a stranger that has seen the first listing, if it gets one,
/// and checks that nothing outside was touched.
async fn with_stranger(
  body : async (Folder, Stranger) -> Unit,
  files~ : Bool = true,
  permitted~ : Bool = true,
  root~ : Bool = false,
) -> Unit {
  with_folder(folder => {
    write("\{folder.there}/note", b"mine")
    write("\{folder.here}/secret", b"secret")
    let root = if root { Some(folder.there) } else { None }
    @async.with_task_group(group => {
      let stranger = stranger(group, folder.there, files~, permitted~, root?)
      if files && permitted {
        guard stranger.next() is [FileResponse({ union: Dir(_), })] else {
          fail("no listing")
        }
      }
      body(folder, stranger)
      group.return_immediately()
    })
    assert_eq(names(folder.here), ["secret"])
    assert_eq(read("\{folder.here}/secret"), b"secret")
  })
}

///|
async test "names that would leave the folder" {
  with_stranger((folder, stranger) => {
    let there = folder.there
    for
      name in [
        "../here/new",
        "\{folder.here}/new",
        "a/../../here/new",
        "..\\new",
        "a\u{0}",
        ".",
        "..",
        "",
        "a//b",
      ] {
      stranger.refused(
        upload(1, "\{there}/up", [entry("ok", 1), entry(name, 1)]),
      )
      stranger.refused(Rename(@proto.FileRename(1, "\{there}/note", name)))
    }
    let path = "\{there}/../here/secret"
    stranger.refused(upload(1, path, [entry("", 1)]))
    stranger.refused(RemoveFile(@proto.FileRemoveFile(1, path, 0)))
    stranger.refused(RemoveDir(@proto.FileRemoveDir(1, path, true)))
    stranger.refused(Create(@proto.FileDirCreate(1, path)))
    // Paths that depend on where this program runs, only for reading.
    for path in ["", "note", "../here/secret", path] {
      stranger.refused(download(1, path))
    }
    stranger.is_quiet()
    assert_eq(names(there), ["note"])
    assert_eq(read("\{there}/note"), b"mine")
  })
}

///|
async test "links out of the folder" {
  with_stranger((folder, stranger) => {
    let there = folder.there
    @fs.mkdir("\{there}/up")
    @fs.symlink(target=folder.here, "\{there}/up/out")
    @fs.symlink(target="\{folder.here}/secret", "\{there}/up/file")
    for name in ["out/new", "out/secret", "file"] {
      stranger.act(upload(1, "\{there}/up", [entry(name, 3)]))
      stranger.respond(digest(1, 0, 3))
      guard stranger.next() is [FileResponse({ union: Error({ id: 1, .. }), })] else {
        fail("\{name} was not refused")
      }
    }
    // Nor are they followed on the way out.
    stranger.act(download(2, "\{there}/up"))
    let answers = stranger.next()
    guard answers
      is [FileResponse({ union: Dir({ id: 2, entries: [], .. }), }), ..] else {
      fail("\{Repr(answers)}")
    }
  })
}

///|
async test "a machine that shares one folder" {
  with_stranger(root=true, (folder, stranger) => {
    let there = folder.there
    @fs.symlink(target=folder.here, "\{there}/out")
    for path in [folder.here, "\{there}/out", "\{there}x"] {
      stranger.refused(ReadDir(@proto.ReadDir(path, true)))
      if path != "\{there}/out" {
        stranger.refused(AllFiles(@proto.ReadAllFiles(1, path, true)))
      }
      stranger.refused(Create(@proto.FileDirCreate(1, "\{path}/new")))
      stranger.refused(download(1, path))
    }
    // Whoever wants to remove the link learns nothing of what is behind it.
    stranger.act(AllFiles(@proto.ReadAllFiles(1, "\{there}/out", true)))
    guard stranger.next()
      is [FileResponse({ union: Dir({ id: 1, entries: [], .. }), })] else {
      fail("not an empty list")
    }
    stranger.act(ReadDir(@proto.ReadDir("", false)))
    guard stranger.next() is [FileResponse({ union: Dir({ path, .. }), })] else {
      fail("no listing")
    }
    assert_eq(path, there)
  })
}

///|
async test "a shared folder without a full path" {
  let refused = try {
    new_machine("/nowhere", root="relative") |> ignore
    false
  } catch {
    @transfer.TransferError::BadPath(_) => true
    error => raise error
  }
  assert_true(refused)
}

///|
async test "a viewer that may not have files" {
  // In an ordinary session, and where files are not permitted.
  for permitted in [true, false] {
    with_stranger(files=!permitted, permitted~, (folder, stranger) => {
      let there = folder.there
      stranger.act(ReadDir(@proto.ReadDir("", true)))
      stranger.act(RemoveFile(@proto.FileRemoveFile(1, "\{there}/note", 0)))
      stranger.act(upload(1, "\{there}/up", [entry("", 1)]))
      stranger.respond(digest(1, 0, 1))
      // The server is done with this viewer.
      stranger.task.wait()
      assert_eq(stranger.take().length(), 0)
      stranger.machine.server.wait_for_room()
      assert_eq(names(there), ["note"])
    })
  }
}

///|
async test "nothing before the login" {
  with_folder(folder => {
    write("\{folder.there}/note", b"mine")
    let machine = new_machine(folder.there)
    @async.with_task_group(group => {
      let task = group.spawn(no_wait=true, () => machine.server.run())
      let stranger = { machine, task, }
      stranger.act(
        RemoveFile(@proto.FileRemoveFile(1, "\{folder.there}/note", 0)),
      )
      assert_eq(machine.host.take_files().length(), 0)
      machine.host.close() |> ignore
      machine.server.update()
      task.wait()
      assert_eq(stranger.take().length(), 0)
    })
    assert_eq(names(folder.there), ["note"])
  })
}

///|
async test "the permission is taken away in the middle" {
  with_stranger((folder, stranger) => {
    let there = folder.there
    write("\{there}/big", noise(2_000_000, 1))
    stranger.act(upload(1, "\{there}/up", [entry("", 300)]))
    stranger.respond(digest(1, 0, 300))
    guard stranger.next() is [FileAction({ union: SendConfirm(_), })] else {
      fail("no answer")
    }
    stranger.respond(block(1, 0, Bytes::make(200, 1)))
    while size_of_partial(there) < 200 {
      @async.sleep(1)
    }
    // The rest comes together with the end.
    stranger.act(download(2, "\{there}/big"))
    stranger.respond(block(1, 0, Bytes::make(100, 1)))
    stranger.respond(Done(@proto.FileTransferDone(1, 0)))
    stranger.act(RemoveFile(@proto.FileRemoveFile(3, "\{there}/note", 0)))
    stranger.machine.host.set_permission(File, false) |> ignore
    stranger.machine.server.update()
    stranger.task.wait()
    stranger.act(ReadDir(@proto.ReadDir("", true)))
    assert_eq(stranger.take().length(), 0)
    guard names(there) is [_, _, part] && part.has_suffix(".part") else {
      fail("\{names(there).join(" ")}")
    }
    assert_eq(read("\{there}/note"), b"mine")
  })
}

///|
/// Waits until the server does nothing more, and returns how much it wants to
/// send by then.
async fn Stranger::backlog(self : Stranger) -> Int32 {
  let mut sum = 0
  let mut still = 0
  while still < 50 {
    @async.sleep(10)
    let messages = self.machine.host.take_outgoing()
    still = if messages.is_empty() { still + 1 } else { 0 }
    sum = messages.fold(init=sum, (sum, bytes) => sum + bytes.length())
  }
  sum
}

///|
async test "a viewer that asks and does not listen" {
  with_stranger((folder, stranger) => {
    let there = folder.there
    write("\{there}/big", noise(20_000_000, 1))
    let long = "long name ".repeat(20)
    for i in 0..<300 {
      write("\{there}/many/\{long}\{i}", b"")
    }
    // A download stops until the network has taken what was read.
    stranger.act(download(1, "\{there}/big"))
    while !(stranger.next() is [.., FileResponse({ union: Digest(_), })]) {

    }
    stranger.act(accept(1))
    let sent = stranger.backlog()
    assert_true(sent > 0 && sent <= 512 * 1024)
    // So do listings.
    for _ in 0..<500 {
      stranger.act(ReadDir(@proto.ReadDir("\{there}/many", false)))
    }
    let sent = stranger.backlog()
    assert_true(sent > 1_000_000 && sent < 6_000_000)
    // And then nothing more is taken from the viewer.
    let data = Bytes::make(1_000_000, 1)
    let mut taken = 0
    while @async.with_timeout_opt(200, () => {
            stranger.machine.server.wait_for_room()
          })
          is Some(_) {
      stranger.respond(block(9, 0, data))
      taken += 1
      assert_true(taken < 12)
    }
    assert_true(taken >= 8)
    // It goes on when the viewer listens again.
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        for ;; {
          stranger.take() |> ignore
          @async.sleep(1)
        }
      })
      stranger.machine.server.wait_for_room()
      group.return_immediately()
    })
  })
}

///|
async test "a viewer that starts many transfers and finishes none" {
  with_stranger((folder, stranger) => {
    for id in 1..<=40 {
      stranger.act(upload(id, "\{folder.there}/\{id}", [entry("", 1)]))
      stranger.respond(digest(id, 0, 1))
    }
    stranger.backlog() |> ignore
    // A block that nobody asked for would fail its transfer.
    for id in 1..<=16 {
      stranger.respond(block(id, 0, b"x"))
    }
    stranger.backlog() |> ignore
    let partial = names(folder.there).filter(name => name.has_suffix(".part"))
    assert_eq(partial.length(), 16)
    // The rest follows when they end.
    for id in 1..<=16 {
      stranger.respond(Done(@proto.FileTransferDone(id, 0)))
    }
    stranger.backlog() |> ignore
    for id in 17..<=32 {
      stranger.respond(block(id, 0, b"y"))
      stranger.respond(Done(@proto.FileTransferDone(id, 0)))
    }
    stranger.backlog() |> ignore
    assert_eq(read("\{folder.there}/16"), b"x")
    assert_eq(read("\{folder.there}/32"), b"y")
    assert_false(@fs.exists("\{folder.there}/33"))
  })
}

///|
async test "a viewer that does not listen does not hold up another" {
  with_folder(folder => {
    let data = noise(2_000_000, 1)
    write("\{folder.there}/big", data)
    @async.with_task_group(group => {
      let slow = stranger(group, folder.there)
      slow.act(download(1, "\{folder.there}/big"))
      while !(slow.next() is [.., FileResponse({ union: Digest(_), })]) {

      }
      slow.act(accept(1))
      folder.visit(visitor => {
        let id = visitor.transfer.download(
          "\{folder.there}/big",
          into=folder.here,
        )
        assert_true(visitor.finish(id) is Ok({ done: 1, .. }))
      })
      group.return_immediately()
    })
    assert_true(read("\{folder.here}/big") == data)
  })
}

///|
async test "random requests stay in the shared folder" {
  let mut state = 7U
  let pick : (Int32) -> Int32 = n => {
    state = state * 1664525 + 1013904223
    ((state >> 8) % n.reinterpret_as_uint()).reinterpret_as_int()
  }
  with_stranger(root=true, (folder, stranger) => {
    let there = folder.there
    @fs.symlink(target=folder.here, "\{there}/out")
    @fs.mkdir("\{there}/sub")
    // All of them are in the temporary folder.
    let paths = [
      there,
      "\{there}/note",
      "\{there}/sub",
      "\{there}/sub/x",
      "\{there}/out",
      "\{there}/out/secret",
      "\{there}/../here/secret",
      folder.here,
      "\{folder.here}/secret",
    ]
    let some = ["", "x", "sub/x", "../here/secret", "out/secret", "note"]
    for round in 0..<3000 {
      let id = 1 + pick(4)
      let path = paths[pick(paths.length())]
      let name = some[pick(some.length())]
      match pick(16) {
        0 => stranger.act(ReadDir(@proto.ReadDir(path, true)))
        1 => stranger.act(ReadEmptyDirs(@proto.ReadEmptyDirs(path, true)))
        2 => stranger.act(AllFiles(@proto.ReadAllFiles(id, path, true)))
        3 => stranger.act(Create(@proto.FileDirCreate(id, path)))
        4 => stranger.act(RemoveFile(@proto.FileRemoveFile(id, path, 0)))
        5 => stranger.act(RemoveDir(@proto.FileRemoveDir(id, path, true)))
        6 => stranger.act(Rename(@proto.FileRename(id, path, name)))
        7 => stranger.act(download(id, path))
        8 | 9 => stranger.act(upload(id, path, [entry(name, 2), entry("y", 2)]))
        10 => stranger.act(Cancel(@proto.FileTransferCancel(id)))
        11 => stranger.respond(digest(id, pick(3), 2))
        12 => stranger.act(accept(id))
        13 | 14 => stranger.respond(block(id, pick(2), b"no"))
        _ => stranger.respond(Done(@proto.FileTransferDone(id, 0)))
      }
      if round % 20 == 0 {
        stranger.machine.server.wait_for_room()
        @async.sleep(1)
        for answer in stranger.take() {
          if answer is FileResponse({ union: Block({ data, .. }), }) {
            assert_false(data == b"secret")
          }
        }
      }
    }
    stranger.machine.host.close() |> ignore
    stranger.machine.server.update()
    stranger.task.wait()
  })
}
