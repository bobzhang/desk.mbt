///|
/// Test values, as in oracle/src/world.rs.
const PASSWORD : String = "oracle-password"

///|
const PASSWORD_WITH_2FA : String = "oracle-password-2fa"

///|
const CODE_2FA : String = "123456"

///|
/// Reads what the machine in the oracle reports.
priv struct Reports {
  output : @process.ReadFromProcess
}

///|
/// The next message the machine says it got, as `word`.
async fn Reports::next(self : Reports, word : String) -> Bytes {
  guard self.output.text.read_line() is Some(line) else {
    fail("the oracle stopped")
  }
  guard line.split(" ").to_array() is [first, hex] && first == word else {
    fail("expected \{word}, got \{line}")
  }
  @hex.decode(hex)
}

///|
priv struct World {
  ports : Map[String, UInt16]
  reports : Reports
  /// Commands for the oracle.
  input : @process.WriteToProcess
  /// Folders for the files of this side and of the machine.
  here : String
  there : String
}

///|
fn World::server(self : World, name : String) -> String {
  "127.0.0.1:\{self.ports[name]}"
}

///|
fn server_key() -> String raise {
  @base64.encode(signing_key(1).public_key().to_bytes())
}

///|
fn viewer_config(
  peer_id~ : String = PEER_ID,
  password~ : String = "",
) -> @session.Config {
  @session.Config(
    peer_id~,
    my_id="987654321",
    my_name="interop",
    platform="Mac OS",
    session_id=42,
    password~,
    decoders=[VP9, VP8],
  )
}

///|
/// Calls `next` until `pick` takes an event.
async fn[X] wait_for(
  remote : @viewer.Remote,
  pick : (@session.Event) -> X?,
) -> X {
  while remote.next() is Some(events) {
    for event in events {
      if pick(event) is Some(picked) {
        return picked
      }
    }
  }
  fail("the session ended early")
}

///|
/// Asks for a password, gets it wrong, logs in, watches, controls and leaves.
async fn whole_session(world : World) -> String {
  let remote = @viewer.Remote::connect(
    server=world.server("rendezvous"),
    server_key=server_key(),
    config=viewer_config(),
  )
  defer remote.abort()
  let asked : (@session.Event) -> Bool? = event => {
    if event is PasswordNeeded(wrong~) {
      Some(wrong)
    } else {
      None
    }
  }
  assert_false(wait_for(remote, asked))
  // The empty login we sent to ask for approval is refused too.
  assert_false(wait_for(remote, asked))
  remote.act(session => session.login("not the password"))
  assert_true(wait_for(remote, asked))
  remote.act(session => session.login(PASSWORD))
  let peer = wait_for(remote, event => {
    if event is LoggedIn(peer) {
      Some(peer)
    } else {
      None
    }
  })
  assert_eq(peer.hostname, "machine")
  // The machine denied this before we logged in.
  let mut may_restart = true
  remote.act(session => may_restart = session.allows(Restart))
  assert_false(may_restart)
  assert_eq(peer.displays.length(), 2)
  assert_eq(peer.displays[1].x, 1920)
  let login : @proto.LoginRequest = @proto.decode(world.reports.next("login"))
  assert_eq(login.my_name, "interop")
  let delay = wait_for(remote, event => {
    if event is Network(delay~, target_bitrate~) {
      Some((delay, target_bitrate))
    } else {
      None
    }
  })
  assert_eq(delay, (7, 900))
  // It must come back unchanged, or the host misjudges the network.
  let echo : @proto.Message = @proto.decode(world.reports.next("received"))
  guard echo.union is TestDelay({ time: 12345, .. }) else {
    fail("the delay probe came back changed")
  }
  let cursor = wait_for(remote, event => {
    if event is CursorShape(cursor) {
      Some(cursor)
    } else {
      None
    }
  })
  assert_eq(cursor.id, 0xfedcba9876543211UL)
  assert_true(
    cursor.compressed_rgba == @fs.read_binary("oracle/testdata/cursor.zst"),
  )
  // The clip as make_clips.c wrote it: length, key flag and data of each frame.
  let mut clip = @fs.read_binary("oracle/testdata/screen0.vp9")[:]
  let mut pts = -1L
  for n in 0..<30 {
    let video = wait_for(remote, event => {
      if event is Video(video) {
        Some(video)
      } else {
        None
      }
    })
    guard video.codec == VP9 && video.frames is [frame] else {
      fail("frame \{n} is not one VP9 frame")
    }
    let length = clip[0].to_int() |
      (clip[1].to_int() << 8) |
      (clip[2].to_int() << 16) |
      (clip[3].to_int() << 24)
    assert_eq(frame.key, n == 0)
    assert_true(frame.pts > pts)
    assert_true(frame.data[:] == clip[5:5 + length])
    pts = frame.pts
    clip = clip[5 + length:]
  }
  let controls = send_controls(remote, world.reports, peer)
  share_clipboard(remote, world.reports, peer)
  remote.disconnect()
  let last : @proto.Message = @proto.decode(world.reports.next("received"))
  guard last.union is Misc({ union: CloseReason(_), }) else {
    fail("the machine was not told that we left")
  }
  "logged in on the third try, 30 frames, \{controls} control messages, the clipboard both ways"
}

///|
/// Sends each kind of control and checks that the machine got the same bytes in
/// the same order.
async fn send_controls(
  remote : @viewer.Remote,
  reports : Reports,
  peer : @session.Peer,
) -> Int32 {
  let sent : Array[Bytes] = []
  for message in controls(peer) {
    sent.push(@proto.encode(message))
    remote.act(session => session.send(message))
  }
  for i, expected in sent {
    guard reports.next("received") == expected else {
      fail("control \{i} arrived changed")
    }
  }
  remote.act(session => session.switch_display(1))
  let switch : @proto.Message = @proto.decode(reports.next("received"))
  guard switch.union is Misc({ union: SwitchDisplay({ display: 1, .. }), }) else {
    fail("the display did not switch")
  }
  let only : @proto.Message = @proto.decode(reports.next("received"))
  guard only.union is Misc({ union: CaptureDisplays({ set: [1], .. }), }) else {
    fail("the old display was not turned off")
  }
  sent.length() + 2
}

///|
/// The machine answers each clipboard with one of its own.
async fn share_clipboard(
  remote : @viewer.Remote,
  reports : Reports,
  peer : @session.Peer,
) -> Unit {
  let { version, platform, .. } = peer
  let here = @utf8.encode("copied here ".repeat(20))
  guard @clipboard.message([{ format: Text, data: here, }], version~, platform~)
    is Some(message) else {
    fail("nothing to send")
  }
  remote.act(session => session.send(message))
  guard (@proto.decode(reports.next("received")) : @proto.Message).union
    is MultiClipboards({ clipboards, }) &&
    @clipboard.received(clipboards) is [{ format: Text, data, }] &&
    data == here else {
    fail("the machine got another clipboard")
  }
  let there = wait_for(remote, event => {
    if event is Clipboard(all) {
      Some(@clipboard.received(all))
    } else {
      None
    }
  })
  guard there is [{ format: Text, data, }, { format: Html, .. }] &&
    @utf8.decode(data).has_prefix("Copied on the machine: 桌面, héllo.\n") else {
    fail("the machine's clipboard arrived changed")
  }
}

///|
/// A click, a scroll, typing in every mode and losing focus, on the second display.
fn controls(peer : @session.Peer) -> Array[@proto.Message] {
  let platform = @input.Platform::parse(peer.platform)
  let mouse = @input.Mouse(platform~, on_mac=true)
  let view = @input.View::fit(
    peer.displays[1],
    platform~,
    canvas_width=640,
    canvas_height=400,
  )
  let at = view.to_remote(320, 200)
  let events = mouse.button(Left, down=true, position=at)
  events.append(mouse.button(Left, down=false, position=at))
  events.append(mouse.wheel(0, 300))
  events.append(mouse.trackpad(0, -120))
  events.append(mouse.button(Right, down=true))
  events.append(mouse.release_all())
  let messages = events.map(event => @proto.Message(union=MouseEvent(event)))
  for mode in [@input.Mode::Map, Translate, Legacy] {
    let keyboard = @input.Keyboard(platform~, mode~, on_mac=true)
    let shift = @input.Modifiers(shift=true)
    let keys = []
    for
      input in [
        @input.KeyInput("ShiftLeft", "Shift", down=true, modifiers=shift),
        KeyInput("KeyA", "A", down=true, modifiers=shift),
        KeyInput("KeyA", "A", down=false, modifiers=shift),
        KeyInput("ArrowUp", "ArrowUp", down=true, modifiers=shift),
      ] {
      keys.append(keyboard.event(input))
    }
    keys.append(keyboard.release_all())
    messages.append(keys.map(key => @proto.Message(union=KeyEvent(key))))
  }
  messages.push(
    @proto.Message(union=KeyEvent(@input.text_event("héllo 桌面"))),
  )
  messages
}

///|
/// Through a server that offers encryption, with a token so that we take it, to
/// a machine that wants a second factor.
async fn two_factor(world : World) -> String {
  let remote = @viewer.Remote::connect(
    server=world.server("rendezvous_kx"),
    server_key=server_key(),
    config=viewer_config(password=PASSWORD_WITH_2FA),
    token="any token",
  )
  defer remote.abort()
  let asked : (@session.Event) -> Bool? = event => {
    if event is TwoFactorNeeded(wrong~) {
      Some(wrong)
    } else {
      None
    }
  }
  assert_false(wait_for(remote, asked))
  remote.act(session => session.submit_2fa("000000"))
  assert_true(wait_for(remote, asked))
  remote.act(session => session.submit_2fa(CODE_2FA))
  wait_for(remote, event => if event is LoggedIn(_) { Some(()) } else { None })
  world.reports.next("login") |> ignore
  remote.disconnect()
  // The answer to the delay probe may or may not go out before we leave.
  for ;; {
    let message : @proto.Message = @proto.decode(world.reports.next("received"))
    if message.union is Misc({ union: CloseReason(_), }) {
      return "logged in with a second factor, server connection encrypted"
    }
  }
}

///|
/// After a drop: neither the password nor the code is needed again.
async fn logged_in_again(world : World) -> String {
  let config = viewer_config(password=PASSWORD_WITH_2FA)
  let connect : async (@session.Config, Bytes?) -> @viewer.Remote = (
    config,
    identity,
  ) => {
    @viewer.Remote::connect(
      server=world.server("rendezvous"),
      server_key=server_key(),
      config~,
      identity?,
    )
  }
  let logged_in = event => {
    if event is @session.Event::LoggedIn(_) {
      Some(())
    } else {
      None
    }
  }
  let first = connect(config, None)
  defer first.abort()
  wait_for(first, event => {
    if event is TwoFactorNeeded(..) {
      Some(())
    } else {
      None
    }
  })
  first.act(session => session.submit_2fa(CODE_2FA))
  wait_for(first, logged_in)
  world.reports.next("login") |> ignore
  first.abort()
  let again = connect(
    { ..config, password: "", credential: first.credential(), },
    first.identity(),
  )
  defer again.abort()
  wait_for(again, event => {
    match event {
      PasswordNeeded(..) | TwoFactorNeeded(..) => Some(false)
      LoggedIn(_) => Some(true)
      _ => None
    }
  })
  |> assert_true
  world.reports.next("login") |> ignore
  again.disconnect()
  for ;; {
    let message : @proto.Message = @proto.decode(world.reports.next("received"))
    if message.union is Misc({ union: CloseReason(_), }) {
      return "logged in with neither password nor code after a drop"
    }
  }
}

///|
/// Straight to the machine, by a name that RustDesk does not take for one.
async fn by_address(world : World) -> String {
  let address = "localhost:\{world.ports["direct"]}"
  let config = viewer_config(password=PASSWORD)
  let refused = try {
    @viewer.Remote::connect_direct(address, config~).abort()
    false
  } catch {
    @net.NetError::NotEncrypted => true
    error => raise error
  }
  assert_true(refused)
  let remote = @viewer.Remote::connect_direct(
    address,
    config~,
    allow_unencrypted=true,
  )
  defer remote.abort()
  assert_false(remote.is_encrypted())
  assert_true(remote.is_local())
  wait_for(remote, event => if event is LoggedIn(_) { Some(()) } else { None })
  world.reports.next("login") |> ignore
  wait_for(remote, event => if event is Video(_) { Some(()) } else { None })
  remote.disconnect()
  for ;; {
    let message : @proto.Message = @proto.decode(world.reports.next("received"))
    if message.union is Misc({ union: CloseReason(_), }) {
      return "logged in without a server, unencrypted and only when allowed"
    }
  }
}

///|
/// The server says where the machine is, in our network or behind its router, and
/// nothing goes through the relay.
async fn without_relay(world : World, server : String) -> String {
  let remote = @viewer.Remote::connect(
    server=world.server(server),
    server_key=server_key(),
    config=viewer_config(password=PASSWORD),
  )
  defer remote.abort()
  assert_true(remote.is_direct())
  assert_true(remote.is_encrypted())
  assert_true(remote.identity() is Some(_))
  wait_for(remote, event => if event is LoggedIn(_) { Some(()) } else { None })
  world.reports.next("login") |> ignore
  wait_for(remote, event => if event is Video(_) { Some(()) } else { None })
  remote.disconnect()
  for ;; {
    let message : @proto.Message = @proto.decode(world.reports.next("received"))
    if message.union is Misc({ union: CloseReason(_), }) {
      return "straight to the machine, encrypted, without the relay"
    }
  }
}

///|
async fn refused(
  world : World,
  server_key : String,
  peer_id : String,
  expected : @net.NetError,
) -> String {
  let got : Error? = try {
    @viewer.Remote::connect(
      server=world.server("rendezvous"),
      server_key~,
      config=viewer_config(peer_id~),
    ).abort()
    None
  } catch {
    error => Some(error)
  }
  guard (got is Some(@net.NetError::IdNotFound) && expected is IdNotFound) ||
    (got is Some(@net.NetError::Offline) && expected is Offline) ||
    (got is Some(@net.NetError::KeyMismatch) && expected is KeyMismatch) else {
    fail("got \{got.map(error => error.to_string()).unwrap_or("a connection")}")
  }
  "refused with \{@debug.to_string(expected)}"
}

///|
/// The rendezvous server, relay and machine of the oracle, in order: they share
/// one line of reports.
let world_cases : Array[(String, async (World) -> String)] = [
  ("session", whole_session),
  ("session_2fa", two_factor),
  ("session_again", logged_in_again),
  ("direct", by_address),
  ("same_network", w => without_relay(w, "rendezvous_lan")),
  ("through_routers", w => without_relay(w, "rendezvous_punch")),
  ("hosting", visited),
  ("hosting_files", visited_for_files),
  ("program", whole_program),
  ("program_direct", program_by_address),
  ("nearby", nearby),
  ("files_list", files_list),
  ("files_download", files_download),
  ("files_upload", files_upload),
  ("files_resume_download", w => files_resume(w, upload=false)),
  ("files_resume_upload", w => files_resume(w, upload=true)),
  ("files_conflict_download", w => files_conflict(w, upload=false)),
  ("files_conflict_upload", w => files_conflict(w, upload=true)),
  ("files_many", files_many),
  ("files_manage", files_manage),
  ("files_careful", files_careful),
  ("files_remove_cut", files_remove_cut),
  ("files_credential", files_credential),
  ("unknown_id", w => refused(w, server_key(), "999999999", IdNotFound)),
  ("offline_id", w => refused(w, server_key(), "222222222", Offline)),
  (
    "wrong_server_key",
    w => {
      refused(
        w,
        @base64.encode(signing_key(9).public_key().to_bytes()),
        PEER_ID,
        KeyMismatch,
      )
    },
  ),
]
