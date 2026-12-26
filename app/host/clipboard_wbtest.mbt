///|
/// A clipboard that only this test has.
priv struct Board {
  mut count : Int64
  mut types : Array[String]
  mut items : Array[@clipboard.Item]
  /// How often content was read.
  mut reads : Int32
}

///|
fn Board::Board() -> Board {
  { count: 0, types: [], items: [], reads: 0, }
}

///|
/// Another program copies this.
fn Board::copy(self : Board, text : String, mark~ : String = "") -> Unit {
  self.items = [{ format: Text, data: @utf8.encode(text), }]
  self.types = ["public.utf8-plain-text", mark]
  self.count += 1
}

///|
fn Board::text(self : Board) -> String {
  guard self.items is [{ data, .. }, ..] else { return "" }
  @utf8.decode_lossy(data)
}

///|
fn Board::clipboard(self : Board) -> @clipboard.Clipboard {
  {
    count: () => self.count,
    types: () => self.types,
    get: format => {
      self.reads += 1
      self.items
      .iter()
      .find_first(item => item.format == format)
      .map(item => item.data)
    },
    put: items => {
      self.items = items
      self.types = [@clipboard.OWNER_TYPE]
      self.count += 1
      self.count
    },
    pixels: _ => None,
  }
}

///|
fn copied(text : String) -> @proto.Message_Union {
  let all = [
    @proto.Clipboard::Clipboard(false, @utf8.encode(text), 0, 0, Text, ""),
  ]
  MultiClipboards(@proto.MultiClipboards(all))
}

///|
/// What the machine got of clipboards and keys, in short, until all that the
/// page sent so far has been dealt with.
async fn Client::shared(
  self : Client,
  seen : @async.Queue[@proto.Message_Union],
) -> Array[String] {
  // Goes out at any time, in order with everything else.
  self.send(Quality("low"))
  let all = []
  for ;; {
    match seen.get() {
      Misc({ union: Option({ image_quality: Low, .. }), }) => return all
      MultiClipboards({ clipboards: [one], }) =>
        all.push("copy \{@utf8.decode_lossy(one.content)}")
      Clipboard(one) => all.push("old copy \{@utf8.decode_lossy(one.content)}")
      KeyEvent(event) if event.down => all.push("key")
      _ => ()
    }
  }
}

///|
/// Waits until the clipboard holds this.
async fn Board::holds(self : Board, text : String) -> Unit {
  while self.text() != text {
    @async.sleep(10)
  }
}

///|
/// Logs in anyone, records what comes, and sends what `say` gets.
fn talking(
  seen : @async.Queue[@proto.Message_Union],
  say : @async.Queue[@proto.Message_Union],
) -> async (Peer) -> Unit {
  peer => {
    peer.ask_login() |> ignore
    peer.accept()
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        for ;; {
          peer.send(say.get())
        }
      })
      while peer.next() is Some(union) {
        seen.put(union)
      }
    })
  }
}

///|
/// Longer than it takes to notice a copy.
async fn settle() -> Unit {
  @async.sleep(CLIPBOARD_PAUSE * 3)
}

///|
async test "a copy is on the machine before the key that pastes it" {
  let seen = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), recording(seen), bench => {
    board.copy("one")
    let page = bench.watching()
    assert_eq(page.shared(seen), [])
    page.send(Focus)
    assert_eq(page.shared(seen), ["copy one"])
    // Once is enough.
    page.send(Blur)
    page.send(Focus)
    page.send(key("KeyA", "a", true))
    page.send(key("KeyA", "a", false))
    assert_eq(page.shared(seen), ["key"])
    board.copy("two")
    page.send(key("KeyV", "v", true))
    assert_eq(page.shared(seen), ["copy two", "key"])
  })
}

///|
async test "a copy made while the picture has the keyboard goes out by itself" {
  let seen = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), recording(seen), bench => {
    let page = bench.watching()
    page.send(Focus)
    assert_eq(page.shared(seen), [])
    board.copy("from a menu")
    settle()
    assert_eq(page.shared(seen), ["copy from a menu"])
  })
}

///|
async test "what is copied for other programs stays here" {
  let seen = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), recording(seen), bench => {
    board.copy("private")
    let page = bench.watching()
    settle()
    // A click without the focus, which cannot really happen.
    page.send(Button(place, button=0, down=true, held=no_keys))
    page.send(Button(place, button=0, down=false, held=no_keys))
    assert_eq(page.shared(seen), [])
    page.send(Focus)
    page.send(Blur)
    assert_eq(page.shared(seen), ["copy private"])
    board.reads = 0
    board.copy("more")
    settle()
    assert_eq(page.shared(seen), [])
    // Nor does it get lost with the page.
    page.send(Focus)
    assert_eq(page.shared(seen), ["copy more"])
    let page = bench.page()
    board.copy("even more")
    settle()
    assert_eq(page.shared(seen), [])
  })
}

///|
async test "passwords from a password manager stay here" {
  let seen = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), recording(seen), bench => {
    let page = bench.watching()
    page.send(Focus)
    board.copy("hunter2", mark="org.nspasteboard.ConcealedType")
    page.send(key("KeyV", "v", true))
    settle()
    assert_eq(page.shared(seen), ["key"])
    assert_eq(board.reads, 0)
    board.copy("public")
    settle()
    assert_eq(page.shared(seen), ["copy public"])
  })
}

///|
async test "a copy on the machine arrives here and does not go back" {
  let seen = @async.Queue(kind=Unbounded)
  let say = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), talking(seen, say), bench => {
    let page = bench.watching()
    page.send(Focus)
    say.put(copied("from there"))
    board.holds("from there")
    settle()
    page.send(key("KeyV", "v", true))
    assert_eq(page.shared(seen), ["key"])
    // What makes no sense changes nothing.
    let count = board.count
    let bad = @proto.Clipboard::Clipboard(true, b"\xff", 0, 0, Text, "")
    say.put(Clipboard(bad))
    say.put(copied(""))
    say.put(copied("again"))
    board.holds("again")
    assert_eq(board.count, count + 1)
    // Not after connecting again either.
    bench.connect(page)
    page.status_is(status => status is Connecting)
    page.status_is(status => status is Watching(..))
    page.send(Focus)
    assert_eq(page.shared(seen), [])
    board.copy("from here")
    page.send(Focus)
    assert_eq(page.shared(seen), ["copy from here"])
  })
}

///|
async test "nothing goes either way unless both sides want it" {
  let seen = @async.Queue(kind=Unbounded)
  let say = @async.Queue(kind=Unbounded)
  let board = Board()
  with_bench(clipboard=board.clipboard(), talking(seen, say), bench => {
    let page = bench.watching()
    let allowed = got => {
      match got {
        Message(Allowed(clipboard~, ..)) => Some(clipboard)
        _ => None
      }
    }
    assert_true(page.until(allowed))
    page.send(Focus)
    assert_eq(page.shared(seen), [])
    async fn nothing() {
      board.copy("mine")
      settle()
      page.send(key("KeyV", "v", true))
      page.send(key("KeyV", "v", false))
      let sent = page.shared(seen)
      assert_true(sent.iter().all(what => what == "key"))
      say.put(copied("theirs"))
      settle()
      assert_eq(board.text(), "mine")
    }

    page.send(ShareClipboard(false))
    nothing()
    page.send(ShareClipboard(true))
    settle()
    assert_eq(page.shared(seen), ["copy mine"])
    page.send(ViewOnly(true))
    nothing()
    page.send(ViewOnly(false))
    settle()
    assert_eq(page.shared(seen), ["copy mine"])
    say.put(
      Misc(@proto.Misc(union=PermissionInfo(PermissionInfo(Clipboard, false)))),
    )
    assert_false(page.until(allowed))
    nothing()
    say.put(
      Misc(@proto.Misc(union=PermissionInfo(PermissionInfo(Clipboard, true)))),
    )
    assert_true(page.until(allowed))
    settle()
    assert_eq(page.shared(seen), ["copy mine"])
  })
}

///|
async test "the machine learns whether to send copies" {
  let logins = @async.Queue(kind=Unbounded)
  let seen = @async.Queue(kind=Unbounded)
  let script : async (Peer) -> Unit = peer => {
    logins.put(peer.ask_login().option.unwrap().disable_clipboard)
    peer.accept()
    while peer.next() is Some(union) {
      seen.put(union)
    }
  }
  let changed = union => {
    match union {
      @proto.Message_Union::Misc({ union: Option(option), }) =>
        Some(option.disable_clipboard)
      _ => None
    }
  }
  with_bench(clipboard=Board().clipboard(), script, bench => {
    let page = bench.watching()
    assert_true(logins.get() is NotSet)
    page.send(ShareClipboard(false))
    while !(changed(seen.get()) is Some(Yes)) {

    }
    // A page that loads again learns of it.
    let page = bench.page()
    page.until(got => {
      if got is Message(ShareClipboard(false)) {
        Some(())
      } else {
        None
      }
    })
    page.send(ShareClipboard(true))
    while !(changed(seen.get()) is Some(No)) {

    }
  })
  // Without a clipboard it should send none, and the page offers nothing.
  with_bench(script, bench => {
    let page = bench.watching()
    assert_true(logins.get() is Yes)
    page.until(got => {
      if got is Message(Allowed(clipboard=false, ..)) {
        Some(())
      } else {
        None
      }
    })
    page.send(Focus)
    page.send(ShareClipboard(true))
    assert_eq(page.shared(seen), [])
  })
}
