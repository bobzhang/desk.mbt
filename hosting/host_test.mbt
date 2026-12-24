///|
const SECOND : Int64 = 1000

///|
/// 2033-05-18, when RFC 6238 has a test vector.
const START : Int64 = 2_000_000_000_000

///|
fn access(
  permanent~ : String = "s3cret",
  approval~ : @hosting.Approval = Both,
) -> @hosting.Access raise {
  let access = @hosting.Access(id="123456789", salt="salt01", approval~, random=n => {
    Bytes::make(n, 7)
  })
  if permanent != "" {
    access.set_permanent_password(
      Some(@hosting.hash_password(permanent, salt="salt01")),
    )
  }
  access
}

///|
fn display(x : Int32, width : Int32, height : Int32) -> @hosting.Display {
  @hosting.Display(x~, width~, height~, name="screen \{x}")
}

///|
fn host_config(
  permissions~ : @hosting.Permissions = Permissions(),
  address~ : String = "192.168.1.20",
  idle_minutes? : Int32,
  platform~ : String = "Linux",
  displays~ : Array[@hosting.Display] = [
    display(0, 1920, 1080),
    display(1920, 1280, 720),
    display(3200, 800, 600),
  ],
) -> @hosting.Config {
  @hosting.Config(
    machine=Machine(username="ann", hostname="desk", platform~, encoders=[
      VP9,
      AV1,
    ]),
    displays~,
    primary=1,
    permissions~,
    address~,
    idle_minutes?,
  )
}

///|
fn viewer_config(
  password~ : String = "s3cret",
  peer_id~ : String = "123456789",
  my_id~ : String = "987654321",
  my_name~ : String = "Tester",
  session_id~ : UInt64 = 42,
  version~ : String = "1.3.8",
  platform~ : String = "Mac OS",
  toggles~ : Array[@session.Toggle] = [],
  acknowledge_video~ : Bool = false,
  quality~ : @session.Quality = Balanced,
  fps? : Int32,
) -> @session.Config {
  @session.Config(
    peer_id~,
    my_id~,
    my_name~,
    platform~,
    session_id~,
    version~,
    password~,
    decoders=[VP9, AV1],
    toggles~,
    acknowledge_video~,
    quality~,
    fps?,
  )
}

///|
/// A viewer and a host with nothing but this test between them.
priv struct Pair {
  host : @hosting.Host
  viewer : @session.Viewer
  mut now : Int64
  mut seen : Array[@session.Event]
  mut events : Array[@hosting.Event]
}

///|
/// Everything up to the first pause.
fn connect(
  access~ : @hosting.Access,
  quality~ : @hosting.QualityControl = QualityControl(now=START),
  now~ : Int64 = START,
  host~ : @hosting.Config = host_config(),
  viewer : @session.Config,
) -> Pair raise {
  let pair = {
    host: @hosting.Host(host, access~, quality~, now~),
    viewer: @session.Viewer(viewer),
    now,
    seen: [],
    events: [],
  }
  pair.run()
  pair
}

///|
/// Carries messages both ways until neither side has any.
fn Pair::run(self : Pair) -> Unit raise {
  while true {
    let to_viewer = self.host.take_outgoing()
    for message in to_viewer {
      self.seen.append(self.viewer.receive(message))
    }
    let to_host = self.viewer.take_outgoing()
    for message in to_host {
      self.events.append(self.host.receive(message, now=self.now))
    }
    if to_viewer.is_empty() && to_host.is_empty() {
      break
    }
  }
}

///|
fn Pair::did(self : Pair, events : Array[@hosting.Event]) -> Unit raise {
  self.events.append(events)
  self.run()
}

///|
fn Pair::wait(self : Pair, seconds : Int32) -> Unit raise {
  for _ in 0..<seconds {
    self.now += SECOND
    self.did(self.host.tick(now=self.now))
  }
}

///|
/// What the host did since the last call.
fn Pair::host_did(self : Pair) -> Array[@hosting.Event] {
  let events = self.events
  self.events = []
  events
}

///|
fn Pair::viewer_saw(self : Pair) -> Array[@session.Event] {
  let seen = self.seen
  self.seen = []
  seen
}

///|
fn Pair::clear(self : Pair) -> Unit {
  self.host_did() |> ignore
  self.viewer_saw() |> ignore
}

///|
fn logged_in(
  viewer~ : @session.Config = viewer_config(),
  host~ : @hosting.Config = host_config(),
  quality~ : @hosting.QualityControl = QualityControl(now=START),
) -> Pair raise {
  let pair = connect(access=access(), quality~, host~, viewer)
  assert_true(pair.viewer.is_logged_in())
  assert_true(pair.host.is_logged_in())
  pair.clear()
  pair
}

///|
/// Straight to the host, whatever a real viewer would do.
fn Pair::force(
  self : Pair,
  union : @proto.Message_Union,
) -> Array[@hosting.Event] raise {
  self.host.receive(@proto.encode(@proto.Message(union~)), now=self.now)
}

///|
fn Pair::force_misc(
  self : Pair,
  union : @proto.Misc_Union,
) -> Array[@hosting.Event] raise {
  self.force(Misc(@proto.Misc(union~)))
}

///|
fn sent(host : @hosting.Host) -> Array[@proto.Message_Union] raise {
  host
  .take_outgoing()
  .map(bytes => (@proto.decode(bytes) : @proto.Message).union)
}

///|
fn errors(host : @hosting.Host) -> Array[String] raise {
  sent(host).filter_map(union => {
    match union {
      LoginResponse({ union: Error(reason), .. }) => Some(reason)
      _ => None
    }
  })
}

///|
test "the hash of a password, as Python's hashlib has it" {
  assert_eq(
    @hex.encode(@hosting.hash_password("s3cret", salt="salt01")),
    "5345f58fc6a0734658ec6a27cc951d770fb048bee3e70dc5849f8bd8dbbf1250",
  )
  assert_eq(
    @hex.encode(@hosting.hash_password("pässwörd✓", salt="salt01")),
    "7f118142ebbe13325cc13ac2e968695d19ae55050787b4154744d7a5c4bb8a61",
  )
}

///|
/// The proof of "s3cret" for this salt and challenge, also from hashlib.
fn login_request(
  proof~ : String = "6cabcbb3420b810cb30f10c370e079a8aa3edbcdeccdf0ec3c5a6db35b555c45",
) -> @proto.LoginRequest raise {
  let request : @proto.LoginRequest = Default::default()
  request.username = "123456789"
  request.my_id = "987654321"
  request.my_name = "Tester"
  request.version = "1.5.5"
  request.password = @hex.decode(proof)
  request
}

///|
/// A host that heard nothing yet.
fn alone(
  access~ : @hosting.Access,
  host~ : @hosting.Config = host_config(),
  now~ : Int64 = START,
) -> @hosting.Host raise {
  let host = @hosting.Host(
    host,
    access~,
    quality=QualityControl(now=START),
    now~,
  )
  guard sent(host) is [Hash({ salt: "salt01", challenge: "9999999999999999", })] else {
    fail("no hash")
  }
  host
}

///|
fn receive(
  host : @hosting.Host,
  union : @proto.Message_Union,
  now~ : Int64 = START,
) -> Array[@hosting.Event] raise {
  host.receive(@proto.encode(@proto.Message(union~)), now~)
}

///|
test "a login with bytes computed elsewhere" {
  let host = alone(access=access())
  let events = receive(host, LoginRequest(login_request()))
  assert_true(host.is_logged_in())
  debug_inspect(
    events,
    content=(
      #|[
      #|  LoggedIn(
      #|    {
      #|      id: "987654321",
      #|      name: "Tester",
      #|      platform: "",
      #|      version: "1.5.5",
      #|      address: "192.168.1.20",
      #|    },
      #|  ),
      #|  Capture([1]),
      #|  KeyFrameNeeded([1]),
      #|  DecodingChanged,
      #|  Streams(
      #|    {
      #|      cursor: true,
      #|      cursor_position: false,
      #|      focus: false,
      #|      clipboard: true,
      #|      audio: true,
      #|    },
      #|  ),
      #|]
    ),
  )
}

///|
test "what a viewer sees of a login" {
  let pair = connect(access=access(), viewer_config())
  debug_inspect(
    pair.host_did(),
    content=(
      #|[
      #|  LoggedIn(
      #|    {
      #|      id: "987654321",
      #|      name: "Tester",
      #|      platform: "Mac OS",
      #|      version: "1.3.8",
      #|      address: "192.168.1.20",
      #|    },
      #|  ),
      #|  Capture([1]),
      #|  KeyFrameNeeded([1]),
      #|  DecodingChanged,
      #|  Streams(
      #|    {
      #|      cursor: true,
      #|      cursor_position: false,
      #|      focus: false,
      #|      clipboard: true,
      #|      audio: true,
      #|    },
      #|  ),
      #|]
    ),
  )
  debug_inspect(
    pair.viewer_saw(),
    content=(
      #|[
      #|  LoggedIn(
      #|    {
      #|      username: "ann",
      #|      hostname: "desk",
      #|      platform: "Linux",
      #|      version: "1.3.8",
      #|      displays: [
      #|        {
      #|          x: 0,
      #|          y: 0,
      #|          width: 1920,
      #|          height: 1080,
      #|          name: "screen 0",
      #|          online: true,
      #|          cursor_embedded: false,
      #|          scale: 1,
      #|        },
      #|        {
      #|          x: 1920,
      #|          y: 0,
      #|          width: 1280,
      #|          height: 720,
      #|          name: "screen 1920",
      #|          online: true,
      #|          cursor_embedded: false,
      #|          scale: 1,
      #|        },
      #|        {
      #|          x: 3200,
      #|          y: 0,
      #|          width: 800,
      #|          height: 600,
      #|          name: "screen 3200",
      #|          online: true,
      #|          cursor_embedded: false,
      #|          scale: 1,
      #|        },
      #|      ],
      #|      current_display: 1,
      #|      windows_sessions: [],
      #|      current_windows_session: 0,
      #|    },
      #|  ),
      #|  PermissionChanged(PrivacyMode, false),
      #|]
    ),
  )
}

///|
test "a wrong password, then none, then the right one" {
  let pair = connect(access=access(), viewer_config(password="guess"))
  assert_true(
    pair.host_did()
    is [LoginRefused("Wrong Password"), ApprovalNeeded({ name: "Tester", .. })],
  )
  assert_true(pair.viewer_saw() is [PasswordNeeded(wrong=true)])
  pair.viewer.login("")
  pair.run()
  // The host asked already, and says nothing.
  assert_true(pair.host_did() is [] && pair.viewer_saw() is [])
  pair.viewer.login("s3cret")
  pair.run()
  assert_true(pair.host_did() is [LoggedIn(_), ..])
  assert_true(pair.viewer_saw() is [LoggedIn(_), ..])
}

///|
test "each connection has its own challenge" {
  let mut calls = 0
  let access = @hosting.Access(id="1", salt="s", random=n => {
    calls += 1
    Bytes::makei(n, i => (i * calls).to_byte())
  })
  let challenges = []
  for _ in 0..<2 {
    let host = @hosting.Host(
      host_config(),
      access~,
      quality=QualityControl(now=0),
      now=0,
    )
    guard sent(host) is [Hash(hash)] else { fail("no hash") }
    challenges.push(hash.challenge)
  }
  assert_eq(challenges, ["23456789abcdefgh", "2468acegiknqsuwy"])
}

///|
test "someone at the machine accepts" {
  for approval in [@hosting.Click, Both] {
    let access = access(permanent="", approval~)
    let pair = connect(access~, viewer_config(password=""))
    assert_true(pair.host_did() is [ApprovalNeeded({ id: "987654321", .. })])
    assert_true(
      pair.viewer_saw() is [PasswordNeeded(wrong=false), WaitingForApproval],
    )
    pair.did(pair.host.accept(now=pair.now))
    assert_true(pair.host_did() is [LoggedIn(_), Capture([1]), ..])
    assert_true(pair.viewer_saw() is [LoggedIn(_), ..])
  }
}

///|
test "with clicks only a password does not help" {
  let access = access(approval=Click)
  let pair = connect(access~, viewer_config())
  assert_true(pair.host_did() is [ApprovalNeeded(_)])
  assert_true(pair.viewer_saw() is [WaitingForApproval])
  assert_false(pair.host.is_logged_in())
}

///|
test "someone at the machine declines" {
  let pair = connect(access=access(), viewer_config(password=""))
  pair.clear()
  pair.did(pair.host.close())
  assert_true(pair.host_did() is [Closed("Closed manually by the peer")])
  assert_true(pair.viewer_saw() is [Closed("Closed manually by the peer")])
  assert_true(pair.host.close() is [])
}

///|
test "accepting takes a caller, and more than passwords" {
  let not_wanted = (host : @hosting.Host) => {
    try {
      host.accept(now=START) |> ignore
      false
    } catch {
      NotWanted => true
      _ => false
    }
  }
  // Nobody asked yet.
  assert_true(not_wanted(alone(access=access())))
  let pair = connect(
    access=access(approval=Password),
    viewer_config(password=""),
  )
  assert_true(pair.host_did() is [])
  assert_true(not_wanted(pair.host))
  let pair = logged_in()
  assert_true(not_wanted(pair.host))
  pair.host.close() |> ignore
  assert_true(not_wanted(pair.host))
}

///|
test "old viewers are not told to wait for approval" {
  let host = alone(access=access(approval=Click))
  let request = login_request()
  request.version = "1.1.9"
  assert_true(receive(host, LoginRequest(request)) is [ApprovalNeeded(_)])
  assert_eq(errors(host), [])
}

///|
test "a temporary password is good for one login" {
  let access = access(permanent="")
  access.set_temporary_password("abc234")
  let first = connect(access~, viewer_config(password="abc234"))
  assert_true(
    first.host_did() is [TemporaryPasswordSpent, LoggedIn(_), Capture(_), ..],
  )
  assert_false(access.has_temporary_password())
  let config = viewer_config(password="abc234", session_id=43)
  let second = connect(access~, config)
  assert_false(second.host.is_logged_in())
  // With no password left, only approval remains.
  assert_true(second.host_did() is [ApprovalNeeded(_)])
  // The next one does not help those with the last.
  access.set_temporary_password("def567")
  let third = connect(access~, config)
  assert_true(third.viewer_saw() is [PasswordNeeded(wrong=true)])
}

///|
test "both passwords work side by side" {
  let access = access()
  access.set_temporary_password("abc234")
  let permanent = connect(access~, viewer_config())
  assert_true(permanent.host.is_logged_in())
  // One-time means gone once somebody is in.
  assert_true(permanent.host_did() is [TemporaryPasswordSpent, LoggedIn(_), ..])
  access.set_temporary_password("abc234")
  assert_true(
    connect(access~, viewer_config(password="abc234")).host.is_logged_in(),
  )
}

///|
test "ten wrong passwords in a row spend the temporary one" {
  let access = access()
  access.set_temporary_password("abc234")
  let mut spent = 0
  let mut now = START
  for i in 1..<=10 {
    now += 60 * SECOND
    let host = alone(access~, now~)
    let events = receive(
      host,
      LoginRequest(login_request(proof="00".repeat(32))),
      now~,
    )
    if events.any(event => event is TemporaryPasswordSpent) {
      spent = i
    }
  }
  assert_eq(spent, 10)
  assert_false(access.has_temporary_password())
}

///|
test "a dropped connection comes back with its temporary password" {
  let access = access(permanent="")
  let config = viewer_config(password="abc234")
  let begin = (now : Int64) => {
    access.set_temporary_password("abc234")
    let pair = connect(access~, config, now~)
    assert_true(pair.host.is_logged_in())
    access.set_temporary_password("other2")
    pair
  }
  let back = (now : Int64, session_id : UInt64) => {
    let config = viewer_config(password="abc234", session_id~)
    connect(access~, config, now~).host.is_logged_in()
  }
  let pair = begin(START)
  pair.wait(100)
  assert_true(back(pair.now + 29 * SECOND, 42))
  assert_false(back(pair.now + 29 * SECOND, 41))
  assert_false(back(pair.now + 60 * SECOND, 42))
  // Not after somebody ended it.
  let pair = begin(START + 1000 * SECOND)
  pair.host.close() |> ignore
  assert_false(back(pair.now, 42))
  let pair = begin(START + 2000 * SECOND)
  pair.viewer.close()
  pair.run()
  assert_true(pair.host_did() is [.., Closed("Peer close")])
  assert_false(back(pair.now, 42))
}

///|
fn with_codes() -> @hosting.Access raise {
  let access = access()
  access.set_second_factor(Some(b"12345678901234567890"))
  access
}

///|
/// From RFC 6238 for `START`.
const CODE : String = "279037"

///|
test "a second factor" {
  let access = with_codes()
  let pair = connect(access~, viewer_config())
  assert_true(pair.viewer_saw() is [TwoFactorNeeded(wrong=false)])
  assert_true(pair.host_did() is [])
  pair.viewer.submit_2fa("000000")
  pair.run()
  assert_true(pair.viewer_saw() is [TwoFactorNeeded(wrong=true)])
  assert_true(pair.host_did() is [LoginRefused("Wrong 2FA Code")])
  assert_false(pair.host.is_logged_in())
  pair.viewer.submit_2fa(CODE)
  pair.run()
  assert_true(pair.host.is_logged_in())
  // Someone who saw the code cannot use it, with the password or not.
  let other = connect(access~, viewer_config(session_id=43))
  other.viewer.submit_2fa(CODE)
  other.run()
  assert_false(other.host.is_logged_in())
  assert_true(other.viewer_saw() is [_, TwoFactorNeeded(wrong=true)])
}

///|
test "a code does not help without the password" {
  let access = with_codes()
  let pair = connect(access~, viewer_config(password="guess"))
  pair.clear()
  let code : @proto.Message_Union = Auth_2Fa(@proto.Auth2FA(CODE, b"", false))
  assert_true(pair.force(code) is [])
  // Nor after a right one was followed by a wrong one.
  pair.viewer.login("s3cret")
  pair.run()
  assert_true(pair.viewer_saw() is [TwoFactorNeeded(wrong=false)])
  pair.viewer.login("guess")
  pair.run()
  pair.clear()
  assert_true(pair.force(code) is [])
  assert_false(pair.host.is_logged_in())
}

///|
test "no code for a session that just dropped, nor when accepted" {
  let access = with_codes()
  let pair = connect(access~, viewer_config())
  pair.viewer.submit_2fa(CODE)
  pair.run()
  let back = (password : String, session_id : UInt64, now : Int64) => {
    let config = viewer_config(password~, session_id~)
    connect(access~, config, now~).host.is_logged_in()
  }
  assert_false(back("guess", 42, pair.now))
  assert_false(back("s3cret", 43, pair.now))
  assert_true(back("s3cret", 42, pair.now + 29 * SECOND))
  assert_false(back("s3cret", 42, pair.now + 60 * SECOND))
  let pair = connect(access~, viewer_config(password=""))
  pair.did(pair.host.accept(now=pair.now))
  assert_true(pair.host.is_logged_in())
}

///|
test "a session without a number needs a code each time" {
  let access = with_codes()
  let config = viewer_config(session_id=0)
  let pair = connect(access~, config)
  pair.viewer.submit_2fa(CODE)
  pair.run()
  assert_true(pair.host.is_logged_in())
  assert_false(connect(access~, config).host.is_logged_in())
}

///|
test "guessing codes ends like guessing passwords" {
  let access = with_codes()
  let pair = connect(access~, viewer_config())
  for _ in 0..<7 {
    pair.viewer.submit_2fa("000000")
    pair.run()
  }
  pair.clear()
  pair.viewer.submit_2fa(CODE)
  pair.run()
  assert_true(pair.host_did() is [LoginRefused("Please try 1 minute later")])
  assert_true(
    pair.viewer_saw() is [LoginFailed("Please try 1 minute later", closed=true)],
  )
  // Passwords have their own count.
  let other = connect(access~, viewer_config())
  assert_true(other.viewer_saw() is [TwoFactorNeeded(wrong=false)])
}

///|
test "too many wrong passwords from one address, over all its connections" {
  let access = access()
  let attempt = (password : String, address : String, now : Int64) => {
    let host = host_config(address~)
    connect(access~, host~, viewer_config(password~), now~).viewer_saw()
  }
  for _ in 0..<7 {
    assert_true(
      attempt("guess", "10.0.0.1", START) is [PasswordNeeded(wrong=true)],
    )
  }
  // Now even the right one is not looked at.
  assert_true(
    attempt("s3cret", "10.0.0.1", START)
    is [LoginFailed("Please try 1 minute later", closed=true)],
  )
  assert_true(attempt("s3cret", "10.0.0.2", START) is [LoggedIn(_), ..])
  assert_true(
    attempt("s3cret", "10.0.0.1", START + 60 * SECOND) is [LoggedIn(_), ..],
  )
}

///|
test "logins that are turned away for good" {
  let refused = (change : (@proto.LoginRequest) -> Unit, reason : String) => {
    let host = alone(access=access())
    let request = login_request()
    change(request)
    guard receive(host, LoginRequest(request))
      is [LoginRefused(told), Closed(why)] else {
      fail("not refused: \{reason}")
    }
    assert_eq((told, why), (reason, reason))
    assert_eq(errors(host), [reason])
    assert_true(host.is_closed())
    assert_true(receive(host, LoginRequest(login_request())) is [])
  }
  refused(request => request.username = "111222333", "Offline")
  refused(request => request.username = "", "Offline")
  refused(
    request => request.union = FileTransfer(@proto.FileTransfer("/", true)),
    "No permission of file transfer",
  )
  refused(
    request => {
      request.union = PortForward(@proto.PortForward("localhost", 22, false))
    },
    "No permission of IP tunneling",
  )
  refused(
    request => request.union = ViewCamera(@proto.ViewCamera()),
    "No permission of viewing camera",
  )
  refused(
    request => request.union = Terminal(@proto.Terminal("")),
    "No permission of terminal",
  )
}

///|
test "a login to an address reaches whoever is there" {
  for peer_id in ["192.168.1.9", "192.168.1.9:21118", "desk.example.com:21118"] {
    let pair = connect(access=access(), viewer_config(peer_id~))
    assert_true(pair.host.is_logged_in())
  }
}

///|
test "nobody else steps in while someone decides" {
  let access = access()
  let pair = connect(access~, viewer_config(password=""))
  pair.clear()
  let request = login_request()
  request.my_name = "Your boss"
  assert_true(
    pair.force(LoginRequest(request))
    is [LoginRefused("Connection not allowed"), Closed(_)],
  )
}

///|
test "a machine without displays" {
  let host = host_config(displays=[])
  let pair = connect(access=access(), host~, viewer_config())
  assert_true(
    pair.host_did() is [LoginRefused("No displays"), Closed("No displays")],
  )
  // They may turn up while the viewer looks for its password.
  let pair = connect(access=access(), host~, viewer_config(password=""))
  pair.clear()
  pair.did(pair.host.set_displays([display(0, 640, 480)]))
  assert_true(pair.host_did() is [] && pair.viewer_saw() is [])
  pair.viewer.login("s3cret")
  pair.run()
  assert_true(
    pair.viewer_saw()
    is [
      LoggedIn({ displays: [{ width: 640, .. }], current_display: 0, .. }),
      ..,
    ],
  )
}

///|
test "a login that takes too long" {
  let pair = connect(access=access(), viewer_config(password="guess"))
  pair.clear()
  // The viewer answers probes all along.
  pair.wait(179)
  assert_true(pair.host_did() is [])
  pair.wait(1)
  assert_true(pair.host_did() is [Closed("Timeout")])
  assert_true(pair.host.is_closed())
  // One that is in may stay.
  let pair = logged_in()
  pair.wait(1000)
  assert_true(pair.host.is_logged_in())
}

///|
test "a viewer that is gone" {
  let pair = logged_in()
  pair.wait(5)
  for i in 1L..<30 {
    assert_true(pair.host.tick(now=pair.now + i * SECOND) is [])
  }
  assert_true(pair.host.tick(now=pair.now + 30 * SECOND) is [Closed("Timeout")])
  assert_true(pair.host.tick(now=pair.now + 31 * SECOND) is [])
}

///|
test "a viewer that does nothing" {
  let pair = logged_in(host=host_config(idle_minutes=2))
  pair.wait(100)
  pair.viewer.send(@proto.Message(union=MouseEvent(MouseEvent(0, 5, 5, []))))
  pair.run()
  pair.wait(120)
  assert_true(pair.host_did() is [Mouse(_)])
  pair.wait(1)
  assert_true(
    pair.host_did()
    is [ReleaseInput, Closed("Connection failed due to inactivity")],
  )
  assert_true(
    pair.viewer_saw() is [.., Closed("Connection failed due to inactivity")],
  )
}
