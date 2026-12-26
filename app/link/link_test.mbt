///|
test "messages survive the trip" {
  let held : @link.Held = { alt: true, ctrl: false, shift: false, meta: true, }
  let place : @link.Place = { x: 0.25, y: -0.5, width: 800, height: 450, }
  let from_page : Array[@link.FromPage] = [
    Ready(decoders=["VP9"], full_colour=true),
    Connect(server="a", key="b", peer_id="c", password="d"),
    ConnectDirect(address="a", password="d"),
    Leave,
    ShowDisplay(1),
    Key(
      code="KeyA",
      key="a",
      down=true,
      held~,
      alt_graph=false,
      caps_lock=true,
      num_lock=false,
    ),
    Move(place, held~),
    Button(place, button=2, down=false, held~),
    Sound(true),
    Decoding(display=0, fps=None, queued=3),
    Decoding(display=0, fps=Some(90), queued=0),
    Share(Start(server="s", key="k", direct=false)),
    Files(Rename(Here, list=1, row=2, name="n")),
    Files(Remove(There, list=1, rows=[(0, 3), (5, 5)])),
    Files(ConfirmRemoval(1)),
    Share(Accept(viewer=3)),
    Share(AskSystem(Accessibility)),
  ]
  for message in from_page {
    assert_eq(@link.FromPage::decode(message.encode()), message)
  }
  let to_page : Array[@link.ToPage] = [
    Status(Idle(error="")),
    Status(
      Watching(
        hostname="h",
        username="u",
        platform="Linux",
        screens=[{ name: "", width: 1920, height: 1080, }],
        current=0,
        encrypted=true,
        direct=true,
        detour="",
      ),
    ),
    Sound(false),
    Files(Removing(None)),
    Files(
      Removing(
        Some({
          id: 1,
          side: Here,
          folder: "/x",
          computer: "",
          items: [{ name: "n", kind: Link, files: 0, }],
          count: 1,
          files: 0,
          trash: true,
          stage: Asking,
          done: 0,
          total: 1,
          problems: ["p"],
          more_problems: 0,
        }),
      ),
    ),
    CursorShape(id="18446744073709551615", width=1, height=2, hot_x=3, hot_y=4),
    Share(Sharing()),
    Share({
      ..Sharing(),
      state: Refused(why="too frequent"),
      missing: [ScreenRecording],
      asking: [
        {
          number: 1,
          name: "ann",
          id: "1",
          address: "192.0.2.1",
          wrong_password: true,
          files: true,
        },
      ],
    }),
  ]
  for message in to_page {
    assert_eq(@link.ToPage::decode(message.encode()), message)
  }
}

///|
test "video head" {
  let head : @link.VideoHead = {
    display: 1,
    codec: 2,
    key: true,
    pts: 0x123456789L,
  }
  assert_eq(@link.VideoHead::read(head.write()), Some(head))
  assert_eq(@link.VideoHead::read(b"short"), None)
}

///|
test "the longest message about files fits what the native side takes" {
  let rows = Array::makei(1000, i => (2_000_000 + i * 2, 2_000_000 + i * 2))
  let message : @link.FromPage = Files(Copy(from=Here, list=1, rows~, into=1))
  let text = message.encode()
  assert_true(text.length() < 64 << 10)
  assert_eq(@link.FromPage::decode(text), message)
}
