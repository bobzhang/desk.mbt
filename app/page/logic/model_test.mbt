///|
/// Gives the messages one after another and returns what was asked for since the
/// first of `watch`.
fn play(
  model : @logic.Model,
  messages : Array[@logic.Msg],
) -> (@logic.Model, Array[@logic.Action]) {
  let mut model = model
  let all = []
  for message in messages {
    let (next, actions) = model.update(message)
    model = next
    all.append(actions)
  }
  (model, all)
}

///|
let linked : @logic.Msg = Linked(decoders=["VP9"], full_colour=true)

///|
fn watching(current~ : Int32 = 0) -> @logic.Msg {
  let screen : @link.Screen = { name: "", width: 1920, height: 1080, }
  Received(
    Status(
      Watching(
        hostname="studio",
        username="ada",
        platform="Windows",
        screens=[screen, screen],
        current~,
        encrypted=true,
        direct=false,
        detour="",
      ),
    ),
  )
}

///|
fn saved(
  key~ : String = "k=",
  peer_id~ : String = "123456789",
  address~ : String = "",
  direct~ : Bool = false,
) -> @link.ToPage {
  Saved(server="s.example", key~, peer_id~, address~, direct~)
}

///|
fn filled() -> @logic.Model {
  play(@logic.Model(), [linked, Received(saved())]).0
}

///|
fn session() -> @logic.Model {
  play(filled(), [ConnectPressed(password=""), watching()]).0
}

///|
test "says what it decodes as soon as it is linked" {
  let (model, actions) = play(@logic.Model(), [linked])
  assert_true(model.linked)
  debug_inspect(
    actions,
    content=(
      #|[Send(Ready(decoders=["VP9"], full_colour=true))]
    ),
  )
}

///|
test "saved values fill the form and the first empty field gets the focus" {
  let (model, actions) = play(@logic.Model(), [
    Received(saved(key="", peer_id="1")),
  ])
  assert_eq(model.server, "s.example")
  assert_eq(actions, [Focus("key")])
}

///|
test "a lost connection does not undo what was typed" {
  let (model, _) = play(filled(), [
    PeerTyped("42"),
    Unlinked,
    linked,
    Received(saved()),
  ])
  assert_eq(model.peer_id, "42")
}

///|
test "connecting trims what was typed" {
  let (model, actions) = play(filled(), [
    ServerTyped(" s.example\t"),
    PeerTyped("123 456 789 "),
    ConnectPressed(password=" p "),
  ])
  assert_eq(model.status, Connecting)
  assert_eq(actions, [
    Send(
      Connect(server="s.example", key="k=", peer_id="123456789", password=" p "),
    ),
    Focus("progress"),
  ])
}

///|
test "an incomplete form is not sent" {
  let (model, actions) = play(filled(), [
    KeyTyped("  "),
    ConnectPressed(password="p"),
  ])
  assert_eq(actions, [Focus("key")])
  assert_true(model.mistake is Some(("key", _)))
  assert_eq(model.status, Idle(error=""))
  // It goes away with the next change.
  assert_eq(play(model, [KeyTyped("k")]).0.mistake, None)
}

///|
test "a wrong password empties the field again" {
  let (model, actions) = play(filled(), [
    ConnectPressed(password="x"),
    Received(Status(NeedPassword(wrong=true))),
    LoginPressed(password="y"),
    Received(Status(NeedPassword(wrong=true))),
  ])
  assert_eq(model.status, NeedPassword(wrong=true))
  assert_eq(actions[2:].to_owned(), [
    AskAgain("login-password"),
    Send(Login(password="y")),
    Focus("progress"),
    AskAgain("login-password"),
  ])
}

///|
test "an empty password is not taken for asking to accept" {
  let (model, _) = play(filled(), [Received(Status(NeedPassword(wrong=false)))])
  let (same, actions) = play(model, [LoginPressed(password="")])
  assert_eq(same.status, NeedPassword(wrong=false))
  assert_eq(actions, [Focus("login-password")])
  let (asked, actions) = play(model, [AskPressed])
  assert_eq(asked.status, WaitingForApproval)
  assert_eq(actions, [Send(Login(password="")), Focus("progress")])
}

///|
test "codes" {
  let (model, actions) = play(filled(), [
    Received(Status(NeedCode(wrong=false))),
    CodePressed(code=" "),
    CodePressed(code="123 456"),
  ])
  assert_eq(model.status, LoggingIn)
  assert_eq(actions, [
    AskAgain("code"),
    Focus("code"),
    Send(Code(code="123456")),
    Focus("progress"),
  ])
}

///|
test "a session begins and ends" {
  let (model, actions) = play(filled(), [watching(current=1)])
  assert_true(model.controls())
  assert_eq(actions, [Watch(display=1), Control(true), Focus("picture")])
  let (model, actions) = play(model, [
    Received(Status(Idle(error="It hung up."))),
  ])
  assert_false(model.controls())
  assert_eq(actions, [Control(false), StopWatching, Focus("peer-id")])
}

///|
test "switching displays" {
  let (_, actions) = play(session(), [
    DisplayPicked(0),
    DisplayPicked(1),
    watching(current=1),
  ])
  assert_eq(actions, [
    Watch(display=1),
    Send(ShowDisplay(1)),
    Focus("picture"),
    Watch(display=1),
    Control(true),
  ])
}

///|
test "view-only stops input before saying so, and starts it after" {
  let (model, actions) = play(session(), [ViewOnlyPressed])
  assert_eq(actions, [Control(false), Send(ViewOnly(true))])
  let (_, actions) = play(model, [ViewOnlyPressed])
  assert_eq(actions, [Send(ViewOnly(false)), Control(true), Focus("picture")])
}

///|
test "a machine that takes no input gets none" {
  let (model, actions) = play(session(), [
    Received(CanControl(false)),
    ViewOnlyPressed,
    ViewOnlyPressed,
    Received(CanControl(true)),
  ])
  assert_eq(actions.filter(action => action is Control(_)), [
    Control(false),
    Control(false),
    Control(false),
    Control(true),
  ])
  assert_true(model.controls())
}

///|
test "input waits while the link is down" {
  let (model, actions) = play(session(), [Unlinked])
  assert_eq(actions, [Control(false)])
  let (model, actions) = play(model, [linked, watching()])
  assert_true(model.controls())
  assert_eq(actions[1:].to_owned(), [Watch(display=0), Control(true)])
}

///|
test "few notices at once, and none twice" {
  let notice = (text : String) => @logic.Msg::Received(Notice(title="", text~))
  let (model, _) = play(filled(), [
    notice("a"),
    notice("b"),
    notice("a"),
    notice("c"),
    notice("d"),
    NoticeDismissed(1),
  ])
  assert_eq(model.notices.map(notice => notice.text), ["a", "d"])
}

///|
test "cursors do not redraw the page" {
  let model = session()
  let shape : @link.ToPage = CursorSelected(id="7")
  let (same, actions) = play(model, [Received(shape)])
  assert_eq(same, model)
  assert_eq(actions, [Cursor(shape)])
}

///|
test "words" {
  assert_eq(@logic.group_id("1234567890"), "1 234 567 890")
  assert_eq(@logic.group_id("123456"), "123 456")
  assert_eq(@logic.group_id("studio-mac"), "studio-mac")
  assert_eq(
    @logic.describe_machine("studio", "ada", "Linux"),
    "ada on studio, Linux",
  )
  assert_eq(@logic.describe_machine("studio", "", ""), "studio")
  assert_true(@logic.has_lock("Mac OS"))
  assert_false(@logic.has_ctrl_alt_del("Mac OS"))
  assert_false(@logic.has_lock("Android"))
}

///|
test "full screen changes when the window says so" {
  let (model, actions) = play(session(), [FullScreenPressed])
  assert_false(model.full_screen)
  assert_eq(actions, [Send(FullScreen(true)), Focus("picture")])
  let (model, _) = play(model, [Received(FullScreen(true))])
  assert_true(model.full_screen)
  assert_eq(play(model, [FullScreenPressed]).1, [
    Send(FullScreen(false)),
    Focus("picture"),
  ])
  // The form has no button to leave it.
  let (_, actions) = play(model, [Received(Status(Idle(error="")))])
  assert_true(actions.contains(Send(FullScreen(false))))
}

///|
test "by address, only the address is needed and sent" {
  let (model, actions) = play(@logic.Model(), [
    linked,
    WayPicked(direct=true),
    ConnectPressed(password="p"),
  ])
  assert_true(model.mistake is Some(("address", _)))
  assert_eq(actions[1:].to_owned(), [Focus("address"), Focus("address")])
  let (model, actions) = play(model, [
    AddressTyped(" 192.168.1.20 "),
    ConnectPressed(password="p"),
  ])
  assert_eq(model.status, Connecting)
  assert_eq(actions, [
    Send(ConnectDirect(address="192.168.1.20", password="p")),
    Focus("progress"),
  ])
}

///|
test "the way last used is back, unless something was typed" {
  let last = saved(address="10.0.0.2", direct=true)
  let (model, actions) = play(@logic.Model(), [linked, Received(last)])
  assert_true(model.direct)
  assert_eq(actions[1:].to_owned(), [Focus("address")])
  let (model, _) = play(filled(), [Unlinked, linked, Received(last)])
  assert_false(model.direct)
}

///|
test "choosing the other way drops the old error" {
  let (model, _) = play(filled(), [
    ConnectPressed(password=""),
    Received(Status(Idle(error="Offline"))),
    WayPicked(direct=true),
  ])
  assert_eq(model.status, Idle(error=""))
}

///|
test "the native side can start in view only" {
  let (model, actions) = play(filled(), [
    ConnectPressed(password=""),
    Received(Watch(quality="balanced", view_only=true)),
    watching(),
  ])
  assert_true(model.view_only)
  assert_eq(actions.filter(action => action is Control(_)), [Control(false)])
  // The next connection starts afresh.
  let (model, _) = play(model, [
    LeavePressed,
    Received(Status(Idle(error=""))),
    ConnectPressed(password=""),
    watching(),
  ])
  assert_true(model.controls())
}

///|
test "sharing the clipboard" {
  let model = session()
  // Nothing to choose until the machine agrees.
  assert_false(model.may_share_clipboard)
  let (model, actions) = play(model, [
    Received(Allowed(sound=true, clipboard=true, files=false)),
    ShareClipboardPressed,
  ])
  assert_true(model.may_share_clipboard)
  assert_false(model.share_clipboard)
  assert_eq(actions, [Send(ShareClipboard(false)), Focus("picture")])
  let (_, actions) = play(model, [ShareClipboardPressed])
  assert_eq(actions, [Send(ShareClipboard(true)), Focus("picture")])
  // The next connection starts afresh, a page that loads again does not.
  let (model, _) = play(model, [
    LeavePressed,
    Received(Status(Idle(error=""))),
    ConnectPressed(password=""),
  ])
  assert_true(model.share_clipboard)
  let (model, _) = play(model, [Received(ShareClipboard(false))])
  assert_false(model.share_clipboard)
}

///|
fn lost(attempt~ : Int32 = 1, seconds~ : Int32 = 1) -> @logic.Msg {
  Received(Status(Reconnecting(error="gone", attempt~, seconds~)))
}

///|
test "a lost connection keeps the picture and the toolbar" {
  let watching_model = { ..session(), full_screen: true, delay: Some(9), }
  let (model, actions) = play(watching_model, [lost()])
  // Full screen stays, too.
  assert_eq(actions, [Control(false), Pause, Focus("away")])
  assert_true(model.has_picture())
  assert_false(model.is_watching() || model.controls())
  assert_eq(model.watched, Some(watching_model.status))
  assert_eq(model.delay, None)
  // The countdown moves no focus.
  let (model, actions) = play(model, [
    lost(seconds=0),
    lost(attempt=2, seconds=2),
  ])
  assert_eq(actions, [])
  let (_, actions) = play(model, [TryNowPressed])
  assert_eq(actions, [Send(Reconnect), Focus("away")])
  let (back, actions) = play(model, [watching(current=1)])
  assert_eq(actions, [Watch(display=1), Control(true), Focus("picture")])
  assert_eq(back.watched, None)
}

///|
test "choices count while the connection is lost" {
  let (model, _) = play(session(), [lost()])
  let (model, actions) = play(model, [
    ViewOnlyPressed,
    QualityPicked("best"),
    // Nothing to choose from yet.
    DisplayPicked(1),
    CtrlAltDelPressed,
  ])
  assert_true(actions.contains(Send(ViewOnly(true))))
  assert_true(actions.contains(Send(Quality("best"))))
  assert_false(actions.contains(Send(ShowDisplay(1))))
  let (_, actions) = play(model, [watching()])
  assert_true(actions.contains(Control(false)))
}

///|
test "a lost connection that ends in a form" {
  let (model, _) = play(session(), [lost()])
  let away = { ..model, full_screen: true, }
  let (model, actions) = play(away, [Received(Status(Idle(error="offline")))])
  assert_eq(actions, [
    Control(false),
    StopWatching,
    Send(FullScreen(false)),
    Focus("peer-id"),
  ])
  assert_eq(model.watched, None)
  // The password is needed again, and lost once more while it is typed.
  let (model, actions) = play(away, [
    Received(Status(NeedPassword(wrong=false))),
    lost(attempt=2),
  ])
  assert_eq(actions, [
    Control(false),
    StopWatching,
    Send(FullScreen(false)),
    AskAgain("login-password"),
    Control(false),
    Pause,
    Focus("away"),
  ])
  assert_true(model.watched is Some(_))
}

///|
test "a page that loads while the connection is lost" {
  let (model, actions) = play(@logic.Model(), [
    linked,
    Received(saved()),
    lost(attempt=3, seconds=4),
  ])
  assert_true(model.has_picture())
  assert_eq(model.watched, None)
  assert_true(actions.contains(Pause))
}

///|
test "when the next attempt starts" {
  assert_eq([0, 1, 8].map(seconds => @logic.next_try(attempt=2, seconds~)), [
    "Attempt 2 is under way…", "Attempt 2 starts in 1 second.", "Attempt 2 starts in 8 seconds.",
  ])
}

///|
test "the files panel closes with a lost connection" {
  let watching_model = session()
  let shown = {
    ..watching_model,
    files: { ..watching_model.files, shown: true, state: Ready, },
  }
  let (model, _) = play(shown, [lost()])
  assert_false(model.files.shown)
  // There is nothing to open it with.
  let (model, actions) = play(model, [Files(Pressed)])
  assert_eq(actions, [])
  assert_false(model.files.shown)
  let (_, actions) = play(model, [watching(), Files(Pressed)])
  assert_true(actions.contains(Send(Files(Open))))
}
