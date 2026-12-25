///|
/// Sends a request as it stands and returns the status line, the headers and the
/// body.
async fn Bench::ask(
  self : Bench,
  path : String,
  host~ : String = self.host.authority,
  meth~ : String = "GET",
  more~ : String = "",
) -> (String, String, Bytes) {
  let socket = @socket.Tcp::connect(@socket.Addr::parse(self.host.authority))
  defer socket.close()
  socket.write(
    @utf8.encode("\{meth} \{path} HTTP/1.1\r\nHost: \{host}\r\n\{more}\r\n"),
  )
  let mut all = b""
  while socket.read() is Some(part) {
    all = all + part
    let text = @utf8.decode_lossy(all)
    if text.find("\r\n\r\n") is Some(end) {
      let head = text[:end].to_owned()
      let first = head.split("\r\n").next().unwrap().to_owned()
      let length = head
        .to_lower()
        .split("\r\n")
        .filter_map(line => line.strip_prefix("content-length: "))
        .next()
        .map_or(0, n => @string.parse_int(n) catch { _ => 0 })
      if all.length() >= end + 4 + length {
        return (first, head, all[end + 4:].to_owned())
      }
    }
  }
  fail("the server closed the connection")
}

///|
async fn silent(peer : Peer) -> Unit {
  peer.rest() |> ignore
}

///|
/// Logs in anyone, then keeps what comes.
fn recording(seen : @async.Queue[@proto.Message_Union]) -> async (Peer) -> Unit {
  peer => {
    peer.ask_login() |> ignore
    peer.accept()
    while peer.next() is Some(union) {
      seen.put(union)
    }
    seen.close()
  }
}

///|
/// What the viewer sent, in short, up to the reply to a mark: options and video
/// requests left out, since they are not input.
async fn inputs(
  seen : @async.Queue[@proto.Message_Union],
  count : Int32,
) -> Array[String] {
  let all = []
  while all.length() < count {
    match seen.get() {
      KeyEvent(event) =>
        all.push(
          "key \{if event.down { "down" } else if event.press { "press" } else { "up" }}",
        )
      MouseEvent(event) => all.push("mouse \{event.mask} \{event.x},\{event.y}")
      _ => ()
    }
  }
  all
}

///|
let place : @link.Place = { x: 0.5, y: 0.5, width: 960, height: 540, }

///|
let no_keys : @link.Held = {
  alt: false,
  ctrl: false,
  shift: false,
  meta: false,
}

///|
fn key(code : String, key : String, down : Bool) -> @link.FromPage {
  Key(
    code~,
    key~,
    down~,
    held=no_keys,
    alt_graph=false,
    caps_lock=false,
    num_lock=false,
  )
}

///|
async test "only the page's own files are served, and secrets need the token" {
  with_bench(silent, bench => {
    @fs.write_text(
      "\{bench.folder}/secret.txt",
      "x",
      create_mode=CreateOrTruncate,
    )
    let token = bench.host.token
    async fn status(path : String) {
      bench.ask(path).0
    }

    let (first, head, body) = bench.ask("/?\{token}")
    assert_eq(first, "HTTP/1.1 200 OK")
    assert_eq(@utf8.decode_lossy(body), "<title>desk</title>")
    assert_true(head.contains("default-src 'none'"))
    assert_true(
      head.contains("connect-src 'self' ws://\{bench.host.authority};"),
    )
    assert_eq(status("/"), "HTTP/1.1 403 Forbidden")
    assert_eq(status("/?\{token}0"), "HTTP/1.1 403 Forbidden")
    assert_eq(status("/?-\{token[1:]}"), "HTTP/1.1 403 Forbidden")
    // Known, but not built here.
    assert_eq(status("/page.js"), "HTTP/1.1 404 Not Found")
    for
      path in [
        "/secret.txt", "/../secret.txt", "/data/settings.json", "//", "/%2e%2e/x",
      ] {
      assert_eq(status(path), "HTTP/1.1 404 Not Found")
    }
    assert_eq(status("/cursor/1"), "HTTP/1.1 403 Forbidden")
    assert_eq(status("/cursor/1?\{token}"), "HTTP/1.1 404 Not Found")
    assert_eq(status("/cursor/x?\{token}"), "HTTP/1.1 404 Not Found")
    assert_eq(
      bench.ask("/?\{token}", meth="DELETE").0,
      "HTTP/1.1 405 Method Not Allowed",
    )
    for host in ["example.org", "localhost", "127.0.0.1", ""] {
      assert_eq(bench.ask("/?\{token}", host~).0, "HTTP/1.1 403 Forbidden")
    }
  })
}

///|
async test "the socket needs the token and the page's origin" {
  with_bench(silent, bench => {
    let good = "http://\{bench.host.authority}"
    let upgrade = "Upgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n"
    async fn ask(token : String, origin : String) {
      bench.ask("/ws?\{token}", more=upgrade + origin).0
    }
    let token = bench.host.token
    assert_eq(ask("", "Origin: \{good}\r\n"), "HTTP/1.1 403 Forbidden")
    assert_eq(ask(token, ""), "HTTP/1.1 403 Forbidden")
    assert_eq(ask(token, "Origin: null\r\n"), "HTTP/1.1 403 Forbidden")
    assert_eq(
      ask(token, "Origin: http://example.org\r\n"),
      "HTTP/1.1 403 Forbidden",
    )
    assert_true(ask(token, "Origin: \{good}\r\n").has_prefix("HTTP/1.1 101"))
  })
}

///|
async test "a password, the picture and another display" {
  let requests = []
  with_bench(
    peer => {
      requests.push(peer.ask_login())
      peer.accept()
      peer.video(0, true, b"first")
      peer.video(1, true, b"not wanted")
      peer.video(0, false, b"second")
      let to = peer.until(union => {
        match union {
          Misc({ union: SwitchDisplay(switch), }) => Some(switch.display)
          _ => None
        }
      })
      peer.until(refreshed)
      peer.video(0, false, b"late")
      peer.video(to, false, b"too early")
      peer.video(to, true, b"third")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.page()
      assert_true(page.status() is Idle(error=""))
      bench.connect(page)
      assert_true(page.status() is Connecting)
      assert_true(page.status() is LoggingIn)
      guard page.status()
        is Watching(
          hostname="far",
          username="ann",
          platform="Linux",
          screens~,
          current=0,
          encrypted=true,
          direct=false,
        ) else {
        fail("not watching")
      }
      assert_eq(screens.map(screen => screen.name), ["one", "two"])
      assert_true(page.next_other() is Message(CanControl(true)))
      let (head, data) = page.frame()
      assert_eq(data, b"first")
      assert_true(head.key && head.codec == 1 && head.pts == 7)
      assert_eq(page.frame().1, b"second")
      page.send(ShowDisplay(9))
      page.send(ShowDisplay(1))
      assert_true(page.status() is Watching(current=1, ..))
      let (head, data) = page.frame()
      assert_eq(data, b"third")
      assert_eq(head.display, 1)
    },
  )
  guard requests is [request] else { fail("one login") }
  assert_eq(request.password.length(), 32)
  assert_true(is_own_name(request.my_id))
  guard request.option is Some(option) else { fail("no options") }
  assert_true(option.disable_audio is NotSet && option.disable_clipboard is Yes)
}

///|
async test "a wrong password, then the second factor" {
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.refuse("Wrong Password")
      peer.until(login_request) |> ignore
      peer.refuse("2FA Required")
      let code = union => {
        match union {
          @proto.Message_Union::Auth_2Fa(auth) => Some(auth.code)
          _ => None
        }
      }
      assert_eq(peer.until(code), "111111")
      peer.refuse("Wrong 2FA Code")
      assert_eq(peer.until(code), "222222")
      peer.accept()
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.page()
      bench.connect(page)
      page.status_is(status => status is NeedPassword(wrong=true))
      page.send(Login(password="better"))
      assert_true(page.status() is LoggingIn)
      assert_true(page.status() is NeedCode(wrong=false))
      page.send(Code(code=" 111111 "))
      assert_true(page.status() is LoggingIn)
      assert_true(page.status() is NeedCode(wrong=true))
      page.send(Code(code="222222"))
      page.status_is(status => status is Watching(..))
    },
  )
}

///|
async test "no password: someone there accepts" {
  with_bench(
    peer => {
      assert_eq(peer.ask_login().password, b"")
      peer.refuse("Empty Password")
      peer.until(login_request) |> ignore
      peer.refuse("Empty Password")
      peer.refuse("No Password Access")
      @async.sleep(50)
      peer.accept()
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.page()
      bench.connect(page, password="")
      page.status_is(status => status is NeedPassword(wrong=false))
      page.send(Login(password=""))
      page.status_is(status => status is WaitingForApproval)
      assert_true(page.status() is (WaitingForApproval | Watching(..)))
    },
  )
}

///|
async test "a machine that waited too long for a password" {
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.refuse("Empty Password")
      // Until the page asks.
      @async.sleep(100)
    },
    bench => {
      let page = bench.page()
      bench.connect(page, password="")
      page.status_is(status => status is NeedPassword(wrong=false))
      page.status_is(status => status is Idle(error=NO_LOGIN))
    },
  )
}

///|
async test "the reasons why it ended are readable" {
  let scripts : Array[(String, async (Peer) -> Unit)] = [
    (
      "Too many wrong attempts",
      peer => {
        peer.ask_login() |> ignore
        peer.refuse("Too many wrong attempts")
      },
    ),
    (
      "The other machine ended the session: bye",
      peer => {
        peer.ask_login() |> ignore
        peer.accept()
        peer.misc(CloseReason("bye"))
      },
    ),
    // A first connection that never worked does not come back.
    ("The connection was lost.", peer => peer.ask_login() |> ignore),
    (
      "The other machine sent something that makes no sense.",
      peer => {
        peer.ask_login() |> ignore
        peer.write(b"\xff\xff\xff")
      },
    ),
  ]
  for script in scripts {
    let (want, script) = script
    with_bench(script, bench => {
      let page = bench.page()
      bench.connect(page)
      let got = page.ended()
      if !got.has_prefix(want) {
        fail("got “\{got}” instead of “\{want}”")
      }
    })
  }
}

///|
async test "a refused connection says what to change" {
  // Nothing listens on a port that was just given back.
  let server = @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
  let port = server.local_addr().port
  server.close()
  with_bench(silent, bench => {
    let page = bench.page()
    page.send(ConnectDirect(address="127.0.0.1:\{port}", password=""))
    assert_true(page.ended().contains("direct IP access"))
  })
  let refused = reason(@net.NetError::Failed(Rendezvous, "Connection refused"))
  assert_false(refused.contains("direct IP access"))
  let far = reason(@net.NetError::Failed(Peer, "connect(): No route to host"))
  assert_true(
    far.contains("Local Network") && far.contains("started desk from"),
  )
  assert_true(reason(@net.NetError::IdNotFound).contains("uses this server"))
}

///|
async test "mistakes in the form and an unreachable server" {
  with_bench(silent, bench => {
    let page = bench.page()
    async fn ask(server : String, key : String, peer_id : String) {
      page.send(Connect(server~, key~, peer_id~, password="x"))
      page.ended()
    }
    let key = server_key()
    let server = bench.machine.address()
    assert_eq(ask(server, key, " "), "Enter the ID of the other machine.")
    assert_eq(ask(" ", key, PEER), "Enter the address of the server.")
    assert_eq(ask(server, "", PEER), "Enter the key of the server.")
    assert_eq(
      ask(server, "abc", PEER),
      "The server key is not valid. Copy it from the server again.",
    )
    let closed = listen()
    let nowhere = "127.0.0.1:\{closed.local_addr().port}"
    closed.close()
    assert_true(
      ask(nowhere, key, PEER).has_prefix("The connection to the server failed"),
    )
    // The key belongs to another server.
    assert_true(
      ask(server, @base64.encode(signing_key(9).public_key().to_bytes()), PEER).has_prefix(
        "The other side could not prove who it is",
      ),
    )
  })
}

///|
async test "leaving while connecting, and connecting again" {
  let mut calls = 0
  with_bench(
    peer => {
      calls += 1
      if calls == 1 {
        // Says nothing at all.
        peer.rest() |> ignore
      } else {
        peer.ask_login() |> ignore
        peer.accept()
        peer.rest() |> ignore
      }
    },
    bench => {
      let page = bench.page()
      // At once, before the task had a chance.
      bench.connect(page)
      page.send(Leave)
      page.status_is(status => status is Connecting)
      assert_true(page.status() is Idle(error=""))
      calls = 0
      bench.connect(page)
      page.status_is(status => status is LoggingIn)
      page.send(Leave)
      assert_true(page.status() is Idle(error=""))
      calls = 1
      bench.connect(page)
      page.status_is(status => status is Watching(..))
      // A new connection replaces the old one without its end showing.
      bench.connect(page)
      assert_true(page.status() is Connecting)
      page.status_is(status => status is Watching(..))
    },
  )
}

///|
async test "input keeps its order, and moves do not pile up" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(recording(seen), bench => {
    let page = bench.watching()
    page.send(key("KeyA", "a", true))
    page.send(Move(place, held=no_keys))
    page.send(Button(place, button=0, down=true, held=no_keys))
    page.send(key("KeyA", "a", false))
    page.send(Button(place, button=0, down=false, held=no_keys))
    let got = inputs(seen, 5)
    assert_eq(got[0], "key down")
    assert_true(got.contains("mouse 0 960,540"))
    let kinds = got.map(line => line.split(",").next().unwrap().to_owned())
    assert_eq(kinds, [
      "key down", "mouse 0 960", "mouse 9 960", "key up", "mouse 10 960",
    ])
  })
  let session = Session(with_password=false)
  for x in 0..<10_000 {
    let event : @proto.MouseEvent = Default::default()
    event.x = x
    session.add(Move([event]))
  }
  guard session.todo.length() == 1 &&
    session.todo.back() is Some(Move([{ x: 9999, .. }])) else {
    fail("only the last move counts")
  }
  // A machine that takes nothing.
  for _ in 0..<(2 * MAX_TODO) {
    session.act(_ => ())
  }
  assert_eq(session.todo.length(), MAX_TODO)
  assert_eq(session.ended, Some("The other machine stopped taking input."))
}

///|
async test "held keys and buttons are lifted" {
  let ways : Array[async (Client) -> Unit] = [
    page => page.send(Blur),
    page => page.send(ShowDisplay(1)),
    page => page.send(ViewOnly(true)),
    page => page.send(Leave),
    // The page goes away.
    page => page.ws.close(),
  ]
  for way in ways {
    let seen = @async.Queue(kind=Unbounded)
    with_bench(recording(seen), bench => {
      let page = bench.watching()
      page.send(key("ShiftLeft", "Shift", true))
      page.send(Button(place, button=2, down=true, held=no_keys))
      let before = inputs(seen, 3)
      assert_eq(before, ["key down", "mouse 0 960,540", "mouse 17 960,540"])
      way(page)
      let after = inputs(seen, 2)
      assert_eq(after[0], "key up")
      assert_true(after[1].has_prefix("mouse 18 "))
    })
  }
}

///|
async test "nothing is sent when only watching or not allowed to control" {
  let seen = @async.Queue(kind=Unbounded)
  let deny = @async.Queue(kind=Unbounded)
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      record_and_permit(peer, deny, seen)
    },
    bench => {
      let page = bench.watching()
      async fn everything() {
        page.send(key("KeyA", "a", true))
        page.send(key("KeyA", "a", false))
        page.send(Move(place, held=no_keys))
        page.send(Button(place, button=0, down=true, held=no_keys))
        page.send(Button(place, button=0, down=false, held=no_keys))
        page.send(Wheel(dx=0, dy=120, mode=0, trackpad=false, held=no_keys))
        page.send(CtrlAltDel)
        page.send(LockScreen)
      }
      page.send(ViewOnly(true))
      everything()
      page.send(ViewOnly(false))
      // Had anything got through, a key would come first.
      page.send(Button(place, button=1, down=true, held=no_keys))
      page.send(Button(place, button=1, down=false, held=no_keys))
      assert_eq(inputs(seen, 3), [
        "mouse 0 960,540", "mouse 33 960,540", "mouse 34 960,540",
      ])
      deny.put(false)
      let told = got => {
        match got {
          Message(CanControl(on)) => Some(on)
          _ => None
        }
      }
      while page.until(told) {

      }
      everything()
      // Goes out at any time, and so shows that the viewer got this far.
      page.send(Quality("best"))
      for ;; {
        match seen.get() {
          Misc({ union: Option(_), }) => break
          KeyEvent(_) | MouseEvent(_) => fail("input without permission")
          _ => ()
        }
      }
      deny.put(true)
      assert_true(page.until(told))
      page.send(Button(place, button=1, down=true, held=no_keys))
      assert_eq(inputs(seen, 1), ["mouse 33 960,540"])
    },
  )
}

///|
async test "a machine that never allowed input" {
  with_bench(
    peer => {
      peer.misc(PermissionInfo(@proto.PermissionInfo(Keyboard, false)))
      peer.ask_login() |> ignore
      peer.accept()
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      let told = got => {
        match got {
          Message(CanControl(false)) => Some(())
          _ => None
        }
      }
      page.until(told)
    },
  )
}

///|
async fn record_and_permit(
  peer : Peer,
  permissions : @async.Queue[Bool],
  seen : @async.Queue[@proto.Message_Union],
) -> Unit {
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        let enabled = permissions.get()
        peer.misc(PermissionInfo(@proto.PermissionInfo(Keyboard, enabled)))
      }
    })
    while peer.next() is Some(union) {
      seen.put(union)
    }
  })
}

///|
async test "a page that loads again finds everything" {
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      peer.send(
        CursorData(
          @proto.CursorData(77, 1, 2, 16, 16, b"\x28\xb5\x2f\xfd shape"),
        ),
      )
      peer.video(0, true, b"first")
      peer.until(refreshed)
      peer.video(0, false, b"useless")
      peer.video(0, true, b"again")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      let shape = got => {
        match got {
          Message(CursorShape(id~, hot_x=1, hot_y=2, width=16, height=16)) =>
            Some(id)
          _ => None
        }
      }
      assert_eq(page.until(shape), "77")
      let (first, head, body) = bench.ask("/cursor/77?\{bench.host.token}")
      assert_eq(first, "HTTP/1.1 200 OK")
      assert_true(head.contains("Content-Encoding: zstd"))
      assert_eq(body, b"\x28\xb5\x2f\xfd shape")
      assert_eq(page.frame().1, b"first")
      // The new page replaces the old one, which ends.
      let again = bench.open()
      let ended = @async.with_timeout_opt(1000, () => {
        for ;; {
          page.next() |> ignore
        }
      }) catch {
        error if @async.is_being_cancelled() => raise error
        _ => Some(())
      }
      assert_true(ended is Some(_))
      again.send(Ready(decoders=["VP9"], full_colour=false))
      guard again.next() is Message(Saved(peer_id~, server~, ..)) else {
        fail("no saved settings")
      }
      assert_eq(peer_id, PEER)
      assert_eq(server, bench.machine.address())
      assert_true(
        again.next() is Message(Watch(quality="balanced", view_only=false)),
      )
      assert_true(
        again.next_other() is Message(Status(Watching(current=0, ..))),
      )
      assert_true(again.next_other() is Message(CanControl(true)))
      assert_eq(again.until(shape), "77")
      let (head, data) = again.frame()
      assert_true(head.key)
      assert_eq(data, b"again")
    },
  )
}

///|
async test "messages that make no sense do no harm" {
  with_bench(silent, bench => {
    let page = bench.page()
    page.ws.send_text("{")
    page.ws.send_text("[\"Nonsense\", 1]")
    page.ws.send_text("null")
    page.ws.send_binary(b"\xff\x00")
    // Out of place: there is no session.
    page.send(Login(password="x"))
    page.send(Code(code="1"))
    page.send(Leave)
    page.send(Move(place, held=no_keys))
    page.send(Quality("nonsense"))
    page.status_is(status => status is Idle(error=""))
    bench.connect(page, password="")
    page.status_is(status => status is Connecting)
    // Far too long: this page is dropped, the viewer goes on.
    page.ws.send_text("x".repeat(MAX_FROM_PAGE + 1)) catch {
      _ => ()
    }
    let dropped = try {
      for ;; {
        page.next() |> ignore
      }
      false
    } catch {
      error if @async.is_being_cancelled() => raise error
      _ => true
    }
    assert_true(dropped)
    bench.page() |> ignore
  })
}

///|
async test "a place that makes no sense stays on the screen" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(recording(seen), bench => {
    let page = bench.watching()
    for x in [-5.0, 1.0e300, 0.0 / 0.0] {
      let place : @link.Place = { x, y: x, width: 0, height: -1, }
      page.send(Button(place, button=0, down=true, held=no_keys))
      page.send(Button(place, button=0, down=false, held=no_keys))
    }
    page.send(Button(place, button=77, down=true, held=no_keys))
    page.send(Move(place, held=no_keys))
    for ;; {
      let line = inputs(seen, 1)[0]
      if line == "mouse 0 960,540" {
        break
      }
    }
  })
}

///|
async test "a slow page slows the machine down and misses nothing" {
  let frames = 60
  let mut sent = 0
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      for i in 0..<frames {
        peer.video(0, i == 0, Bytes::make(1 << 20, i.to_byte()))
        sent += 1
      }
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      // Time enough for all of it, if nothing held it back.
      let mut last = -1
      while sent != last {
        last = sent
        @async.sleep(300)
      }
      if sent > 45 {
        fail("\{sent} MiB were taken in for a page that reads nothing")
      }
      // Input still goes out, and nothing got lost.
      for i in 0..<frames {
        let (_, data) = page.frame()
        assert_eq(data.length(), 1 << 20)
        assert_eq(data[0], i.to_byte())
      }
    },
  )
}

///|
async test "leaving works while the page is slow" {
  let mut gone = false
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      let data = Bytes::make(1 << 20, 0)
      for i in 0..<1000 {
        peer.video(0, i == 0, data) catch {
          error if @async.is_being_cancelled() => raise error
          _ => {
            gone = true
            break
          }
        }
      }
    },
    bench => {
      let _page = bench.watching()
      @async.sleep(200)
      bench.host.shut_down()
      while !gone {
        @async.sleep(10)
      }
    },
  )
}

///|
async test "closing the window says goodbye" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(recording(seen), bench => {
    let _page = bench.watching()
    bench.host.shut_down()
    for ;; {
      if seen.get() is Misc({ union: CloseReason(_), }) {
        break
      }
    }
    // Nothing is left to end.
    bench.host.shut_down()
  })
}

///|
async test "quality and the key frame reach the machine" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(recording(seen), bench => {
    let page = bench.watching()
    page.send(Quality("best"))
    for ;; {
      if seen.get() is Misc({ union: Option({ image_quality: Best, .. }), }) {
        break
      }
    }
    // Asked too early, and only once: it still goes out.
    page.send(NeedKeyFrame(display=0))
    while refreshed(seen.get()) is None {

    }
  })
}

///|
async test "settings are kept, without the password" {
  with_bench(silent, bench => {
    let path = "\{bench.folder}/data/settings.json"
    let page = bench.page()
    bench.connect(page, password="do not keep")
    page.status_is(status => status is Connecting)
    let mut text = ""
    while text == "" {
      @async.sleep(10)
      text = @fs.read_text(path) catch { _ => "" }
    }
    assert_false(text.contains("do not keep"))
    assert_true(text.contains(PEER))
    let saved = Settings::load(path)
    assert_eq(saved, bench.host.control.settings)
    assert_true(is_own_name(saved.my_id))
    assert_false(@fs.exists("\{path}.part"))
    for broken in ["", "{", "[]", "{\"server\": 1}"] {
      @fs.write_text(path, broken, create_mode=CreateOrTruncate)
      let fresh = Settings::load(path)
      assert_eq(fresh.server, "")
      assert_true(is_own_name(fresh.my_id))
      assert_true(fresh.my_id != saved.my_id)
    }
  })
}

///|
async test "settings from before connections by address still count" {
  with_bench(silent, bench => {
    let path = "\{bench.folder}/old.json"
    @fs.write_text(
      path,
      "{\"server\": \"s\", \"key\": \"k\", \"peer_id\": \"1\", \"my_id\": \"desk-01234567\"}",
      create_mode=CreateOrTruncate,
    )
    assert_eq(Settings::load(path), {
      server: "s",
      key: "k",
      peer_id: "1",
      address: "",
      direct: false,
      my_id: "desk-01234567",
    })
  })
}

///|
async test "by address: unencrypted, and view only on our own machine" {
  let seen = @async.Queue(kind=Unbounded)
  let logins = []
  with_bench(
    peer => {
      logins.push(peer.ask_login())
      peer.accept()
      while peer.next() is Some(union) {
        seen.put(union)
      }
    },
    bench => {
      let page = bench.page()
      assert_true(page.status() is Idle(error=""))
      page.send(ConnectDirect(address=" ", password="x"))
      assert_eq(page.ended(), "Enter the address of the other machine.")
      // An ID in the wrong place must not go to whoever has that address.
      page.send(ConnectDirect(address="123 456 789", password="x"))
      assert_true(page.ended().contains("is not an address"))
      page.send(ConnectDirect(address="host:x", password="x"))
      assert_true(page.ended().contains("is not a valid address"))
      bench.connect_directly(page)
      page.until(got => {
        match got {
          Message(Watch(view_only=true, ..)) => Some(())
          _ => None
        }
      })
      assert_true(page.next_other() is Message(Notice(title="View only", ..)))
      assert_true(page.status() is Watching(encrypted=false, direct=true, ..))
      page.send(key("KeyA", "a", true))
      page.send(key("KeyA", "a", false))
      page.send(ViewOnly(false))
      page.send(Button(place, button=0, down=true, held=no_keys))
      assert_eq(inputs(seen, 2), ["mouse 0 960,540", "mouse 9 960,540"])
      let { address, direct, .. } = bench.host.control.settings
      assert_true(direct && address.has_prefix("localhost:"))
    },
  )
  // Hosts refuse a login for an ID that is not theirs, unless it is an address.
  assert_eq(logins.map(login => login.username), ["127.0.0.1"])
}

///|
async test "view only and quality do not carry over to the next connection" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      while peer.next() is Some(union) {
        seen.put(union)
      }
    },
    bench => {
      let page = bench.watching()
      page.send(ViewOnly(true))
      page.send(Quality("best"))
      while !(seen.get()
            is Misc({ union: Option({ image_quality: Best, .. }), })) {

      }
      // A page that loads again learns both.
      let page = bench.open()
      page.send(Ready(decoders=["VP9"], full_colour=false))
      assert_true(page.next() is Message(Saved(_)))
      assert_true(page.next() is Message(Watch(quality="best", view_only=true)))
      bench.connect(page)
      page.status_is(status => status is Connecting)
      page.status_is(status => status is Watching(..))
      page.send(Button(place, button=0, down=true, held=no_keys))
      assert_eq(inputs(seen, 2), ["mouse 0 960,540", "mouse 9 960,540"])
    },
  )
}

///|
test "the store of cursors is bounded" {
  let session = Session(with_password=false)
  let cursor = (id : UInt64, size : Int32) => {
    let cursor : @session.Cursor = {
      id,
      hot_x: 0,
      hot_y: 0,
      width: 1,
      height: 1,
      compressed_rgba: Bytes::make(size, 0),
    }
    cursor
  }
  for id in 0UL..<300UL {
    session.keep_cursor(cursor(id, 10)) |> ignore
  }
  assert_eq(session.cursors.length(), MAX_CURSORS)
  assert_eq(session.cursor_bytes, MAX_CURSORS * 10)
  assert_true(session.cursors.get(0) is None)
  // Seen again: it is the newest now.
  session.keep_cursor(cursor(44, 20)) |> ignore
  assert_eq(session.keep_cursor(cursor(1000, 10)), [45UL])
  for id in 2000UL..<2040UL {
    session.keep_cursor(cursor(id, 1 << 20)) |> ignore
  }
  assert_true(session.cursor_bytes <= MAX_CURSOR_BYTES)
  assert_true(session.cursors.get(2039) is Some(_))
}

///|
async test "full screen is the window's to change" {
  with_bench(silent, bench => {
    let page = bench.page()
    assert_true(page.next_other() is Message(Status(Idle(error=""))))
    page.send(FullScreen(true))
    // Nothing is said until the window really did it.
    @async.sleep(50)
    assert_eq(bench.asked_full_screen, [true])
    bench.host.full_screen_changed(true)
    assert_true(page.next_other() is Message(FullScreen(true)))
    // A page that loads again has to know.
    let again = bench.open()
    again.send(Ready(decoders=["VP9"], full_colour=false))
    assert_true(again.next_other() is Message(Saved(_)))
    assert_true(again.next_other() is Message(Watch(_)))
    assert_true(again.next_other() is Message(Status(_)))
    assert_true(again.next_other() is Message(FullScreen(true)))
    bench.host.full_screen_changed(false)
    assert_true(again.next_other() is Message(FullScreen(false)))
  })
}

///|
test "the mouse trace" {
  let mouse = @input.Mouse(platform=MacOS)
  let events = mouse.button(Left, down=true, position=(1440, 270))
  events.append(
    mouse.button(Left, down=false, modifiers=Modifiers(shift=true, meta=true)),
  )
  debug_inspect(
    events.map(describe_mouse),
    content=(
      #|[
      #|  "move 1440,270",
      #|  "down left 1440,270",
      #|  "up left 1440,270 with keys Shift, Meta",
      #|]
    ),
  )
}

///|
test "why a connection is relayed" {
  let why = (error : @net.NetError) => why_relayed(NotReachedNearby(error))
  assert_true(
    why(Failed(Peer, "x: No route to host")).contains("Local Network"),
  )
  // By ID there is no "direct IP access" to turn on.
  assert_false(why(Failed(Peer, "x: Connection refused")).contains("direct IP"))
  assert_true(why(Timeout(Peer)).contains("firewall"))
}
