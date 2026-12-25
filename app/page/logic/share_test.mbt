///|
fn caller(number : Int32, name~ : String = "ann") -> @link.Viewer {
  {
    number,
    name,
    id: "987654321",
    address: "192.0.2.7",
    wrong_password: false,
    files: false,
  }
}

///|
fn sharing(
  state~ : @link.ShareState = Online,
  asking~ : Array[@link.Viewer] = [],
  connected~ : Array[@link.Viewer] = [],
  control~ : Bool = true,
  missing~ : Array[@link.Permission] = [],
) -> @logic.Msg {
  Received(
    Share({
      ..@link.Sharing(),
      state,
      server: "s.example",
      key: "k=",
      asking,
      connected,
      control,
      missing,
    }),
  )
}

///|
test "the page to share offers the server of the form" {
  let (model, actions) = play(filled(), [Share(Opened)])
  assert_true(model.share.shown && model.share.offered)
  assert_eq((model.share.server, model.share.key), ("s.example", "k="))
  // Not the switch: the key that opened this may still be down.
  assert_eq(actions, [Send(Share(Check)), Focus("share")])
  // Nothing is shared by looking at it.
  assert_false(model.share.is_on())
  let (model, actions) = play(model, [Share(Switched)])
  assert_eq(actions, [
    Send(Share(Start(server="s.example", key="k=", direct=false))),
  ])
  assert_false(model.share.offered)
  // It says on only once the native side does.
  assert_false(model.share.is_on())
  let (model, actions) = play(model, [sharing(state=Starting), Share(Switched)])
  assert_true(model.share.is_on())
  assert_eq(actions, [Send(Share(Stop))])
  let (model, actions) = play(model, [Share(BackPressed)])
  assert_false(model.share.shown)
  assert_true(model.share.is_on())
  assert_eq(actions, [Focus("peer-id")])
}

///|
test "the server used last comes before the one of the form" {
  let known : @link.Sharing = {
    ..@link.Sharing(),
    server: "mine.example",
    key: "m=",
  }
  let (model, _) = play(filled(), [Received(Share(known)), Share(Opened)])
  assert_eq(model.share.server, "mine.example")
  assert_false(model.share.offered)
  let (model, _) = play(filled(), [Share(Opened), Received(Share(known))])
  assert_eq(model.share.server, "mine.example")
  // What is typed stays.
  let (model, _) = play(model, [
    Share(ServerTyped("new")),
    Received(Share(known)),
  ])
  assert_eq(model.share.server, "new")
}

///|
test "sharing does not start without a server and its key" {
  let (model, _) = play(@logic.Model(), [linked, Share(Opened)])
  let (model, actions) = play(model, [Share(Switched)])
  assert_eq(actions, [Focus("share-server")])
  assert_true(model.share.mistake is Some(("share-server", _)))
  let (model, actions) = play(model, [
    Share(ServerTyped(" s.example ")),
    Share(Switched),
    Share(KeyTyped("k= ")),
    Share(Switched),
  ])
  assert_eq(actions, [
    Focus("share-key"),
    Send(Share(Start(server="s.example", key="k=", direct=false))),
  ])
  assert_eq(model.share.mistake, None)
}

///|
test "a question takes the focus, and only works after a moment" {
  let (model, actions) = play(session(), [sharing(asking=[caller(4)])])
  assert_eq(actions, [Interrupt("asking"), CountDown(4)])
  let (model, actions) = play(model, [Share(AcceptPressed(4))])
  assert_eq(actions, [])
  // Refusing always works.
  assert_eq(play(model, [Share(RefusePressed(4))]).1, [
    Send(Share(Disconnect(viewer=4))),
  ])
  let (model, _) = play(model, [Share(Seen(4))])
  // The same one again changes nothing, and neither does one behind it.
  let (model, actions) = play(model, [
    sharing(asking=[caller(4)]),
    sharing(asking=[caller(4), caller(5)]),
    Share(AcceptPressed(4)),
  ])
  assert_eq(actions, [Send(Share(Accept(viewer=4)))])
  // The next one has to be read first.
  let (model, actions) = play(model, [
    sharing(asking=[caller(5)], connected=[caller(4)]),
    Share(AcceptPressed(4)),
    Share(AcceptPressed(5)),
    Share(Seen(4)),
    Share(AcceptPressed(5)),
  ])
  assert_eq(actions, [Interrupt("asking"), CountDown(5)])
  let (model, actions) = play(model, [sharing()])
  assert_eq(actions, [Resume])
  assert_false(model.share.armed)
}

///|
test "who is connected" {
  let sign = (connected, control) => {
    play(filled(), [sharing(connected~, control~)]).0.share.sign()
  }
  assert_eq(sign([], true), None)
  assert_eq(sign([caller(1)], true), Some("ann sees and controls this Mac"))
  assert_eq(sign([caller(1)], false), Some("ann sees this Mac's screen"))
  assert_eq(
    sign([caller(1), caller(2, name="")], true),
    Some("ann and 987 654 321 see and control this Mac"),
  )
  assert_eq(
    sign([{ ..caller(1), files: true, }], true),
    Some("ann reads and changes files on this Mac"),
  )
  assert_eq(
    sign([{ ..caller(1), files: true, }, caller(2, name="bob")], false),
    Some("bob sees this Mac's screen. ann reads and changes files on this Mac"),
  )
  let share = play(filled(), [sharing(control=false)]).0.share
  assert_eq(
    share.asks({ ..caller(1), files: true, }),
    "Let ann read and change files on this Mac?",
  )
  assert_eq(share.asks(caller(1)), "Let ann see this Mac's screen?")
  assert_eq(
    sign([caller(1), caller(2), caller(3)], false),
    Some("3 viewers see this Mac's screen"),
  )
}

///|
test "a fixed password is as strong as RustDesk wants it" {
  for
    row in [
      ("", 4),
      ("abc", 3),
      ("abcdefgh", 2),
      ("Abcdefgh", 1),
      ("Abcdef1", 1),
      ("Abcdefg1", 0),
    ] {
    assert_eq(@logic.password_lacks(row.0).length(), row.1)
  }
  let (model, _) = play(filled(), [Share(Opened), Share(ChoosePressed)])
  assert_true(model.share.choosing)
  let (weak, actions) = play(model, [Share(Chosen(password="abc", again="abc"))])
  assert_eq(actions, [Focus("fixed-password")])
  assert_eq(
    weak.share.mistake,
    Some(
      (
        "fixed-password", "This password is too weak. It needs at least 8 characters, a digit and a capital letter.",
      ),
    ),
  )
  let (model, actions) = play(weak, [
    Share(Chosen(password="Abcdefg1", again="Abcdefg2")),
  ])
  assert_true(model.share.mistake is Some(("fixed-password-again", _)))
  assert_eq(actions, [AskAgain("fixed-password-again")])
  let (model, actions) = play(model, [
    Share(Chosen(password=" Abcdefg1", again="Abcdefg1 ")),
  ])
  assert_false(model.share.choosing)
  assert_eq(actions, [
    Send(Share(SetPassword(password="Abcdefg1"))),
    Focus("choose-password"),
  ])
}

///|
test "control that macOS allowed late needs a new start" {
  let restart = message => play(filled(), [message]).0.share.must_restart()
  assert_true(restart(sharing(control=false)))
  assert_false(restart(sharing(control=false, missing=[Accessibility])))
  assert_false(restart(sharing(control=true)))
  assert_false(restart(sharing(state=Off(error=""), control=false)))
}

///|
test "only the form to connect leads to the page to share" {
  let (model, actions) = play(session(), [Share(Opened)])
  assert_false(model.share.shown)
  assert_eq(actions, [])
  // Sharing can be ended from anywhere.
  assert_eq(play(model, [Share(StopPressed)]).1, [Send(Share(Stop))])
}

///|
test "by address it takes no server, but never by itself" {
  let (model, _) = play(@logic.Model(), [linked, Share(Opened)])
  assert_false(model.share.direct)
  let (model, actions) = play(model, [Share(DirectSwitched), Share(Switched)])
  assert_eq(actions, [Send(Share(Start(server="", key="", direct=true)))])
  // Half of a server is still a mistake.
  let (half, actions) = play(model, [
    Share(ServerTyped("s.example")),
    Share(Switched),
  ])
  assert_eq(actions, [Focus("share-key")])
  assert_true(half.share.mistake is Some(("share-key", _)))
  let (_, actions) = play(half, [
    Share(KeyTyped("k=")),
    Share(Switched),
    Share(DirectSwitched),
    Share(Switched),
  ])
  assert_eq(actions, [
    Send(Share(Start(server="s.example", key="k=", direct=true))),
    Send(Share(Start(server="s.example", key="k=", direct=false))),
  ])
}
