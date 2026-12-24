///|
test "the picture keeps its shape, centred" {
  debug_inspect(
    @logic.fit(
      area_width=1000,
      area_height=1000,
      width=1920,
      height=1080,
      density=1,
    ),
    content="{ left: 0, top: 218, width: 1000, height: 563 }",
  )
  debug_inspect(
    @logic.fit(
      area_width=1000,
      area_height=300,
      width=1000,
      height=1000,
      density=2,
    ),
    content="{ left: 350, top: 0, width: 300, height: 300 }",
  )
}

///|
test "a high-density display shows every pixel" {
  // 1920 device pixels are 960 CSS pixels.
  let rect = @logic.fit(
    area_width=961,
    area_height=700,
    width=1920,
    height=1080,
    density=2,
  )
  assert_eq(rect.width, 960)
  assert_eq(rect.height, 540)
  // Edges are on whole device pixels.
  assert_eq(rect.left * 2 % 1, 0)
  assert_eq(rect.top * 2 % 1, 0)
}

///|
test "no room, no picture" {
  let rect = @logic.fit(
    area_width=0,
    area_height=10,
    width=1920,
    height=1080,
    density=2,
  )
  assert_eq(rect.width, 0)
  assert_eq(rect.place(5, 5).x, 0)
}

///|
test "places are fractions, also outside the picture" {
  let rect : @logic.Rect = { left: 100, top: 50, width: 400, height: 200, }
  assert_eq(rect.place(200, 100), { x: 0.25, y: 0.25, width: 400, height: 200, })
  assert_eq(rect.place(0, 300), { x: -0.25, y: 1.25, width: 400, height: 200, })
}

///|
test "codecs" {
  assert_eq(@logic.codec_name(0, b""), Some("vp8"))
  // The marker and profile 0; then profile 1.
  assert_eq(@logic.codec_name(1, b"\x82\x49"), Some(@logic.VP9))
  assert_eq(@logic.codec_name(1, b"\xa2\x49"), Some(@logic.VP9_FULL_COLOUR))
  // A delimiter, then a sequence header of profile 0 or 1.
  assert_eq(@logic.codec_name(2, b"\x12\x00\x0a\x0b\x00\x00"), Some(@logic.AV1))
  assert_eq(
    @logic.codec_name(2, b"\x12\x00\x0a\x0b\x20\x00"),
    Some(@logic.AV1_FULL_COLOUR),
  )
  assert_eq(@logic.codec_name(2, b"\x12"), Some(@logic.AV1))
  assert_eq(@logic.codec_name(3, b""), None)
}

///|
test "offers only what the browser confirmed" {
  assert_eq(@logic.offer(_ => true), (["VP9", "AV1", "VP8"], true))
  assert_eq(@logic.offer(_ => false), ([], false))
  // AV1 could come without full colour, so none is asked for.
  assert_eq(
    @logic.offer(codec => codec != @logic.AV1_FULL_COLOUR),
    (["VP9", "AV1", "VP8"], false),
  )
  assert_eq(@logic.offer(codec => codec.has_prefix("av01")), (["AV1"], true))
}

///|
test "decoding starts with a key frame" {
  let gate = @logic.Gate(1000)
  assert_false(gate.admit(key=false))
  // One is on its way.
  assert_false(gate.ask(1500))
  assert_true(gate.ask(3000))
  assert_true(gate.admit(key=true))
  assert_true(gate.admit(key=false))
  assert_false(gate.ask(9000))
}

///|
test "a failing decoder does not ask in a tight loop" {
  let gate = @logic.Gate(0)
  let asked = []
  for time in 0..<60000 {
    // Every key frame fails at once.
    gate.admit(key=true) |> ignore
    gate.lose()
    if gate.ask(time.to_double()) {
      asked.push(time)
    }
  }
  assert_eq(asked, [0, 2000, 6000, 14000, 30000])
  gate.succeed()
  gate.lose()
  assert_true(gate.ask(70000))
  assert_true(gate.ask(72000))
}

///|
test "decoding speed" {
  let speed = @logic.Speed()
  assert_eq(speed.fps(), None)
  let mut now = 0.0
  for i in 0..<20 {
    let pts = i.to_double()
    // The first three take long, later ones 5 ms.
    let time = if i < 3 { 100.0 } else { 5.0 }
    speed.enter(pts~, now~)
    now += time
    speed.leave(pts~, now~)
  }
  assert_eq(speed.fps(), Some(200))
  // Three at once take 5 ms each, not 5, 10 and 15.
  for pts in [20.0, 21, 22] {
    speed.enter(pts~, now~)
  }
  assert_eq(speed.queued(), 3)
  for pts in [20.0, 21, 22] {
    now += 5
    speed.leave(pts~, now~)
  }
  assert_eq(speed.fps(), Some(200))
  // One that never came out does not count as waiting for ever.
  speed.enter(pts=23, now~)
  speed.enter(pts=24, now~)
  speed.leave(pts=24, now=now + 5)
  assert_eq(speed.queued(), 0)
}

///|
let no_keys : @link.Held = {
  alt: false,
  ctrl: false,
  shift: false,
  meta: false,
}

///|
test "only the last move of a frame is sent" {
  let moves = @logic.Moves()
  let place = (x : Double) => ({ x, y: 0, width: 1, height: 1, } : @link.Place)
  assert_eq(moves.flush(), None)
  assert_true(moves.hold(place(0.1), no_keys))
  assert_false(moves.hold(place(0.2), no_keys))
  assert_eq(moves.flush(), Some(Move(place(0.2), held=no_keys)))
  assert_eq(moves.flush(), None)
  assert_false(moves.hold(place(0.2), no_keys))
  assert_eq(moves.flush(), None)
  assert_true(moves.hold(place(0.3), no_keys))
}

///|
test "wheel or trackpad" {
  let guess = @logic.WheelGuess()
  let ask = (mode, steps_x, steps_y, now) => {
    guess.is_trackpad(mode~, steps_x~, steps_y~, now~)
  }
  assert_false(ask(0, 0, -120, 0))
  assert_false(ask(0, 0, 240, 1000))
  assert_true(ask(0, 0, -9, 2000))
  assert_true(ask(0, 0, -120, 2100))
  assert_false(ask(0, 0, -120, 2500))
  assert_true(ask(0, 120, 120, 3000))
  assert_false(ask(1, 0, -9, 3100))
}

///|
fn show(strokes : Array[@logic.Stroke]) -> String {
  strokes.map(s => "\{if s.down { "+" } else { "-" }}\{s.code}").join(" ")
}

///|
test "keys that macOS never lifts are lifted with Command" {
  let keys = @logic.Keys(mac=true)
  let press = (code, key) => show(keys.press(code~, key~, repeat=false))
  assert_eq(press("MetaLeft", "Meta"), "+MetaLeft")
  assert_eq(press("ShiftLeft", "Shift"), "+ShiftLeft")
  assert_eq(press("KeyC", "c"), "+KeyC")
  assert_eq(press("KeyC", "c"), "-KeyC +KeyC")
  assert_eq(show(keys.press(code="KeyC", key="c", repeat=true)), "+KeyC")
  assert_eq(show(keys.release(code="MetaLeft", key="Meta")), "-MetaLeft -KeyC")
  assert_true(keys.any())
  assert_eq(show(keys.release(code="ShiftLeft", key="Shift")), "-ShiftLeft")
  assert_false(keys.any())
}

///|
test "the key that opened the session is not released on the machine" {
  let keys = @logic.Keys(mac=false)
  assert_eq(show(keys.release(code="Enter", key="Enter")), "")
}

///|
test "Caps Lock on a Mac" {
  let keys = @logic.Keys(mac=true)
  let (code, key) = ("CapsLock", "CapsLock")
  assert_eq(show(keys.press(code~, key~, repeat=false)), "+CapsLock -CapsLock")
  assert_eq(show(keys.release(code~, key~)), "+CapsLock -CapsLock")
}

///|
test "every button is told apart" {
  assert_eq(@logic.button_changes(0, 1), [(0, true)])
  // Left stays down while right goes down, and then left comes up.
  assert_eq(@logic.button_changes(1, 3), [(2, true)])
  assert_eq(@logic.button_changes(3, 2), [(0, false)])
  assert_eq(@logic.button_changes(2, 4 | 8 | 16), [
    (2, false),
    (1, true),
    (3, true),
    (4, true),
  ])
}

///|
test "the way out of the picture" {
  let all = { ..no_keys, ctrl: true, alt: true, shift: true, }
  assert_true(@logic.is_release("Escape", all))
  assert_false(@logic.is_release("Escape", no_keys))
  assert_false(@logic.is_release("KeyA", all))
}

///|
test "cursors" {
  let cursors = @logic.Cursors()
  let add = (id : String, width) => {
    cursors.add(id~, width~, height=32, hot_x=4, hot_y=40)
  }
  assert_eq(cursors.css(1), "default")
  assert_true(add("a", 32))
  assert_eq(cursors.css(1), "default")
  cursors.fill("a", "data:a")
  // The hot spot stays inside.
  assert_eq(cursors.css(1), "image-set(url(\"data:a\") 1x) 4 31, default")
  // Half as big, but not below what can be seen.
  assert_eq(cursors.css(0.8), "image-set(url(\"data:a\") 1.25x) 3 25, default")
  assert_eq(cursors.css(0.1), cursors.css(0.75))
  assert_eq(cursors.css(100), cursors.css(4))
  // Nothing to fetch, or too much.
  assert_false(add("b", 0))
  assert_false(add("c", 5000))
  assert_eq(cursors.css(1), "default")
  cursors.select("a")
  assert_true(cursors.css(1) != "default")
  // One in use stays while others come and go.
  for i in 0..<500 {
    add("n\{i}", 32) |> ignore
    cursors.select("a")
  }
  assert_true(cursors.css(1) != "default")
  cursors.select("n0")
  assert_eq(cursors.css(1), "default")
}
