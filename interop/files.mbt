///|
/// A session for files with the machine of the oracle, which runs RustDesk's own
/// file code in the folder `ORACLE_FILES`.
priv struct Copier {
  remote : @viewer.Remote
  viewer : @transfer.Viewer
  disk : @files.Disk
  events : Array[@transfer.Event]
  /// Blocks sent or received so far, and at how many to stop.
  mut blocks : Int32
  mut cut_at : Int32
}

///|
async fn Copier::open(
  world : World,
  folder~ : String = "",
  password~ : String = PASSWORD,
  credential? : @session.Credential,
) -> Copier {
  let config = {
    ..viewer_config(password~),
    purpose: Files(folder~, hidden=false),
    credential,
  }
  let remote = @viewer.Remote::connect(
    server=world.server("rendezvous"),
    server_key=server_key(),
    config~,
  )
  let peer = wait_for(remote, event => {
    match event {
      LoggedIn(peer) => Some(Some(peer))
      PasswordNeeded(_) => Some(None)
      _ => None
    }
  })
  guard peer is Some(peer) else { fail("the machine wants a password") }
  world.reports.next("login") |> ignore
  let viewer = @transfer.Viewer(
    peer_version=peer.version,
    peer_platform=peer.platform,
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
  )
  {
    remote,
    viewer,
    disk: @files.Disk(home="/nowhere"),
    events: [],
    blocks: 0,
    cut_at: @int.MAX_VALUE,
  }
}

///|
/// Sends what is to be sent and carries out operations until none is left.
/// Returns false when it is time for the cut.
async fn Copier::work(self : Copier) -> Bool {
  for ;; {
    for message in self.viewer.take_outgoing() {
      self.count(message)
      self.remote.act(session => session.send(message))
    }
    if self.blocks >= self.cut_at {
      return false
    }
    guard self.viewer.next_operation() is Some((number, operation)) else {
      return true
    }
    let reply = self.disk.run(operation)
    self.events.append(self.viewer.complete(number, reply))
  }
}

///|
fn Copier::count(self : Copier, message : @proto.Message) -> Unit {
  if message.union is FileResponse({ union: Block({ data, .. }), }) &&
    data.length() > 0 {
    self.blocks += 1
  }
}

///|
/// Goes on until `pick` takes an event, or until the cut.
async fn[X] Copier::until(self : Copier, pick : (@transfer.Event) -> X?) -> X? {
  for ;; {
    guard self.work() else { return None }
    while !self.events.is_empty() {
      if pick(self.events.remove(0)) is Some(found) {
        return Some(found)
      }
    }
    guard self.remote.next() is Some(events) else {
      fail("the session ended early")
    }
    for event in events {
      if event is File(message) {
        self.count(message)
        self.events.append(self.viewer.receive(message))
      }
    }
  }
}

///|
/// Waits for the end of a transfer that must succeed.
async fn Copier::finish(self : Copier, id : Int32) -> @transfer.Totals {
  let totals = self.until(event => {
    match event {
      Finished(id=over, totals) if over == id => Some(Ok(totals))
      Completed(id=over) if over == id =>
        Some(Ok({ done: 1, skipped: 0, failed: 0, }))
      Failed(..)
      | FileFailed(..)
      | FolderFailed(..)
      | Refused(_)
      | ListingFailed(_)
      | Conflict(_) => Some(Err(@debug.to_string(event)))
      _ => None
    }
  })
  match totals {
    Some(Ok(totals)) => totals
    Some(Err(event)) => fail(event)
    None => fail("cut off")
  }
}

///|
async fn Copier::folder(self : Copier) -> (String, Array[@transfer.Entry]) {
  let listed = self.until(event => {
    match event {
      Folder(path~, entries~) => Some(Ok((path, entries)))
      ListingFailed(reason) => Some(Err(reason))
      _ => None
    }
  })
  match listed {
    Some(Ok(listed)) => listed
    Some(Err(reason)) => fail(reason)
    None => fail("cut off")
  }
}

///|
/// Leaves with a goodbye, once the machine has heard it.
async fn Copier::leave(self : Copier, world : World) -> Unit {
  self.viewer.stop()
  self.work() |> ignore
  self.remote.disconnect()
  guard world.reports.output.text.read_line() is Some("files closed") else {
    fail("the machine was not told that we left")
  }
}

///|
/// Loses the connection in the middle of a transfer.
async fn Copier::cut(self : Copier) -> Unit {
  self.remote.abort()
  self.viewer.stop()
  self.cut_at = @int.MAX_VALUE
  while self.viewer.next_operation() is Some((number, operation)) {
    let reply = self.disk.run(operation)
    self.viewer.complete(number, reply) |> ignore
  }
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
async fn write(path : String, data : Bytes) -> Unit {
  if path.rev_before("/") is Some(folder) {
    @fs.mkdir(folder.to_owned(), recursive=true, allow_existing=true)
  }
  @fs.write_binary(path, data, create_mode=CreateOrTruncate)
}

///|
/// A folder with everything that could go wrong: nested and empty folders, an
/// empty file, odd names, and a large file that compresses well.
async fn make_tree(folder : String) -> Map[String, Bytes] {
  let line = @utf8.encode("The quick brown fox jumps over the lazy dog. ")
  let files : Map[String, Bytes] = {
    "readme.txt": b"hello",
    "empty": b"",
    "deep/er/桌面 é.bin": noise(300_000, 1),
    "deep/.hidden": b"x",
    "a \"quoted\" name": b"q",
    "big.log": Bytes::makei(3_000_000, i => line[i % line.length()]),
    "picture.png": noise(200_000, 2),
  }
  for name, data in files {
    write("\{folder}/\{name}", data)
  }
  @fs.mkdir("\{folder}/hollow/inner", recursive=true)
  files
}

///|
async fn check_tree(folder : String, files : Map[String, Bytes]) -> Unit {
  for name, data in files {
    guard @fs.read_binary("\{folder}/\{name}") == data else {
      fail("\{name} arrived changed")
    }
  }
  assert_true(@fs.kind("\{folder}/hollow/inner") is Directory)
}

///|
async fn check_same_time(a : String, b : String) -> Unit {
  assert_eq(@fs.mtime(a).sec(), @fs.mtime(b).sec())
}

///|
/// The two sides' folders for one case.
async fn World::sides(self : World, name : String) -> (String, String) {
  let here = "\{self.here}/\{name}"
  let there = "\{self.there}/\{name}"
  @fs.mkdir(here)
  @fs.mkdir(there)
  (here, there)
}

///|
async fn files_list(world : World) -> String {
  let (_, there) = world.sides("list")
  write("\{there}/b.txt", b"12345")
  write("\{there}/.hidden", b"")
  write("\{there}/sub/x", b"")
  @fs.symlink(target="\{there}/sub", "\{there}/link")
  // A folder that is not there means the user's own.
  let copier = Copier::open(world, folder="\{there}/none")
  defer copier.remote.abort()
  let (path, _) = copier.folder()
  assert_eq(path, world.there)
  let names = (entries : Array[@transfer.Entry]) => {
    let names = entries.map(entry => {
      "\{entry.name} \{@debug.to_string(entry.kind)}"
    })
    names.sort_by(String::lexical_compare)
    names
  }
  copier.viewer.list_folder(there)
  let (path, entries) = copier.folder()
  assert_eq(path, there)
  assert_eq(names(entries), ["b.txt File", "link FolderLink", "sub Folder"])
  guard entries.iter().find_first(entry => entry.name == "b.txt")
    is Some({ size: 5, modified, .. }) else {
    fail("a wrong size")
  }
  assert_eq(modified.to_int64(), @fs.mtime("\{there}/b.txt").sec())
  copier.viewer.list_folder(there, hidden=true)
  assert_eq(copier.folder().1.length(), 4)
  copier.viewer.list_folder("\{there}/none")
  let failed = copier.until(event => {
    if event is ListingFailed(reason) {
      Some(reason)
    } else {
      None
    }
  })
  copier.leave(world)
  "three entries, then: \{failed.unwrap()}"
}

///|
async fn files_download(world : World) -> String {
  let (here, there) = world.sides("download")
  let files = make_tree("\{there}/tree")
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let id = copier.viewer.download("\{there}/tree", into=here)
  let totals = copier.finish(id)
  assert_eq(totals.done, files.length())
  let one = copier.viewer.download(
    "\{there}/tree/readme.txt",
    into=here,
    name="one.txt",
  )
  copier.finish(one) |> ignore
  copier.leave(world)
  check_tree("\{here}/tree", files)
  check_same_time("\{here}/tree/big.log", "\{there}/tree/big.log")
  assert_eq(@fs.read_binary("\{here}/one.txt"), b"hello")
  "\{totals.done} files, \{copier.blocks} blocks"
}

///|
async fn files_upload(world : World) -> String {
  let (here, there) = world.sides("upload")
  let files = make_tree("\{here}/tree")
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let id = copier.viewer.upload("\{here}/tree", target="\{there}/tree")
  let totals = copier.finish(id)
  assert_eq(totals.done, files.length())
  let one = copier.viewer.upload(
    "\{here}/tree/readme.txt",
    target="\{there}/one.txt",
  )
  copier.finish(one) |> ignore
  copier.leave(world)
  check_tree("\{there}/tree", files)
  check_same_time("\{here}/tree/big.log", "\{there}/tree/big.log")
  assert_eq(@fs.read_binary("\{there}/one.txt"), b"hello")
  "\{totals.done} files, \{copier.blocks} blocks"
}

///|
/// Cuts a transfer of one large file in the middle, in a folder after a small
/// one, and goes on over a new connection.
async fn files_resume(world : World, upload~ : Bool) -> String {
  let name = if upload { "resume_up" } else { "resume_down" }
  let (here, there) = world.sides(name)
  let (from, to) = if upload { (here, there) } else { (there, here) }
  let data = noise(4_000_000, 3)
  write("\{from}/tree/a.txt", b"first")
  write("\{from}/tree/b.bin", data)
  let start : (Copier, Bool) -> Int32 raise = (copier, resuming) => {
    if upload {
      copier.viewer.upload("\{here}/tree", target="\{there}/tree", resuming~)
    } else {
      copier.viewer.download("\{there}/tree", into=here, resuming~)
    }
  }
  let copier = Copier::open(world)
  copier.cut_at = 12
  start(copier, false) |> ignore
  let over = copier.until(event => {
    if event is (Finished(_, ..) | Failed(..)) {
      Some(())
    } else {
      None
    }
  })
  assert_true(over is None)
  copier.cut()
  assert_false(@fs.exists("\{to}/tree/b.bin"))
  // The machine may still be writing what it got.
  @async.sleep(200)
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let id = start(copier, true)
  let totals = copier.finish(id)
  copier.leave(world)
  // The machine sends files in the order of its disk, so the small one may not
  // have been there yet.
  assert_eq(totals.done + totals.skipped, 2)
  assert_true(@fs.read_binary("\{to}/tree/b.bin") == data)
  assert_eq(@fs.read_binary("\{to}/tree/a.txt"), b"first")
  let left = @fs.readdir("\{to}/tree", include_hidden=true)
  assert_eq(left.length(), 2)
  // All of it would be 31.
  assert_true(copier.blocks < 24)
  "\{copier.blocks} of 31 blocks the second time"
}

///|
/// Files that are already there: one is replaced, one kept.
async fn files_conflict(world : World, upload~ : Bool) -> String {
  let name = if upload { "conflict_up" } else { "conflict_down" }
  let (here, there) = world.sides(name)
  let (from, to) = if upload { (here, there) } else { (there, here) }
  for name in ["a", "b", "c"] {
    write("\{from}/tree/\{name}", @utf8.encode("new \{name}"))
  }
  write("\{to}/tree/a", b"old")
  write("\{to}/tree/b", b"older")
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let id = if upload {
    copier.viewer.upload("\{here}/tree", target="\{there}/tree")
  } else {
    copier.viewer.download("\{there}/tree", into=here)
  }
  let next : (@transfer.Event) -> Result[@transfer.Conflict, @transfer.Totals]? = event => {
    match event {
      Conflict(conflict) => Some(Ok(conflict))
      Finished(totals, ..) => Some(Err(totals))
      _ => None
    }
  }
  let mut asked = 0
  let totals = for ;; {
    match copier.until(next) {
      Some(Ok(conflict)) => {
        asked += 1
        assert_eq(conflict.upload, upload)
        let size = if conflict.name == "a" { 3UL } else { 5 }
        assert_eq(conflict.existing.size, size)
        let overwrite = conflict.name == "a"
        copier.events.append(
          copier.viewer.answer(id, conflict.file, overwrite~),
        )
      }
      Some(Err(totals)) => break totals
      None => fail("cut off")
    }
  }
  assert_eq(totals, { done: 2, skipped: 1, failed: 0, })
  copier.leave(world)
  assert_eq(@fs.read_binary("\{to}/tree/a"), b"new a")
  assert_eq(@fs.read_binary("\{to}/tree/b"), b"older")
  assert_eq(@fs.read_binary("\{to}/tree/c"), b"new c")
  "asked \{asked} times"
}

///|
async fn files_manage(world : World) -> String {
  let (_, there) = world.sides("manage")
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let viewer = copier.viewer
  copier.finish(viewer.create_folder("\{there}/new/er")) |> ignore
  write("\{there}/new/er/file", b"1")
  copier.finish(viewer.rename("\{there}/new/er/file", "other")) |> ignore
  assert_true(@fs.exists("\{there}/new/er/other"))
  copier.finish(viewer.remove_folder("\{there}/new")) |> ignore
  copier.leave(world)
  assert_false(@fs.exists("\{there}/new"))
  "created, renamed and removed"
}

///|
/// A second connection beside a session logs in with what the first one has.
async fn files_credential(world : World) -> String {
  let first = @viewer.Remote::connect(
    server=world.server("rendezvous"),
    server_key=server_key(),
    config=viewer_config(password=PASSWORD),
  )
  defer first.abort()
  wait_for(first, event => if event is LoggedIn(_) { Some(()) } else { None })
  world.reports.next("login") |> ignore
  let mut credential = None
  first.act(session => credential = session.credential())
  first.disconnect()
  while world.reports.output.text.read_line() is Some(line) {
    let message : @proto.Message = @proto.decode(
      @hex.decode(line.split(" ").last().unwrap()),
    )
    if message.union is Misc({ union: CloseReason(_), }) {
      break
    }
  }
  guard credential is Some(credential) else { fail("nothing to log in with") }
  let copier = Copier::open(world, password="", credential~)
  defer copier.remote.abort()
  copier.folder() |> ignore
  copier.leave(world)
  "logged in without asking again"
}

///|
/// Several transfers at once each way, one of which is cancelled in the middle.
async fn files_many(world : World) -> String {
  let (here, there) = world.sides("many")
  let names = ["a", "b", "c", "d"]
  for i, name in names {
    write("\{here}/\{name}", noise(1_000_000, i.reinterpret_as_uint() + 10))
  }
  let copier = Copier::open(world)
  defer copier.remote.abort()
  let viewer = copier.viewer
  for upload in [true, false] {
    let ids = names.map(name => {
      if upload {
        viewer.upload("\{here}/\{name}", target="\{there}/\{name}")
      } else {
        viewer.download("\{there}/\{name}", into=here, name="\{name}2")
      }
    })
    copier.until(event => if event is Started(..) { Some(()) } else { None })
    |> ignore
    viewer.cancel(ids[3])
    for _ in 0..<3 {
      let done = copier.until(event => {
        match event {
          Finished(totals, ..) => Some(totals.done)
          _ => None
        }
      })
      assert_eq(done, Some(1))
    }
    // Cancelling leaves nothing behind, and the machine still listens.
    copier.finish(viewer.create_folder("\{there}/new")) |> ignore
    let (folder, all) = if upload { (there, 4) } else { (here, 7) }
    assert_eq(@fs.readdir(folder, include_hidden=true).length(), all)
    if upload {
      write("\{there}/d", b"another")
    }
  }
  copier.leave(world)
  for name in names[:3] {
    let data = @fs.read_binary("\{here}/\{name}")
    assert_true(@fs.read_binary("\{there}/\{name}") == data)
    assert_true(@fs.read_binary("\{here}/\{name}2") == data)
  }
  "three of four each way"
}
