///|
/// Waits between attempts are 50 times shorter than for people.
let hurried : Patience = Patience(second=20)

///|
/// A machine that does something else at each visit; the last one repeats.
fn visits(scripts : Array[async (Peer) -> Unit]) -> async (Peer) -> Unit {
  let mut count = 0
  peer => {
    let script = scripts[count.min(scripts.length() - 1)]
    count += 1
    script(peer)
  }
}

///|
/// Logs in anyone and closes the connection a moment later, without a word.
async fn dropping(peer : Peer) -> Unit {
  peer.ask_login() |> ignore
  peer.accept()
  @async.sleep(50)
}

///|
/// Logs in anyone and stays.
async fn staying(peer : Peer) -> Unit {
  peer.ask_login() |> ignore
  peer.accept()
  peer.rest() |> ignore
}

///|
/// The statuses up to the first that `last` takes, and that one.
async fn Client::statuses(
  self : Client,
  last : (@link.Status) -> Bool,
) -> Array[@link.Status] {
  let all = []
  for ;; {
    let status = self.status()
    all.push(status)
    if last(status) {
      return all
    }
  }
}

///|
/// A bench whose page watches a machine that is about to drop the connection.
/// `then` starts when it has.
async fn with_drop(
  script : async (Peer) -> Unit,
  then : async (Bench, Client) -> Unit,
  patience~ : Patience = hurried,
) -> Unit {
  with_bench(script, patience~, bench => {
    let page = bench.watching()
    page.status_is(status => status is Reconnecting(attempt=1, seconds=1, ..))
    then(bench, page)
  })
}

///|
async test "a dropped session comes back without asking" {
  let logins = []
  with_drop(
    visits([
      peer => {
        logins.push(peer.ask_login())
        peer.accept()
      },
      peer => {
        logins.push(peer.ask_login())
        peer.accept()
        peer.video(0, true, b"back")
        peer.rest() |> ignore
      },
    ]),
    (_, page) => {
      let all = page.statuses(status => status is Watching(..))
      debug_inspect(
        all[:all.length() - 1].to_owned(),
        content=(
          #|[Reconnecting(error="The connection was lost.", attempt=1, seconds=0)]
        ),
      )
      assert_eq(page.frame().1, b"back")
    },
  )
  guard logins is [first, second] else { fail("two logins") }
  assert_eq(first.password.length(), 32)
  assert_eq(first.password, second.password)
  assert_eq(first.session_id, second.session_id)
}

///|
async test "failed attempts wait longer and longer" {
  with_drop(
    visits([
      dropping,
      // Gone before the login.
      _ => (),
      peer => peer.send(Hash(@proto.Hash("salt01", "abc123"))),
      staying,
    ]),
    (bench, page) => {
      bench.machine.offline = 2
      let waits = []
      let mut last = 1
      for status in page.statuses(status => status is Watching(..)) {
        assert_false(status is NeedPassword(..))
        if status is Reconnecting(attempt~, seconds~, error~) {
          assert_eq(error, "The connection was lost.")
          if attempt != last {
            last = attempt
            waits.push((attempt, seconds))
          }
        }
      }
      assert_eq(waits, [(2, 2), (3, 4), (4, 8), (5, 16)])
      // It has been a success before the next drop only if it lasts.
      guard bench.host.control.session is Some({ comeback: Some(_), .. }) else {
        fail("not a comeback")
      }
    },
  )
}

///|
async test "gives up in the end" {
  with_drop(dropping, patience=Patience(second=2), (bench, page) => {
    bench.machine.offline = 1000
    assert_eq(page.ended(), "The other machine is offline.")
    assert_true(bench.host.control.session is None)
  })
}

///|
async test "a machine that throws us out at once is not a success" {
  with_drop(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
    },
    (_, page) => {
      page.status_is(status => status is Watching(..))
      page.status_is(status => status is Reconnecting(attempt=3, seconds=4, ..))
    },
  )
}

///|
async test "a refusal is not worth another attempt" {
  with_drop(
    visits([
      dropping,
      peer => {
        peer.ask_login() |> ignore
        peer.refuse("Connection not allowed")
      },
      _ => fail("came again"),
    ]),
    (_, page) => {
      assert_eq(page.ended(), "Connection not allowed")
      @async.sleep(100)
    },
  )
}

///|
async test "a goodbye is not a drop" {
  with_bench(
    visits([
      peer => {
        peer.ask_login() |> ignore
        peer.accept()
        peer.misc(CloseReason(""))
      },
      _ => fail("came again"),
    ]),
    patience=hurried,
    bench => {
      let page = bench.watching()
      assert_eq(page.ended(), "The other machine ended the session.")
      @async.sleep(100)
    },
  )
}

///|
async test "a silent machine is given up, a still one is not" {
  let still : async (Peer) -> Unit = peer => {
    peer.ask_login() |> ignore
    peer.accept()
    for _ in 0..<20 {
      let probe : @proto.TestDelay = Default::default()
      peer.send(TestDelay(probe))
      @async.sleep(100)
    }
    peer.misc(CloseReason("enough"))
  }
  with_bench(
    // `staying` never says a word after the login.
    visits([staying, still]),
    patience=Patience(second=20, silence=1000),
    bench => {
      let page = bench.watching()
      let all = page.statuses(status => status is Watching(..))
      assert_true(
        all[0]
        is Reconnecting(error="The other machine went silent.", attempt=1, ..),
      )
      assert_true(page.status() is Idle(error=_))
    },
  )
}

///|
async test "a slow page is not a silent machine" {
  let frames = 40
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      for i in 0..<frames {
        peer.video(0, i == 0, Bytes::make(1 << 20, i.to_byte()))
      }
      peer.misc(CloseReason("enough"))
      peer.rest() |> ignore
    },
    patience=Patience(second=20, silence=500),
    bench => {
      let page = bench.watching()
      // Reads nothing for much longer than a machine may be silent.
      @async.sleep(1500)
      assert_true(bench.host.control.session is Some({ comeback: None, .. }))
      for i in 0..<frames {
        assert_eq(page.frame().1[0], i.to_byte())
      }
    },
  )
}

///|
test "sleep is noticed" {
  let vigil = Vigil(1_000)
  assert_false(vigil.slept(2_000))
  // A busy computer is late, too.
  assert_false(vigil.slept(5_000))
  assert_false(vigil.is_gone(5_000, quiet=14_999, silence=15_000))
  assert_true(vigil.is_gone(5_000, quiet=15_000, silence=15_000))
  // Set back.
  assert_false(vigil.slept(0))
  assert_true(vigil.slept(3_600_000))
  assert_false(vigil.slept(3_601_000))
  // The machine gets a moment to be heard, but no more than that.
  assert_false(vigil.is_gone(3_601_000, quiet=3_600_000, silence=15_000))
  assert_true(vigil.is_gone(3_605_000, quiet=3_604_000, silence=15_000))
}

///|
async test "time asleep does not count, and the next attempt comes at once" {
  with_drop(visits([dropping, staying]), patience=Patience(second=100), (
    bench,
    page,
  ) => {
    guard bench.host.control.session is Some(session) &&
      session.comeback is Some(comeback) else {
      fail("no comeback")
    }
    comeback.since -= 3_600_000
    comeback.wait = 30
    session.vigil.last -= 3_600_000
    page.status_is(status => status is Watching(..))
    assert_true(@async.now() - comeback.since < 30_000)
  })
}

///|
async test "leaving stops the wait, and later drops mean nothing" {
  with_drop(
    visits([dropping, _ => fail("came again")]),
    patience=Patience(second=200),
    (bench, page) => {
      page.send(Leave)
      page.status_is(status => status is Idle(error=""))
      assert_true(bench.host.control.session is None)
      // Nothing is left that this could wake.
      page.send(Reconnect)
      @async.sleep(400)
      assert_true(bench.host.control.status is Idle(error=""))
    },
  )
}

///|
async test "trying now skips the wait" {
  with_drop(
    visits([dropping, staying]),
    // Longer than the test may take.
    patience=Patience(second=60_000),
    (_, page) => {
      page.send(Reconnect)
      page.status_is(status => status is Watching(..))
    },
  )
}

///|
async test "with another salt the password is needed again, and then kept" {
  let logins = []
  async fn salted(peer : Peer, salt : String) {
    peer.send(Hash(@proto.Hash(salt, "abc123")))
    logins.push(peer.until(login_request).password)
  }

  with_drop(
    visits([
      dropping,
      peer => {
        salted(peer, "salt02")
        peer.refuse("Empty Password")
        logins.push(peer.until(login_request).password)
        peer.accept()
        @async.sleep(50)
      },
      peer => {
        salted(peer, "salt02")
        peer.accept()
        peer.rest() |> ignore
      },
    ]),
    (_, page) => {
      page.status_is(status => status is NeedPassword(wrong=false))
      page.send(Login(password="new"))
      page.status_is(status => status is Watching(..))
      page.status_is(status => status is Reconnecting(..))
      page.status_is(status => status is Watching(..))
    },
  )
  guard logins is [b"", typed, kept] else { fail("three logins") }
  assert_eq(typed.length(), 32)
  assert_eq(typed, kept)
}

///|
async test "a password changed meanwhile is asked for" {
  let logins = []
  with_drop(
    visits([
      dropping,
      peer => {
        logins.push(peer.ask_login().password.length())
        peer.refuse("Wrong Password")
        // Gone while the user types.
        @async.sleep(50)
      },
      peer => {
        logins.push(peer.ask_login().password.length())
        peer.rest() |> ignore
      },
    ]),
    (_, page) => {
      page.status_is(status => status is NeedPassword(wrong=true))
      page.status_is(status => status is Reconnecting(attempt=2, ..))
      page.status_is(status => status is NeedPassword(wrong=false))
    },
  )
  // What was refused is not offered again.
  assert_eq(logins, [32, 0])
}

///|
async test "someone who accepted is asked again" {
  with_bench(
    visits([
      dropping,
      peer => {
        assert_eq(peer.ask_login().password, b"")
        peer.accept()
        peer.rest() |> ignore
      },
    ]),
    patience=hurried,
    bench => {
      let page = bench.page()
      bench.connect(page, password="")
      page.status_is(status => status is Watching(..))
      page.status_is(status => status is Reconnecting(..))
      page.status_is(status => status is NeedPassword(wrong=false))
      page.status_is(status => status is Watching(..))
    },
  )
}

///|
/// As RustDesk does for 30 seconds.
async test "a machine that remembers the session asks for no second factor" {
  let known : Map[UInt64, Unit] = Map([])
  with_bench(
    visits([
      peer => {
        let id = peer.ask_login().session_id
        peer.refuse("2FA Required")
        peer.until(union => if union is Auth_2Fa(_) { Some(()) } else { None })
        known[id] = ()
        peer.accept()
        @async.sleep(50)
      },
      peer => {
        let login = peer.ask_login()
        assert_true(login.password != b"" && known.contains(login.session_id))
        peer.accept()
        peer.rest() |> ignore
      },
    ]),
    patience=hurried,
    bench => {
      let page = bench.page()
      bench.connect(page)
      page.status_is(status => status is NeedCode(..))
      page.send(Code(code="123456"))
      page.status_is(status => status is Reconnecting(..))
      let all = page.statuses(status => status is Watching(..))
      assert_true(
        all[:all.length() - 1].iter().all(status => status is Reconnecting(..)),
      )
    },
  )
}

///|
async test "everything is as it was, also what was chosen meanwhile" {
  let drop = @async.Queue(kind=Unbounded)
  let logins = []
  let seen = @async.Queue(kind=Unbounded)
  let shown = union => {
    match union {
      @proto.Message_Union::Misc({ union: SwitchDisplay(switch), }) =>
        Some(switch.display)
      _ => None
    }
  }
  with_bench(
    visits([
      peer => {
        peer.ask_login() |> ignore
        peer.accept()
        peer.until(shown) |> ignore
        drop.get()
      },
      peer => {
        logins.push(peer.ask_login())
        peer.accept()
        while peer.next() is Some(union) {
          seen.put(union)
        }
      },
    ]),
    patience=Patience(second=300),
    bench => {
      let page = bench.watching()
      page.send(Quality("best"))
      page.send(ShowDisplay(1))
      page.status_is(status => status is Watching(current=1, ..))
      drop.put(())
      page.status_is(status => status is Reconnecting(..))
      page.send(ViewOnly(true))
      // A page that loads now has to know where it is.
      let page = bench.open()
      page.send(Ready(decoders=["VP9"], full_colour=false))
      assert_true(page.next() is Message(Saved(_)))
      assert_true(page.next() is Message(Watch(quality="best", view_only=true)))
      assert_true(page.status() is Reconnecting(attempt=1, ..))
      let all = page.statuses(status => status is Watching(..))
      assert_true(all[all.length() - 1] is Watching(current=1, ..))
      for ;; {
        if shown(seen.get()) is Some(index) {
          assert_eq(index, 1)
          break
        }
      }
    },
  )
  guard logins is [{ option: Some(option), .. }] else { fail("no options") }
  assert_true(option.image_quality is Best)
  assert_true(option.disable_keyboard is Yes)
  assert_true(option.show_remote_cursor is Yes)
}

///|
async test "nothing stays held, and nothing typed meanwhile is sent" {
  let drop = @async.Queue(kind=Unbounded)
  let seen = @async.Queue(kind=Unbounded)
  with_bench(
    visits([
      peer => {
        peer.ask_login() |> ignore
        peer.accept()
        peer.until(union => {
          if union is MouseEvent(event) && event.mask == 17 {
            Some(())
          } else {
            None
          }
        })
        drop.get()
      },
      recording(seen),
    ]),
    patience=Patience(second=300),
    bench => {
      let page = bench.watching()
      page.send(key("ShiftLeft", "Shift", true))
      page.send(Button(place, button=2, down=true, held=no_keys))
      @async.sleep(100)
      drop.put(())
      page.status_is(status => status is Reconnecting(..))
      page.send(key("KeyA", "a", true))
      page.send(key("KeyA", "a", false))
      page.send(Blur)
      page.status_is(status => status is Watching(..))
      page.send(key("KeyB", "b", true))
      let all = inputs(seen, 3)
      assert_eq(all[0], "key up")
      assert_true(all[1].has_prefix("mouse 18 "))
      assert_eq(all[2], "key down")
    },
  )
}

///|
async test "a release that nobody heard is repeated" {
  let seen = @async.Queue(kind=Unbounded)
  with_bench(
    visits([staying, recording(seen)]),
    // Longer than a release may have been on its way.
    patience=Patience(second=20, silence=3000),
    bench => {
      let page = bench.watching()
      page.send(key("KeyA", "a", true))
      @async.sleep(1500)
      page.send(key("KeyA", "a", false))
      page.status_is(status => status is Reconnecting(..))
      page.status_is(status => status is Watching(..))
      page.send(key("KeyB", "b", true))
      assert_eq(inputs(seen, 2), ["key up", "key down"])
    },
  )
}

///|
/// Where the display that was shown went.
test "a display that moved or is gone" {
  let displays = (names : Array[String]) => {
    names.map(name => {
      let display : @session.Display = {
        x: 0,
        y: 0,
        width: 1,
        height: 1,
        name,
        online: true,
        cursor_embedded: false,
        scale: 1,
      }
      display
    })
  }
  assert_eq(find_display(displays(["one", "two"]), (1, "two")), Some(1))
  assert_eq(find_display(displays(["two", "one"]), (1, "two")), Some(0))
  assert_eq(find_display(displays(["one"]), (1, "two")), None)
  // Some machines name none of them.
  assert_eq(find_display(displays(["", "", ""]), (1, "")), Some(1))
  assert_eq(find_display([], (0, "")), None)
}

///|
async test "another machine under the same ID gets nothing" {
  with_drop(visits([dropping, _ => fail("connected")]), (bench, page) => {
    bench.machine.seed = 3
    assert_true(page.ended().contains("Another machine"))
  })
}

///|
async test "by address nothing is offered, since anybody may answer" {
  let logins = []
  with_bench(
    visits([
      dropping,
      peer => {
        logins.push(peer.ask_login().password)
        peer.refuse("Empty Password")
        logins.push(peer.until(login_request).password)
        peer.accept()
        @async.sleep(50)
      },
      staying,
    ]),
    patience=hurried,
    bench => {
      let page = bench.page()
      bench.connect_directly(page)
      page.status_is(status => status is Watching(..))
      page.send(ViewOnly(false))
      page.status_is(status => status is Reconnecting(..))
      page.status_is(status => status is NeedPassword(wrong=false))
      page.send(Login(password="secret"))
      page.status_is(status => status is Watching(..))
      assert_false(bench.host.control.view_only)
      page.status_is(status => status is Reconnecting(..))
      // This time it lets us in unasked, as a stranger would.
      page.until(got => {
        match got {
          Message(Watch(view_only=true, ..)) => Some(())
          _ => None
        }
      })
      page.status_is(status => status is Watching(..))
      assert_true(bench.host.control.view_only)
    },
  )
  guard logins is [b"", typed] else { fail("two logins") }
  assert_eq(typed.length(), 32)
}

///|
async test "a copy made while away waits for the picture to have the focus" {
  let drop = @async.Queue(kind=Unbounded)
  let (before, after) = (
    @async.Queue(kind=Unbounded),
    @async.Queue(kind=Unbounded),
  )
  let board = Board()
  with_bench(
    visits([
      peer => {
        @async.with_task_group(group => {
          group.spawn_bg(no_wait=true, () => recording(before)(peer))
          drop.get()
          group.return_immediately()
        })
      },
      recording(after),
    ]),
    clipboard=board.clipboard(),
    patience=hurried,
    bench => {
      let page = bench.watching()
      board.copy("one")
      page.send(Focus)
      assert_eq(page.shared(before), ["copy one"])
      // Low marks the end for `shared`, and the choice would come up again.
      page.send(Quality("best"))
      while !(bench.host.control.quality is Best) {
        @async.sleep(1)
      }
      drop.put(())
      page.status_is(status => status is Reconnecting(..))
      board.copy("secret of another program")
      page.status_is(status => status is Watching(..))
      settle()
      assert_eq(page.shared(after), [])
      board.copy("two")
      page.send(Focus)
      assert_eq(page.shared(after), ["copy two"])
    },
  )
}

///|
async test "sound and clipboard stay off, and nothing old is played" {
  let logins = []
  let drop = @async.Queue(kind=Unbounded)
  with_bench(
    visits([
      peer => {
        logins.push(peer.ask_login())
        peer.accept()
        drop.get()
      },
      peer => {
        logins.push(peer.ask_login())
        peer.accept()
        peer.rest() |> ignore
      },
    ]),
    clipboard=Board().clipboard(),
    patience=hurried,
    bench => {
      let page = bench.watching()
      page.send(Sound(false))
      page.send(ShareClipboard(false))
      while bench.host.control.share_clipboard {
        @async.sleep(1)
      }
      guard bench.host.control.page is Some(inside) else { fail("no page") }
      inside.sound.push_back(b"old")
      drop.put(())
      page.status_is(status => status is Reconnecting(..))
      assert_true(inside.sound.is_empty())
      page.status_is(status => status is Watching(..))
      page.until(got => {
        if got is Message(Sound(false)) {
          Some(())
        } else {
          None
        }
      })
    },
  )
  guard logins is [{ option: Some(first), .. }, { option: Some(second), .. }] else {
    fail("two logins")
  }
  assert_true(first.disable_audio is NotSet)
  assert_true(first.disable_clipboard is NotSet)
  assert_true(second.disable_audio is Yes)
  assert_true(second.disable_clipboard is Yes)
}

///|
async test "on our own machine the user's choice stands" {
  with_bench(
    visits([
      dropping,
      peer => {
        peer.ask_login() |> ignore
        peer.until(login_request) |> ignore
        peer.accept()
        peer.rest() |> ignore
      },
    ]),
    patience=Patience(second=300),
    bench => {
      let page = bench.page()
      bench.connect_directly(page)
      page.status_is(status => status is Watching(..))
      page.status_is(status => status is Reconnecting(..))
      page.send(ViewOnly(false))
      page.send(Sound(true))
      page.status_is(status => status is NeedPassword(..))
      page.send(Login(password="secret"))
      for ;; {
        match page.next() {
          Message(Notice(..) | Watch(..)) => fail("told again")
          Message(Sound(on)) => {
            assert_true(on)
            break
          }
          _ => ()
        }
      }
      assert_false(bench.host.control.view_only)
    },
  )
}

///|
async test "a transfer goes on after the session came back" {
  with_far(patience=hurried, (bench, far) => {
    let data = noise(40_000_000)
    put("\{bench.folder}/files/big", data)
    let page = bench.watching()
    let (here, there) = page.open_files()
    page.files(Copy(from=Here, list=here, rows=[(0, 0)], into=there))
    page.transfer(transfer => transfer.stage is Running && transfer.bytes > 0)
    |> ignore
    far.drop.put(())
    page.status_is(status => status is Reconnecting(..))
    page.status_is(status => status is Watching(..))
    // Its connection went with the session, though that one still worked.
    assert_true(bench.host.control.files.line is None)
    // The first report is right already.
    let stopped = page.told(message => {
      if message is Transfers(all) {
        Some(all)
      } else {
        None
      }
    })
    guard stopped is [{ stage: Interrupted, can_continue: true, .. } as stopped] else {
      fail("not interrupted")
    }
    assert_false(@fs.exists("\{far.folder}/big"))
    page.open_files() |> ignore
    page.files(Continue(transfer=stopped.id))
    page.transfer(transfer => transfer.stage is Over && transfer.done == 1)
    |> ignore
    assert_true(@fs.read_binary("\{far.folder}/big") == data)
    // Neither login for files needed the user.
    assert_eq(far.logins.map(login => login.password.length()), [32, 32])
    assert_eq(far.logins[0].session_id, far.logins[1].session_id)
  })
}
