///|
/// Whatever two viewers send, all that went down goes up exactly once.
test "nothing stays down after any events" {
  let held : Map[String, Unit] = Map([])
  let wrong = []
  let toggle = (name : String, down : Bool, repeat : Bool) => {
    if held.contains(name) == (down && !repeat) || (repeat && !down) {
      wrong.push("\{name} \{down} \{repeat}")
    }
    if down {
      held[name] = ()
    } else {
      held.remove(name)
    }
  }
  let mut time = 0L
  let machine = @system.Machine(system={
    post: action => {
      match action {
        Key(code, down~, repeat~, ..) => toggle("key \{code}", down, repeat)
        Button(click, _, down~, ..) =>
          toggle(show_click({ ..click, count: 1, }), down, false)
        _ => ()
      }
    },
    displays: () => [{ x: 0, y: 0, width: 100, height: 100, }],
    pointer: () => (0, 0),
    key_of: _ => None,
    now: () => {
      time += 7
      time
    },
    double_click: () => 500,
  })
  let mut seed = 42U
  let random = (n : UInt32) => {
    seed = seed * 1103515245 + 12345
    (seed >> 8) % n
  }
  let modifiers = () => {
    let all : Array[@proto.ControlKey] = [Shift, Control, Alt, Meta, CapsLock]
    all.filter(_ => random(4) == 0)
  }
  let viewers = [@system.Injector(machine), @system.Injector(machine)]
  for _ in 0..<50 {
    for _ in 0..<400 {
      let viewer = viewers[random(2).reinterpret_as_int()]
      if random(3) == 0 {
        let mask = random(300).reinterpret_as_int()
        viewer.mouse(mouse(mask, 5, 5, modifiers=modifiers()))
        continue
      }
      let union : @proto.KeyEvent_Union = match random(6) {
        0 => ControlKey(Shift)
        1 => ControlKey(RWin)
        2 => ControlKey(Tab)
        3 => Seq("c")
        _ => Chr(random(0x70))
      }
      let mode : @proto.KeyboardMode = match random(3) {
        0 => Map
        1 => Translate
        _ => Legacy
      }
      let down = random(2) == 0
      let press = random(8) == 0
      viewer.key(key(union, down~, press~, modifiers=modifiers(), mode~))
    }
    for viewer in viewers {
      viewer.release_all()
    }
    assert_eq(held.length(), 0)
  }
  assert_eq(wrong, [])
}
