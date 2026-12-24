///|
fn config(password~ : String = "") -> @session.Config {
  @session.Config(
    peer_id="123456789",
    my_id="987654321",
    my_name="Tester",
    platform="Mac OS",
    session_id=42,
    password~,
  )
}

///|
fn viewer(password~ : String = "") -> @session.Viewer raise {
  @session.Viewer(config(password~))
}

///|
fn receive(
  viewer : @session.Viewer,
  union : @proto.Message_Union,
) -> Array[@session.Event] raise {
  viewer.receive(@proto.encode(@proto.Message(union~)))
}

///|
fn receive_misc(
  viewer : @session.Viewer,
  union : @proto.Misc_Union,
) -> Array[@session.Event] raise {
  receive(viewer, Misc(@proto.Misc(union~)))
}

///|
let hash : @proto.Message_Union = Hash(@proto.Hash("salt01", "abc123"))

///|
fn refuse(reason : String) -> @proto.Message_Union {
  LoginResponse(@proto.LoginResponse(false, false, b"", union=Error(reason)))
}

///|
fn accept(peer : @proto.PeerInfo) -> @proto.Message_Union {
  LoginResponse(@proto.LoginResponse(false, false, b"", union=PeerInfo(peer)))
}

///|
fn display(x : Int32, width : Int32, height : Int32) -> @proto.DisplayInfo {
  @proto.DisplayInfo(x, 0, width, height, "", true, false, 1)
}

///|
fn peer(version~ : String = "1.5.5") -> @proto.PeerInfo {
  let peer : @proto.PeerInfo = Default::default()
  peer.username = "ann"
  peer.hostname = "desk"
  peer.platform = "Windows"
  peer.version = version
  peer.displays = [display(0, 1920, 1080), display(1920, 1280, 720)]
  peer.current_display = 1
  peer
}

///|
fn logged_in(
  config~ : @session.Config = config(password="secret"),
  version~ : String = "1.5.5",
) -> @session.Viewer raise {
  let viewer = @session.Viewer(config)
  receive(viewer, hash) |> ignore
  receive(viewer, accept(peer(version~))) |> ignore
  viewer.take_outgoing() |> ignore
  viewer
}

///|
fn sent(viewer : @session.Viewer) -> Array[@proto.Message_Union] raise {
  viewer
  .take_outgoing()
  .map(bytes => (@proto.decode(bytes) : @proto.Message).union)
}

///|
fn sent_misc(viewer : @session.Viewer) -> Array[@proto.Misc_Union] raise {
  sent(viewer).map(union => {
    guard union is Misc(misc) else { fail("not a misc message") }
    misc.union
  })
}

///|
fn sent_login(viewer : @session.Viewer) -> @proto.LoginRequest raise {
  guard sent(viewer) is [LoginRequest(request)] else {
    fail("expected one login request")
  }
  request
}

///|
fn sent_option(viewer : @session.Viewer) -> @proto.OptionMessage raise {
  guard sent_misc(viewer) is [Option(option)] else {
    fail("expected one option")
  }
  option
}

///|
/// The error an action raises.
fn error_of(f : () -> Unit raise @session.SessionError) -> String {
  try {
    f()
    "none"
  } catch {
    error => @debug.to_string(error)
  }
}

///|
/// Hashes made with Python's hashlib.
const SECRET : String = "dc87b51513503dbc68f6f7753306758c06fc53883b4864ee6dad7ffd335dff94"

///|
test "login with a known password" {
  let viewer = viewer(password="secret")
  assert_eq(viewer.take_outgoing().length(), 0)
  assert_true(receive(viewer, hash) is [])
  let request = sent_login(viewer)
  assert_eq(@hex.encode(request.password), SECRET)
  assert_eq(request.username, "123456789")
  assert_eq(request.my_id, "987654321")
  assert_eq(request.my_name, "Tester")
  assert_eq(request.my_platform, "Mac OS")
  assert_eq(request.version, "1.3.8")
  assert_eq(request.session_id, 42)
  assert_false(request.video_ack_required)
  assert_true(request.union is NotSet)
  assert_false(viewer.is_logged_in())
  guard receive(viewer, accept(peer())) is [LoggedIn(peer)] else {
    fail("not logged in")
  }
  assert_true(viewer.is_logged_in())
  debug_inspect(
    peer,
    content=(
      #|{
      #|  username: "ann",
      #|  hostname: "desk",
      #|  platform: "Windows",
      #|  version: "1.5.5",
      #|  displays: [
      #|    {
      #|      x: 0,
      #|      y: 0,
      #|      width: 1920,
      #|      height: 1080,
      #|      name: "",
      #|      online: true,
      #|      cursor_embedded: false,
      #|      scale: 1,
      #|    },
      #|    {
      #|      x: 1920,
      #|      y: 0,
      #|      width: 1280,
      #|      height: 720,
      #|      name: "",
      #|      online: true,
      #|      cursor_embedded: false,
      #|      scale: 1,
      #|    },
      #|  ],
      #|  current_display: 1,
      #|  windows_sessions: [],
      #|  current_windows_session: 0,
      #|}
    ),
  )
}

///|
test "password hash with other characters" {
  let viewer = viewer(password="pässwörd 桌面")
  receive(viewer, Hash(@proto.Hash("s4lt", "chal99"))) |> ignore
  assert_eq(
    @hex.encode(sent_login(viewer).password),
    "fcbdfea4a7e5fc5491f98b01e04f088f8339bf5d6dc6e719df5299ecbc14796e",
  )
}

///|
test "no password: ask, while the host may accept" {
  let viewer = viewer()
  assert_true(receive(viewer, hash) is [PasswordNeeded(wrong=false)])
  assert_eq(sent_login(viewer).password, b"")
  // Someone at the host accepts before the password is typed.
  assert_true(receive(viewer, accept(peer())) is [LoggedIn(_)])
  debug_inspect(error_of(() => viewer.login("secret")), content="\"NotWanted\"")
}

///|
test "wrong password, then the right one" {
  let viewer = viewer(password="wrong")
  receive(viewer, hash) |> ignore
  assert_eq(
    @hex.encode(sent_login(viewer).password),
    "615ca37c412e6275227e3fb5bc5bfa923c71e6faeccabce8babc55e410740afc",
  )
  assert_true(
    receive(viewer, refuse("Wrong Password")) is [PasswordNeeded(wrong=true)],
  )
  assert_eq(viewer.take_outgoing().length(), 0)
  viewer.login("secret")
  assert_eq(@hex.encode(sent_login(viewer).password), SECRET)
  assert_true(receive(viewer, accept(peer())) is [LoggedIn(_)])
}

///|
test "password given before the host's salt" {
  let viewer = viewer()
  viewer.login("secret")
  assert_eq(viewer.take_outgoing().length(), 0)
  assert_true(receive(viewer, hash) is [])
  assert_eq(@hex.encode(sent_login(viewer).password), SECRET)
}

///|
test "approval instead of a password" {
  let viewer = viewer(password="secret")
  receive(viewer, hash) |> ignore
  viewer.take_outgoing() |> ignore
  assert_true(
    receive(viewer, refuse("No Password Access")) is [WaitingForApproval],
  )
  viewer.login("")
  assert_eq(sent_login(viewer).password, b"")
  assert_true(
    receive(viewer, refuse("Empty Password")) is [PasswordNeeded(wrong=false)],
  )
  assert_true(receive(viewer, accept(peer())) is [LoggedIn(_)])
}

///|
test "second factor" {
  let viewer = viewer(password="secret")
  debug_inspect(
    error_of(() => viewer.submit_2fa("123456")),
    content="\"NotWanted\"",
  )
  receive(viewer, hash) |> ignore
  viewer.take_outgoing() |> ignore
  assert_true(
    receive(viewer, refuse("2FA Required")) is [TwoFactorNeeded(wrong=false)],
  )
  viewer.submit_2fa("000000")
  assert_true(sent(viewer) is [Auth_2Fa({ code: "000000", .. })])
  assert_true(
    receive(viewer, refuse("Wrong 2FA Code")) is [TwoFactorNeeded(wrong=true)],
  )
  viewer.submit_2fa("123456")
  assert_true(
    sent(viewer) is [Auth_2Fa({ code: "123456", trust_this_device: false, .. })],
  )
  assert_true(receive(viewer, accept(peer())) is [LoggedIn(_)])
  debug_inspect(
    error_of(() => viewer.submit_2fa("123456")),
    content="\"NotWanted\"",
  )
}

///|
test "logins the host refuses" {
  let viewer = viewer()
  // A blocked address is told so before anything else.
  assert_true(
    receive(viewer, refuse("Your ip is blocked by the peer"))
    is [LoginFailed("Your ip is blocked by the peer", closed=true)],
  )
  assert_true(viewer.is_closed())
  assert_true(receive(viewer, hash) is [])
  assert_eq(viewer.take_outgoing().length(), 0)
  debug_inspect(error_of(() => viewer.login("x")), content="\"Closed\"")
  let viewer = @session.Viewer(config(password="secret"))
  receive(viewer, hash) |> ignore
  assert_true(
    receive(viewer, refuse("Wayland login screen is not supported"))
    is [LoginFailed(_, closed=false)],
  )
  assert_false(viewer.is_closed())
}

///|
test "unexpected order" {
  let viewer = viewer(password="secret")
  // Nothing but the login counts before it.
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(b"x", true, 0),
  ])
  let video : @proto.Message_Union = VideoFrame(
    @proto.VideoFrame(0, union=Vp9S(frames)),
  )
  assert_true(receive(viewer, video) is [])
  assert_true(receive(viewer, CursorId(1)) is [])
  assert_true(receive(viewer, PeerInfo(peer())) is [])
  assert_eq(viewer.displays().length(), 0)
  let unasked = try {
    receive(viewer, accept(peer())) |> ignore
    false
  } catch {
    @session.SessionError::Unexpected => true
    _ => false
  }
  assert_true(unasked)
  assert_false(viewer.is_logged_in())
  // The host cannot collect hashes with challenges of its choice.
  receive(viewer, hash) |> ignore
  assert_eq(viewer.take_outgoing().length(), 1)
  assert_true(receive(viewer, Hash(@proto.Hash("a", "b"))) is [])
  assert_eq(viewer.take_outgoing().length(), 0)
  receive(viewer, accept(peer())) |> ignore
  assert_true(receive(viewer, hash) is [])
  assert_true(receive(viewer, refuse("Wrong Password")) is [])
  assert_true(receive(viewer, accept(peer())) is [])
  assert_true(viewer.is_logged_in())
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
test "nothing is sent before the login" {
  let viewer = viewer()
  let message = @proto.Message(union=CursorId(1))
  let refused = [
    error_of(() => viewer.send(message)),
    error_of(() => viewer.switch_display(0)),
    error_of(() => viewer.capture_displays([0])),
    error_of(() => viewer.refresh_video(0)),
    error_of(() => viewer.select_windows_session(1)),
  ]
  assert_eq(refused, Array::make(5, "NotLoggedIn"))
  viewer.set_quality(Best)
  viewer.set_fps(60)
  viewer.set_toggle(DisableAudio, true)
  viewer.video_received()
  viewer.adjust_fps([{ display: 0, fps: Some(1), queued: 9, }], direct=true)
  assert_eq(viewer.take_outgoing().length(), 0)
  // The settings go with the login instead.
  receive(viewer, hash) |> ignore
  guard sent_login(viewer).option is Some(option) else { fail("no options") }
  assert_true(option.image_quality is Best)
  assert_eq(option.custom_fps, 60)
  assert_true(option.disable_audio is Yes)
  assert_true(option.disable_clipboard is NotSet)
}

///|
test "options in the login" {
  let request = config => {
    let viewer = @session.Viewer(config)
    receive(viewer, hash) |> ignore
    sent_login(viewer)
  }
  let plain = request(config(password="secret")).option.unwrap()
  assert_true(plain.image_quality is NotSet)
  assert_eq(plain.custom_image_quality, 0)
  assert_eq(plain.custom_fps, 0)
  assert_true(plain.enable_file_transfer is NotSet)
  let decoding = plain.supported_decoding.unwrap()
  assert_eq((decoding.ability_vp8, decoding.ability_vp9), (0, 1))
  assert_eq((decoding.ability_h264, decoding.ability_h265), (0, 0))
  assert_true(decoding.prefer is Auto)
  let request = request({
    ..config(password="secret"),
    decoders: [VP8, VP9, AV1],
    i444: true,
    prefer: Some(AV1),
    quality: Custom(80),
    toggles: [ViewOnly, LockAfterSessionEnd],
    acknowledge_video: true,
  })
  assert_true(request.video_ack_required)
  let option = request.option.unwrap()
  assert_true(option.image_quality is NotSet)
  assert_eq(option.custom_image_quality, 80 << 8)
  assert_true(option.disable_keyboard is Yes)
  assert_true(option.disable_clipboard is Yes)
  assert_true(option.show_remote_cursor is Yes)
  assert_true(option.lock_after_session_end is NotSet)
  let decoding = option.supported_decoding.unwrap()
  assert_eq(
    (decoding.ability_vp8, decoding.ability_vp9, decoding.ability_av1),
    (1, 1, 1),
  )
  assert_eq((decoding.ability_h264, decoding.ability_h265), (0, 0))
  assert_true(decoding.prefer is AV1)
  let i444 = decoding.i444.unwrap()
  assert_true(i444.vp9 && i444.av1 && !i444.vp8 && !i444.h264 && !i444.h265)
}

///|
test "bad options" {
  let bad = [
    error_of(() => @session.Viewer({ ..config(), fps: Some(200), }) |> ignore),
    error_of(() => {
      @session.Viewer({ ..config(), quality: Custom(0), }) |> ignore
    }),
  ]
  let viewer = logged_in()
  bad.push(error_of(() => viewer.set_fps(4)))
  bad.push(error_of(() => viewer.set_quality(Custom(4096))))
  bad.push(error_of(() => viewer.switch_display(2)))
  bad.push(error_of(() => viewer.refresh_video(-1)))
  bad.push(error_of(() => viewer.capture_displays([0, 2])))
  bad.push(error_of(() => viewer.capture_displays([])))
  assert_eq(viewer.take_outgoing().length(), 0)
  debug_inspect(
    bad,
    content=(
      #|[
      #|  "BadOption(\"fps 200\")",
      #|  "BadOption(\"quality 0\")",
      #|  "BadOption(\"fps 4\")",
      #|  "BadOption(\"quality 4096\")",
      #|  "NoSuchDisplay(2)",
      #|  "NoSuchDisplay(-1)",
      #|  "NoSuchDisplay(2)",
      #|  "BadOption(\"no displays\")",
      #|]
    ),
  )
}

///|
test "video" {
  let viewer = logged_in(config={
    ..config(password="secret"),
    acknowledge_video: true,
  })
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(b"key", true, 0),
    @proto.EncodedVideoFrame(b"delta", false, 16),
  ])
  guard receive(viewer, VideoFrame(@proto.VideoFrame(1, union=Vp9S(frames))))
    is [Video({ display: 1, codec: VP9, frames: [first, second], })] else {
    fail("no video")
  }
  assert_eq((first.data, first.key, first.pts), (b"key", true, 0L))
  assert_eq((second.data, second.key, second.pts), (b"delta", false, 16L))
  viewer.video_received()
  assert_true(sent_misc(viewer) is [VideoReceived(true)])
  let video = (display, union) => {
    receive(viewer, VideoFrame(@proto.VideoFrame(display, union~)))
  }
  assert_true(video(0, Av1S(frames)) is [Video({ codec: AV1, .. })])
  assert_true(video(0, Vp8S(frames)) is [Video({ codec: VP8, .. })])
  // Displays that do not exist, empty messages and other formats.
  assert_true(video(2, Vp9S(frames)) is [])
  assert_true(video(-1, Vp9S(frames)) is [])
  assert_true(video(0, Vp9S(@proto.EncodedVideoFrames([]))) is [])
  assert_true(video(0, NotSet) is [])
  assert_true(video(0, H264S(frames)) is [UnsupportedVideo("H.264")])
  assert_true(video(0, H265S(frames)) is [])
  // Without the option nothing is acknowledged.
  let viewer = logged_in()
  viewer.video_received()
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
test "cursors" {
  let viewer = logged_in()
  let cursor = (hotx, hoty, width, height, size) => {
    let colors = Bytes::make(size, b'z')
    let data = @proto.CursorData::CursorData(
      7, hotx, hoty, width, height, colors,
    )
    receive(viewer, CursorData(data))
  }
  guard cursor(3, 4, 32, 16, 100)
    is [
      CursorShape(
        { id: 7, hot_x: 3, hot_y: 4, width: 32, height: 16, compressed_rgba, },
      ),
    ] else {
    fail("no shape")
  }
  assert_eq(compressed_rgba.length(), 100)
  assert_true(cursor(0, 0, 512, 512, 100) is [CursorShape(_)])
  for
    bad in [
      (0, 0, 513, 1, 10),
      (0, 0, 0, 1, 10),
      (0, 0, 1, -1, 10),
      (32, 0, 32, 32, 10),
      (0, -1, 32, 32, 10),
      // 2x2 is 16 bytes, for which Zstandard needs at most 79.
      (0, 0, 2, 2, 80),
    ] {
    let (hotx, hoty, width, height, size) = bad
    assert_true(cursor(hotx, hoty, width, height, size) is [CursorSelected(7)])
  }
  assert_true(cursor(0, 0, 2, 2, 79) is [CursorShape(_)])
  assert_true(
    receive(viewer, CursorId(0xFFFF_FFFF_FFFF_FFFF)) is [CursorSelected(id)] &&
    id == 0xFFFF_FFFF_FFFF_FFFF,
  )
  assert_true(
    receive(viewer, CursorPosition(@proto.CursorPosition(-5, 9)))
    is [CursorPosition(-5, 9)],
  )
}

///|
test "displays that change" {
  let viewer = logged_in()
  let switch = (index, width, height) => {
    receive_misc(
      viewer,
      SwitchDisplay(@proto.SwitchDisplay(index, 100, -50, width, height, true)),
    )
  }
  assert_true(
    switch(1, 800, 600)
    is [
      DisplayChanged(
        1,
        {
          x: 100,
          y: -50,
          width: 800,
          height: 600,
          cursor_embedded: true,
          scale: 1,
          ..
        },
      ),
    ],
  )
  // A size that makes no sense leaves the display as it was.
  assert_true(switch(1, -1, 600) is [DisplayChanged(1, { width: 800, .. })])
  assert_true(
    switch(1, 0x7FFFFFFF, 2) is [DisplayChanged(1, { width: 800, .. })],
  )
  assert_true(switch(2, 800, 600) is [])
  assert_true(switch(-1, 800, 600) is [])
  assert_true(
    receive_misc(viewer, FollowCurrentDisplay(1)) is [FollowDisplay(1)],
  )
  assert_true(receive_misc(viewer, FollowCurrentDisplay(9)) is [])
  // One was unplugged, and what is left is odd.
  let update : @proto.PeerInfo = Default::default()
  update.displays = [
    @proto.DisplayInfo(0, 0, 100_000, 5, "odd", true, false, 0),
  ]
  assert_true(
    receive(viewer, PeerInfo(update))
    is [DisplaysChanged([{ width: 0, height: 0, scale: 1, name: "odd", .. }])],
  )
  debug_inspect(
    error_of(() => viewer.switch_display(1)),
    content="\"NoSuchDisplay(1)\"",
  )
  update.displays = Array::make(1000, display(0, 1, 1))
  receive(viewer, PeerInfo(update)) |> ignore
  assert_eq(viewer.displays().length(), 64)
}

///|
test "login without displays" {
  let viewer = viewer(password="secret")
  receive(viewer, hash) |> ignore
  let info = peer()
  info.displays = []
  info.current_display = -3
  info.windows_sessions = Some(
    @proto.WindowsSessions([@proto.WindowsSession(2, "Console: ann")], 1),
  )
  assert_true(
    receive(viewer, accept(info))
    is [
      LoggedIn(
        {
          displays: [],
          current_display: 0,
          windows_sessions: [{ sid: 2, .. }],
          current_windows_session: 1,
          ..
        },
      ),
    ],
  )
  viewer.take_outgoing() |> ignore
  viewer.select_windows_session(2)
  assert_true(sent_misc(viewer) is [SelectedSid(2)])
}

///|
test "switching displays" {
  let viewer = logged_in()
  viewer.switch_display(1)
  assert_true(
    sent_misc(viewer)
    is [
      SwitchDisplay({ display: 1, width: 0, .. }),
      CaptureDisplays({ add: [], sub: [], set: [1], }),
    ],
  )
  viewer.capture_displays([0, 1])
  assert_true(sent_misc(viewer) is [CaptureDisplays({ set: [0, 1], .. })])
  viewer.refresh_video(1)
  assert_true(sent_misc(viewer) is [RefreshVideoDisplay(1)])
  // Before 1.2.4 a host shows one display at a time.
  let viewer = logged_in(version="1.2.3")
  viewer.switch_display(1)
  assert_true(sent_misc(viewer) is [SwitchDisplay({ display: 1, .. })])
  viewer.refresh_video(1)
  assert_true(sent_misc(viewer) is [RefreshVideo(true)])
  debug_inspect(
    error_of(() => viewer.capture_displays([0])),
    content="\"Unsupported\"",
  )
}

///|
test "changing options" {
  let viewer = logged_in()
  viewer.set_quality(Balanced)
  assert_true(sent_option(viewer).image_quality is Balanced)
  viewer.set_quality(Custom(100))
  assert_eq(sent_option(viewer).custom_image_quality, 25600)
  viewer.set_fps(60)
  assert_eq(sent_option(viewer).custom_fps, 60)
  viewer.set_decoders([VP8])
  let decoding = sent_option(viewer).supported_decoding.unwrap()
  assert_eq((decoding.ability_vp8, decoding.ability_vp9), (1, 0))
  viewer.set_toggle(ShowRemoteCursor, true)
  assert_true(sent_option(viewer).show_remote_cursor is Yes)
  viewer.set_toggle(DisableAudio, false)
  assert_true(sent_option(viewer).disable_audio is No)
  viewer.set_toggle(ViewOnly, true)
  let option = sent_option(viewer)
  assert_true(option.disable_keyboard is Yes)
  assert_true(option.disable_clipboard is Yes)
  assert_true(option.show_remote_cursor is Yes)
  assert_true(option.lock_after_session_end is No)
  // These wait, so that the clipboard stays off while only watching.
  viewer.set_toggle(DisableClipboard, false)
  viewer.set_toggle(LockAfterSessionEnd, true)
  assert_eq(viewer.take_outgoing().length(), 0)
  viewer.set_toggle(ViewOnly, false)
  let option = sent_option(viewer)
  assert_true(option.disable_keyboard is No)
  assert_true(option.disable_clipboard is No)
  assert_true(option.show_remote_cursor is Yes)
  assert_true(option.lock_after_session_end is Yes)
}

///|
test "clipboard and audio" {
  let viewer = logged_in()
  let text = @proto.Clipboard::Clipboard(false, b"hello", 0, 0, Text, "")
  let audio : @proto.Message_Union = AudioFrame(@proto.AudioFrame(b"opus"))
  let format : @proto.Misc_Union = AudioFormat(@proto.AudioFormat(48000, 2))
  assert_true(
    receive(viewer, Clipboard(text)) is [Clipboard([{ content: b"hello", .. }])],
  )
  assert_true(
    receive(viewer, MultiClipboards(@proto.MultiClipboards([text, text])))
    is [Clipboard([_, _])],
  )
  assert_true(receive(viewer, audio) is [Audio(b"opus")])
  assert_true(
    receive_misc(viewer, format) is [AudioFormat(sample_rate=48000, channels=2)],
  )
  viewer.set_toggle(DisableAudio, true)
  viewer.set_toggle(ViewOnly, true)
  assert_true(receive(viewer, audio) is [])
  assert_true(receive_misc(viewer, format) is [])
  assert_true(receive(viewer, Clipboard(text)) is [])
}

///|
test "what the host denies before the login" {
  let viewer = viewer(password="secret")
  let permission = (permission, enabled) => {
    receive_misc(
      viewer,
      PermissionInfo(@proto.PermissionInfo(permission, enabled)),
    )
  }
  assert_true(permission(Keyboard, false) is [])
  assert_true(permission(Audio, false) is [])
  assert_true(permission(Keyboard, false) is [])
  assert_true(permission(Audio, true) is [])
  receive(viewer, Hash(@proto.Hash("salt", "challenge"))) |> ignore
  assert_true(
    receive(viewer, accept(peer()))
    is [LoggedIn(_), PermissionChanged(Keyboard, false)],
  )
  assert_false(viewer.allows(Keyboard))
  assert_true(viewer.allows(Audio))
}

///|
test "notices from the host" {
  let viewer = logged_in()
  assert_true(viewer.allows(Keyboard))
  let permission = (permission, enabled) => {
    receive_misc(
      viewer,
      PermissionInfo(@proto.PermissionInfo(permission, enabled)),
    )
  }
  assert_true(
    permission(Keyboard, false) is [PermissionChanged(Keyboard, false)],
  )
  assert_false(viewer.allows(Keyboard))
  assert_true(viewer.allows(Clipboard))
  permission(Keyboard, false) |> ignore
  assert_true(permission(Keyboard, true) is [PermissionChanged(Keyboard, true)])
  assert_true(viewer.allows(Keyboard))
  let box = @proto.MessageBox::MessageBox(
    "info", "Title", "Text", "https://example.com",
  )
  assert_true(
    receive(viewer, MessageBox(box))
    is [MessageBox(kind="info", title="Title", text="Text")],
  )
  assert_true(
    receive_misc(viewer, ChatMessage(@proto.ChatMessage("hi"))) is [Chat("hi")],
  )
  assert_true(receive_misc(viewer, Uac(true)) is [SecurityPrompt(true)])
  assert_true(
    receive_misc(viewer, ForegroundWindowElevated(true))
    is [ElevatedWindow(true)],
  )
}

///|
test "delay probes" {
  // The host times these from the start, also while it waits for a password.
  let viewer = viewer()
  let probe = from_client => {
    receive(viewer, TestDelay(@proto.TestDelay(5, from_client, 12, 3000)))
  }
  assert_true(probe(false) is [Network(delay=12, target_bitrate=3000)])
  assert_true(
    sent(viewer)
    is [
      TestDelay(
        { time: 5, from_client: false, last_delay: 12, target_bitrate: 3000, },
      ),
    ],
  )
  assert_true(probe(true) is [])
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
test "closing" {
  let viewer = logged_in()
  viewer.close()
  viewer.close()
  assert_true(sent_misc(viewer) is [CloseReason("")])
  debug_inspect(
    error_of(() => viewer.send(@proto.Message(union=CursorId(1)))),
    content="\"Closed\"",
  )
  let viewer = logged_in()
  assert_true(
    receive_misc(viewer, CloseReason("Closed manually by the peer"))
    is [Closed("Closed manually by the peer")],
  )
  assert_true(viewer.is_closed())
  viewer.close()
  viewer.set_fps(30)
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
test "messages we do not handle" {
  let viewer = logged_in()
  let ignored : Array[@proto.Message_Union] = [
    NotSet,
    FileAction(Default::default()),
    FileResponse(Default::default()),
    Cliprdr(Default::default()),
    VoiceCallRequest(Default::default()),
    VoiceCallResponse(Default::default()),
    TerminalResponse(Default::default()),
    PortForwardChannel(Default::default()),
    ScreenshotResponse(Default::default()),
    SignedId(Default::default()),
    LoginRequest(Default::default()),
    MouseEvent(Default::default()),
    Misc(@proto.Misc()),
    Misc(@proto.Misc(union=StopService(true))),
    Misc(@proto.Misc(union=RestartRemoteDevice(true))),
  ]
  for message in ignored {
    assert_true(receive(viewer, message) is [])
  }
  // Field 100, which a later version might add.
  assert_true(viewer.receive(b"\xa2\x06\x01x") is [])
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
/// Cuts and flips bytes in real messages. Each must parse or be refused, and the
/// session has to work afterwards.
test "damaged messages" {
  let viewer = logged_in()
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(b"frame", true, 1),
  ])
  let samples : Array[@proto.Message_Union] = [
    accept(peer()),
    PeerInfo(peer()),
    VideoFrame(@proto.VideoFrame(1, union=Vp9S(frames))),
    CursorData(@proto.CursorData(7, 1, 1, 4, 4, b"colors")),
    Misc(
      @proto.Misc(
        union=SwitchDisplay(@proto.SwitchDisplay(1, 1, 1, 9, 9, false)),
      ),
    ),
  ]
  let mut refused = 0
  for union in samples {
    let bytes = @proto.encode(@proto.Message(union~))
    let damaged = [
      ..Array::makei(bytes.length(), n => bytes[:n].to_owned()),
      ..Array::makei(bytes.length() * 8, bit => {
        Bytes::makei(bytes.length(), i => {
          if i == bit / 8 {
            bytes[i] ^ (1 << (bit % 8)).to_byte()
          } else {
            bytes[i]
          }
        })
      }),
    ]
    for bytes in damaged {
      // A flipped bit can turn the message into one that ends the session.
      let target = if viewer.is_closed() { logged_in() } else { viewer }
      ignore(target.receive(bytes)) catch {
        @session.SessionError::Malformed => refused += 1
        error => raise error
      }
    }
  }
  assert_true(refused > 100)
  assert_true(receive(logged_in(), CursorId(1)) is [CursorSelected(1)])
}

///|
fn decoders(fps : Int32?, queued : Int32) -> Array[@session.Decoder] {
  [{ display: 0, fps, queued, }]
}

///|
/// The frame rates asked for in the last second.
fn fps_sent(viewer : @session.Viewer) -> Array[Int32] raise {
  sent_misc(viewer).filter_map(union => {
    if union is Option(option) {
      Some(option.custom_fps)
    } else {
      None
    }
  })
}

///|
/// RustDesk's test `manual_fps_update_allows_the_same_automatic_limit_again`.
test "a new frame rate lets the same limit be sent again" {
  let viewer = logged_in()
  viewer.adjust_fps(decoders(Some(23), 0), direct=true)
  assert_eq(fps_sent(viewer), [20])
  viewer.adjust_fps(decoders(Some(23), 0), direct=true)
  assert_eq(fps_sent(viewer), [])
  viewer.set_fps(90)
  assert_eq(fps_sent(viewer), [90])
  viewer.adjust_fps(decoders(Some(23), 0), direct=true)
  assert_eq(fps_sent(viewer), [20])
}

///|
test "frame rate follows the decoder" {
  let viewer = logged_in()
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(b"x", true, 0),
  ])
  // Not measured yet.
  viewer.adjust_fps(decoders(None, 0), direct=false)
  viewer.adjust_fps([], direct=false)
  assert_eq(fps_sent(viewer), [])
  // Fast enough, so the default of 30 stays.
  viewer.adjust_fps(decoders(Some(200), 0), direct=false)
  assert_eq(fps_sent(viewer), [30])
  // Falls behind: 20 a second through a relay leaves 16.
  viewer.adjust_fps(decoders(Some(20), 5), direct=false)
  assert_eq(fps_sent(viewer), [16])
  // Recovers, but only after more than three calm seconds.
  let sent = []
  for _ in 0..<5 {
    viewer.adjust_fps(decoders(Some(200), 0), direct=false)
    sent.push(fps_sent(viewer).length())
  }
  assert_eq(sent, [0, 0, 0, 1, 0])
  // A long queue halves the rate and asks for a key frame once per 10 seconds.
  let mut refreshes = 0
  for second in 0..<12 {
    receive(viewer, VideoFrame(@proto.VideoFrame(0, union=Vp9S(frames))))
    |> ignore
    viewer.adjust_fps(decoders(Some(20), 40), direct=false)
    for union in sent_misc(viewer) {
      match union {
        RefreshVideoDisplay(0) => refreshes += 1
        Option(option) => {
          assert_eq(second, 0)
          assert_eq(option.custom_fps, 8)
        }
        _ => fail("unexpected message")
      }
    }
  }
  assert_eq(refreshes, 2)
  // Displays that do not exist are left out.
  viewer.adjust_fps([{ display: 9, fps: Some(1), queued: 99, }], direct=false)
  assert_eq(viewer.take_outgoing().length(), 0)
}

///|
test "a display without video does not count" {
  let viewer = logged_in()
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(b"x", true, 0),
  ])
  let mut last = []
  for _ in 0..<20 {
    receive(viewer, VideoFrame(@proto.VideoFrame(0, union=Vp9S(frames))))
    |> ignore
    viewer.adjust_fps(
      [
        { display: 0, fps: Some(100), queued: 0, },
        { display: 1, fps: Some(10), queued: 0, },
      ],
      direct=true,
    )
    last = [..last, ..fps_sent(viewer)]
  }
  // 9 because of the slow display, and 30 once that has been still for a while.
  assert_eq(last, [9, 30])
}

///|
test "a session for files" {
  let config = {
    ..config(password="secret"),
    purpose: Files(folder="/tmp", hidden=true),
  }
  let viewer = @session.Viewer(config)
  receive(viewer, hash) |> ignore
  let request = sent_login(viewer)
  guard request.union is FileTransfer(wanted) else { fail("not for files") }
  assert_eq(wanted.dir, "/tmp")
  assert_true(wanted.show_hidden)
  assert_true(request.option is None)
  let response : @proto.Message_Union = FileResponse(Default::default())
  assert_eq(receive(viewer, response).length(), 0)
  receive(viewer, accept(peer())) |> ignore
  assert_true(receive(viewer, response) is [File(_)])
  // Nothing else belongs there.
  assert_eq(receive(viewer, CursorId(1)).length(), 0)
}

///|
/// A viewer for the next session with the same host.
fn viewer_again(
  viewer : @session.Viewer,
  password~ : String = "",
) -> @session.Viewer raise {
  @session.Viewer({ ..config(password~), credential: viewer.credential(), })
}

///|
test "a credential logs in again" {
  let first = viewer(password="secret")
  assert_true(first.credential() is None)
  receive(first, hash) |> ignore
  // Not known to be right yet.
  assert_true(first.credential() is None)
  receive(first, accept(peer())) |> ignore
  let again = viewer_again(first)
  assert_true(receive(again, hash) is [])
  assert_eq(@hex.encode(sent_login(again).password), SECRET)
  // Another challenge, another answer, and the same one as from the password.
  let other : @proto.Message_Union = Hash(@proto.Hash("salt01", "xyz789"))
  let again = viewer_again(first)
  receive(again, other) |> ignore
  let known = viewer(password="secret")
  receive(known, other) |> ignore
  assert_eq(sent_login(again).password, sent_login(known).password)
  // It was not refused, so the next attempt may use it, too.
  assert_true(viewer_again(again).credential() is Some(_))
}

///|
test "a credential answers one challenge with its own salt" {
  let first = logged_in()
  let again = viewer_again(first)
  assert_true(
    receive(again, Hash(@proto.Hash("salt02", "abc123")))
    is [PasswordNeeded(wrong=false)],
  )
  assert_eq(sent_login(again).password, b"")
  // The right salt comes too late.
  assert_true(receive(again, hash) is [])
  assert_eq(again.take_outgoing().length(), 0)
  // Someone accepts: nothing is known that would do so again.
  receive(again, accept(peer())) |> ignore
  assert_true(again.credential() is None)
}

///|
test "a refused credential is forgotten" {
  for reason in ["Wrong Password", "Empty Password", "Too many attempts"] {
    let again = viewer_again(logged_in())
    receive(again, hash) |> ignore
    receive(again, refuse(reason)) |> ignore
    assert_true(again.credential() is None)
  }
  // A second factor does not refuse it.
  let again = viewer_again(logged_in())
  receive(again, hash) |> ignore
  receive(again, refuse("2FA Required")) |> ignore
  assert_true(again.credential() is Some(_))
}

///|
test "a password counts more than a credential" {
  let again = viewer_again(logged_in(), password="other")
  receive(again, hash) |> ignore
  assert_true(@hex.encode(sent_login(again).password) != SECRET)
  receive(again, accept(peer())) |> ignore
  assert_true(again.credential() is Some(_))
}

///|
test "no credential when someone accepted" {
  assert_true(logged_in(config=config()).credential() is None)
}
