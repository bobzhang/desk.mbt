///|
/// A machine with a folder of its own, which takes a session to watch and others
/// for files.
priv struct Far {
  folder : String
  /// Logins for files, in order.
  logins : Array[@proto.LoginRequest]
  /// How many sessions for files got a goodbye.
  mut goodbyes : Int32
  /// How many sessions to watch have ended.
  mut watched : Int32
  /// Messages of a files session after which the connection breaks.
  mut cut_after : Int32
  /// Counts the messages from now on.
  cut : @async.Queue[Unit]
  /// Whether it wants a second factor from sessions for files.
  mut code : Bool
  /// Whether it takes back the right to files, asked for by the test.
  revoke : @async.Queue[Unit]
  /// Ends the session to watch without a goodbye.
  drop : @async.Queue[Unit]
}

///|
/// Logs in anyone with the password, or someone there accepts.
async fn Far::serve(self : Far, peer : Peer, approve~ : Bool) -> Unit {
  let request = peer.ask_login()
  if approve {
    peer.refuse("No Password Access")
  }
  guard request.union is FileTransfer(wanted) else {
    peer.accept()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        self.revoke.get()
        peer.misc(PermissionInfo(@proto.PermissionInfo(File, false)))
      })
      group.spawn_bg(no_wait=true, () => {
        self.drop.get()
        group.return_immediately()
      })
      peer.rest() |> ignore
    })
    self.watched += 1
    return
  }
  self.logins.push(request)
  if self.code {
    peer.refuse("2FA Required")
    peer.until(union => if union is Auth_2Fa(_) { Some(()) } else { None })
  }
  self.serve_files(peer, wanted)
}

///|
async fn Far::serve_files(
  self : Far,
  peer : Peer,
  wanted : @proto.FileTransfer,
) -> Unit {
  let info : @proto.PeerInfo = Default::default()
  info.platform = "Linux"
  info.version = "1.5.6"
  peer.send(
    LoginResponse(@proto.LoginResponse(false, false, b"", union=PeerInfo(info))),
  )
  let host = @transfer.Host(
    viewer_version="1.5.6",
    viewer_platform="Linux",
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
  )
  let disk = @files.Disk(home=self.folder)
  defer disk.close()
  let wake = @async.Cond()
  let mut over = false
  let mut left = self.cut_after
  host.open_folder(wanted.dir, hidden=wanted.show_hidden)
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      while peer.next() is Some(union) {
        if union is Misc({ union: CloseReason(_), }) {
          self.goodbyes += 1
        }
        host.receive(@proto.Message(union~)) |> ignore
        if self.cut.try_get() is Some(_) {
          left = self.cut_after
        }
        left -= 1
        if left <= 0 {
          break
        }
        wake.signal()
      }
      over = true
      wake.signal()
    })
    while !over {
      let mut moved = false
      for message in host.take_outgoing() {
        peer.send(message.union)
        moved = true
      }
      if host.next_operation() is Some((id, operation)) {
        host.complete(id, disk.run(operation)) |> ignore
        moved = true
      }
      if !moved {
        wake.wait()
      }
    }
  })
  host.stop()
  while host.next_operation() is Some((id, operation)) {
    host.complete(id, disk.run(operation)) |> ignore
  }
}

///|
async fn with_far(
  test_ : async (Bench, Far) -> Unit,
  approve~ : Bool = false,
  patience~ : Patience = Patience(),
  trash~ : Bool = true,
) -> Unit {
  let folder = @fs.tmpdir(prefix="desk-far")
  defer @fs.remove(folder, recursive=true)
  let far = {
    folder,
    logins: [],
    goodbyes: 0,
    watched: 0,
    cut_after: @int.MAX_VALUE,
    cut: @async.Queue(kind=Unbounded),
    code: false,
    revoke: @async.Queue(kind=Unbounded),
    drop: @async.Queue(kind=Unbounded),
  }
  with_bench(peer => far.serve(peer, approve~), patience~, trash~, bench => {
    test_(bench, far)
  })
}

///|
async fn Client::files(self : Client, message : @link.FilesFromPage) -> Unit {
  self.send(Files(message))
}

///|
async fn[T] Client::told(self : Client, pick : (@link.FilesToPage) -> T?) -> T {
  self.until(got => {
    if got is Message(Files(message)) {
      pick(message)
    } else {
      None
    }
  })
}

///|
async fn Client::files_state(self : Client) -> @link.FilesState {
  self.told(message => if message is State(state) { Some(state) } else { None })
}

///|
async fn Client::files_state_is(
  self : Client,
  wanted : (@link.FilesState) -> Bool,
) -> Unit {
  while !wanted(self.files_state()) {

  }
}

///|
/// The next listing of a side: its number, path and length.
async fn Client::listing(
  self : Client,
  wanted : @link.Side,
) -> (Int32, String, Int32) {
  self.told(message => {
    match message {
      Folder(side, list~, path~, rows~, ..) if side == wanted =>
        Some((list, path, rows))
      _ => None
    }
  })
}

///|
async fn Client::rows(
  self : Client,
  side : @link.Side,
  list : Int32,
  first~ : Int32 = 0,
) -> Array[@link.Row] {
  self.files(Look(side, list~, first~))
  self.told(message => {
    match message {
      Rows(of, list=number, rows~, ..) if of == side && number == list =>
        Some(rows)
      _ => None
    }
  })
}

///|
/// Waits until the last transfer is as wanted.
async fn Client::transfer(
  self : Client,
  wanted : (@link.Transfer) -> Bool,
) -> @link.Transfer {
  self.told(message => {
    match message {
      Transfers([.., last]) if wanted(last) => Some(last)
      _ => None
    }
  })
}

///|
async fn Client::trouble(self : Client) -> (@link.Side, String) {
  self.told(message => {
    if message is Trouble(side, text) {
      Some((side, text))
    } else {
      None
    }
  })
}

///|
/// Opens the files and returns the numbers of both listings.
async fn Client::open_files(self : Client) -> (Int32, Int32) {
  self.files(Open)
  self.files_state_is(state => state is Ready)
  let mut here = None
  let mut there = None
  while here is None || there is None {
    self.told(message => {
      match message {
        Folder(Here, list~, ..) => {
          here = Some(list)
          Some(())
        }
        Folder(There, list~, ..) => {
          there = Some(list)
          Some(())
        }
        _ => None
      }
    })
  }
  (here.unwrap(), there.unwrap())
}

///|
async fn put(path : String, data : Bytes) -> Unit {
  if path.rev_find("/") is Some(at) {
    @fs.mkdir(path[:at].to_owned(), recursive=true, allow_existing=true)
  }
  @fs.write_binary(path, data, create_mode=CreateOrTruncate)
}

///|
/// Bytes that do not compress.
fn noise(length : Int32) -> Bytes {
  let mut state = 1U
  Bytes::makei(length, _ => {
    state = state * 1664525 + 1013904223
    (state >> 24).to_byte()
  })
}

///|
async test "files go both ways, and the password is not asked for again" {
  with_far((bench, far) => {
    let near = "\{bench.folder}/files"
    let data = noise(700_000)
    put("\{far.folder}/tree/deep/a.bin", data)
    put("\{far.folder}/tree/b.txt", b"b")
    put("\{far.folder}/c.txt", b"c")
    put("\{far.folder}/.hidden", b"")
    put("\{near}/up.bin", data)
    let page = bench.watching()
    let (here, there) = page.open_files()
    guard far.logins is [login] else { fail("not one login") }
    assert_eq(login.password.length(), 32)
    assert_eq(login.my_id, bench.host.control.settings.my_id)
    // Folders first.
    let rows = page.rows(There, there)
    assert_eq(rows.map(row => row.name), ["tree", "c.txt"])
    assert_eq(rows.map(row => row.folder), [true, false])
    assert_eq(rows.map(row => row.size), [None, Some(1)])
    page.files(Copy(from=There, list=there, rows=[(0, 1)], into=here))
    let over = page.transfer(transfer => transfer.stage is Over)
    assert_eq((over.done, over.items_done, over.failed), (3, 2, 0))
    assert_eq((over.name, over.items, over.upload), ("tree", 2, false))
    assert_eq(over.total, Some(over.bytes))
    assert_true(@fs.read_binary("\{near}/tree/deep/a.bin") == data)
    assert_eq(@fs.read_binary("\{near}/c.txt"), b"c")
    page.files(Show(Here, Again))
    let (here, _, count) = page.listing(Here)
    assert_eq(count, 3)
    // tree, c.txt, up.bin
    page.files(Copy(from=Here, list=here, rows=[(2, 2)], into=there))
    page.transfer(transfer => transfer.upload && transfer.stage is Over)
    |> ignore
    assert_true(@fs.read_binary("\{far.folder}/up.bin") == data)
    page.files(Hidden(true))
    assert_eq(page.listing(There).2, 4)
    page.files(Close)
    page.files_state_is(state => state is Closed(error=""))
    page.send(Leave)
    while far.watched == 0 || far.goodbyes == 0 {
      @async.sleep(5)
    }
  })
}

///|
async test "going through folders" {
  with_far((bench, far) => {
    put("\{far.folder}/one/two/x", b"")
    @fs.mkdir("\{bench.folder}/files/sub")
    let page = bench.watching()
    let (here, there) = page.open_files()
    page.files(Show(There, Into(list=there, row=0)))
    let (list, path, _) = page.listing(There)
    assert_eq(path, "\{far.folder}/one")
    // This row was in the folder before.
    page.files(Show(There, Into(list=there, row=0)))
    page.files(Show(There, Into(list~, row=5)))
    page.files(Show(There, Up))
    assert_eq(page.listing(There).1, far.folder)
    page.files(Show(There, Path("\{far.folder}/none")))
    assert_true(page.trouble() is (There, "it is not there"))
    page.files(Show(Here, Into(list=here, row=0)))
    assert_eq(page.listing(Here).1, "\{bench.folder}/files/sub")
    page.files(Show(Here, Path("etc")))
    assert_eq(page.trouble().0, Here)
    page.files(Show(Here, Path("\{bench.folder}/none")))
    assert_true(page.trouble() is (Here, "it is not there"))
    // Home is the test's folder.
    page.files(Show(Here, Home))
    assert_eq(page.listing(Here).1, "\{bench.folder}/files")
    for name in ["", "..", "a/b", "."] {
      page.files(CreateFolder(There, name~))
      assert_eq(page.trouble().0, There)
      page.files(CreateFolder(Here, name~))
      assert_eq(page.trouble().0, Here)
    }
    page.files(CreateFolder(There, name=" new "))
    assert_eq(page.listing(There).2, 2)
    assert_true(@fs.kind("\{far.folder}/new") is Directory)
    page.files(CreateFolder(Here, name="new"))
    assert_eq(page.listing(Here).2, 2)
    // A page that loads again finds the same folders.
    let page = bench.page()
    page.files_state_is(state => state is Ready)
    assert_eq(page.listing(Here).2, 2)
    assert_eq(page.listing(There).1, far.folder)
  })
}

///|
/// The next word about a removal that is as wanted.
async fn Client::removal(
  self : Client,
  wanted : (@link.Removal) -> Bool,
) -> @link.Removal {
  self.told(message => {
    match message {
      Removing(Some(removal)) if wanted(removal) => Some(removal)
      _ => None
    }
  })
}

///|
async fn Client::no_removal(self : Client) -> Unit {
  self.told(message => if message is Removing(None) { Some(()) } else { None })
}

///|
/// Asks to remove rows, and waits for the question.
async fn Client::ask_to_remove(
  self : Client,
  side : @link.Side,
  list : Int32,
  rows : Array[(Int32, Int32)],
) -> @link.Removal {
  self.files(Remove(side, list~, rows~))
  self.removal(removal => removal.stage is Asking)
}

///|
async fn names_in(folder : String) -> Array[String] {
  let names = @fs.readdir(folder, include_hidden=true)
  names.sort_by(String::lexical_compare)
  names
}

///|
async test "removing from the machine, only after a question" {
  with_far((bench, far) => {
    put("\{far.folder}/tree/deep/a", b"a")
    put("\{far.folder}/tree/.b", b"b")
    @fs.mkdir("\{far.folder}/void")
    put("\{far.folder}/c.txt", b"c")
    put("\{bench.folder}/files/mine", b"m")
    @fs.symlink(target="\{bench.folder}/files", "\{far.folder}/way")
    let page = bench.watching()
    let (_, there) = page.open_files()
    // tree, void, way, c.txt
    let asked = page.ask_to_remove(There, there, [(0, 3)])
    assert_eq(asked.items, [
      { name: "tree", kind: Folder, files: 2, },
      { name: "void", kind: Folder, files: 0, },
      { name: "way", kind: Link, files: 0, },
      { name: "c.txt", kind: File, files: 0, },
    ])
    assert_eq((asked.count, asked.files, asked.trash), (4, 2, false))
    assert_eq((asked.side, asked.folder), (There, far.folder))
    // The answer to another question does not count, and no is no.
    page.files(ConfirmRemoval(asked.id + 1))
    page.files(EndRemoval(asked.id))
    page.no_removal()
    page.files(ConfirmRemoval(asked.id))
    let asked = page.ask_to_remove(There, there, [(0, 1), (3, 3)])
    assert_eq(names_in(far.folder).length(), 4)
    page.files(ConfirmRemoval(asked.id))
    assert_eq(page.listing(There).2, 1)
    page.no_removal()
    assert_eq(names_in(far.folder), ["way"])
    assert_eq(names_in("\{bench.folder}/files"), ["mine"])
  })
}

///|
async test "removing from this computer, with a Trash and without one" {
  for trash in [true, false] {
    with_far(trash~, (bench, far) => {
      let near = "\{bench.folder}/files"
      put("\{near}/tree/deep/a", b"a")
      put("\{near}/tree/b", b"b")
      put("\{near}/c", b"c")
      put("\{far.folder}/tree/b", b"far")
      put("\{bench.folder}/outside/precious", b"p")
      @fs.symlink(target="\{bench.folder}/outside", "\{near}/way")
      @fs.symlink(target="\{bench.folder}/outside", "\{near}/tree/way")
      let page = bench.watching()
      let (here, _) = page.open_files()
      let asked = page.ask_to_remove(Here, here, [(0, 2)])
      assert_eq((asked.count, asked.files, asked.trash), (3, 2, trash))
      assert_eq(asked.computer, "")
      page.files(ConfirmRemoval(asked.id))
      assert_eq(page.listing(Here).2, 0)
      page.no_removal()
      assert_eq(names_in(near), [])
      if trash {
        assert_eq(names_in("\{bench.folder}/trash"), ["c", "tree", "way"])
        assert_eq(names_in("\{bench.folder}/trash/tree"), ["b", "deep", "way"])
      }
      assert_eq(names_in("\{bench.folder}/outside"), ["precious"])
      assert_eq(names_in("\{far.folder}/tree"), ["b"])
    })
  }
}

///|
async test "what changes between the question and the answer stays" {
  for side in [@link.Side::There, Here] {
    for trash in [true, false] {
      with_far(trash~, (bench, far) => {
        let folder = match side {
          Here => "\{bench.folder}/files"
          There => far.folder
        }
        let outside = "\{bench.folder}/outside"
        put("\{outside}/a", b"p")
        for name in ["gone/a", "linked/a", "more/a", "plain"] {
          put("\{folder}/\{name}", b"x")
        }
        let page = bench.watching()
        let (here, there) = page.open_files()
        let list = if side is Here { here } else { there }
        let asked = page.ask_to_remove(side, list, [(0, 3)])
        @fs.remove("\{folder}/gone", recursive=true)
        @fs.remove("\{folder}/linked", recursive=true)
        @fs.symlink(target=outside, "\{folder}/linked")
        put("\{folder}/more/new", b"n")
        page.files(ConfirmRemoval(asked.id))
        let over = page.removal(removal => removal.stage is Over)
        let problems = over.problems.copy()
        problems.sort_by(String::lexical_compare)
        assert_eq(problems, [
          "“gone”: it is not there any more",
          "“linked”: \{CHANGED}",
          "“more”: \{CHANGED}",
        ])
        assert_eq(names_in(folder), ["linked", "more"])
        assert_eq(names_in("\{folder}/more"), ["a", "new"])
        assert_eq(names_in(outside), ["a"])
        page.files(EndRemoval(over.id))
        page.no_removal()
      })
    }
  }
}

///|
async test "a question goes away with the folder it is about" {
  with_far((bench, far) => {
    put("\{far.folder}/a/b", b"b")
    @fs.mkdir("\{bench.folder}/files/a")
    let page = bench.watching()
    let (here, there) = page.open_files()
    let near = page.ask_to_remove(Here, here, [(0, 0)])
    page.files(Show(Here, Into(list=here, row=0)))
    page.no_removal()
    page.files(ConfirmRemoval(near.id))
    let asked = page.ask_to_remove(There, there, [(0, 0)])
    page.files(Show(There, Into(list=there, row=0)))
    page.no_removal()
    let (inside, _, _) = page.listing(There)
    page.files(ConfirmRemoval(asked.id))
    // Rows of a listing that is no longer shown.
    page.files(Remove(There, list=there, rows=[(0, 0)]))
    assert_eq(page.trouble(), (There, READ_AGAIN))
    page.files(Rename(There, list=there, row=0, name="x"))
    assert_eq(page.trouble(), (There, READ_AGAIN))
    page.files(Rename(There, list=inside, row=0, name="c"))
    page.listing(There) |> ignore
    assert_eq(names_in("\{far.folder}/a"), ["c"])
    assert_eq(names_in("\{bench.folder}/files"), ["a"])
  })
}

///|
async test "a removal that is cut off does not go on with the next connection" {
  with_far((bench, far) => {
    for i in 0..<300 {
      put("\{far.folder}/many/\{i}", b"")
    }
    let page = bench.watching()
    let (_, there) = page.open_files()
    let asked = page.ask_to_remove(There, there, [(0, 0)])
    assert_eq(asked.files, 300)
    far.cut_after = 60
    far.cut.put(())
    page.files(ConfirmRemoval(asked.id))
    let over = page.removal(removal => removal.stage is Over)
    assert_eq(over.problems.length(), 1)
    assert_eq(far.watched, 0)
    // The machine may still be busy with what it got.
    @async.sleep(100)
    let left = names_in("\{far.folder}/many").length()
    assert_true(0 < left && left < 300)
    far.cut_after = @int.MAX_VALUE
    let (_, there) = page.open_files()
    page.files(ConfirmRemoval(asked.id))
    page.rows(There, there) |> ignore
    @async.sleep(100)
    assert_eq(names_in("\{far.folder}/many").length(), left)
    // A question is gone altogether.
    let asked = page.ask_to_remove(There, there, [(0, 0)])
    assert_eq(asked.files, left)
    page.files(Close)
    page.no_removal()
    page.open_files() |> ignore
    page.files(ConfirmRemoval(asked.id))
    @async.sleep(100)
    assert_eq(names_in("\{far.folder}/many").length(), left)
  })
}

///|
async test "stopping a removal" {
  with_far((bench, far) => {
    for i in 0..<3000 {
      put("\{far.folder}/many/\{i}", b"")
    }
    let page = bench.watching()
    let (_, there) = page.open_files()
    let asked = page.ask_to_remove(There, there, [(0, 0)])
    page.files(ConfirmRemoval(asked.id))
    // Another one has to wait.
    page.files(Remove(There, list=there, rows=[(0, 0)]))
    assert_eq(page.trouble().0, There)
    page.files(EndRemoval(asked.id))
    let over = page.removal(removal => removal.stage is Over)
    assert_eq(over.problems.length(), 1)
    page.listing(There) |> ignore
    @async.sleep(100)
    let left = names_in("\{far.folder}/many").length()
    assert_true(left > 0)
    @async.sleep(100)
    assert_eq(names_in("\{far.folder}/many").length(), left)
  })
}

///|
async test "renaming on both sides" {
  with_far((bench, far) => {
    let near = "\{bench.folder}/files"
    for folder in [near, far.folder] {
      put("\{folder}/a", b"a")
      put("\{folder}/b", b"b")
    }
    put("\{bench.folder}/outside", b"o")
    let page = bench.watching()
    let (here, there) = page.open_files()
    for side in [@link.Side::Here, There] {
      let folder = if side is Here { near } else { far.folder }
      let list = if side is Here { here } else { there }
      for name in ["", " ", "/", ".", "..", "../outside", "x/y", "a\u{0}"] {
        page.files(Rename(side, list~, row=0, name~))
        assert_eq(page.trouble().0, side)
      }
      assert_eq(names_in(folder), ["a", "b"])
      page.files(Rename(side, list~, row=0, name="b"))
      let (at, text) = page.trouble()
      assert_eq(at, side)
      assert_true(text.contains("the name is taken"))
      // It is read again in any case.
      let (list, _, _) = page.listing(side)
      assert_eq(@fs.read_binary("\{folder}/b"), b"b")
      page.files(Rename(side, list~, row=0, name="A"))
      let (list, _, _) = page.listing(side)
      page.files(Rename(side, list~, row=0, name=" c "))
      page.listing(side) |> ignore
      assert_eq(names_in(folder), ["b", "c"])
      page.files(CreateFolder(side, name="b"))
      assert_true(page.trouble().1.contains("already there"))
    }
    assert_eq(names_in(bench.folder).contains("outside"), true)
  })
}

///|
async test "files that are already there" {
  with_far((bench, far) => {
    let near = "\{bench.folder}/files"
    for name in ["a", "b", "c", "d"] {
      put("\{far.folder}/\{name}", @utf8.encode("new \{name}"))
      put("\{near}/\{name}", b"old")
    }
    let page = bench.watching()
    let (here, there) = page.open_files()
    page.files(Copy(from=There, list=there, rows=[(0, 0), (1, 3)], into=here))
    let answer = async fn(overwrite, all) {
      let asked = page.transfer(transfer => transfer.question is Some(_))
      guard asked.question is Some(question) else { fail("no question") }
      page.files(
        Answer(
          transfer=asked.id,
          job=question.job,
          file=question.file,
          overwrite~,
          all~,
        ),
      )
      assert_eq((question.size, question.existing_size), (5, 3))
      question.name
    }
    let kept = answer(false, false)
    let mut next = answer(true, false)
    // An older report can still tell of the same question.
    while next == kept {
      next = answer(true, false)
    }
    answer(true, true) |> ignore
    let over = page.transfer(transfer => transfer.stage is Over)
    assert_eq((over.done, over.skipped, over.failed), (3, 1, 0))
    for name in ["a", "b", "c", "d"] {
      let expected = if name == kept { "old" } else { "new \{name}" }
      assert_eq(@fs.read_text("\{near}/\{name}"), expected)
    }
  })
}

///|
async test "a lost files connection does not end the session, and files go on" {
  with_far((bench, far) => {
    let near = "\{bench.folder}/files"
    let data = noise(2_000_000)
    put("\{near}/big", data)
    far.cut_after = 8
    let page = bench.watching()
    let (here, there) = page.open_files()
    page.files(Copy(from=Here, list=here, rows=[(0, 0)], into=there))
    let mut error = ""
    let mut stopped = None
    while error == "" || stopped is None {
      page.told(message => {
        match message {
          State(Closed(error=why)) => {
            error = why
            Some(())
          }
          Transfers([{ stage: Interrupted, .. } as transfer]) => {
            stopped = Some(transfer)
            Some(())
          }
          _ => None
        }
      })
    }
    assert_eq(stopped.map(transfer => transfer.can_continue), Some(true))
    assert_false(@fs.exists("\{far.folder}/big"))
    assert_eq(far.watched, 0)
    far.cut_after = @int.MAX_VALUE
    page.open_files() |> ignore
    page.files(Continue(transfer=stopped.unwrap().id))
    page.transfer(transfer => transfer.stage is Over && transfer.done == 1)
    |> ignore
    assert_true(@fs.read_binary("\{far.folder}/big") == data)
    page.files(Forget(transfer=stopped.unwrap().id))
    page.told(message => if message is Transfers([]) { Some(()) } else { None })
    assert_eq(far.watched, 0)
  })
}

///|
async test "cancelling a transfer leaves nothing behind" {
  with_far((bench, far) => {
    put("\{bench.folder}/files/big", noise(40_000_000))
    put("\{bench.folder}/files/small", b"s")
    let page = bench.watching()
    let (here, there) = page.open_files()
    page.files(Copy(from=Here, list=here, rows=[(0, 0)], into=there))
    let running = page.transfer(transfer => transfer.stage is Running)
    page.files(Cancel(transfer=running.id))
    let over = page.transfer(transfer => transfer.stage is Cancelled)
    assert_false(over.can_continue)
    // The connection is still good.
    page.files(Copy(from=Here, list=here, rows=[(1, 1)], into=there))
    page.transfer(transfer => transfer.id != over.id && transfer.stage is Over)
    |> ignore
    assert_eq(@fs.readdir(far.folder, include_hidden=true), ["small"])
  })
}

///|
async test "without a password it is asked for in the panel" {
  with_far(approve=true, (bench, far) => {
    let page = bench.page()
    bench.connect(page, password="")
    page.status_is(status => status is NeedPassword(..))
    page.send(Login(password=""))
    page.status_is(status => status is Watching(..))
    page.files(Open)
    page.files_state_is(state => state is NeedPassword(wrong=false))
    assert_eq(far.logins[0].password, b"")
  })
}

///|
async test "a second factor for the files" {
  with_far((bench, far) => {
    far.code = true
    let page = bench.watching()
    page.files(Open)
    page.files_state_is(state => state is NeedCode(wrong=false))
    page.files(Code(code=" 123456 "))
    page.files_state_is(state => state is Ready)
  })
}

///|
async test "taking back the right to files ends their connection" {
  with_far((bench, far) => {
    let page = bench.watching()
    page.open_files() |> ignore
    far.revoke.put(())
    page.files_state_is(state => state is Closed(error=NO_FILES))
    page.files(Open)
    page.files_state_is(state => state is Closed(error=NO_FILES))
    assert_eq(far.logins.length(), 1)
    assert_eq(far.watched, 0)
  })
}

///|
async test "messages about files that make no sense do no harm" {
  with_far((bench, far) => {
    put("\{far.folder}/a", b"a")
    let page = bench.page()
    page.files(Open)
    page.files(Cancel(transfer=1))
    bench.connect(page)
    page.status_is(status => status is Watching(..))
    page.files(Show(There, Home))
    page.files(Copy(from=There, list=1, rows=[(0, 0)], into=1))
    let (here, there) = page.open_files()
    page.files(Open)
    for rows in [[(-5, -1)], [(3, 9)], [(1, 0)], []] {
      page.files(Copy(from=There, list=there, rows~, into=here))
    }
    page.files(Copy(from=There, list=there + 1, rows=[(0, 0)], into=here))
    page.files(Look(There, list=there, first=-1))
    page.files(Look(There, list=there, first=1))
    page.files(Answer(transfer=1, job=1, file=0, overwrite=true, all=true))
    page.files(Continue(transfer=7))
    page.files(Login(password="x"))
    page.files(Code(code="x"))
    // Each file once, whatever the ranges.
    page.files(
      Copy(
        from=There,
        list=there,
        rows=[(-9, 0), (0, 2147483647), (0, 0)],
        into=here,
      ),
    )
    let over = page.transfer(transfer => transfer.stage is Over)
    assert_eq((over.id, over.items, over.done), (1, 1, 1))
    assert_eq(far.logins.length(), 1)
  })
}

///|
test "how a side sorts and names what it shows" {
  let entry = (kind : @transfer.Kind, name) => {
    let entry : @transfer.Entry = {
      kind,
      name,
      hidden: false,
      size: 1,
      modified: 0,
    }
    entry
  }
  let pane = Pane()
  pane.show("/x", [
    entry(File, "b"),
    entry(File, "A"),
    entry(FolderLink, "z"),
    entry(FileLink, "evil\u{202e}txt.exe"),
    entry(Folder, "Y"),
  ])
  assert_eq(pane.rows(0).map(row => row.name), [
    "Y", "z", "A", "b", "evil\u{fffd}txt.exe",
  ])
  // What is copied has its real name.
  guard pane.items([(4, 4)], system=Unix) is [item] else { fail("not one") }
  assert_eq(item.path, "/x/evil\u{202e}txt.exe")
  let many = Array::makei(1000, i => entry(File, "\{i}"))
  pane.show("/x", many)
  assert_eq(pane.rows(900).length(), 100)
  assert_eq(pane.rows(0).length(), @link.ROWS)
}

///|
test "only one direction at a time, and few at once" {
  let viewer = @transfer.Viewer(
    peer_version="1.5.6",
    peer_platform="Linux",
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
  )
  let files = Files(None, None)
  let items = count => {
    Array::makei(count, i => {
      let item : Item = {
        path: "/x/\{i}",
        name: "\{i}",
        state: Waiting,
        size: Some(1),
        files: no_files,
      }
      item
    })
  }
  files.add_batch(upload=true, into="/y", items(6))
  files.add_batch(upload=false, into="/y", items(1))
  files.add_batch(upload=true, into="/y", items(1))
  let running = () => {
    start_waiting(files.batches, viewer, Unix)
    files.batches.map(batch => batch.jobs.length())
  }
  assert_eq(running(), [4, 0, 0])
  let finish = (batch : Batch, count) => {
    for job in batch.jobs.keys().take(count).collect() {
      guard batch.jobs.get(job) is Some(item) else { continue }
      batch.note(item, Finished({ ..no_files, done: 1, }, id=job))
    }
  }
  finish(files.batches[0], 3)
  assert_eq(running(), [3, 0, 0])
  finish(files.batches[0], 3)
  assert_eq(running(), [0, 1, 0])
  assert_true(files.batches[0].stage is Over)
  finish(files.batches[1], 1)
  assert_eq(running(), [0, 0, 1])
}

///|
test "problems are few and in plain words" {
  let batch = Batch(1, upload=true, into="/y", [])
  for i in 0..<30 {
    batch.problem("\{i}")
  }
  assert_eq((batch.problems.length(), batch.more_problems), (20, 10))
  assert_eq(file_reason("Permission denied (os error 13)"), "no permission")
  assert_eq(file_reason("odd\nthing"), "odd\u{fffd}thing")
}
