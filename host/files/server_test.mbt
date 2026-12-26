///|
/// A machine that serves files to one viewer, put together as `host/service.mbt`
/// does it, with a connection that holds little.
priv struct Machine {
  host : @hosting.Host
  server : @files.FileServer
  to_viewer : @async.Queue[Bytes]
  to_host : @async.Queue[Bytes]
  wake : @async.Cond
}

///|
let access : @hosting.Access = @hosting.Access(
  id="123456789",
  salt="salt",
  permanent=@hosting.hash_password("s3cret", salt="salt"),
  approval=Password,
) catch {
  _ => abort("unreachable")
}

///|
fn new_machine(
  home : String,
  root? : String,
  permitted~ : Bool = true,
) -> Machine raise {
  let host = @hosting.Host(
    @hosting.Config(
      machine=Machine(username="ann", hostname="desk", platform="Mac OS"),
      displays=[Display(width=800, height=600)],
      permissions=Permissions(file=permitted),
      address="192.168.1.20",
    ),
    access~,
    quality=QualityControl(now=@async.now()),
    now=@async.now(),
  )
  let wake = @async.Cond()
  {
    host,
    server: @files.FileServer(
      host,
      on_output=() => wake.broadcast(),
      home~,
      root?,
    ),
    to_viewer: @async.Queue(kind=Blocking(2)),
    to_host: @async.Queue(kind=Blocking(2)),
    wake,
  }
}

///|
/// Something may have happened to the session.
fn Machine::changed(self : Machine) -> Unit {
  self.server.update()
  self.wake.broadcast()
}

///|
/// Serves until the session or the connection ends.
async fn Machine::serve(self : Machine) -> Unit {
  defer {
    self.host.lost() |> ignore
    self.to_viewer.close()
    self.to_host.close()
  }
  @async.with_task_group(group => {
    let files = group.spawn(no_wait=true, () => self.server.run())
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        let messages = self.host.take_outgoing()
        for message in messages {
          self.to_viewer.put(message) catch {
            error if @async.is_being_cancelled() => raise error
            _ => return
          }
        }
        if messages.is_empty() {
          self.server.sent()
          self.wake.wait()
        }
      }
    })
    while !self.host.is_closed() {
      let message = self.to_host.get() catch {
        error if @async.is_being_cancelled() => raise error
        _ => break
      }
      self.host.receive(message, now=@async.now()) |> ignore
      self.changed()
      self.server.wait_for_room()
    }
    self.host.lost() |> ignore
    self.changed()
    // It ends by itself.
    files.wait()
    group.return_immediately()
  })
}

///|
/// Our viewer, with files of its own.
priv struct Visitor {
  machine : Machine
  session : @session.Viewer
  mut transfer : @transfer.Viewer
  disk : @disk.Disk
  events : Array[@transfer.Event]
  /// Blocks sent or received so far, and at how many to stop.
  mut blocks : Int32
  mut cut_at : Int32
}

///|
async fn Machine::visit(
  self : Machine,
  folder~ : String = "",
  hidden~ : Bool = false,
) -> Visitor {
  let session = @session.Viewer(
    @session.Config(
      purpose=Files(folder~, hidden~),
      peer_id="123456789",
      my_id="987654321",
      my_name="Tester",
      platform="Mac OS",
      session_id=0,
      password="s3cret",
    ),
  )
  let visitor = {
    machine: self,
    session,
    transfer: new_viewer("", ""),
    disk: @disk.Disk(home="/nowhere"),
    events: [],
    blocks: 0,
    cut_at: @int.MAX_VALUE,
  }
  while !session.is_logged_in() {
    guard visitor.receive() else { fail("the machine closed the connection") }
  }
  visitor
}

///|
fn new_viewer(version : String, platform : String) -> @transfer.Viewer {
  @transfer.Viewer(
    peer_version=version,
    peer_platform=platform,
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
  )
}

///|
/// Takes one message, or returns false if the machine has gone.
async fn Visitor::receive(self : Visitor) -> Bool {
  let message = self.machine.to_viewer.get() catch {
    error if @async.is_being_cancelled() => raise error
    _ => return false
  }
  for event in self.session.receive(message) {
    match event {
      LoggedIn(peer) => self.transfer = new_viewer(peer.version, peer.platform)
      File(message) => {
        self.count(message)
        self.events.append(self.transfer.receive(message))
      }
      _ => ()
    }
  }
  self.flush()
  true
}

///|
async fn Visitor::flush(self : Visitor) -> Unit {
  for message in self.session.take_outgoing() {
    self.machine.to_host.put(message) catch {
      error if @async.is_being_cancelled() => raise error
      _ => ()
    }
  }
}

///|
async fn Visitor::send(self : Visitor, message : @proto.Message) -> Unit {
  self.count(message)
  self.session.send(message)
  self.flush()
}

///|
fn Visitor::count(self : Visitor, message : @proto.Message) -> Unit {
  if message.union is FileResponse({ union: Block({ data, .. }), }) &&
    data.length() > 0 {
    self.blocks += 1
  }
}

///|
/// Goes on until `pick` takes an event. Returns `None` at the cut, or if the
/// machine ends the session.
async fn[X] Visitor::until(
  self : Visitor,
  pick : (@transfer.Event) -> X?,
) -> X? {
  for ;; {
    while !self.events.is_empty() {
      if pick(self.events.remove(0)) is Some(found) {
        return Some(found)
      }
    }
    for message in self.transfer.take_outgoing() {
      self.send(message)
    }
    if self.blocks >= self.cut_at {
      return None
    }
    if self.transfer.next_operation() is Some((number, operation)) {
      let reply = self.disk.run(operation)
      self.events.append(self.transfer.complete(number, reply))
    } else if self.events.is_empty() && !self.receive() {
      return None
    }
  }
}

///|
/// How a transfer or action ends. `overwrite` answers questions on the way.
async fn Visitor::finish(
  self : Visitor,
  id : Int32,
  overwrite? : (String) -> Bool,
) -> Result[@transfer.Totals, String] {
  for ;; {
    let event = self.until(event => {
      match event {
        Conflict(_) => Some(event)
        Finished(id=over, _) | Completed(id=over) | Failed(id=over, ..) if over ==
          id => Some(event)
        FileFailed(..) | FolderFailed(..) | Refused(_) =>
          Some(Failed(id~, reason="\{Repr(event)}"))
        _ => None
      }
    })
    match event {
      Some(Conflict(conflict)) => {
        guard overwrite is Some(overwrite) else { fail("a conflict") }
        self.events.append(
          self.transfer.answer(
            conflict.id,
            conflict.file,
            overwrite=overwrite(conflict.name),
          ),
        )
      }
      Some(Finished(totals, ..)) => return Ok(totals)
      Some(Completed(_)) => return Ok({ done: 1, skipped: 0, failed: 0, })
      Some(Failed(reason~, ..)) => return Err(reason)
      _ => fail("cut off")
    }
  }
}

///|
async fn Visitor::folder(self : Visitor) -> Result[(String, String), String] {
  let listed = self.until(event => {
    match event {
      Folder(path~, entries~) => {
        let names = entries.map(entry => entry.name)
        names.sort_by(String::lexical_compare)
        Some(Ok((path, names.join(" "))))
      }
      ListingFailed(reason) => Some(Err(reason))
      _ => None
    }
  })
  guard listed is Some(listed) else { fail("cut off") }
  listed
}

///|
/// Something in a folder of the machine.
async fn Visitor::entry(
  self : Visitor,
  folder : String,
  name : String,
) -> @transfer.Entry {
  self.transfer.list_folder(folder, hidden=true)
  for ;; {
    let found = self.until(event => {
      match event {
        Folder(path~, entries~) if path == folder =>
          Some(entries.iter().find_first(entry => entry.name == name))
        ListingFailed(_) => Some(None)
        _ => None
      }
    })
    guard found is Some(Some(entry)) else { fail("no \{name}") }
    return entry
  }
}

///|
/// The connection is gone. Nothing of ours stays open.
async fn Visitor::leave(self : Visitor) -> Unit {
  self.machine.to_viewer.close()
  self.machine.to_host.close()
  self.transfer.stop()
  while self.transfer.next_operation() is Some((number, operation)) {
    self.transfer.complete(number, self.disk.run(operation)) |> ignore
  }
}

///|
/// Two folders in a new temporary one: `here` for the viewer and `there` for the
/// machine.
async fn with_folder(body : async (Folder) -> Unit) -> Unit {
  let root = @fs.realpath(@fs.tmpdir(prefix="desk-host-files"))
  defer @async.protect_from_cancel(() => @fs.remove(root, recursive=true))
  @fs.mkdir("\{root}/here")
  @fs.mkdir("\{root}/there")
  body({ here: "\{root}/here", there: "\{root}/there", })
}

///|
priv struct Folder {
  here : String
  there : String
}

///|
/// Runs `body` with a viewer of a new machine, and checks that the machine stops
/// when the viewer leaves.
async fn Folder::visit(
  self : Folder,
  body : async (Visitor) -> Unit,
  root? : String,
  folder~ : String = "",
) -> Unit {
  let machine = new_machine(self.there, root?)
  @async.with_task_group(group => {
    let serving = group.spawn(() => machine.serve())
    let visitor = machine.visit(folder~)
    defer visitor.disk.close()
    body(visitor)
    visitor.leave()
    serving.wait()
  })
}

///|
async fn write(path : String, data : Bytes) -> Unit {
  let above = path.rev_before("/").unwrap().to_owned()
  @fs.mkdir(above, recursive=true, allow_existing=true)
  @fs.write_binary(path, data, create_mode=CreateOrTruncate)
}

///|
async fn read(path : String) -> Bytes {
  @fs.read_binary(path)
}

///|
async fn names(path : String) -> Array[String] {
  let names = @fs.readdir(path, include_hidden=true)
  names.sort_by(String::lexical_compare)
  names
}

///|
/// Bytes that do not compress, the same for the same seed.
fn noise(length : Int32, seed : UInt32) -> Bytes {
  let mut state = seed
  Bytes::makei(length, _ => {
    state = state * 1664525 + 1013904223
    (state >> 24).to_byte()
  })
}

///|
let tree : Array[(String, Bytes)] = [
  ("empty", b""),
  ("readme.txt", b"hello"),
  ("big.log", Bytes::make(1_000_000, b'a')),
  ("deep/er/桌面 é.bin", noise(300_000, 1)),
  ("deep/.hidden", b"x"),
]

///|
async fn make_tree(folder : String) -> Unit {
  for file in tree {
    write("\{folder}/\{file.0}", file.1)
  }
  @fs.mkdir("\{folder}/hollow/inner", recursive=true)
}

///|
async fn check_tree(folder : String) -> Unit {
  for file in tree {
    assert_true(read("\{folder}/\{file.0}") == file.1)
  }
  assert_true(@fs.kind("\{folder}/hollow/inner") is Directory)
}

///|
async test "listings" {
  with_folder(folder => {
    write("\{folder.there}/note", b"1")
    write("\{folder.there}/.secret", b"1")
    write("\{folder.there}/sub/x", b"1")
    // The first one comes unasked: the folder of the login.
    folder.visit(folder="\{folder.there}/sub", visitor => {
      assert_eq(visitor.folder(), Ok(("\{folder.there}/sub", "x")))
      visitor.transfer.list_folder("")
      assert_eq(visitor.folder(), Ok((folder.there, "note sub")))
      visitor.transfer.list_folder(folder.there, hidden=true)
      assert_eq(visitor.folder(), Ok((folder.there, ".secret note sub")))
      visitor.transfer.list_folder("\{folder.there}/none")
      assert_eq(visitor.folder(), Err("no such file or folder"))
    })
    // One that is not there means the user's own.
    folder.visit(folder="\{folder.there}/none", visitor => {
      assert_eq(visitor.folder(), Ok((folder.there, "note sub")))
    })
  })
}

///|
async test "folders there and back" {
  with_folder(folder => {
    make_tree("\{folder.here}/tree")
    folder.visit(visitor => {
      let up = visitor.transfer.upload(
        "\{folder.here}/tree",
        target="\{folder.there}/tree",
        hidden=true,
      )
      assert_eq(visitor.finish(up), Ok({ done: 5, skipped: 0, failed: 0, }))
      check_tree("\{folder.there}/tree")
      let down = visitor.transfer.download(
        "\{folder.there}/tree",
        into=folder.here,
        name="back",
      )
      assert_eq(visitor.finish(down), Ok({ done: 5, skipped: 0, failed: 0, }))
      check_tree("\{folder.here}/back")
    })
    assert_eq(
      @fs.mtime("\{folder.here}/tree/big.log").sec(),
      @fs.mtime("\{folder.there}/tree/big.log").sec(),
    )
  })
}

///|
async test "more transfers at once than files may be open" {
  with_folder(folder => {
    let count = 40
    for i in 0..<count {
      write("\{folder.here}/\{i}/a", noise(1000, i.reinterpret_as_uint()))
      write("\{folder.here}/\{i}/b", noise(1000, i.reinterpret_as_uint() + 99))
    }
    folder.visit(visitor => {
      for upload in [true, false] {
        let ids = Array::makei(count, i => {
          if upload {
            visitor.transfer.upload(
              "\{folder.here}/\{i}",
              target="\{folder.there}/\{i}",
            )
          } else {
            visitor.transfer.download(
              "\{folder.there}/\{i}",
              into="\{folder.here}/back",
            )
          }
        })
        let mut done = 0
        while done < ids.length() {
          let totals = visitor.until(event => {
            if event is Finished(totals, ..) {
              Some(totals)
            } else {
              None
            }
          })
          assert_eq(totals, Some({ done: 2, skipped: 0, failed: 0, }))
          done += 1
        }
      }
    })
    for i in 0..<count {
      let data = noise(1000, i.reinterpret_as_uint() + 99)
      assert_true(read("\{folder.here}/back/\{i}/b") == data)
    }
  })
}

///|
async fn size_of_partial(folder : String) -> Int64 {
  for name in names(folder) {
    if name.has_suffix(".part") {
      return @fs.file_size("\{folder}/\{name}")
    }
  }
  0
}

///|
async test "a cut in the middle, and going on" {
  let data = noise(3_000_000, 3)
  for upload in [true, false] {
    with_folder(folder => {
      let (from, to) = if upload {
        (folder.here, folder.there)
      } else {
        (folder.there, folder.here)
      }
      write("\{from}/tree/a", b"first")
      write("\{from}/tree/b", data)
      let start = (visitor : Visitor, resuming : Bool) => {
        if upload {
          visitor.transfer.upload(
            "\{folder.here}/tree",
            target="\{folder.there}/tree",
            resuming~,
          )
        } else {
          visitor.transfer.download(
            "\{folder.there}/tree",
            into=folder.here,
            resuming~,
          )
        }
      }
      folder.visit(visitor => {
        visitor.cut_at = 14
        start(visitor, false) |> ignore
        let ended = visitor.until(event => {
          if event is (Finished(_) | Failed(..)) {
            Some(event)
          } else {
            None
          }
        })
        assert_true(ended is None)
        // What has not reached the disk by the end is lost.
        while size_of_partial("\{to}/tree") < 10 * 128 * 1024 {
          @async.sleep(5)
        }
      })
      // Complete files have their names, and the other has none yet.
      let left = names("\{to}/tree")
      assert_true(left is ["a", part] && part.has_suffix(".part"))
      folder.visit(visitor => {
        guard visitor.finish(start(visitor, true)) is Ok(totals) else {
          fail("not finished")
        }
        assert_eq((totals.done + totals.skipped, totals.failed), (2, 0))
        // All of it would be 24.
        assert_true(visitor.blocks < 20)
      })
      assert_eq(names("\{to}/tree"), ["a", "b"])
      assert_true(read("\{to}/tree/b") == data)
    })
  }
}

///|
async test "conflicts" {
  for upload in [true, false] {
    with_folder(folder => {
      let (from, to) = if upload {
        (folder.here, folder.there)
      } else {
        (folder.there, folder.here)
      }
      for name in ["a", "b", "c"] {
        write("\{from}/tree/\{name}", b"new")
      }
      write("\{to}/tree/a", b"old a")
      write("\{to}/tree/b", b"old b")
      folder.visit(visitor => {
        let id = if upload {
          visitor.transfer.upload(
            "\{folder.here}/tree",
            target="\{folder.there}/tree",
          )
        } else {
          visitor.transfer.download("\{folder.there}/tree", into=folder.here)
        }
        assert_eq(
          visitor.finish(id, overwrite=name => name == "a"),
          Ok({ done: 2, skipped: 1, failed: 0, }),
        )
      })
      assert_eq(read("\{to}/tree/a"), b"new")
      assert_eq(read("\{to}/tree/b"), b"old b")
      assert_eq(read("\{to}/tree/c"), b"new")
      assert_eq(names("\{to}/tree"), ["a", "b", "c"])
    })
  }
}

///|
async test "creating, renaming and removing" {
  with_folder(folder => {
    let there = folder.there
    folder.visit(visitor => {
      let transfer = visitor.transfer
      let ok : Result[@transfer.Totals, String] = Ok({
        done: 1,
        skipped: 0,
        failed: 0,
      })
      assert_eq(visitor.finish(transfer.create_folder("\{there}/a/b")), ok)
      write("\{there}/a/b/file", b"1")
      write("\{there}/a/other", b"2")
      let file = visitor.entry("\{there}/a/b", "file")
      let folder = visitor.entry("\{there}/a", "b")
      let other = visitor.entry("\{there}/a", "other")
      let all = visitor.entry(there, "a")
      assert_eq(visitor.finish(transfer.rename("\{there}/a/b", file, "x")), ok)
      assert_eq(names("\{there}/a/b"), ["x"])
      assert_eq(
        visitor.finish(transfer.rename("\{there}/a", folder, "other")),
        Err("the name is taken"),
      )
      assert_eq(read("\{there}/a/other"), b"2")
      let doomed = @transfer.Doomed::{ entry: other, files: [], }
      assert_eq(visitor.finish(transfer.remove("\{there}/a", [doomed])), ok)
      let doomed = @transfer.Doomed::{
        entry: all,
        files: [{ ..file, name: "b/x", }],
      }
      assert_eq(
        visitor.finish(transfer.remove(there, [doomed])),
        Ok({ done: 2, skipped: 0, failed: 0, }),
      )
      assert_eq(names(there), [])
    })
  })
}
