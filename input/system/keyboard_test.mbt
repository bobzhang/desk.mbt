///|
/// A few keys of a layout where Y and Z are swapped, like German.
fn german(char : Char) -> UInt32? {
  match char {
    'z' => Some(0x10)
    'y' => Some(0x06)
    'ü' => Some(0x21)
    '-' => Some(0x2C)
    _ => None
  }
}

///|
fn all_keys() -> Array[String] {
  let names = [
    "Escape", "Minus", "Equal", "Backspace", "Tab", "BracketLeft", "BracketRight",
    "Enter", "ControlLeft", "Semicolon", "Quote", "Backquote", "ShiftLeft", "Backslash",
    "Comma", "Period", "Slash", "ShiftRight", "AltLeft", "Space", "ScrollLock", "IntlBackslash",
    "KanaMode", "Lang1", "Lang2", "IntlRo", "IntlYen", "ControlRight", "PrintScreen",
    "AltRight", "Home", "ArrowUp", "PageUp", "ArrowLeft", "ArrowRight", "End", "ArrowDown",
    "PageDown", "Insert", "Delete", "Pause", "MetaLeft", "MetaRight", "ContextMenu",
    "NumpadAdd", "NumpadSubtract", "NumpadMultiply", "NumpadDivide", "NumpadDecimal",
    "NumpadEnter", "NumpadEqual", "NumpadComma",
  ]
  for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ" {
    names.push("Key\{c}")
  }
  for i in 0..<10 {
    names.push("Digit\{i}")
    names.push("Numpad\{i}")
  }
  for i in 1..<21 {
    names.push("F\{i}")
  }
  names
}

///|
fn without_flags(text : String) -> String {
  match text.find(" ") {
    Some(i) => text[:i].to_owned()
    None => text
  }
}

///|
test "every key our viewer has arrives in Map mode" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let keyboard = @input.Keyboard(platform=MacOS, mode=Map)
  let names = all_keys()
  assert_eq(names.length(), 118)
  for name in names {
    let code = @input.key_code(name, MacOS).unwrap().to_string(radix=16)
    for down in [true, false] {
      let modifiers = @input.Modifiers(
        alt=name.has_prefix("Alt") && down,
        ctrl=name.has_prefix("Control") && down,
        shift=name.has_prefix("Shift") && down,
        meta=name.has_prefix("Meta") && down,
      )
      for event in keyboard.event(KeyInput(name, "", down~, modifiers~)) {
        viewer.key(event)
      }
      let sign = if down { "+" } else { "-" }
      assert_eq(without_flags(desk.take()), "\{sign}\{code}")
    }
  }
}

///|
/// Sends keys the way a browser reports them.
fn typing(
  mode : @input.Mode,
  on_mac~ : Bool = false,
  layout~ : (Char) -> UInt32? = _ => None,
) -> (String, String, Bool, @input.Modifiers, Bool) -> String {
  let desk = desk(layout~)
  let viewer = @system.Injector(desk.machine)
  let keyboard = @input.Keyboard(platform=MacOS, mode~, on_mac~)
  (code, key, down, modifiers, caps_lock) => {
    let input = @input.KeyInput(code, key, down~, modifiers~, caps_lock~)
    for event in keyboard.event(input) {
      viewer.key(event)
    }
    desk.take()
  }
}

///|
test "our viewer in Map mode: Shift, repeat, a shortcut and Caps Lock" {
  let send = typing(Map)
  let none = @input.Modifiers()
  let shift = @input.Modifiers(shift=true)
  let meta = @input.Modifiers(meta=true)
  inspect(send("ShiftLeft", "Shift", true, shift, false), content="+38 shift")
  inspect(send("KeyA", "A", true, shift, false), content="+0 shift")
  inspect(send("KeyA", "A", true, shift, false), content="*0 shift")
  inspect(send("ShiftLeft", "Shift", false, none, false), content="-38")
  inspect(send("KeyA", "a", false, none, false), content="-0")
  inspect(send("MetaRight", "Meta", true, meta, false), content="+36 rcmd")
  inspect(send("KeyC", "c", true, meta, false), content="+8 rcmd")
  inspect(send("KeyC", "c", false, meta, false), content="-8 rcmd")
  inspect(send("MetaRight", "Meta", false, none, false), content="-36")
  inspect(send("KeyB", "B", true, none, true), content="+b caps")
  inspect(send("KeyB", "B", false, none, true), content="-b caps")
  // Also with digits, as RustDesk's own test has it for a Mac host.
  inspect(send("Digit1", "1", true, none, true), content="+12 caps")
  inspect(send("Digit1", "1", false, none, false), content="-12")
  inspect(send("CapsLock", "CapsLock", true, none, true), content="")
}

///|
test "our viewer in Translate mode" {
  let send = typing(Translate)
  let none = @input.Modifiers()
  let shift = @input.Modifiers(shift=true)
  let ctrl = @input.Modifiers(ctrl=true)
  inspect(send("KeyA", "ä", true, none, false), content="'ä'")
  inspect(send("KeyA", "ä", false, none, false), content="")
  inspect(send("ShiftLeft", "Shift", true, shift, false), content="+38 shift")
  inspect(send("Digit1", "!", true, shift, false), content="'!' shift")
  inspect(send("ShiftLeft", "Shift", false, none, false), content="-38")
  inspect(send("ControlLeft", "Control", true, ctrl, false), content="+3b ctrl")
  inspect(send("KeyC", "c", true, ctrl, false), content="+8 ctrl")
  inspect(send("KeyC", "c", false, ctrl, false), content="-8 ctrl")
  inspect(send("ControlLeft", "Control", false, none, false), content="-3b")
  inspect(send("Enter", "Enter", true, none, false), content="+24")
  inspect(send("Enter", "Enter", false, none, false), content="-24")
}

///|
test "our viewer in Legacy mode" {
  let send = typing(Legacy, layout=german)
  let none = @input.Modifiers()
  let meta = @input.Modifiers(meta=true)
  let both = @input.Modifiers(meta=true, shift=true)
  inspect(send("KeyA", "a", true, none, false), content="'a'")
  inspect(send("KeyA", "a", true, none, false), content="'a'")
  inspect(send("KeyA", "a", false, none, false), content="")
  inspect(send("KeyA", "A", true, none, true), content="'A'")
  inspect(send("KeyA", "A", false, none, true), content="")
  inspect(send("KeyA", "桌", true, none, false), content="'桌'")
  inspect(send("MetaLeft", "Meta", true, meta, false), content="+37 cmd")
  // The key that has this letter here.
  inspect(send("KeyY", "z", true, meta, false), content="+10 cmd")
  inspect(send("KeyY", "z", false, meta, false), content="-10 cmd")
  inspect(
    send("ShiftLeft", "Shift", true, both, false),
    content="+38 cmd shift",
  )
  inspect(send("KeyY", "Z", true, both, false), content="+10 cmd shift")
  // Command goes up first.
  inspect(send("ShiftLeft", "Shift", false, meta, false), content="-38 cmd")
  inspect(send("MetaLeft", "Meta", false, none, false), content="-37")
  inspect(send("KeyY", "z", false, none, false), content="-10")
  inspect(send("ArrowUp", "ArrowUp", true, none, false), content="+7e")
  inspect(send("ArrowUp", "ArrowUp", false, none, false), content="-7e")
}

///|
test "our viewer's text and commands" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(@input.text_event("héé"))
  inspect(desk.take(), content="'h'; 'é'; 'é'")
  viewer.key(@input.lock_screen())
  inspect(desk.take(), content="lock")
  viewer.key(@input.ctrl_alt_del(MacOS))
  inspect(desk.take(), content="+75 ctrl opt; -75 ctrl opt")
  // For Windows. On a Mac RustDesk ignores it as well.
  viewer.key(@input.ctrl_alt_del(Windows))
  inspect(desk.take(), content="")
  // Nothing of it stays down.
  viewer.release_all()
  inspect(desk.take(), content="")
}

///|
test "press is down and up" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(ControlKey(Return), press=true))
  inspect(desk.take(), content="+24; -24")
  viewer.key(key(ControlKey(Return), press=true, down=true))
  inspect(desk.take(), content="+24; -24")
  viewer.key(key(Chr(7), press=true, mode=Map))
  inspect(desk.take(), content="+7; -7")
  viewer.key(key(ControlKey(Meta), press=true))
  inspect(desk.take(), content="+37 cmd; -37")
  viewer.key(key(Chr('v'.to_uint()), press=true, modifiers=[Meta]))
  inspect(desk.take(), content="+9 cmd; -9 cmd")
  // Text only once.
  viewer.key(key(Chr('v'.to_uint()), press=true))
  viewer.key(key(Unicode('é'.to_uint()), press=true, down=true))
  viewer.key(key(Seq("ab"), press=true))
  inspect(desk.take(), content="'v'; 'é'; 'a'; 'b'")
  viewer.release_all()
  inspect(desk.take(), content="")
}

///|
test "named keys" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  // The codes of RustDesk's enigo, `key_to_keycode`.
  let expected : Array[(@proto.ControlKey, String)] = [
    (Alt, "3a"),
    (Menu, "3a"),
    (Option, "3a"),
    (Backspace, "33"),
    (CapsLock, "39"),
    (Control, "3b"),
    (Delete, "75"),
    (DownArrow, "7d"),
    (End, "77"),
    (Escape, "35"),
    (F1, "7a"),
    (F2, "78"),
    (F3, "63"),
    (F4, "76"),
    (F5, "60"),
    (F6, "61"),
    (F7, "62"),
    (F8, "64"),
    (F9, "65"),
    (F10, "6d"),
    (F11, "67"),
    (F12, "6f"),
    (Home, "73"),
    (LeftArrow, "7b"),
    (Meta, "37"),
    (PageDown, "79"),
    (PageUp, "74"),
    (Return, "24"),
    (RightArrow, "7c"),
    (Shift, "38"),
    (Space, "31"),
    (Tab, "30"),
    (UpArrow, "7e"),
    (Numpad0, "52"),
    (Numpad1, "53"),
    (Numpad2, "54"),
    (Numpad3, "55"),
    (Numpad4, "56"),
    (Numpad5, "57"),
    (Numpad6, "58"),
    (Numpad7, "59"),
    (Numpad8, "5b"),
    (Numpad9, "5c"),
    (Clear, "47"),
    (Snapshot, "69"),
    (Help, "72"),
    (NumLock, "47"),
    (RWin, "36"),
    (Multiply, "43"),
    (Add, "45"),
    (Subtract, "4e"),
    (Decimal, "41"),
    (Divide, "4b"),
    (Equals, "51"),
    (NumpadEnter, "4c"),
    (RAlt, "3d"),
    (RControl, "3e"),
    (RShift, "3c"),
    // Ours: RustDesk has no keys for these.
    (Insert, "72"),
    (Pause, "71"),
    (Apps, "6e"),
    (VolumeUp, "48"),
    (VolumeDown, "49"),
    (VolumeMute, "4a"),
  ]
  for each in expected {
    let (name, code) = each
    viewer.key(key(ControlKey(name), down=true))
    assert_eq(without_flags(desk.take()), "+\{code}")
    viewer.key(key(ControlKey(name)))
    assert_eq(without_flags(desk.take()), "-\{code}")
  }
  let none : Array[@proto.ControlKey] = [
    Unknown,
    Cancel,
    Junja,
    Final,
    Kanji,
    Convert,
    Select,
    Execute,
    Sleep,
    Power,
    CtrlAltDel,
  ]
  for name in none {
    viewer.key(key(ControlKey(name), press=true))
  }
  inspect(desk.take(), content="")
}

///|
test "Legacy events list their modifiers" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  // Command and Tab, with Command held for long.
  viewer.key(key(ControlKey(Meta), down=true))
  viewer.key(key(ControlKey(Tab), down=true, modifiers=[Meta]))
  viewer.key(key(ControlKey(Tab), modifiers=[Meta]))
  viewer.key(key(ControlKey(Meta)))
  inspect(desk.take(), content="+37 cmd; +30 cmd; -30 cmd; -37")
  // A modifier that is not listed any more is up.
  viewer.key(key(ControlKey(RWin), down=true))
  viewer.key(key(ControlKey(Shift), down=true, modifiers=[Meta]))
  viewer.key(key(ControlKey(Escape), down=true, modifiers=[Shift]))
  inspect(desk.take(), content="+36 rcmd; +38 rcmd shift; -36 shift; +35 shift")
  // A release does not list all.
  viewer.key(key(ControlKey(Escape)))
  inspect(desk.take(), content="-35 shift")
  viewer.release_all()
  desk.take() |> ignore
  // Every modifier, and each only once.
  viewer.key(
    key(ControlKey(F11), press=true, modifiers=[
      Alt,
      Control,
      Shift,
      Meta,
      CapsLock,
      NumLock,
      RShift,
      Unknown,
    ]),
  )
  inspect(
    desk.take(),
    content="+67 cmd ctrl opt shift caps; -67 cmd ctrl opt shift caps",
  )
}

///|
test "characters with Option alone are text" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(Chr('å'.to_uint()), down=true, modifiers=[Alt]))
  viewer.key(key(Chr('å'.to_uint()), modifiers=[Alt]))
  inspect(desk.take(), content="'å' opt")
}

///|
test "shortcuts by character" {
  let desk = desk(layout=german)
  let viewer = @system.Injector(desk.machine)
  let press = (char : Char, modifiers) => {
    viewer.key(key(Chr(char.to_uint()), press=true, modifiers~))
    desk.take()
  }
  inspect(press('z', [Meta]), content="+10 cmd; -10 cmd")
  inspect(press('-', [Meta]), content="+2c cmd; -2c cmd")
  // Where the layout has no such letter, as in Russian, the US one counts.
  inspect(press('c', [Control]), content="+8 ctrl; -8 ctrl")
  inspect(press('/', [Meta]), content="+2c cmd; -2c cmd")
  // A program can still find these by what they type.
  inspect(press('+', [Meta, Shift]), content="'+' cmd shift")
  inspect(press('ж', [Meta]), content="'ж' cmd")
}

///|
test "shortcuts sent as text, by viewers that are not Macs" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let seq = text => {
    viewer.key(key(Seq(text), down=true, mode=Translate))
    desk.take()
  }
  viewer.key(key(Chr(0x37), down=true, mode=Translate))
  inspect(desk.take(), content="+37 cmd")
  inspect(seq("c"), content="+8 cmd; -8 cmd")
  // Not a shortcut: what an input method made while Command was down.
  inspect(seq("你好"), content="'你'; '好'")
  inspect(seq("\u{3}"), content="")
  viewer.key(key(Chr(0x37), mode=Translate))
  viewer.key(key(Chr(0x3B), down=true, mode=Translate))
  inspect(desk.take(), content="-37; +3b ctrl")
  inspect(seq("\u{3}"), content="+8 ctrl; -8 ctrl")
  inspect(seq("\r"), content="+24; -24")
  // Held already, so only a repeat.
  viewer.key(key(Chr(8), down=true, mode=Translate))
  desk.take() |> ignore
  inspect(seq("c"), content="*8 ctrl")
}

///|
test "text is split into characters" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let seq = text => {
    viewer.key(key(Seq(text), down=true))
    desk.take()
  }
  inspect(
    seq("a\nb\r\nc\td\b"),
    content="'a'; +24; -24; 'b'; +24; -24; 'c'; +30; -30; 'd'; +33; -33",
  )
  inspect(seq("e\u{301}x"), content="'e\u{301}'; 'x'")
  assert_eq(
    seq("👩‍👩‍👧👍🏽🇫🇷🇩🇪❤️"),
    "'👩‍👩‍👧'; '👍🏽'; '🇫🇷'; '🇩🇪'; '❤️'",
  )
  inspect(seq("\u{0}\u{1b}\u{7}"), content="")
  // More accents than an event has room for.
  let zalgo = "a" + "\u{301}".repeat(50)
  assert_eq(seq(zalgo).split("; ").count(), 3)
}

///|
test "hostile text" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(Seq("x".repeat(1_000_000)), down=true))
  assert_eq(desk.log.length(), 10_000)
  desk.log.clear()
  viewer.key(key(Seq("🙂".repeat(1_000_000)), down=true))
  assert_eq(desk.log.length(), 5_000)
  desk.log.clear()
  // Halves of surrogate pairs, alone and the wrong way round.
  let emoji = "🙂"
  let high = emoji[:1].to_owned()
  let low = emoji[1:].to_owned()
  for text in [high, low, low + high, high + high, "a" + high, low + "a"] {
    viewer.key(key(Seq(text), down=true))
    viewer.key(key(Seq(text), down=true, modifiers=[Meta]))
  }
  inspect(desk.take(), content="'a'; +0 cmd; -0 cmd; 'a'; +0 cmd; -0 cmd")
  viewer.key(key(Seq(high + emoji + low), down=true))
  inspect(desk.take(), content="'🙂'")
}

///|
test "hostile codes" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let codes : Array[UInt32] = [
    0x100, 0xFFFF, 0x1_0000, 0xD800, 0xDFFF, 0x11_0000, 0x7FFF_FFFF, 0x8000_0000,
    0xFFFF_FFFF,
  ]
  for code in codes {
    for mode in ([Map, Translate] : Array[@proto.KeyboardMode]) {
      viewer.key(key(Chr(code), press=true, mode~))
      viewer.key(key(Win2WinHotkey(code), press=true, mode~))
    }
  }
  inspect(desk.take(), content="")
  for code in codes {
    if code < 0xD800 || code == 0xFFFF || code == 0x1_0000 {
      continue
    }
    viewer.key(key(Chr(code), press=true))
    viewer.key(key(Chr(code), press=true, modifiers=[Meta]))
    viewer.key(key(Unicode(code), press=true))
  }
  viewer.key(key(NotSet, press=true))
  viewer.key(key(Chr(0x37), mode=Map))
  inspect(desk.take(), content="")
  viewer.release_all()
  inspect(desk.take(), content="")
}

///|
test "unknown modes are Legacy, as RustDesk takes them" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(Chr('a'.to_uint()), down=true, mode=Auto))
  viewer.key(key(ControlKey(Tab), press=true, mode=Map))
  inspect(desk.take(), content="'a'; +30; -30")
}

///|
test "releasing all: keys, then buttons, then modifiers" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(Chr(0x38), down=true, mode=Map))
  viewer.key(key(Chr(0), down=true, mode=Map))
  viewer.key(key(Chr(0x37), down=true, mode=Map))
  viewer.key(key(Chr(1), down=true, mode=Map))
  viewer.key(key(Chr('v'.to_uint()), down=true, modifiers=[Shift, Meta]))
  viewer.mouse(mouse(9, 0, 0, modifiers=[Shift, Meta]))
  desk.take() |> ignore
  viewer.release_all()
  inspect(
    desk.take(),
    content="-9 cmd shift; -1 cmd shift; -0 cmd shift; left up 100,100 cmd shift; -37 shift; -38",
  )
  viewer.release_all()
  // Late releases find nothing.
  viewer.key(key(Chr('v'.to_uint()), modifiers=[]))
  viewer.key(key(Chr(0), mode=Map))
  viewer.mouse(mouse(10, 0, 0))
  inspect(desk.take(), content="")
}

///|
test "two viewers with the same key" {
  let desk = desk()
  let one = @system.Injector(desk.machine)
  let two = @system.Injector(desk.machine)
  let shift = key(Chr(0x38), down=true, mode=Map)
  let a = key(Chr(0), down=true, mode=Map)
  one.key(shift)
  two.key(shift)
  one.key(a)
  two.key(a)
  one.mouse(mouse(9, 0, 0))
  desk.take() |> ignore
  one.key(shift)
  one.key(a)
  one.mouse(mouse(9, 0, 0, modifiers=[Shift]))
  two.mouse(mouse(9, 0, 0, modifiers=[Shift]))
  inspect(desk.take(), content="*0 shift")
  one.release_all()
  inspect(desk.take(), content="")
  // The other still has its Shift, and the first has none.
  two.key(key(Chr(2), press=true, mode=Map))
  one.key(key(Chr(2), press=true, mode=Map))
  inspect(desk.take(), content="+2 shift; -2 shift; +2; -2")
  two.release_all()
  inspect(desk.take(), content="-0 shift; left up 100,100 shift; -38")
}

///|
test "keys that only Macs have" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.key(key(Chr(0x3F), down=true, mode=Map))
  viewer.key(key(Chr(0xA0), press=true, mode=Map))
  viewer.key(key(Chr(0x3F), mode=Map))
  inspect(desk.take(), content="+3f fn; +a0 fn; -a0 fn; -3f")
}
