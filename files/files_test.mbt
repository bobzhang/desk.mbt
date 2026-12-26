///|
suberror NoCodec

///|
/// Two folders in a new temporary one, and both ends of a session.
priv struct Pair {
  root : String
  here : @files.Disk
  there : @files.Disk
  mut viewer : @transfer.Viewer
  mut host : @transfer.Host
  events : Array[@transfer.Event]
  to_host : Array[@proto.Message]
  to_viewer : Array[@proto.Message]
}

///|
fn new_viewer() -> @transfer.Viewer {
  @transfer.Viewer(
    peer_version="1.5.6",
    peer_platform="Linux",
    here=Unix,
    compress=_ => b"",
    decompress=(_, _) => raise NoCodec,
  )
}

///|
fn new_host(root? : String) -> @transfer.Host raise {
  @transfer.Host(
    viewer_version="1.5.6",
    viewer_platform="Linux",
    here=Unix,
    compress=_ => b"",
    decompress=(_, _) => raise NoCodec,
    root?,
  )
}

///|
/// Runs a test in a new folder and removes that afterwards.
async fn with_pair(body : async (Pair) -> Unit) -> Unit {
  let root = @fs.realpath(@fs.tmpdir(prefix="desk-files"))
  defer @async.protect_from_cancel(() => @fs.remove(root, recursive=true))
  @fs.mkdir("\{root}/here")
  @fs.mkdir("\{root}/there")
  let pair = {
    root,
    here: @files.Disk(home="\{root}/here"),
    there: @files.Disk(home="\{root}/there"),
    viewer: new_viewer(),
    host: new_host(),
    events: [],
    to_host: [],
    to_viewer: [],
  }
  defer pair.here.close()
  defer pair.there.close()
  body(pair)
}

///|
async fn Pair::write(self : Pair, path : String, data : BytesView) -> Unit {
  let path = "\{self.root}/\{path}"
  let above = path.rev_before("/").unwrap()
  @fs.mkdir(above, recursive=true, allow_existing=true)
  @fs.write_binary(path, data, create_mode=CreateOrTruncate)
}

///|
async fn Pair::read(self : Pair, path : String) -> Bytes {
  @fs.read_binary("\{self.root}/\{path}")
}

///|
async fn Pair::names(self : Pair, path : String) -> Array[String] {
  let names = @fs.readdir("\{self.root}/\{path}", include_hidden=true)
  names.sort_by(String::lexical_compare)
  names
}

///|
async fn Pair::exists(self : Pair, path : String) -> Bool {
  let _ = @fs.kind("\{self.root}/\{path}", follow_symlink=false) catch {
    _ => return false
  }
  true
}

///|
async fn Pair::link(self : Pair, target : String, path : String) -> Unit {
  @fs.symlink(target="\{self.root}/\{target}", "\{self.root}/\{path}")
}

///|
/// Goes on until nothing moves, or until `limit` messages have passed.
async fn Pair::run(self : Pair, limit~ : Int32 = @int.MAX_VALUE) -> Unit {
  let mut passed = 0
  let mut moved = true
  while moved {
    moved = false
    if self.viewer.next_operation() is Some((id, operation)) {
      moved = true
      self.events.append(self.viewer.complete(id, self.here.run(operation)))
    }
    if self.host.next_operation() is Some((id, operation)) {
      moved = true
      let _ = self.host.complete(id, self.there.run(operation))
    }
    self.to_host.append(self.viewer.take_outgoing())
    self.to_viewer.append(self.host.take_outgoing())
    if self.to_host.length() > 0 {
      guard passed < limit else { return }
      passed += 1
      moved = true
      let _ = self.host.receive(self.to_host.remove(0))
    }
    if self.to_viewer.length() > 0 {
      guard passed < limit else { return }
      passed += 1
      moved = true
      self.events.append(self.viewer.receive(self.to_viewer.remove(0)))
    }
  }
  assert_true(self.viewer.is_idle() && self.host.is_idle())
}

///|
async fn Pair::reconnect(self : Pair) -> Unit {
  self.viewer.stop()
  while self.viewer.next_operation() is Some((id, operation)) {
    let _ = self.viewer.complete(id, self.here.run(operation))
  }
  self.host.stop()
  while self.host.next_operation() is Some((id, operation)) {
    let _ = self.host.complete(id, self.there.run(operation))
  }
  self.to_host.clear()
  self.to_viewer.clear()
  self.viewer = new_viewer()
  self.host = new_host()
  self.events.clear()
}

///|
fn Pair::finished(self : Pair, id : Int32) -> (Int32, Int32, Int32)? {
  for event in self.events {
    if event is Finished(id=other, totals) && other == id {
      return Some((totals.done, totals.skipped, totals.failed))
    }
  }
  None
}

///|
fn noise(length : Int32) -> Bytes {
  Bytes::makei(length, i => (i * 31 + (i >> 8) * 7).to_byte())
}

///|
async test "a folder there and back" {
  with_pair(pair => {
    let big = noise(1_000_000)
    pair.write("here/src/big.bin", big)
    pair.write("here/src/empty", b"")
    pair.write("here/src/a/b/ünï 文.txt", b"text")
    pair.write("here/src/.hidden", b"h")
    @fs.mkdir("\{pair.root}/here/src/hollow/inner", recursive=true)
    let id = pair.viewer.upload(
      "\{pair.root}/here/src",
      target="\{pair.root}/there/new/copy",
    )
    pair.run()
    assert_eq(pair.finished(id), Some((4, 0, 0)))
    let id = pair.viewer.download(
      "\{pair.root}/there/new/copy",
      into="\{pair.root}/here",
      name="back",
    )
    pair.run()
    assert_eq(pair.finished(id), Some((4, 0, 0)))
    for folder in ["there/new/copy", "here/back"] {
      assert_eq(pair.names(folder), [
        ".hidden", "a", "big.bin", "empty", "hollow",
      ])
      assert_eq(pair.read("\{folder}/big.bin"), big)
      assert_eq(pair.read("\{folder}/empty"), b"")
      assert_eq(pair.read("\{folder}/a/b/ünï 文.txt"), b"text")
      assert_eq(pair.names("\{folder}/hollow"), ["inner"])
      assert_eq(
        @fs.mtime("\{pair.root}/\{folder}/big.bin").sec(),
        @fs.mtime("\{pair.root}/here/src/big.bin").sec(),
      )
    }
  })
}

///|
async test "the time of the source is kept" {
  with_pair(pair => {
    let disk = pair.here
    let place : @transfer.Place = { folder: "\{pair.root}/here", parts: ["f"], }
    let run = operation => assert_eq(disk.run(operation), Finished)
    run(OpenTarget(slot=1, place, partial="f.part", offset=0))
    run(WriteTarget(slot=1, offset=0, data=b"data"))
    run(Commit(slot=1, modified=1_000_000_000, replace=false))
    assert_eq(
      disk.run(Inspect(place, partial="f.part")),
      Found(existing=Some({ size: 4, modified: 1_000_000_000, }), partial=None),
    )
    // Without leave to replace, the received data stays beside the file.
    run(OpenTarget(slot=1, place, partial="f.part", offset=0))
    run(WriteTarget(slot=1, offset=0, data=b"new"))
    assert_eq(
      disk.run(Commit(slot=1, modified=1, replace=false)),
      Failed("the name is taken"),
    )
    run(Close(slot=1, discard=false))
    assert_eq(pair.read("here/f"), b"data")
    assert_eq(pair.read("here/f.part"), b"new")
    // Nobody's clock says this.
    run(OpenTarget(slot=1, place, partial="f.part", offset=0))
    run(Commit(slot=1, modified=0xffff_ffff_ffff_ffff, replace=true))
    assert_eq(pair.names("here"), ["f"])
  })
}

///|
async test "an interrupted transfer goes on" {
  let data = noise(1_000_000)
  for up in [false, true] {
    with_pair(pair => {
      let (from, to) = if up { ("here", "there") } else { ("there", "here") }
      pair.write("\{from}/big", data)
      let start = resuming => {
        if up {
          pair.viewer.upload(
            "\{pair.root}/here/big",
            target="\{pair.root}/there/big",
            resuming~,
          )
        } else {
          pair.viewer.download(
            "\{pair.root}/there/big",
            into="\{pair.root}/here",
            resuming~,
          )
        }
      }
      let _ = start(false)
      pair.run(limit=8)
      pair.reconnect()
      let names = pair.names(to)
      assert_eq(names.length(), 1)
      assert_true(names[0].has_suffix(".part"))
      let had = @fs.file_size("\{pair.root}/\{to}/\{names[0]}")
      assert_true(had >= 131072L && had < 1_000_000L)
      let id = start(true)
      let mut transferred = 0UL
      while pair.finished(id) is None {
        pair.run(limit=1)
        for progress in pair.viewer.progress(now=0) {
          transferred = progress.transferred
        }
      }
      pair.run()
      assert_true(transferred <= (1_000_000L - had).reinterpret_as_uint64())
      assert_eq(pair.names(to), ["big"])
      assert_eq(pair.read("\{to}/big"), data)
    })
  }
}

///|
async test "existing files" {
  with_pair(pair => {
    pair.write("there/d/a", b"new")
    pair.write("there/d/b", b"new")
    pair.write("here/d/a", b"old!")
    pair.write("here/d/b", b"old!")
    let id = pair.viewer.download(
      "\{pair.root}/there/d",
      into="\{pair.root}/here",
    )
    pair.run() catch {
      _ => ()
    }
    guard pair.events.last() is Some(Conflict({ file: 0, name: "a", .. })) else {
      fail("no question")
    }
    pair.events.append(pair.viewer.answer(id, 0, overwrite=true))
    pair.run() catch {
      _ => ()
    }
    pair.events.append(pair.viewer.answer(id, 1, overwrite=false))
    pair.run()
    assert_eq(pair.finished(id), Some((1, 1, 0)))
    assert_eq(pair.read("here/d/a"), b"new")
    assert_eq(pair.read("here/d/b"), b"old!")
  })
}

///|
async test "links in the target lead nowhere" {
  with_pair(pair => {
    pair.write("there/d/sub/f", b"evil")
    pair.write("there/d/g", b"evil")
    pair.write("here/outside/f", b"mine")
    @fs.mkdir("\{pair.root}/here/d")
    pair.link("here/outside", "here/d/sub")
    pair.link("here/outside/f", "here/d/g")
    let id = pair.viewer.download(
      "\{pair.root}/there/d",
      into="\{pair.root}/here",
      overwrite=true,
    )
    pair.run()
    assert_eq(pair.finished(id), Some((0, 0, 2)))
    assert_eq(pair.read("here/outside/f"), b"mine")
    assert_eq(pair.names("here/outside"), ["f"])
    // The folder itself.
    pair.link("here/outside", "here/e")
    pair.write("there/e/f", b"evil")
    let _ = pair.viewer.download(
      "\{pair.root}/there/e",
      into="\{pair.root}/here",
      overwrite=true,
    )
    pair.run()
    assert_eq(pair.read("here/outside/f"), b"mine")
  })
}

///|
async test "a link in the place of an unfinished file" {
  with_pair(pair => {
    pair.write("here/outside", b"mine")
    let place : @transfer.Place = { folder: "\{pair.root}/here", parts: ["f"], }
    pair.link("here/outside", "here/f.part")
    let offsets : Array[UInt64] = [0, 1]
    for offset in offsets {
      let reply = pair.here.run(
        OpenTarget(slot=1, place, partial="f.part", offset~),
      )
      assert_true(reply is Failed(_))
    }
    assert_true(pair.here.run(Inspect(place, partial="f.part")) is Failed(_))
    assert_eq(pair.read("here/outside"), b"mine")
    // One that comes up while the file is written.
    let place = { ..place, parts: ["d", "f"], }
    assert_eq(
      pair.here.run(OpenTarget(slot=1, place, partial="p", offset=0)),
      Finished,
    )
    @fs.rename("\{pair.root}/here/d", "\{pair.root}/here/moved")
    @fs.mkdir("\{pair.root}/here/other")
    pair.write("here/other/p", b"mine")
    pair.link("here/other", "here/d")
    assert_true(
      pair.here.run(Commit(slot=1, modified=1, replace=true)) is Failed(_),
    )
    assert_true(pair.here.run(Close(slot=1, discard=true)) is Failed(_))
    assert_eq(pair.names("here/other"), ["p"])
    assert_eq(pair.read("here/other/p"), b"mine")
  })
}

///|
async test "a host with a root and a link out of it" {
  with_pair(pair => {
    pair.write("there/secret", b"secret")
    pair.write("there/share/f", b"shared")
    pair.link("there/secret", "there/share/link")
    pair.link("there", "there/share/up")
    pair.host = new_host(root="\{pair.root}/there/share")
    for path in ["link", "up/secret", "up/share/f", "../secret"] {
      let id = pair.viewer.download(
        "\{pair.root}/there/share/\{path}",
        into="\{pair.root}/here",
      )
      pair.run()
      assert_true(
        pair.events.last() is Some(Failed(id=other, ..)) && other == id,
      )
    }
    assert_eq(pair.names("here"), [])
  })
}

///|
async test "listing" {
  with_pair(pair => {
    pair.write("there/b", b"12")
    pair.write("there/.h", b"1")
    @fs.mkdir("\{pair.root}/there/a")
    pair.link("there/a", "there/to-folder")
    pair.link("there/nothing", "there/to-nothing")
    pair.host.open_folder("", hidden=true)
    pair.run()
    guard pair.events is [Folder(path~, entries~)] else { fail("no listing") }
    assert_eq(path, "\{pair.root}/there")
    assert_eq(entries.map(entry => (entry.name, entry.kind, entry.size)), [
      (".h", File, 1),
      ("a", Folder, 0),
      ("b", File, 2),
      ("to-folder", FolderLink, 0),
      ("to-nothing", FileLink, 0),
    ])
    assert_true(entries[0].hidden && !entries[1].hidden)
    pair.viewer.list_folder(path)
    pair.viewer.list_folder(path + "/b")
    pair.viewer.list_folder(path + "/missing")
    pair.run()
    assert_true(pair.events[1] is Folder(entries=[_, _, _, _], ..))
    assert_true(pair.events[2] is ListingFailed(_))
    assert_eq(pair.events[3], ListingFailed("no such file or folder"))
  })
}

///|
/// What the user would be asked about, in a folder of the host.
async fn Pair::doom(
  self : Pair,
  folder : String,
  names : Array[String],
) -> Array[@transfer.Doomed] {
  let all = []
  self.viewer.list_folder(folder, hidden=true)
  self.run()
  guard self.events.pop() is Some(Folder(entries~, ..)) else {
    fail("no listing")
  }
  for name in names {
    guard entries.iter().find_first(entry => entry.name == name) is Some(entry) else {
      fail("no \{name}")
    }
    let files = if entry.kind is Folder {
      self.viewer.list_files("\{folder}/\{name}") |> ignore
      self.run()
      guard self.events.pop() is Some(Counted(files~, ..)) else {
        fail("not counted")
      }
      files
    } else {
      []
    }
    all.push(@transfer.Doomed::{ entry, files, })
  }
  all
}

///|
/// Gets the listing that follows a login.
async fn Pair::enter(self : Pair) -> Unit {
  self.host.open_folder("", hidden=false)
  self.run()
  self.events.clear()
}

///|
async test "creating, renaming and removing" {
  with_pair(pair => {
    pair.write("there/d/a", b"a")
    pair.write("there/d/b", b"b")
    pair.write("there/d/sub/.c", b"c")
    pair.write("there/d/back\\slash", b"c")
    pair.write("there/kept", b"kept")
    @fs.mkdir("\{pair.root}/there/d/hollow/inner", recursive=true)
    pair.link("there/kept", "there/d/link")
    pair.link("there", "there/d/sub/up")
    pair.enter()
    let root = "\{pair.root}/there"
    let d = root + "/d"
    let a = pair.doom(d, ["a"])[0].entry
    let _ = pair.viewer.create_folder(root + "/x/y")
    let taken = pair.viewer.rename(d, a, "b")
    let linked = pair.viewer.rename(d, a, "link")
    let _ = pair.viewer.rename(d, a, "z")
    pair.run()
    let _ = pair.viewer.rename(d, { ..a, name: "z", }, "Z")
    pair.run()
    assert_eq(pair.events.filter(event => event is Failed(..)), [
      Failed(id=taken, reason="the name is taken"),
      Failed(id=linked, reason="the name is taken"),
    ])
    pair.viewer.remove(d, pair.doom(d, ["b"])) |> ignore
    pair.run()
    assert_eq(pair.names("there/d"), [
      "Z", "back\\slash", "hollow", "link", "sub",
    ])
    assert_true(pair.exists("there/x/y"))
    let doomed = pair.doom(root, ["d"])
    assert_eq(doomed[0].files.length(), 3)
    let id = pair.viewer.remove(root, doomed)
    pair.run()
    assert_eq(pair.finished(id), Some((4, 0, 0)))
    assert_true(!pair.exists("there/d"))
    assert_eq(pair.read("there/kept"), b"kept")
    // Only the link goes, not what is behind it.
    pair.link("there/x", "there/link")
    let place : @transfer.Place = { folder: root, parts: ["link"], }
    assert_eq(pair.there.run(RemoveFolder(place, recursive=true)), Finished)
    assert_true(!pair.exists("there/link") && pair.exists("there/x/y"))
  })
}

///|
async test "links to other places are removed without going there" {
  with_pair(pair => {
    pair.write("outside/precious", b"mine")
    pair.write("there/d/inside", b"i")
    pair.link("outside", "there/folder")
    pair.link("outside/precious", "there/file")
    pair.link("outside/nothing", "there/dangling")
    pair.link("outside", "there/d/deep")
    pair.enter()
    let root = "\{pair.root}/there"
    // A viewer that takes a link for a folder finds nothing in it.
    let _ = pair.viewer.list_files(root + "/folder")
    pair.run()
    assert_true(pair.events.pop() is Some(Counted(files=[], ..)))
    let doomed = pair.doom(root, ["folder", "file", "dangling", "d"])
    let id = pair.viewer.remove(root, doomed)
    pair.run()
    assert_eq(pair.finished(id), Some((5, 0, 0)))
    assert_eq(pair.names("there"), [])
    assert_eq(pair.names("outside"), ["precious"])
  })
}

///|
async test "a folder that became a link before the answer" {
  with_pair(pair => {
    for path in ["outside/a", "outside/sub/a", "there/d/a", "there/e/sub/a"] {
      pair.write(path, b"a")
    }
    pair.enter()
    let root = "\{pair.root}/there"
    let doomed = pair.doom(root, ["d", "e"])
    @fs.remove("\{root}/d", recursive=true)
    pair.link("outside", "there/d")
    @fs.remove("\{root}/e/sub", recursive=true)
    pair.link("outside/sub", "there/e/sub")
    let id = pair.viewer.remove(root, doomed)
    pair.run()
    // The link in the second folder is removed with it.
    assert_eq(pair.finished(id), Some((1, 2, 1)))
    assert_eq(pair.names("there"), ["d"])
    assert_eq(pair.names("outside"), ["a", "sub"])
    assert_eq(pair.names("outside/sub"), ["a"])
  })
}

///|
async test "what cannot be removed stays and is named" {
  with_pair(pair => {
    pair.write("there/d/a", b"a")
    pair.write("there/d/locked/b", b"b")
    pair.enter()
    let root = "\{pair.root}/there"
    let doomed = pair.doom(root, ["d"])
    @fs.chmod("\{root}/d/locked", 0o555)
    let id = pair.viewer.remove(root, doomed)
    pair.run()
    @fs.chmod("\{root}/d/locked", 0o755)
    assert_eq(pair.finished(id), Some((1, 0, 2)))
    assert_true(
      pair.events.contains(
        FileFailed(id~, file=1, name="d/locked/b", reason="permission denied"),
      ) ||
      pair.events.contains(
        FileFailed(id~, file=0, name="d/locked/b", reason="permission denied"),
      ),
    )
    assert_eq(pair.names("there/d"), ["locked"])
    assert_eq(pair.names("there/d/locked"), ["b"])
  })
}

///|
async test "throwing away" {
  with_pair(pair => {
    pair.write("outside/precious", b"mine")
    pair.write("here/d/a", b"a")
    pair.link("outside", "here/link")
    pair.link("here/d", "here/way")
    @fs.mkdir("\{pair.root}/trash")
    let folder = "\{pair.root}/here"
    let place = parts => @transfer.Place::{ folder, parts, }
    assert_false(pair.here.has_trash(folder))
    assert_true(pair.here.throw_away(place(["d"])) is Failed(_))
    let disk = @files.Disk(trash=@files.Trash::folder("\{pair.root}/trash"))
    assert_true(disk.has_trash(folder))
    for parts in [[], [".."], ["../outside"], ["way", "a"], ["none"], [""]] {
      assert_true(disk.throw_away(place(parts)) is Failed(_))
    }
    assert_eq(disk.throw_away(place(["d"])), Finished)
    assert_eq(disk.throw_away(place(["link"])), Finished)
    pair.write("here/d/a", b"again")
    assert_eq(disk.throw_away(place(["d"])), Finished)
    assert_eq(pair.names("here"), ["way"])
    assert_eq(pair.names("trash"), ["d", "d 2", "link"])
    assert_eq(pair.read("trash/d 2/a"), b"again")
    assert_eq(pair.names("outside"), ["precious"])
  })
}

///|
/// RustDesk's transfer_skips_sockets_and_fifos and
/// deleting_a_folder_removes_its_sockets_and_fifos.
async test "pipes are not sent, but removed with their folder" {
  with_pair(pair => {
    pair.write("there/d/file", b"data")
    let result = @process.run("mkfifo", ["\{pair.root}/there/d/.pipe"])
    assert_eq(result.exit_code, 0)
    let path = "\{pair.root}/there/d"
    let id = pair.viewer.download(path, into="\{pair.root}/here")
    pair.run()
    assert_eq(pair.finished(id), Some((1, 0, 0)))
    let pipe : @transfer.Place = { folder: path, parts: [".pipe"], }
    assert_true(pair.there.run(OpenSource(slot=9, pipe)) is Failed(_))
    pair.enter()
    let above = "\{pair.root}/there"
    let id = pair.viewer.remove(above, pair.doom(above, ["d"]))
    pair.run()
    assert_eq(pair.finished(id), Some((3, 0, 0)))
    assert_true(!pair.exists("there/d"))
  })
}

///|
/// RustDesk's transfer_preserves_folder_containing_only_a_hidden_link.
async test "a folder with only a link counts as empty" {
  with_pair(pair => {
    @fs.mkdir("\{pair.root}/there/d/folder", recursive=true)
    pair.link("there/missing", "there/d/folder/.link")
    let _ = pair.viewer.download(
      "\{pair.root}/there/d",
      into="\{pair.root}/here",
    )
    pair.run()
    assert_eq(pair.names("here/d"), ["folder"])
    assert_eq(pair.names("here/d/folder"), [])
  })
}

///|
async test "files and folders that cannot be read" {
  with_pair(pair => {
    pair.write("here/d/a", b"a")
    pair.write("here/d/b", b"b")
    pair.write("here/d/closed/c", b"c")
    @fs.chmod("\{pair.root}/here/d/a", 0)
    @fs.chmod("\{pair.root}/here/d/closed", 0)
    defer @async.protect_from_cancel(() => {
      @fs.chmod("\{pair.root}/here/d/closed", 0o700)
    })
    let id = pair.viewer.upload(
      "\{pair.root}/here/d",
      target="\{pair.root}/there/d",
    )
    pair.run()
    assert_eq(pair.finished(id), Some((1, 0, 1)))
    assert_true(
      pair.events.contains(
        FolderFailed(path="closed", reason="permission denied"),
      ),
    )
    assert_true(
      pair.events.contains(
        FileFailed(id~, file=0, name="a", reason="permission denied"),
      ),
    )
    assert_eq(pair.names("there/d"), ["b"])
  })
}

///|
/// RustDesk's failed_file_does_not_hold_up_later_jobs: the files change after
/// they were listed.
async test "a failed transfer does not hold up others" {
  with_pair(pair => {
    for folder in ["one", "two"] {
      // Long enough for the others to start.
      pair.write("there/\{folder}/a", noise(2_000_000))
      pair.write("there/\{folder}/b", b"data")
      pair.write("there/\{folder}/c", b"data")
    }
    pair.write("there/single", b"data")
    let download = path => {
      pair.viewer.download(
        "\{pair.root}/there/\{path}",
        into="\{pair.root}/here",
      )
    }
    let one = download("one")
    let single = download("single")
    let two = download("two")
    while pair.events.filter(event => event is Started(..)).length() < 3 {
      pair.run(limit=1)
    }
    @fs.remove("\{pair.root}/there/one/b")
    @fs.mkdir("\{pair.root}/there/one/b")
    @fs.remove("\{pair.root}/there/two/c")
    pair.run()
    assert_eq(pair.finished(one), Some((2, 0, 1)))
    assert_eq(pair.finished(two), Some((2, 0, 1)))
    assert_eq(pair.finished(single), Some((1, 0, 0)))
  })
}

///|
/// RustDesk's upload_receiver_leaves_a_file_it_did_not_write.
async test "a skipped file is not touched" {
  with_pair(pair => {
    pair.write("here/d/b", b"new")
    pair.write("here/d/c", b"new")
    pair.write("there/d/b", b"kept")
    pair.write("there/d/b.download", b"partial")
    let before = @fs.mtime("\{pair.root}/there/d/b")
    let id = pair.viewer.upload(
      "\{pair.root}/here/d",
      target="\{pair.root}/there/d",
      overwrite=false,
    )
    pair.run()
    assert_eq(pair.finished(id), Some((1, 1, 0)))
    assert_eq(pair.read("there/d/b"), b"kept")
    assert_true(@fs.mtime("\{pair.root}/there/d/b") == before)
    assert_eq(pair.read("there/d/b.download"), b"partial")
  })
}

///|
async test "names the logic would not give" {
  with_pair(pair => {
    pair.write("secret", b"secret")
    for
      parts in [[".."], ["..", "secret"], ["a/../../secret"], [""], ["a\u{0}"]] {
      let place : @transfer.Place = { folder: "\{pair.root}/here", parts, }
      let operations : Array[@transfer.Operation] = [
        OpenSource(slot=1, place),
        OpenTarget(slot=1, place, partial="p", offset=0),
        CreateFolder(place),
        Rename({ ..place, parts: ["f"], }, name=parts.join("/")),
        RemoveFile(place),
        RemoveFolder(place, recursive=true),
        ListTree(place, hidden=true, special=true, follow=true, limit=9),
      ]
      for operation in operations {
        assert_true(pair.here.run(operation) is Failed(_))
      }
    }
    assert_eq(pair.read("secret"), b"secret")
    assert_eq(pair.names("here"), [])
  })
}
