///|
test "a download of a file" {
  let data = noise(300_000)
  let pair = pair(there=[("/data/a.bin", data, 1000)])
  let id = pair.viewer.download("/data/a.bin", into="/home")
  pair.run()
  pair.check_finished(id, (1, 0, 0))
  assert_eq(pair.here.files.get("/home/a.bin"), Some((data, 1000)))
  assert_eq(pair.sent_blocks, 3)
  assert_eq(pair.here.unfinished(), [])
}

///|
test "an upload of a file" {
  let data = noise(300_000)
  let pair = pair(here=[("/home/a.bin", data, 1000)])
  let id = pair.viewer.upload("/home/a.bin", target="/data/new/b.bin")
  pair.run()
  pair.check_finished(id, (1, 0, 0))
  assert_eq(pair.there.files.get("/data/new/b.bin"), Some((data, 1000)))
  assert_eq(pair.there.unfinished(), [])
}

///|
let folder : Array[(String, Bytes, UInt64)] = [
  ("/src/docs/a.txt", b"aaaaaaaaaaaaaaaa", 11),
  ("/src/docs/empty", b"", 12),
  ("/src/docs/deep/er/.hidden", b"xyz", 13),
  ("/src/docs/photo.JPG", b"aaaaaaaaaaaaaaaa", 14),
]

///|
fn check_folder(disk : Disk, root : String) -> Unit raise {
  for file in folder {
    let path = file.0.replace(old="/src/docs", new=root)
    assert_eq(disk.files.get(path), Some((file.1, file.2)))
  }
  assert_true(disk.folders.contains(root + "/hollow/inner/"))
}

///|
test "a download of a folder with empty files and folders" {
  let pair = pair(there=folder)
  pair.there.make_parents("/src/docs/hollow/inner/")
  let id = pair.viewer.download("/src/docs", into="/home")
  pair.run()
  assert_true(
    pair.events.contains(Finished(id~, { done: 4, skipped: 0, failed: 0, })),
  )
  pair.check_quiet()
  check_folder(pair.here, "/home/docs")
}

///|
test "an upload of a folder with empty files and folders" {
  let pair = pair(here=folder)
  pair.here.make_parents("/src/docs/hollow/inner/")
  let id = pair.viewer.upload("/src/docs", target="/there/docs")
  pair.run()
  pair.check_finished(id, (4, 0, 0))
  check_folder(pair.there, "/there/docs")
}

///|
test "empty folders alone" {
  let pair = pair()
  pair.there.make_parents("/src/none/")
  pair.here.make_parents("/src/none/")
  let _ = pair.viewer.download("/src/none", into="/home")
  let _ = pair.viewer.upload("/src/none", target="/up/none")
  pair.run()
  pair.check_quiet()
  assert_true(pair.here.folders.contains("/home/none/"))
  assert_true(pair.there.folders.contains("/up/none/"))
}

///|
test "blocks are compressed when that helps" {
  let zeros = Bytes::make(200_000, 0)
  let pair = pair(there=[
    ("/d/zeros", zeros, 1),
    ("/d/zeros.ZIP", zeros, 1),
    ("/d/noise", noise(1000), 1),
  ])
  pair.budget = 0
  let _ = pair.viewer.download("/d", into="/home")
  pair.budget = @int.MAX_VALUE
  let sizes = []
  while true {
    pair.budget = 1
    pair.run()
    pair.to_viewer.each(message => {
      if message.union
        is FileResponse({ union: Block({ data, compressed, file_num, .. }), }) &&
        !sizes.contains((file_num, data.length(), compressed)) {
        sizes.push((file_num, data.length(), compressed))
      }
    })
    if pair.viewer.is_idle() {
      break
    }
  }
  assert_eq(sizes, [
    (0, 5, true),
    (0, 0, false),
    (1, 131072, false),
    (1, 68928, false),
    (1, 0, false),
    (2, 1000, false),
    (2, 0, false),
  ])
  assert_eq(pair.here.get("/home/d/zeros"), Some(zeros))
  assert_eq(pair.here.get("/home/d/zeros.ZIP"), Some(zeros))
}

///|
test "several transfers go on together" {
  let big = noise(2_000_000)
  let pair = pair(here=[("/big", big, 1), ("/small", b"s", 1)], there=[
    ("/there/big", big, 1),
    ("/there/small", b"t", 1),
  ])
  let _ = pair.viewer.upload("/big", target="/up/big")
  let _ = pair.viewer.download("/there/big", into="/down")
  let up = pair.viewer.upload("/small", target="/up/small")
  let down = pair.viewer.download("/there/small", into="/down")
  pair.run()
  let order = pair.events.filter_map(event => {
    match event {
      Finished(id~, _) => Some(id)
      _ => None
    }
  })
  assert_eq(order.length(), 4)
  assert_true(order[:2].contains(up) && order[:2].contains(down))
  assert_eq(pair.there.get("/up/big"), Some(big))
  assert_eq(pair.here.get("/down/big"), Some(big))
  pair.check_quiet()
}

///|
test "listings" {
  let pair = pair(there=[
    ("/home/.secret", b"1", 5),
    ("/home/note", b"12", 6),
    ("/other/x", b"", 7),
  ])
  pair.host.open_folder("/gone", hidden=false)
  pair.run()
  assert_eq(pair.events, [
    Folder(path="/home", entries=[entry("note", File, 2, 6)]),
  ])
  pair.events.clear()
  pair.viewer.list_folder("/home", hidden=true)
  pair.viewer.list_folder("/nowhere")
  pair.viewer.list_folder("/other")
  pair.run()
  assert_eq(pair.events, [
    Folder(path="/home", entries=[
      entry(".secret", File, 1, 5),
      entry("note", File, 2, 6),
    ]),
    ListingFailed("no such file or folder"),
    Folder(path="/other", entries=[entry("x", File, 0, 7)]),
  ])
}

///|
test "creating, renaming and removing" {
  let pair = pair(there=[
    ("/t/d/a", b"a", 1),
    ("/t/d/b", b"b", 1),
    ("/t/d/sub/c", b"c", 1),
    ("/t/d/sub/broken", b"c", 1),
  ])
  pair.enter()
  let a = pair.entry("/t/d", "a")
  let create = pair.viewer.create_folder("/t/d/new/er")
  let taken = pair.viewer.rename("/t/d", a, "b")
  let folder = pair.viewer.rename("/t/d", a, "SUB")
  let rename = pair.viewer.rename("/t/d", a, "z")
  pair.run()
  let b = pair.entry("/t/d", "b")
  let again = pair.viewer.rename("/t/d", a, "y")
  let case = pair.viewer.rename("/t/d", { ..a, name: "z", }, "Z")
  let remove = pair.viewer.remove("/t/d", [{ entry: b, files: [], }])
  pair.run()
  let started = (event : @transfer.Event) => {
    event is (Started(..) | FileDone(..))
  }
  assert_eq(pair.events.filter(event => !started(event)), [
    Completed(id=create),
    Failed(id=taken, reason="the name is taken"),
    Failed(id=folder, reason="the name is taken"),
    Completed(id=rename),
    Failed(id=again, reason="it is not there any more"),
    Completed(id=case),
    Finished(id=remove, { done: 1, skipped: 0, failed: 0, }),
  ])
  assert_true(pair.there.folders.contains("/t/d/new/er/"))
  assert_eq(pair.there.files.keys().to_array(), [
    "/t/d/sub/c", "/t/d/sub/broken", "/t/d/Z",
  ])
  pair.events.clear()
  pair.there.broken = "broken"
  let partly = pair.viewer.remove("/t/d", pair.doom("/t/d", ["sub", "Z"]))
  pair.run()
  // The folder says itself that it is still there.
  assert_eq(failed_names(pair.events), ["sub/broken", "sub"])
  pair.check_finished(partly, (2, 0, 2))
  pair.there.broken = "\u{0}"
  let all = pair.viewer.remove("/t", pair.doom("/t", ["d"]))
  pair.run()
  pair.check_finished(all, (2, 0, 0))
  assert_true(pair.there.files.is_empty())
  assert_true(!pair.there.folders.contains("/t/d/"))
}

///|
test "removing many files" {
  let files = Array::makei(100, i => ("/t/d/\{i}", b"", 0UL))
  let pair = pair(there=[("/t/e", b"", 0), ..files])
  pair.enter()
  let id = pair.viewer.remove("/t", pair.doom("/t", ["d", "e"]))
  pair.run()
  pair.check_finished(id, (102, 0, 0))
}

///|
test "what changes between the question and the answer" {
  let pair = pair(there=[
    ("/t/d/more/a", b"a", 1),
    ("/t/d/less/a", b"a", 1),
    ("/t/d/less/b", b"b", 1),
    ("/t/d/gone", b"g", 1),
    ("/t/d/other", b"o", 1),
    ("/t/d/plain", b"p", 1),
  ])
  pair.enter()
  let doomed = pair.doom("/t/d", ["more", "less", "gone", "other", "plain"])
  assert_eq(doomed.map(item => item.files.length()), [1, 2, 0, 0, 0])
  pair.there.put("/t/d/more/new", b"n", 2)
  pair.there.files.remove("/t/d/less/a")
  pair.there.files.remove("/t/d/gone")
  pair.there.files.remove("/t/d/other")
  pair.there.put("/t/d/other/inside", b"i", 2)
  let id = pair.viewer.remove("/t/d", doomed)
  pair.run()
  assert_eq(failed_names(pair.events), ["gone", "other", "more"])
  pair.check_finished(id, (3, 2, 3))
  assert_eq(pair.there.files.keys().to_array(), [
    "/t/d/more/a", "/t/d/more/new", "/t/d/other/inside",
  ])
}

///|
test "a removal that is cut or cancelled does not go on by itself" {
  let files = Array::makei(100, i => ("/t/d/\{i}", b"", 0UL))
  let pair = pair(there=files)
  pair.enter()
  let doomed = pair.doom("/t", ["d"])
  pair.budget = 20
  pair.viewer.remove("/t", doomed) |> ignore
  pair.run()
  let left = pair.there.files.length()
  assert_true(0 < left && left < 100)
  pair.reconnect()
  pair.enter()
  assert_eq(pair.there.files.length(), left)
  assert_eq(pair.events, [])
  // The question is no longer about what is there now, but about nothing new.
  let id = pair.viewer.remove("/t", doomed)
  pair.budget = 20
  pair.run()
  pair.viewer.cancel(id)
  pair.budget = @int.MAX_VALUE
  pair.run()
  let kept = pair.there.files.length()
  assert_true(0 < kept && kept < left)
  pair.check_quiet()
}

///|
test "conflicts of a download" {
  let there : Array[(String, Bytes, UInt64)] = [
    ("/d/a", b"new a", 9),
    ("/d/b", b"new b", 9),
    ("/d/c", b"new c", 9),
    ("/d/e", b"new e", 9),
  ]
  let here : Array[(String, Bytes, UInt64)] = [
    ("/home/d/a", b"old", 8),
    ("/home/d/b", b"new b", 9),
    ("/home/d/c", b"old", 8),
    ("/home/d/e", b"old", 8),
  ]
  let pair = pair(here~, there~)
  let id = pair.viewer.download("/d", into="/home")
  pair.run()
  assert_eq(conflicts(pair.events), [
    {
      id,
      file: 0,
      name: "a",
      upload: false,
      source: { size: 5, modified: 9, },
      existing: { size: 3, modified: 8, },
      identical: false,
    },
  ])
  assert_eq(pair.here.get("/home/d/a"), Some(b"old"))
  let wrong = pair.viewer.answer(id, 1, overwrite=true) catch {
    NotAsked => []
    _ => fail("another error")
  }
  assert_eq(wrong, [])
  pair.events.append(pair.viewer.answer(id, 0, overwrite=true))
  pair.run()
  assert_true(conflicts(pair.events)[1].identical)
  pair.events.append(pair.viewer.answer(id, 1, overwrite=false))
  pair.run()
  pair.events.append(pair.viewer.answer(id, 2, overwrite=false, remember=true))
  pair.run()
  pair.check_finished(id, (1, 3, 0))
  assert_eq(pair.here.get("/home/d/a"), Some(b"new a"))
  assert_eq(pair.here.get("/home/d/c"), Some(b"old"))
  assert_eq(pair.here.get("/home/d/e"), Some(b"old"))
}

///|
test "conflicts of an upload" {
  let here : Array[(String, Bytes, UInt64)] = [
    ("/d/a", b"new a", 9),
    ("/d/b", b"new b", 9),
    ("/d/c", b"new c", 9),
  ]
  let there : Array[(String, Bytes, UInt64)] = [
    ("/up/a", b"old", 8),
    ("/up/b", b"old", 8),
    ("/up/c", b"old", 8),
  ]
  let pair = pair(here~, there~)
  let id = pair.viewer.upload("/d", target="/up")
  pair.run()
  assert_eq(conflicts(pair.events), [
    {
      id,
      file: 0,
      name: "a",
      upload: true,
      source: { size: 5, modified: 9, },
      existing: { size: 3, modified: 8, },
      identical: false,
    },
  ])
  pair.events.append(pair.viewer.answer(id, 0, overwrite=false))
  pair.run()
  pair.events.append(pair.viewer.answer(id, 1, overwrite=true, remember=true))
  pair.run()
  pair.check_finished(id, (2, 1, 0))
  assert_eq(pair.there.get("/up/a"), Some(b"old"))
  assert_eq(pair.there.get("/up/b"), Some(b"new b"))
  assert_eq(pair.there.get("/up/c"), Some(b"new c"))
}

///|
test "decided beforehand" {
  let file : (String, Bytes, UInt64) = ("/f", b"new", 9)
  let old : (String, Bytes, UInt64) = ("/f", b"old", 8)
  for overwrite in [true, false] {
    let expected = if overwrite { b"new" } else { b"old" }
    let totals = if overwrite { (1, 0, 0) } else { (0, 1, 0) }
    let down = pair(here=[old], there=[file])
    let id = down.viewer.download("/f", into="/", overwrite~)
    down.run()
    down.check_finished(id, totals)
    assert_eq(down.here.get("/f"), Some(expected))
    let up = pair(here=[file], there=[old])
    let id = up.viewer.upload("/f", target="/f", overwrite~)
    up.run()
    up.check_finished(id, totals)
    assert_eq(up.there.get("/f"), Some(expected))
  }
}

///|
/// Runs with each number of delivered messages before the connection breaks.
fn interrupt(
  start : (Pair, Bool) -> Int32 raise,
  make : () -> Pair raise,
  target : (Pair) -> Disk,
  path : String,
  data : Bytes,
) -> Int32 raise {
  let mut continued = 0
  for budget in 1..<40 {
    let pair = make()
    let _ = start(pair, false)
    pair.budget = budget
    pair.run()
    let whole = pair.viewer.is_idle() && pair.host.is_idle()
    pair.reconnect()
    if whole {
      assert_eq(target(pair).get(path), Some(data))
      continue
    }
    let _ = start(pair, true)
    pair.run()
    assert_true(pair.events.last() is Some(Finished({ failed: 0, .. }, ..)))
    assert_eq(target(pair).get(path), Some(data))
    assert_eq(target(pair).unfinished(), [])
    pair.check_quiet()
    if pair.sent_blocks is (1..<=4) {
      continued += 1
    }
  }
  continued
}

///|
test "an interrupted download goes on where it was" {
  let data = noise(600_000)
  let continued = interrupt(
    (pair, resuming) => pair.viewer.download("/big", into="/home", resuming~),
    () => pair(there=[("/big", data, 77)]),
    pair => pair.here,
    "/home/big",
    data,
  )
  assert_true(continued > 3)
}

///|
test "an interrupted upload goes on where it was" {
  let data = noise(600_000)
  let continued = interrupt(
    (pair, resuming) => pair.viewer.upload("/big", target="/up/big", resuming~),
    () => pair(here=[("/big", data, 77)]),
    pair => pair.there,
    "/up/big",
    data,
  )
  assert_true(continued > 3)
}

///|
/// Leaves the start of `/big` at the other side.
fn interrupted_download() -> (Pair, Bytes) raise {
  let data = noise(600_000)
  let pair = pair(there=[("/big", data, 77)])
  let _ = pair.viewer.download("/big", into="/home")
  pair.budget = 6
  pair.run()
  pair.reconnect()
  assert_eq(pair.here.unfinished().length(), 1)
  (pair, data)
}

///|
test "without resuming it starts again" {
  let (pair, data) = interrupted_download()
  let _ = pair.viewer.download("/big", into="/home")
  pair.run()
  assert_eq(pair.sent_blocks, 5)
  assert_eq(pair.here.get("/home/big"), Some(data))
  assert_eq(pair.here.unfinished(), [])
}

///|
test "a changed source is not continued" {
  let (pair, _) = interrupted_download()
  let changed = Bytes::make(600_000, 1)
  pair.there.put("/big", changed, 78)
  let _ = pair.viewer.download("/big", into="/home", resuming=true)
  pair.run()
  assert_eq(pair.sent_blocks, 5)
  assert_eq(pair.here.get("/home/big"), Some(changed))
}

///|
test "a host that cannot start in the middle is not asked to" {
  let (pair, data) = interrupted_download()
  pair.viewer = new_viewer(version="1.4.1")
  assert_true(!pair.viewer.can_resume())
  let _ = pair.viewer.download("/big", into="/home", resuming=true)
  pair.run()
  assert_eq(pair.sent_blocks, 5)
  assert_eq(pair.here.get("/home/big"), Some(data))
}

///|
test "resuming a folder leaves out what is done" {
  let files = Array::makei(6, i => ("/d/\{i}", noise(200_000 + i), 50UL))
  for up in [false, true] {
    let pair = if up { pair(here=files) } else { pair(there=files) }
    let start = resuming => {
      if up {
        pair.viewer.upload("/d", target="/copy/d", resuming~)
      } else {
        pair.viewer.download("/d", into="/copy", resuming~)
      }
    }
    let _ = start(false)
    pair.budget = 30
    pair.run()
    let copy = if up { pair.there } else { pair.here }
    let done = copy.files
      .keys()
      .filter(path => path.has_prefix("/copy") && !path.has_suffix(".part"))
      .count()
    assert_true(done > 1 && done < 6)
    pair.reconnect()
    let id = start(true)
    pair.run()
    assert_true(
      pair.events.contains(
        Finished(id~, { done: 6 - done, skipped: done, failed: 0, }),
      ),
    )
    assert_true(conflicts(pair.events).is_empty())
    assert_true(pair.sent_blocks <= 2 * (6 - done))
    for file in files {
      assert_eq(copy.get("/copy" + file.0), Some(file.1))
    }
  }
}

///|
test "cancelling removes the unfinished file" {
  let data = noise(600_000)
  for budget in 0..<12 {
    let pair = pair(here=[("/up", data, 1)], there=[("/down", data, 1)])
    let down = pair.viewer.download("/down", into="/home")
    let up = pair.viewer.upload("/up", target="/there/up")
    pair.budget = budget
    pair.run()
    pair.viewer.cancel(down)
    pair.viewer.cancel(up)
    pair.budget = @int.MAX_VALUE
    pair.run()
    pair.check_quiet()
    assert_eq(pair.here.files.length(), 1)
    assert_eq(pair.there.files.length(), 1)
  }
}

///|
test "a host can end a transfer" {
  let pair = pair(there=[("/big", noise(600_000), 1)])
  let id = pair.viewer.download("/big", into="/home")
  pair.budget = 6
  pair.run()
  pair.host.cancel(id, "stopped")
  pair.budget = @int.MAX_VALUE
  pair.run()
  assert_eq(pair.events.last(), Some(Failed(id~, reason="stopped")))
  pair.check_quiet()
}

///|
test "unreadable files are left out" {
  let files : Array[(String, Bytes, UInt64)] = [
    ("/d/a", b"a", 1),
    ("/d/broken", b"b", 1),
    ("/d/c", b"c", 1),
  ]
  let down = pair(there=files)
  down.there.broken = "broken"
  let id = down.viewer.download("/d", into="/home")
  down.run()
  assert_true(
    down.events.contains(Finished(id~, { done: 2, skipped: 0, failed: 1, })),
  )
  assert_eq(failed_names(down.events), ["broken"])
  assert_eq(down.here.files.length(), 2)
  let up = pair(here=files)
  up.here.broken = "broken"
  let id = up.viewer.upload("/d", target="/up")
  up.run()
  up.check_finished(id, (2, 0, 1))
  assert_eq(up.there.files.length(), 2)
}

///|
test "older hosts would misplace files after a gap" {
  let pair = pair(
    here=[("/d/broken", b"b", 1), ("/d/c", b"c", 1)],
    viewer=new_viewer(version="1.5.5"),
  )
  pair.here.broken = "broken"
  let id = pair.viewer.upload("/d", target="/up")
  pair.run()
  assert_eq(pair.events.last(), Some(Failed(id~, reason="broken")))
  pair.check_quiet()
}

///|
test "files that cannot be written are left out of a download" {
  let pair = pair(there=[
    ("/d/a", b"a", 1),
    ("/d/broken", b"b", 1),
    ("/d/c", b"c", 1),
  ])
  pair.here.broken = "broken"
  let id = pair.viewer.download("/d", into="/home")
  pair.run()
  assert_true(
    pair.events.contains(Finished(id~, { done: 2, skipped: 0, failed: 1, })),
  )
  assert_eq(pair.here.files.length(), 2)
}

///|
test "a full disk ends the transfer on both sides" {
  let data = noise(600_000)
  let down = pair(there=[("/f", data, 1)])
  down.here.broken = "write"
  let id = down.viewer.download("/f", into="/home")
  down.run()
  assert_eq(down.events.last(), Some(Failed(id~, reason="disk full")))
  down.check_quiet()
  assert_eq(down.here.files.length(), 0)
  let up = pair(here=[("/f", data, 1)])
  up.there.broken = "write"
  let id = up.viewer.upload("/f", target="/up/f")
  up.run()
  assert_eq(up.events.last(), Some(Failed(id~, reason="disk full")))
  up.check_quiet()
  assert_eq(up.there.files.length(), 0)
}

///|
test "a file that cannot get its name is kept" {
  let pair = pair(there=[("/d/f", b"data", 1)])
  pair.here.broken = "commit"
  let id = pair.viewer.download("/d", into="/home")
  pair.run()
  assert_true(
    pair.events.contains(Finished(id~, { done: 0, skipped: 0, failed: 1, })),
  )
  assert_eq(pair.here.unfinished().length(), 1)
}

///|
test "short reads" {
  let data = noise(1000)
  let pair = pair(there=[("/f", data, 1)])
  pair.there.chunk = 300
  let _ = pair.viewer.download("/f", into="/home")
  pair.run()
  assert_eq(pair.sent_blocks, 4)
  assert_eq(pair.here.get("/home/f"), Some(data))
}

///|
test "two downloads into one file" {
  let data = noise(600_000)
  let pair = pair(there=[("/f", data, 1)])
  let _ = pair.viewer.download("/f", into="/home")
  let _ = pair.viewer.download("/f", into="/home")
  pair.run()
  assert_eq(failed_names(pair.events), [""])
  assert_eq(pair.here.get("/home/f"), Some(data))
  pair.check_quiet()
}

///|
test "progress and speed" {
  let pair = pair(there=[
    ("/d/a", noise(131072), 1),
    ("/d/b", noise(500_000), 1),
  ])
  let id = pair.viewer.download("/d", into="/home")
  pair.run_until(4)
  let first = pair.viewer.progress(now=5000)
  assert_eq(first.length(), 1)
  assert_eq(first[0].speed, 0)
  assert_eq(first[0].total, 631072)
  while pair.viewer.progress(now=5000)[0].bytes < 262144 {
    pair.run_until(1)
  }
  let later = pair.viewer.progress(now=7000)[0]
  assert_eq(later.id, id)
  assert_eq(later.name, "b")
  assert_eq((later.file, later.files), (1, 2))
  assert_eq(later.speed, (later.transferred - first[0].transferred) / 2)
  pair.run_until(@int.MAX_VALUE)
  assert_eq(pair.viewer.progress(now=9000), [])
}

///|
fn Pair::run_until(self : Pair, budget : Int32) -> Unit raise {
  self.budget = budget
  self.run()
}

///|
test "reading waits for the network" {
  let pair = pair(here=[("/f", noise(1000), 1)])
  let _ = pair.viewer.upload("/f", target="/up/f")
  let mut reads = 0
  for _ in 0..<20 {
    while pair.viewer.next_operation(read=false) is Some((id, operation)) {
      if operation is ReadSource(..) {
        reads += 1
      }
      let _ = pair.viewer.complete(id, pair.here.run(operation))
    }
    for message in pair.viewer.take_outgoing() {
      let _ = pair.host.receive(message)
    }
    while pair.host.next_operation() is Some((id, operation)) {
      let _ = pair.host.complete(id, pair.there.run(operation))
    }
    for message in pair.host.take_outgoing() {
      let _ = pair.viewer.receive(message)
    }
  }
  assert_eq(reads, 0)
  assert_true(pair.viewer.next_operation() is Some((_, ReadSource(..))))
}

///|
test "a file that appears in the meantime is kept" {
  let data = noise(600_000)
  for up in [false, true] {
    let pair = if up {
      pair(here=[("/big", data, 77)])
    } else {
      pair(there=[("/big", data, 77)])
    }
    let start = resuming => {
      if up {
        pair.viewer.upload("/big", target="/copy/big", resuming~)
      } else {
        pair.viewer.download("/big", into="/copy", resuming~)
      }
    }
    let _ = start(false)
    pair.run_until(8)
    pair.reconnect()
    let copy = if up { pair.there } else { pair.here }
    assert_eq(copy.unfinished().length(), 1)
    let _ = start(true)
    while copy.open.is_empty() {
      pair.run_until(1)
    }
    copy.put("/copy/big", b"mine", 1)
    pair.run_until(@int.MAX_VALUE)
    assert_eq(copy.get("/copy/big"), Some(b"mine"))
    assert_eq(copy.unfinished().length(), 1)
    pair.check_quiet()
  }
}
