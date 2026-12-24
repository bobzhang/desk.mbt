// These make the system's events and read them back. None is posted.

///|
extern "c" fn Event::read(self : Event) -> FixedArray[Int64] = "desk_input_read"

///|
priv struct Seen {
  kind : Int64
  flags : UInt32
  at : (Int64, Int64)
  code : Int64
  repeat : Int64
  button : Int64
  clicks : Int64
  number : Int64
  by : (Int64, Int64)
  lines : (Int64, Int64)
  points : (Int64, Int64)
  exact : Int64
  text : String
}

///|
/// Set in every key event; it has no name.
const SYNTHETIC : UInt32 = 0x2000_0000

///|
fn seen(action : Action) -> Array[Seen] {
  action
  .events()
  .map(event => {
    let all = event.read()
    let text = Bytes::makei((all.length() - 16) * 2, i => {
      (all[16 + i / 2] >> (i % 2 * 8)).to_byte()
    })
    {
      kind: all[0],
      flags: all[1].to_int().reinterpret_as_uint() & SYNTHETIC.lnot(),
      at: (all[2], all[3]),
      code: all[4],
      repeat: all[5],
      button: all[6],
      clicks: all[7],
      number: all[8],
      by: (all[9], all[10]),
      lines: (all[11], all[12]),
      points: (all[13], all[14]),
      exact: all[15],
      text: @utf16.decode_lossy(text, endianness=Little),
    }
  })
}

///|
fn one(action : Action) -> Seen raise {
  match seen(action) {
    [event] => event
    all => fail("\{all.length()} events")
  }
}

///|
/// From `CGEventTypes.h`.
let kinds : Map[String, Int64] = {
  "left down": 1,
  "left up": 2,
  "right down": 3,
  "right up": 4,
  "moved": 5,
  "left dragged": 6,
  "right dragged": 7,
  "key down": 10,
  "key up": 11,
  "flags changed": 12,
  "scrolled": 22,
  "other down": 25,
  "other up": 26,
  "other dragged": 27,
}

///|
test "keys" {
  let event = one(Key(8, down=true, repeat=false, flags=COMMAND | 8))
  assert_eq(event.kind, kinds["key down"])
  assert_eq(event.code, 8)
  assert_eq(event.flags, 0x10_0008)
  assert_eq(event.repeat, 0)
  let event = one(Key(8, down=false, repeat=false, flags=0))
  assert_eq(event.kind, kinds["key up"])
  assert_eq(event.flags, 0)
  let event = one(Key(8, down=true, repeat=true, flags=0))
  assert_eq(event.repeat, 1)
}

///|
test "keys that have flags of their own" {
  let flags = code => {
    let event = one(Key(code, down=true, repeat=false, flags=SHIFT))
    event.flags
  }
  assert_eq(flags(0), SHIFT)
  // The left arrow, F11, a digit of the keypad and Help.
  assert_eq(flags(0x7B), SHIFT | 0xA0_0000)
  assert_eq(flags(0x67), SHIFT | 0x80_0000)
  assert_eq(flags(0x52), SHIFT | 0x20_0000)
  assert_eq(flags(0x72), SHIFT | 0xC0_0000)
}

///|
test "modifiers" {
  for
    code in (
      [0x36, 0x37, 0x38, 0x39, 0x3A, 0x3B, 0x3C, 0x3D, 0x3E, 0x3F] :
      Array[UInt32]) {
    let event = one(
      Key(code, down=true, repeat=false, flags=modifier_flags(code)),
    )
    assert_eq(event.kind, kinds["flags changed"])
    assert_eq(event.flags, modifier_flags(code))
    assert_eq(event.code, code.to_int64())
    let event = one(Key(code, down=false, repeat=false, flags=0))
    assert_eq(event.kind, kinds["flags changed"])
    assert_eq(event.flags, 0)
  }
}

///|
test "any code makes an event" {
  for code in 0..<0x100 {
    let code = code.reinterpret_as_uint()
    let event = one(Key(code, down=true, repeat=true, flags=0))
    assert_eq(event.code, code.to_int64())
  }
}

///|
test "text" {
  for
    text in [
      "a",
      "é",
      "桌",
      "👩‍👩‍👧",
      "🇫🇷",
      "e" + "\u{301}".repeat(19),
    ] {
    guard seen(Text(text, flags=SHIFT)) is [down, up] else {
      fail("not two events")
    }
    assert_eq(down.text, text)
    assert_eq(up.text, text)
    assert_eq(down.kind, kinds["key down"])
    assert_eq(up.kind, kinds["key up"])
    assert_eq(down.flags, SHIFT)
  }
}

///|
test "buttons" {
  let buttons : Array[(@input.Button, Int64, String)] = [
    (Left, 0, "left"),
    (Right, 1, "right"),
    (Middle, 2, "other"),
    (Back, 3, "other"),
    (Forward, 4, "other"),
  ]
  for each in buttons {
    let (button, number, name) = each
    let click = { button, count: 2, number: 77, }
    let events = [
      ..seen(Button(click, (-5, 6), down=true, flags=CONTROL)),
      ..seen(Move((-5, 6), by=None, click=Some(click), flags=CONTROL)),
      ..seen(Button(click, (-5, 6), down=false, flags=CONTROL)),
    ]
    assert_eq(events.map(event => event.kind), [
      kinds["\{name} down"],
      kinds["\{name} dragged"],
      kinds["\{name} up"],
    ])
    for event in events {
      assert_eq(event.button, number)
      assert_eq(event.clicks, 2)
      assert_eq(event.number, 77)
      assert_eq(event.at, (-5, 6))
      assert_eq(event.flags, CONTROL)
    }
  }
}

///|
test "moves" {
  let event = one(Move((3, 4), by=None, click=None, flags=0))
  assert_eq(event.kind, kinds["moved"])
  assert_eq(event.at, (3, 4))
  assert_eq(event.by, (0, 0))
  let event = one(Move((3, 4), by=Some((-10_000, 9)), click=None, flags=0))
  assert_eq(event.by, (-10_000, 9))
}

///|
test "scrolling" {
  let event = one(Scroll(x=-2, y=3, exact=false, flags=SHIFT))
  assert_eq(event.kind, kinds["scrolled"])
  assert_eq(event.lines, (-2, 3))
  assert_eq(event.exact, 0)
  assert_eq(event.flags, SHIFT)
  let event = one(Scroll(x=-2, y=30, exact=true, flags=0))
  assert_eq(event.points, (-2, 30))
  assert_eq(event.exact, 1)
  // The largest there are keep their sign.
  for exact in [false, true] {
    let event = one(Scroll(x=-MAX_STEP, y=MAX_STEP, exact~, flags=0))
    assert_true(event.lines.0 < 0 && event.lines.1 > 0)
    assert_true(event.points.0 < 0 && event.points.1 > 0)
  }
}

///|
test "locking makes no event" {
  assert_eq(seen(Lock).length(), 0)
}

///|
/// Everything a viewer does, up to the last step.
test "from a viewer to events" {
  let log = []
  let machine = Machine(system={
    ..System::mac(),
    post: action => {
      for event in seen(action) {
        log.push(event)
      }
    },
  })
  let viewer = Injector(machine)
  let keyboard = @input.Keyboard(platform=MacOS, mode=Map)
  let meta = @input.Modifiers(meta=true)
  for
    input in [
      @input.KeyInput("MetaLeft", "Meta", down=true, modifiers=meta),
      @input.KeyInput("ArrowLeft", "ArrowLeft", down=true, modifiers=meta),
    ] {
    for event in keyboard.event(input) {
      viewer.key(event)
    }
  }
  viewer.release_all()
  assert_eq(log.map(event => (event.kind, event.code, event.flags)), [
    (12, 0x37, 0x10_0008),
    (10, 0x7B, 0xB0_0008),
    (11, 0x7B, 0xB0_0008),
    (12, 0x37, 0),
  ])
}

///|
/// Reads only. The rest depends on this Mac.
test "what the system tells" {
  let mac = System::mac()
  for area in (mac.displays)() {
    assert_true(area.width > 0 && area.height > 0)
  }
  let double_click = (mac.double_click)()
  assert_true(double_click >= 100 && double_click <= 10_000)
  let before = (mac.now)()
  assert_true(before > 0 && (mac.now)() >= before)
  assert_true((mac.key_of)('\u{10FFFF}') is None)
  if (mac.key_of)(' ') is Some(code) {
    assert_eq(code, 0x31)
  }
  // No dialog comes from this one.
  may_control() |> ignore
}
