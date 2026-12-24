///|
fn mouse(mask : Int32, x : Int32, y : Int32) -> @proto.Message_Union {
  MouseEvent(MouseEvent(mask, x, y, []))
}

///|
fn key(union : @proto.KeyEvent_Union) -> @proto.Message_Union {
  let event : @proto.KeyEvent = Default::default()
  event.down = true
  event.union = union
  KeyEvent(event)
}

///|
fn text(content : Bytes) -> @proto.Clipboard {
  @proto.Clipboard(false, content, 0, 0, Text, "")
}

///|
fn touch() -> @proto.Message_Union {
  let event : @proto.PointerDeviceEvent = Default::default()
  event.union = TouchEvent(
    @proto.TouchEvent(union=PanStart(@proto.TouchPanStart(1, 2))),
  )
  PointerDeviceEvent(event)
}

///|
/// One of everything a viewer may send that makes the host do something, with
/// the permission it needs.
fn requests() -> Array[(@proto.Message_Union, @proto.PermissionInfo_Permission)] {
  let misc : (@proto.Misc_Union) -> @proto.Message_Union = union => {
    Misc(@proto.Misc(union~))
  }
  let block : @proto.OptionMessage = Default::default()
  block.block_input = Yes
  [
    (mouse(0, 1, 2), Keyboard),
    (touch(), Keyboard),
    (key(Chr(4)), Keyboard),
    (misc(ChangeResolution(@proto.Resolution(800, 600))), Keyboard),
    (Clipboard(text(b"hi")), Clipboard),
    (MultiClipboards(@proto.MultiClipboards([text(b"hi")])), Clipboard),
    (Cliprdr(@proto.Cliprdr()), File),
    (misc(RestartRemoteDevice(true)), Restart),
    (misc(Option(block)), BlockInput),
  ]
}

///|
test "nothing counts before the login" {
  let host = alone(access=access(), host=host_config())
  let misc : (@proto.Misc_Union) -> @proto.Message_Union = union => {
    Misc(@proto.Misc(union~))
  }
  let others : Array[@proto.Message_Union] = [
    NotSet,
    Hash(@proto.Hash("a", "b")),
    LoginResponse(Default::default()),
    PeerInfo(Default::default()),
    TestDelay(@proto.TestDelay(0, true, 0, 0)),
    TestDelay(@proto.TestDelay(0, false, 0, 0)),
    Auth_2Fa(@proto.Auth2FA("", b"", false)),
    VoiceCallRequest(@proto.VoiceCallRequest(1, true)),
    ScreenshotRequest(@proto.ScreenshotRequest(0, "x")),
    misc(ChatMessage(@proto.ChatMessage("hi"))),
    misc(RefreshVideo(true)),
    misc(CaptureDisplays(@proto.CaptureDisplays([], [], [0]))),
    misc(ClientRecordStatus(true)),
    misc(RequestCursorData(1)),
    misc(MessageQuery(@proto.MessageQuery(0))),
    misc(TogglePrivacyMode(@proto.TogglePrivacyMode("x", true))),
  ]
  for message in [..requests().map(one => one.0), ..others] {
    assert_true(receive(host, message) is [])
    assert_eq(sent(host), [])
  }
  // It took no harm.
  assert_true(receive(host, LoginRequest(login_request())) is [LoggedIn(_), ..])
}

///|
test "a second login changes nothing" {
  let pair = logged_in()
  let request = login_request()
  request.my_name = "Somebody else"
  assert_true(pair.force(LoginRequest(request)) is [])
  assert_eq(sent(pair.host), [])
}

///|
test "messages that are broken or too large end the connection" {
  let host = alone(access=access())
  assert_true(
    host.receive(b"\xff\xff\xff", now=START) is [Closed("Malformed message")],
  )
  assert_true(host.is_closed())
  let host = alone(access=access())
  let request = login_request()
  request.avatar = "a".repeat(128 * 1024)
  assert_true(
    receive(host, LoginRequest(request)) is [Closed("Message too large")],
  )
  // Clipboards may be larger, once logged in.
  let pair = logged_in()
  let large = text(Bytes::make(1_000_000, 1))
  assert_true(pair.force(Clipboard(large)) is [Clipboard(_)])
  pair.force(mouse(0, 1, 1)) |> ignore
  assert_true(
    pair.host.receive(b"\x0a\x05", now=START)
    is [ReleaseInput, Closed("Malformed message")],
  )
}

///|
fn option(change : (@proto.OptionMessage) -> Unit) -> @proto.Misc_Union {
  let option : @proto.OptionMessage = Default::default()
  change(option)
  Option(option)
}

///|
test "each permission is asked for, and may change at any time" {
  let all : Array[@proto.PermissionInfo_Permission] = [
    Keyboard,
    Clipboard,
    Audio,
    File,
    Restart,
    Recording,
    BlockInput,
  ]
  for one in requests() {
    let (request, needs) = one
    let pair = logged_in()
    pair.force_misc(option(option => option.enable_file_transfer = Yes))
    |> ignore
    for permission in all {
      if permission == needs {
        continue
      }
      // Without input the clipboard and blocking make no sense either.
      if permission is Keyboard && needs is (Clipboard | File | BlockInput) {
        continue
      }
      if permission is Clipboard && needs is File {
        continue
      }
      pair.did(pair.host.set_permission(permission, false))
      assert_false(pair.viewer.allows(permission))
    }
    assert_true(pair.force(request).length() == 1)
    pair.did(pair.host.set_permission(needs, false))
    assert_false(pair.viewer.allows(needs))
    assert_true(pair.force(request) is [])
    pair.did(pair.host.set_permission(needs, true))
    assert_true(pair.viewer.allows(needs))
    if !(needs is BlockInput) {
      assert_true(pair.force(request).length() == 1)
    }
  }
}

///|
test "denials from the start reach the viewer" {
  let permissions = @hosting.Permissions(keyboard=false, audio=false)
  let pair = connect(
    access=access(),
    host=host_config(permissions~),
    viewer_config(),
  )
  assert_true(
    pair.viewer_saw()
    is [
      LoggedIn(_),
      PermissionChanged(Keyboard, false),
      PermissionChanged(Audio, false),
      PermissionChanged(PrivacyMode, false),
    ],
  )
  // Not even the cursor is wanted: there is no event for streams.
  assert_true(
    pair.host_did()
    is [LoggedIn(_), Capture([1]), KeyFrameNeeded([1]), DecodingChanged],
  )
  // One set before the login counts, and is not news to a stranger.
  let pair = connect(access=access(), viewer_config(password=""))
  pair.clear()
  assert_true(pair.host.set_permission(Restart, false) is [])
  assert_eq(sent(pair.host), [])
  pair.viewer.login("s3cret")
  pair.run()
  assert_false(pair.viewer.allows(Restart))
}

///|
test "taking input away lets go of what is held down" {
  let pair = logged_in()
  pair.force(key(ControlKey(Shift))) |> ignore
  pair.force_misc(option(option => option.block_input = Yes)) |> ignore
  pair.did(pair.host.set_permission(Keyboard, false))
  assert_true(
    pair.host_did()
    is [
      BlockInput(false),
      ReleaseInput,
      Streams({ cursor: false, clipboard: false, audio: true, .. }),
    ],
  )
  // Saying it again does nothing.
  assert_true(pair.host.set_permission(Keyboard, false) is [])
  assert_eq(sent(pair.host), [])
  assert_true(
    try {
      pair.host.set_permission(PrivacyMode, true) |> ignore
      false
    } catch {
      BadOption(_) => true
      _ => false
    },
  )
}

///|
test "view-only" {
  let pair = logged_in(viewer=viewer_config(toggles=[ViewOnly]))
  for one in requests() {
    if one.1 is (Keyboard | Clipboard) {
      assert_true(pair.force(one.0) is [])
    }
  }
  pair.viewer.set_toggle(ViewOnly, false)
  pair.run()
  assert_true(
    pair.host_did()
    is [Streams({ cursor: true, cursor_position: false, clipboard: true, .. })],
  )
  assert_true(pair.force(mouse(0, 1, 1)) is [Mouse(_)])
  pair.viewer.set_toggle(ViewOnly, true)
  pair.run()
  assert_true(
    pair.host_did()
    is [
      ReleaseInput,
      Streams({ cursor: true, cursor_position: true, clipboard: false, .. }),
    ],
  )
  assert_true(pair.force(mouse(0, 1, 1)) is [])
}

///|
test "blocking the machine's own input" {
  let pair = logged_in()
  let yes = option(option => option.block_input = Yes)
  let no = option(option => option.block_input = No)
  assert_true(pair.force_misc(yes) is [BlockInput(true)])
  assert_true(pair.force_misc(yes) is [])
  assert_true(pair.force_misc(no) is [BlockInput(false)])
  let failed = (state : @proto.BackNotification_BlockInputState) => {
    sent(pair.host)
    is [
      Misc(
        {
          union: BackNotification(
            { union: BlockInputState(told), details: "No permission", .. },
          ),
        },
      ),
    ] &&
    told == state
  }
  pair.force_misc(yes) |> ignore
  pair.did(pair.host.set_permission(BlockInput, false))
  assert_true(pair.host_did() is [BlockInput(false)])
  assert_true(pair.force_misc(yes) is [])
  assert_true(failed(BlkOnFailed))
  assert_true(pair.force_misc(no) is [])
  assert_true(failed(BlkOffFailed))
  pair.host.block_input_failed(true, "No permission")
  assert_true(failed(BlkOnFailed))
}

///|
test "input that makes no sense" {
  let pair = logged_in()
  let max = 0x7FFF_FFFF
  for
    bad in [
      mouse(-1, 0, 0),
      mouse(6, 0, 0),
      mouse(7, 0, 0),
      mouse(0, max, 0),
      mouse(1, 0, -max),
      key(NotSet),
      key(Seq("")),
      key(ControlKey(Unknown)),
      key(Unicode(0xD800)),
      key(Unicode(0x110000)),
      PointerDeviceEvent(Default::default()),
      KeyEvent(KeyEvent(true, false, Array::make(17, Shift), Map, union=Chr(1))),
      MouseEvent(MouseEvent(0, 0, 0, Array::make(17, Shift))),
    ] {
    assert_true(pair.force(bad) is [])
  }
  assert_true(
    pair.force(mouse(3, max, -max)) is [Mouse({ x: 10_000, y: -10_000, .. })],
  )
  assert_true(pair.force(mouse(9, -5, 1_000_000)) is [Mouse({ mask: 9, .. })])
  assert_true(pair.force(key(Unicode(0x1F5A5))) is [Key(_)])
  assert_true(pair.force(key(Seq("ok"))) is [Key(_)])
}

///|
test "clipboards from the viewer" {
  let pair = logged_in()
  let image = (width : Int32, height : Int32, size : Int32) => {
    @proto.Clipboard::Clipboard(
      false,
      Bytes::make(size, 0),
      width,
      height,
      ImageRgba,
      "",
    )
  }
  let special = (name : String) => {
    @proto.Clipboard::Clipboard(false, b"x", 0, 0, Special, name)
  }
  let all : Array[@proto.Clipboard] = [
    text(b"hi"),
    image(2, 3, 24),
    image(2, 3, 23),
    image(-2, -3, 24),
    image(65536, 65536, 0),
    special("x"),
    special(""),
  ]
  guard pair.force(MultiClipboards(@proto.MultiClipboards(all)))
    is [Clipboard(good)] else {
    fail("no clipboard")
  }
  assert_eq(good, [all[0], all[1], all[5]])
  assert_true(pair.force(Clipboard(all[2])) is [])
  let many = Array::make(33, all[0])
  assert_true(pair.force(MultiClipboards(MultiClipboards(many))) is [])
  pair.viewer.set_toggle(DisableClipboard, true)
  pair.run()
  assert_true(pair.host_did() is [Streams({ clipboard: false, .. })])
  assert_true(pair.force(Clipboard(all[0])) is [])
}

///|
test "clipboards to the viewer" {
  let entries : Array[@proto.Clipboard] = [
    @proto.Clipboard::Clipboard(false, b"<b>hi</b>", 0, 0, Html, ""),
    text(b"hi"),
  ]
  let get = (version : String, platform : String) => {
    let pair = logged_in(viewer=viewer_config(version~, platform~))
    pair.host.send_clipboard(entries)
    pair.run()
    guard pair.viewer_saw() is [Clipboard(got)] else { fail("nothing") }
    got.length()
  }
  assert_eq(get("1.3.8", "Mac OS"), 2)
  assert_eq(get("1.3.3", "Android"), 2)
  assert_eq(get("1.3.2", "Android"), 1)
  assert_eq(get("1.2.9", "Windows"), 1)
  assert_eq(get("1.3.8", ""), 1)
  let pair = logged_in(viewer=viewer_config(toggles=[DisableClipboard]))
  pair.host.send_clipboard(entries)
  assert_eq(sent(pair.host), [])
}

///|
test "choosing displays" {
  let pair = logged_in()
  pair.viewer.switch_display(0)
  pair.run()
  assert_true(
    pair.host_did() is [Capture([1, 0]), KeyFrameNeeded([0]), Capture([0])],
  )
  assert_true(pair.viewer_saw() is [DisplayChanged(0, { width: 1920, .. })])
  pair.viewer.capture_displays([2, 0])
  pair.run()
  assert_true(pair.host_did() is [Capture([2, 0]), KeyFrameNeeded([2])])
  assert_eq(pair.host.capturing(), [2, 0])
  pair.viewer.refresh_video(2)
  pair.viewer.refresh_video(1)
  pair.run()
  assert_true(pair.host_did() is [KeyFrameNeeded([2])])
  assert_true(pair.force_misc(RefreshVideo(true)) is [KeyFrameNeeded([2, 0])])
  assert_true(pair.force_misc(RefreshVideo(false)) is [])
  let capture = (add : Array[Int32], sub : Array[Int32], set : Array[Int32]) => {
    pair.force_misc(CaptureDisplays(@proto.CaptureDisplays(add, sub, set)))
    |> ignore
    pair.host.capturing()
  }
  assert_eq(capture([1, 1], [], []), [2, 0, 1])
  assert_eq(capture([], [0], []), [2, 1])
  // Names that do not exist change nothing.
  let max = 0x7FFF_FFFF
  assert_eq(capture([3], [], []), [2, 1])
  assert_eq(capture([], [-1, max], []), [2, 1])
  assert_eq(capture([], [], [-1, 3]), [2, 1])
  assert_eq(capture([], [], [0, 3, 0, -1]), [0])
  assert_eq(capture([], [], Array::make(100_000, 2)), [2])
  assert_eq(capture([], [], []), [])
  assert_false(pair.host.wants_video(now=START))
}

///|
test "switches to displays that do not exist, or with a size" {
  let pair = logged_in()
  let switch = (display : Int32, width : Int32, height : Int32) => {
    let to : @proto.SwitchDisplay = Default::default()
    to.display = display
    to.width = width
    to.height = height
    pair.force_misc(SwitchDisplay(to))
  }
  for index in [3, -1, 0x7FFF_FFFF, 1] {
    assert_true(switch(index, 0, 0) is [])
  }
  assert_eq(sent(pair.host), [])
  assert_true(
    switch(2, 640, 480)
    is [
      Capture([1, 2]),
      KeyFrameNeeded([2]),
      ResolutionWanted(display=2, width=640, height=480),
    ],
  )
  assert_true(switch(0, -640, 480) is [Capture([1, 2, 0]), KeyFrameNeeded(_)])
  let size = @proto.Resolution(640, 480)
  let change = (display : Int32) => {
    pair.force_misc(
      ChangeDisplayResolution(
        @proto.DisplayResolution(display, resolution=size),
      ),
    )
  }
  assert_true(change(1) is [ResolutionWanted(display=1, width=640, height=480)])
  assert_true(change(3) is [] && change(-1) is [])
  assert_true(
    pair.force_misc(ChangeResolution(@proto.Resolution(100_000, 1))) is [],
  )
  pair.host.take_outgoing() |> ignore
  pair.force_misc(MessageQuery(@proto.MessageQuery(9))) |> ignore
  assert_eq(sent(pair.host), [])
  pair.force_misc(MessageQuery(@proto.MessageQuery(2))) |> ignore
  assert_true(
    sent(pair.host) is [Misc({ union: SwitchDisplay({ width: 800, .. }), })],
  )
}

///|
test "viewers before 1.2.4 see one display at a time" {
  let pair = logged_in(viewer=viewer_config(version="1.2.3"))
  let to : @proto.SwitchDisplay = Default::default()
  to.display = 2
  assert_true(
    pair.force_misc(SwitchDisplay(to)) is [Capture([2]), KeyFrameNeeded([2])],
  )
}

///|
test "displays that come, go and change" {
  let pair = logged_in()
  let small = display(0, 640, 480)
  pair.did(pair.host.set_displays([small, small]))
  assert_true(pair.host_did() is [KeyFrameNeeded([1])])
  assert_true(pair.viewer_saw() is [DisplaysChanged([_, _])])
  pair.did(pair.host.set_displays([small]))
  assert_true(pair.host_did() is [Capture([0]), KeyFrameNeeded([0])])
  pair.did(pair.host.set_displays([]))
  assert_true(pair.host_did() is [Capture([]), ..])
  assert_true(pair.force_misc(RefreshVideo(true)) is [])
  pair.did(pair.host.set_displays([small, small], primary=1))
  assert_true(pair.host_did() is [Capture([0]), KeyFrameNeeded([0])])
  // A viewer that wants no display does not get one by this.
  pair.force_misc(CaptureDisplays(@proto.CaptureDisplays([], [], []))) |> ignore
  assert_true(pair.host.set_displays([small, small]) is [])
  pair.force_misc(CaptureDisplays(@proto.CaptureDisplays([], [], [1])))
  |> ignore
  pair.run()
  pair.clear()
  pair.did(
    pair.host.update_display(pair.host.capturing()[0], display(100, 1024, 768)),
  )
  assert_true(pair.host_did() is [KeyFrameNeeded(_)])
  assert_true(
    pair.viewer_saw() is [DisplayChanged(_, { x: 100, width: 1024, .. })],
  )
  assert_true(
    try {
      pair.host.update_display(2, small) |> ignore
      false
    } catch {
      NoSuchDisplay(2) => true
      _ => false
    },
  )
}

///|
fn frame() -> @proto.EncodedVideoFrame {
  let frame : @proto.EncodedVideoFrame = Default::default()
  frame.data = b"frame"
  frame.key = true
  frame
}

///|
test "video goes to viewers of its display" {
  let pair = logged_in()
  pair.host.send_video(1, VP9, [frame()], now=START)
  pair.host.send_video(1, AV1, [frame()], now=START)
  pair.host.send_video(0, VP9, [frame()], now=START)
  pair.run()
  assert_true(
    pair.viewer_saw()
    is [
      Video({ display: 1, codec: VP9, frames: [{ data: b"frame", .. }], }),
      Video({ codec: AV1, .. }),
    ],
  )
  assert_true(pair.host.wants_video(now=START))
}

///|
test "a viewer that acknowledges gets one frame at a time" {
  let pair = logged_in(viewer=viewer_config(acknowledge_video=true))
  assert_true(pair.host.wants_video(now=START))
  pair.host.send_video(1, VP9, [frame()], now=START)
  pair.run()
  assert_false(pair.host.wants_video(now=START + 2999))
  assert_true(pair.host.wants_video(now=START + 3000))
  pair.viewer.video_received()
  pair.run()
  assert_true(pair.host.wants_video(now=START))
}

///|
fn cursor(id : UInt64, width~ : Int32 = 2) -> @session.Cursor {
  { id, hot_x: 1, hot_y: 1, width, height: 2, compressed_rgba: b"zstd", }
}

///|
test "cursors" {
  let pair = logged_in()
  pair.host.send_cursor(cursor(5))
  pair.host.send_cursor(cursor(6))
  pair.host.send_cursor(cursor(5))
  pair.host.send_cursor_position(10, 10)
  pair.run()
  assert_true(
    pair.viewer_saw()
    is [
      CursorShape({ id: 5, .. }),
      CursorShape({ id: 6, .. }),
      CursorSelected(5),
    ],
  )
  assert_true(pair.force_misc(RequestCursorData(5)) is [CursorWanted(5)])
  pair.host.send_cursor(cursor(5))
  pair.run()
  assert_true(pair.viewer_saw() is [CursorShape({ id: 5, .. })])
  assert_true(
    try {
      pair.host.send_cursor(cursor(7, width=513))
      false
    } catch {
      _ => true
    },
  )
  pair.viewer.set_toggle(ShowRemoteCursor, true)
  pair.run()
  assert_true(pair.host_did() is [Streams({ cursor_position: true, .. })])
  pair.host.send_cursor_position(10, 20)
  pair.run()
  assert_true(pair.viewer_saw() is [CursorPosition(10, 20)])
}

///|
test "a Retina display is counted in pixels" {
  // 1440 x 900 points, right of another display.
  let displays = [
    display(0, 1920, 1080),
    @hosting.Display(x=1920, y=-100, width=2880, height=1800, scale=2),
  ]
  let viewer = () => viewer_config(toggles=[ShowRemoteCursor])
  let pair = logged_in(
    viewer=viewer(),
    host=host_config(platform="Mac OS", displays~),
  )
  let at = (mask, x, y) => {
    guard pair.force(mouse(mask, x, y)) is [Mouse(event)] else {
      fail("not a mouse event")
    }
    (event.x, event.y)
  }
  for kind in [0, 1 | (1 << 3), 2 | (1 << 3)] {
    assert_eq(at(kind, 1920, -100), (1920, -100))
    assert_eq(at(kind, 4799, 1699), (3359, 799))
    // On another display, where one pixel is one point.
    assert_eq(at(kind, 100, 200), (100, 200))
  }
  // How far, not where.
  for kind in [3, 4, 5] {
    assert_eq(at(kind, 2000, 40), (2000, 40))
  }
  pair.host.send_cursor_position(3359, 799)
  pair.host.send_cursor_position(100, 200)
  pair.run()
  assert_true(
    pair.viewer_saw() is [CursorPosition(4798, 1698), CursorPosition(100, 200)],
  )
  pair.did(pair.host.set_displays([]))
  assert_eq(at(0, 2000, 40), (2000, 40))
  // Viewers divide by the scale of a Linux machine themselves.
  let linux = logged_in(viewer=viewer(), host=host_config(displays~))
  assert_true(linux.force(mouse(0, 4799, 1699)) is [Mouse({ x: 4799, .. })])
  linux.host.send_cursor_position(3359, 799)
  linux.run()
  assert_true(linux.viewer_saw() is [CursorPosition(3359, 799)])
}

///|
test "following the cursor and the window in front" {
  let pair = logged_in(
    viewer=viewer_config(toggles=[FollowRemoteCursor, FollowRemoteWindow]),
  )
  // Display 1 is shown. The others are left and right of it.
  pair.host.send_cursor_position(2000, 10)
  pair.host.send_cursor_position(5, 10)
  pair.host.send_cursor_position(6, 10)
  pair.host.send_cursor_position(5, 5000)
  pair.run()
  assert_true(pair.viewer_saw() is [FollowDisplay(0)])
  pair.viewer.switch_display(0)
  pair.run()
  pair.clear()
  pair.host.send_cursor_position(5, 10)
  pair.host.send_focus(2)
  pair.host.send_focus(9)
  pair.run()
  assert_true(pair.viewer_saw() is [FollowDisplay(2)])
  // Not with several displays in view.
  pair.viewer.capture_displays([0, 1])
  pair.run()
  assert_true(pair.host_did() is [_, _, Streams({ focus: false, .. })])
  pair.host.send_focus(1)
  pair.host.send_cursor_position(2000, 10)
  assert_eq(sent(pair.host), [])
}

///|
test "audio" {
  let pair = logged_in(viewer=viewer_config(toggles=[DisableAudio]))
  pair.host.set_audio_format(sample_rate=48000, channels=2)
  pair.host.send_audio(b"opus")
  assert_eq(sent(pair.host), [])
  // The format comes first when the viewer wants audio after all.
  pair.viewer.set_toggle(DisableAudio, false)
  pair.run()
  pair.host.send_audio(b"opus")
  pair.run()
  assert_true(
    pair.viewer_saw()
    is [AudioFormat(sample_rate=48000, channels=2), Audio(b"opus")],
  )
  pair.did(pair.host.set_permission(Audio, false))
  pair.host.send_audio(b"opus")
  pair.run()
  assert_true(pair.viewer_saw() is [PermissionChanged(Audio, false)])
}

///|
test "chat, notices and requests we decline" {
  let pair = logged_in()
  pair.host.send_chat("hello")
  pair.host.send_message_box(kind="info", title="Desk", text="Going down")
  pair.run()
  assert_true(
    pair.viewer_saw()
    is [Chat("hello"), MessageBox(kind="info", title="Desk", text="Going down")],
  )
  assert_true(
    pair.force_misc(ChatMessage(@proto.ChatMessage("hi"))) is [Chat("hi")],
  )
  assert_true(pair.force_misc(ClientRecordStatus(true)) is [Recording(true)])
  pair.force(VoiceCallRequest(@proto.VoiceCallRequest(7, true))) |> ignore
  pair.force(ScreenshotRequest(@proto.ScreenshotRequest(0, "sid"))) |> ignore
  pair.force_misc(TogglePrivacyMode(@proto.TogglePrivacyMode("x", true)))
  |> ignore
  assert_true(
    sent(pair.host)
    is [
      VoiceCallResponse({ accepted: false, req_timestamp: 7, .. }),
      ScreenshotResponse({ sid: "sid", msg: "Not supported", .. }),
      Misc(
        {
          union: BackNotification(
            { union: PrivacyModeState(PrvOnFailedDenied), impl_key: "x", .. },
          ),
        },
      ),
    ],
  )
}

///|
test "locking the screen at the end" {
  let config = viewer_config(toggles=[LockAfterSessionEnd])
  let pair = logged_in(viewer=config)
  pair.viewer.close()
  pair.run()
  assert_true(pair.host_did() is [LockScreen, Closed("Peer close")])
  let pair = logged_in(viewer=config)
  assert_true(pair.host.close(lock=false) is [Closed(_)])
  let pair = logged_in(viewer=config)
  pair.host.set_permission(Keyboard, false) |> ignore
  assert_true(pair.host.close() is [Closed(_)])
  // Nor when the viewer is back before the old connection ended.
  let access = access()
  let old = connect(access~, config)
  let new = connect(access~, config)
  old.clear()
  new.clear()
  assert_true(old.host.tick(now=START + 30 * SECOND) is [Closed("Timeout")])
  assert_true(new.host.close() is [LockScreen, Closed(_)])
}

///|
test "probes measure the network and set the pace" {
  let quality = @hosting.QualityControl(now=START)
  let pair = logged_in(quality~)
  quality.add_display(1, adjustable=true)
  quality.set_bitrate(1234)
  assert_true(pair.host.tick(now=START) is [])
  // One at a time.
  assert_true(pair.host.tick(now=START + 1000) is [])
  let probes = pair.host.take_outgoing()
  assert_eq(probes.length(), 1)
  assert_true(
    pair.viewer.receive(probes[0]) is [Network(delay=0, target_bitrate=1234)],
  )
  let answers = pair.viewer.take_outgoing()
  pair.host.receive(answers[0], now=START + 1040) |> ignore
  assert_eq(pair.host.delay(), 1040)
  // An answer to nothing does not count.
  pair.host.receive(answers[0], now=START + 9000) |> ignore
  assert_eq(pair.host.delay(), 1040)
  pair.now = START + 10_000
  pair.wait(1)
  assert_true(pair.viewer_saw() is [Network(delay=1040, ..)])
  for _ in 0..<20 {
    pair.wait(1)
  }
  assert_eq(quality.fps(), 30)
  // The viewer stops answering.
  for i in 1L..<6 {
    pair.host.tick(now=pair.now + i * SECOND) |> ignore
  }
  assert_eq(quality.fps(), 5)
}

///|
test "a viewer's own probe comes back" {
  let pair = logged_in()
  let probe = @proto.TestDelay::TestDelay(5, true, 0, 0)
  assert_true(pair.force(TestDelay(probe)) is [])
  assert_eq(sent(pair.host), [TestDelay(probe)])
}

///|
test "quality and frame rate that viewers ask for" {
  let quality = @hosting.QualityControl(now=START, adaptive=false)
  let access = access()
  let slow = connect(
    access~,
    quality~,
    viewer_config(session_id=1, fps=10, quality=Low),
  )
  assert_eq(quality.ratio(), 0.5)
  assert_eq(quality.fps(), 30)
  quality.count_frames(1, 10, now=START)
  assert_eq(quality.fps(), 10)
  let fast = connect(
    access~,
    quality~,
    viewer_config(session_id=2, fps=60, quality=Best),
  )
  // The latest choice of quality counts, and the slowest frame rate.
  assert_eq(quality.ratio(), 1.5)
  slow.viewer.set_quality(Custom(100))
  slow.run()
  assert_eq(quality.ratio(), 2)
  for _ in 0..<10 {
    slow.wait(1)
    fast.wait(1)
  }
  assert_eq(quality.fps(), 10)
  slow.host.close() |> ignore
  assert_eq(quality.ratio(), 2)
  for _ in 0..<10 {
    fast.wait(1)
  }
  assert_eq(quality.fps(), 60)
  assert_true(fast.force_misc(AutoAdjustFps(20)) is [])
  quality.count_frames(1, 10, now=fast.now)
  assert_eq(quality.fps(), 20)
  assert_true(fast.force_misc(AutoAdjustFps(0xFFFF_FFFF)) is [])
  assert_eq(quality.fps(), 20)
}

///|
test "what a viewer decodes" {
  let pair = logged_in()
  assert_true(
    pair.host.decoding() is { codecs: [VP9, AV1], full_colour: [], .. },
  )
  pair.viewer.set_decoders([VP8])
  pair.run()
  assert_true(pair.host_did() is [DecodingChanged])
  pair.viewer.set_decoders([VP8])
  pair.run()
  assert_true(pair.host_did() is [])
  assert_true(pair.host.decoding() is { codecs: [VP8], prefer: None, .. })
  // A viewer that says nothing is taken to know VP9.
  let host = alone(access=access())
  receive(host, LoginRequest(login_request())) |> ignore
  assert_true(host.decoding() is { codecs: [VP9], .. })
}

///|
test "one codec for all viewers" {
  let viewer = (
    codecs : Array[@hosting.Codec],
    prefer : @hosting.Codec?,
    full : Bool,
  ) => {
    let decoding : @hosting.Decoding = {
      codecs,
      full_colour: [VP9, AV1],
      prefer,
      prefer_full_colour: full,
    }
    decoding
  }
  let encoders : Array[@hosting.Codec] = [VP8, VP9, AV1, H264, H265]
  let choose = (viewers : Array[@hosting.Decoding]) => {
    @hosting.choose_codec(viewers, encoders~, full_colour=[VP9])
  }
  let all = encoders
  assert_eq(choose([]), (H265, false))
  assert_eq(choose([viewer(all, None, false)]), (H265, false))
  assert_eq(choose([viewer([VP8, VP9, AV1], None, true)]), (AV1, false))
  assert_eq(choose([viewer(all, Some(VP9), true)]), (VP9, true))
  // Everyone has to be able to decode it, and want full colour.
  assert_eq(
    choose([viewer(all, Some(H264), true), viewer([VP8, VP9], None, false)]),
    (VP9, false),
  )
  // The most wanted; the first of equals.
  assert_eq(
    choose([
      viewer(all, Some(VP8), false),
      viewer(all, Some(AV1), false),
      viewer(all, Some(AV1), false),
    ]).0,
    AV1,
  )
  assert_eq(
    choose([viewer(all, Some(VP8), false), viewer(all, Some(AV1), false)]).0,
    VP8,
  )
  assert_eq(choose([viewer([VP8], None, false)]).0, VP8)
  assert_eq(choose([viewer([], None, false)]).0, VP9)
  assert_eq(
    @hosting.choose_codec([viewer(all, Some(H265), false)], encoders=[VP9]).0,
    VP9,
  )
}

///|
test "options that cannot be used" {
  let raises = (run : (@hosting.Access) -> Unit raise @hosting.HostError) => {
    try {
      run(access())
      false
    } catch {
      @hosting.HostError::BadOption(_) => true
      _ => false
    }
  }
  assert_true(raises(access => access.set_second_factor(Some(b"short"))))
  assert_true(raises(access => access.set_permanent_password(Some(b"plain"))))
  assert_false(raises(access => access.set_second_factor(None)))
}

///|
/// Whatever arrives, the host goes on or closes. A viewer that may only watch
/// never causes anything but what watching needs.
test "random and damaged messages" {
  let random = @random.Rand::chacha8(seed=b"ABCDEFGHIJKLMNOPQRSTUVWXYZ123456")
  let good = [..requests().map(one => one.0), LoginRequest(login_request())].map(union => {
      @proto.encode(@proto.Message(union~))
    },
  )
  let permissions = @hosting.Permissions(
    keyboard=false,
    clipboard=false,
    file=false,
    restart=false,
    block_input=false,
  )
  for round in 0..<3000 {
    let bytes = if round % 3 == 0 {
      Bytes::makei(random.int(limit=40), _ => random.int(limit=256).to_byte())
    } else {
      let bytes = good[random.int(limit=good.length())].to_array()
      for _ in 0..<(1 + random.int(limit=3)) {
        if !bytes.is_empty() {
          bytes[random.int(limit=bytes.length())] = random
            .int(limit=256)
            .to_byte()
        }
      }
      Bytes::from_array(bytes)
    }
    let host = alone(access=access())
    let events = host.receive(bytes, now=START)
    assert_false(host.is_logged_in() && !(events is [LoggedIn(_), ..]))
    let pair = logged_in(host=host_config(permissions~))
    for event in pair.host.receive(bytes, now=START) {
      assert_false(
        event
        is (Mouse(_)
        | Key(_)
        | Pointer(_)
        | Clipboard(_)
        | FileClipboard(_)
        | Restart
        | BlockInput(_)
        | ResolutionWanted(..)
        | LoggedIn(_)),
      )
    }
  }
}
