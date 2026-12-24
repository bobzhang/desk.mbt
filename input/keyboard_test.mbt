///|
fn show(events : Array[@proto.KeyEvent]) -> String {
  events
  .map(e => {
    let state = match e {
      { press: true, .. } => "press"
      { down: true, .. } => "down"
      // Whole text, as RustDesk's `input_string` sends it.
      { union: Seq(_), .. } => "typed"
      _ => "up"
    }
    let what = match e.union {
      ControlKey(key) => @debug.to_string(key)
      Chr(code) if e.mode is Legacy =>
        "'\{code.reinterpret_as_int().unsafe_to_char()}'"
      Chr(code) => "#\{code}"
      Seq(text) => "\"\{text}\""
      other => @debug.to_string(other)
    }
    let modifiers = if e.modifiers.is_empty() {
      ""
    } else {
      " [" + e.modifiers.map(m => @debug.to_string(m)).join(" ") + "]"
    }
    "\{@debug.to_string(e.mode)} \{what} \{state}\{modifiers}"
  })
  .join(", ")
}

///|
/// Presses then releases, with the same flags.
fn tap(
  keyboard : @input.Keyboard,
  code : String,
  key : String,
  modifiers~ : @input.Modifiers = @input.Modifiers(),
  alt_graph~ : Bool = false,
  caps_lock~ : Bool = false,
  num_lock~ : Bool = false,
) -> String {
  let event = down => {
    keyboard.event(
      @input.KeyInput(
        code,
        key,
        down~,
        modifiers~,
        alt_graph~,
        caps_lock~,
        num_lock~,
      ),
    )
  }
  show(event(true) + event(false))
}

///|
let platforms : Array[@input.Platform] = [Windows, Linux, MacOS]

///|
test "every key has a code on every platform, with known exceptions" {
  let missing = []
  for row in windows_reference {
    for platform in platforms {
      if @input.key_code(row.0, platform) is None {
        missing.push("\{row.0} \{@debug.to_string(platform)}")
      }
    }
  }
  inspect(
    missing.join(", "),
    content="F21 MacOS, F22 MacOS, F23 MacOS, F24 MacOS, Convert MacOS, NonConvert MacOS",
  )
  assert_true(@input.key_code("Nonsense", Windows) is None)
  assert_true(@input.key_code("KeyA", Android) is None)
}

///|
test "codes match Emscripten's and Apple's tables" {
  assert_eq(windows_reference.length(), 113)
  for row in windows_reference {
    assert_eq(@input.key_code(row.0, Windows), Some(row.1), msg=row.0)
  }
  assert_eq(mac_reference.length(), 113)
  for row in mac_reference {
    assert_eq(@input.key_code(row.0, MacOS), Some(row.1), msg=row.0)
  }
}

///|
/// evdev took its first codes from the same PS/2 set as Windows.
test "Linux codes are PS/2 codes plus 8 for keys without a prefix" {
  let mut checked = 0
  for row in windows_reference {
    if row.1 <= 0x58 && row.0 != "Pause" {
      assert_eq(@input.key_code(row.0, Linux), Some(row.1 + 8), msg=row.0)
      checked += 1
    }
  }
  assert_eq(checked, 74)
  for i, digit in "1234567890" {
    let code = (i + 2).reinterpret_as_uint()
    assert_eq(@input.key_code("Digit\{digit}", Windows), Some(code))
    assert_eq(@input.key_code("Digit\{digit}", Linux), Some(code + 8))
  }
  // RustDesk's input_service.rs: "XKB keycode for Insert key (110 + 8)".
  assert_eq(@input.key_code("Insert", Linux), Some(118))
}

///|
test "no two keys share a code, except where a Mac has no such key" {
  let codes = windows_reference.map(row => row.0)
  codes.push("PrintScreen")
  for digit in "1234567890" {
    codes.push("Digit\{digit}")
  }
  assert_eq(codes.length(), 124)
  let shared = []
  for platform in platforms {
    let seen : Map[UInt32, String] = Map([])
    for code in codes {
      guard @input.key_code(code, platform) is Some(value) else { continue }
      if seen.get(value) is Some(other) {
        shared.push("\{@debug.to_string(platform)} \{other}=\{code}")
      }
      seen[value] = code
    }
  }
  inspect(
    shared.join(", "),
    content="MacOS ScrollLock=F14, MacOS KanaMode=Lang1, MacOS F15=Pause, MacOS F13=PrintScreen",
  )
}

///|
test "modes follow RustDesk's version checks" {
  // Values from the comment on RustDesk's get_version_number.
  assert_eq(@session.version_number("1.1.10"), 1001100)
  assert_eq(@session.version_number("1.2.3"), 1002030)
  assert_eq(@session.version_number("1.2.3-4"), 1002034)
  assert_eq(@session.version_number(""), 0)
  assert_eq(@session.version_number("1.x.3"), 1000030)
  let mode = (version, platform) => {
    @debug.to_string(
      @input.Mode::for_peer(version, @input.Platform::parse(platform)),
    )
  }
  inspect(mode("1.5.5", "Windows"), content="Map")
  inspect(mode("1.2.0", "Mac OS"), content="Map")
  inspect(mode("1.1.9", "Linux"), content="Legacy")
  inspect(mode("1.5.5", "Android"), content="Legacy")
  inspect(@input.Mode::Translate.is_supported("1.1.9", Linux), content="false")
  assert_eq(@input.Platform::parse("FreeBSD"), Linux)
}

///|
test "map mode sends the physical key" {
  let keyboard = platform => @input.Keyboard(platform~, mode=Map)
  // The key right of Tab types "a" on a French layout and is still KeyQ.
  inspect(
    tap(keyboard(Windows), "KeyQ", "a"),
    content="Map #16 down, Map #16 up",
  )
  inspect(tap(keyboard(Linux), "KeyQ", "a"), content="Map #24 down, Map #24 up")
  inspect(tap(keyboard(MacOS), "KeyQ", "a"), content="Map #12 down, Map #12 up")
  // Dead keys are ordinary keys here; the peer composes.
  inspect(
    tap(keyboard(Windows), "BracketLeft", "Dead"),
    content="Map #26 down, Map #26 up",
  )
  // An on-screen keyboard has no positions.
  inspect(
    tap(keyboard(Linux), "", "é"),
    content=(
      #|Legacy "é" typed
    ),
  )
  inspect(tap(keyboard(Linux), "Fn", "Fn"), content="")
}

///|
test "left and right modifiers stay apart" {
  let pairs = [
    ("ShiftLeft", "ShiftRight", @input.Modifiers(shift=true)),
    ("ControlLeft", "ControlRight", @input.Modifiers(ctrl=true)),
    ("AltLeft", "AltRight", @input.Modifiers(alt=true)),
    ("MetaLeft", "MetaRight", @input.Modifiers(meta=true)),
  ]
  let lines = []
  for pair in pairs {
    let (left, right, modifiers) = pair
    for platform in platforms {
      let keyboard = @input.Keyboard(platform~, mode=Map)
      let l = keyboard.event(@input.KeyInput(left, "", down=true, modifiers~))
      let r = keyboard.event(@input.KeyInput(right, "", down=true, modifiers~))
      // One is still down, so the flag stays set.
      let up = keyboard.event(@input.KeyInput(left, "", down=false, modifiers~))
      assert_eq(up.length(), 1)
      assert_eq(up[0].union, l[0].union)
      lines.push("\{show(l)} / \{show(r)}")
    }
  }
  // Windows codes also appear in RustDesk's keyboard.rs: 0x2A, 0x36, 0x1D,
  // 0xE01D, 0x38, 0xE038, 0xE05B and 0xE05C.
  inspect(
    lines.join("\n"),
    content=(
      #|Map #42 down / Map #54 down
      #|Map #50 down / Map #62 down
      #|Map #56 down / Map #60 down
      #|Map #29 down / Map #57373 down
      #|Map #37 down / Map #105 down
      #|Map #59 down / Map #62 down
      #|Map #56 down / Map #57400 down
      #|Map #64 down / Map #108 down
      #|Map #58 down / Map #61 down
      #|Map #57435 down / Map #57436 down
      #|Map #133 down / Map #134 down
      #|Map #55 down / Map #54 down
    ),
  )
}

///|
/// The four cases of RustDesk's `macos_peer_gets_caps_lock_with_digit_keys`.
test "lock states go with the keys they affect" {
  let caps = (platform, code) => {
    tap(@input.Keyboard(platform~, mode=Map), code, "", caps_lock=true)
  }
  inspect(
    caps(MacOS, "Digit1"),
    content="Map #18 down [CapsLock], Map #18 up [CapsLock]",
  )
  inspect(
    tap(@input.Keyboard(platform=MacOS, mode=Map), "Digit1", "1"),
    content="Map #18 down, Map #18 up",
  )
  inspect(caps(Windows, "Digit1"), content="Map #2 down, Map #2 up")
  inspect(caps(MacOS, "CapsLock"), content="")
  inspect(
    caps(Windows, "KeyA"),
    content="Map #30 down [CapsLock], Map #30 up [CapsLock]",
  )
  inspect(
    caps(Linux, "Semicolon"),
    content="Map #47 down [CapsLock], Map #47 up [CapsLock]",
  )
  let keyboard = @input.Keyboard(platform=Windows, mode=Map)
  inspect(
    tap(keyboard, "Numpad7", "7", num_lock=true),
    content="Map #71 down [NumLock], Map #71 up [NumLock]",
  )
  inspect(tap(keyboard, "Numpad7", "Home"), content="Map #71 down, Map #71 up")
  inspect(
    tap(keyboard, "NumpadEnter", "Enter", num_lock=true),
    content="Map #57372 down, Map #57372 up",
  )
  inspect(tap(keyboard, "NumLock", "NumLock"), content="")
}

///|
test "numpad from a Mac always types digits" {
  let keyboard = mode => @input.Keyboard(platform=Windows, mode~, on_mac=true)
  inspect(
    tap(keyboard(Map), "Numpad7", "7"),
    content="Map #71 down [NumLock], Map #71 up [NumLock]",
  )
  inspect(
    tap(keyboard(Legacy), "Numpad7", "7"),
    content="Legacy Numpad7 down [NumLock], Legacy Numpad7 up [NumLock]",
  )
}

///|
test "Pause goes to Windows by name" {
  let pause = platform => {
    tap(@input.Keyboard(platform~, mode=Map), "Pause", "Pause")
  }
  inspect(pause(Windows), content="Legacy Pause down, Legacy Pause up")
  inspect(pause(Linux), content="Map #127 down, Map #127 up")
}

///|
test "a Mac with an ISO keyboard swaps the keys beside 1 and Z" {
  let iso = @input.Keyboard(platform=MacOS, mode=Map, iso_mac=true)
  inspect(tap(iso, "Backquote", "§"), content="Map #10 down, Map #10 up")
  inspect(tap(iso, "IntlBackslash", "`"), content="Map #50 down, Map #50 up")
}

///|
test "translate mode sends text" {
  let keyboard = platform => @input.Keyboard(platform~, mode=Translate)
  inspect(
    tap(keyboard(Windows), "KeyQ", "a"),
    content=(
      #|Translate "a" down
    ),
  )
  inspect(
    tap(keyboard(Linux), "Digit4", "€", alt_graph=true),
    content=(
      #|Translate "€" down
    ),
  )
  inspect(
    tap(keyboard(Linux), "Enter", "Enter"),
    content="Translate #36 down, Translate #36 up",
  )
  inspect(
    tap(keyboard(Linux), "ArrowUp", "ArrowUp", caps_lock=true),
    content="Translate #111 down, Translate #111 up",
  )
  inspect(
    tap(keyboard(Windows), "Numpad1", "1", num_lock=true),
    content="Translate #79 down [NumLock], Translate #79 up [NumLock]",
  )
}

///|
test "dead keys send only what they compose" {
  for mode in [@input.Mode::Translate, Legacy] {
    let keyboard = @input.Keyboard(platform=Windows, mode~)
    assert_eq(tap(keyboard, "BracketLeft", "Dead"), "")
    assert_eq(tap(keyboard, "KeyE", "Process"), "")
  }
  inspect(
    tap(@input.Keyboard(platform=Windows, mode=Translate), "KeyE", "ê"),
    content=(
      #|Translate "ê" down
    ),
  )
  inspect(
    tap(@input.Keyboard(platform=Windows, mode=Legacy), "KeyE", "ê"),
    content="Legacy 'ê' down, Legacy 'ê' up",
  )
  inspect(
    show([@input.text_event("日本語 😀")]),
    content=(
      #|Legacy "日本語 😀" typed
    ),
  )
}

///|
test "shortcuts in translate mode" {
  let shortcut = (platform, on_mac, modifiers, code, key) => {
    let keyboard = @input.Keyboard(platform~, mode=Translate, on_mac~)
    tap(keyboard, code, key, modifiers~)
  }
  // A French Ctrl+A is on KeyQ; sending the position would press Ctrl+Q.
  inspect(
    shortcut(Windows, false, @input.Modifiers(ctrl=true), "KeyQ", "a"),
    content=(
      #|Translate "a" down
    ),
  )
  // CapsLock must not turn it into Ctrl+Shift+A.
  inspect(
    shortcut(Linux, false, @input.Modifiers(ctrl=true), "KeyA", "A"),
    content=(
      #|Translate "a" down
    ),
  )
  inspect(
    shortcut(Linux, false, @input.Modifiers(ctrl=true, shift=true), "KeyT", "T"),
    content=(
      #|Translate "T" down
    ),
  )
  inspect(
    shortcut(MacOS, false, @input.Modifiers(meta=true), "KeyC", "c"),
    content="Translate #8 down, Translate #8 up",
  )
  // Left Option on a Mac is Alt; the character it would compose is not wanted.
  let keyboard = @input.Keyboard(platform=Windows, mode=Translate, on_mac=true)
  let alt = @input.Modifiers(alt=true)
  keyboard.event(@input.KeyInput("AltLeft", "Alt", down=true, modifiers=alt))
  |> ignore
  inspect(
    tap(keyboard, "KeyF", "ƒ", modifiers=alt),
    content="Translate #33 down, Translate #33 up",
  )
  // Right Option composes.
  let keyboard = @input.Keyboard(platform=Windows, mode=Translate, on_mac=true)
  inspect(tap(keyboard, "AltRight", "Alt", modifiers=alt), content="")
  inspect(
    tap(keyboard, "KeyL", "@", modifiers=alt),
    content=(
      #|Translate "@" down
    ),
  )
}

///|
test "AltGr on Windows" {
  // Windows reports Ctrl first, then AltGr. Browsers then hide both flags.
  let run = mode => {
    let keyboard = @input.Keyboard(platform=Windows, mode~)
    let events = keyboard.event(
      @input.KeyInput(
        "ControlLeft",
        "Control",
        down=true,
        modifiers=@input.Modifiers(ctrl=true),
      ),
    )
    events.append(
      keyboard.event(
        @input.KeyInput("AltRight", "AltGraph", down=true, alt_graph=true),
      ),
    )
    events.append(
      keyboard.event(@input.KeyInput("KeyQ", "@", down=true, alt_graph=true)),
    )
    show(events)
  }
  // The peer's own layout makes the character, so it must see both held.
  inspect(run(Map), content="Map #29 down, Map #57400 down, Map #16 down")
  inspect(
    run(Translate),
    content=(
      #|Translate #29 down, Translate #29 up, Translate "@" down
    ),
  )
  inspect(
    run(Legacy),
    content="Legacy Control down, Legacy Control up, Legacy '@' down",
  )
}

///|
test "legacy mode names keys and lists modifiers" {
  let keyboard = @input.Keyboard(platform=Linux, mode=Legacy)
  let ctrl = @input.Modifiers(ctrl=true)
  inspect(
    show(
      keyboard.event(
        @input.KeyInput("ControlLeft", "Control", down=true, modifiers=ctrl),
      ),
    ),
    content="Legacy Control down",
  )
  inspect(
    tap(keyboard, "KeyC", "c", modifiers=ctrl),
    content="Legacy 'c' down [Control], Legacy 'c' up [Control]",
  )
  inspect(
    show(keyboard.event(@input.KeyInput("ControlLeft", "Control", down=false))),
    content="Legacy Control up",
  )
  inspect(
    tap(
      keyboard,
      "ArrowLeft",
      "ArrowLeft",
      modifiers=@input.Modifiers(alt=true, ctrl=true, shift=true, meta=true),
    ),
    content="Legacy LeftArrow down [Alt Shift Control Meta], Legacy LeftArrow up [Alt Shift Control Meta]",
  )
  inspect(
    tap(keyboard, "KeyA", "A", caps_lock=true),
    content="Legacy 'A' down [CapsLock], Legacy 'A' up [CapsLock]",
  )
  inspect(
    tap(keyboard, "Digit4", "€", alt_graph=true),
    content=(
      #|Legacy "€" typed
    ),
  )
  inspect(
    tap(keyboard, "Backquote", "·"),
    content="Legacy '`' down, Legacy '`' up",
  )
  inspect(tap(keyboard, "ScrollLock", "ScrollLock"), content="")
}

///|
test "a key is released as the character it was pressed as" {
  let keyboard = @input.Keyboard(platform=Linux, mode=Legacy)
  let shift = @input.Modifiers(shift=true)
  let events = keyboard.event(
    @input.KeyInput("ShiftLeft", "Shift", down=true, modifiers=shift),
  )
  events.append(
    keyboard.event(@input.KeyInput("KeyA", "A", down=true, modifiers=shift)),
  )
  events.append(
    keyboard.event(@input.KeyInput("ShiftLeft", "Shift", down=false)),
  )
  // The browser now says "a".
  events.append(keyboard.event(@input.KeyInput("KeyA", "a", down=false)))
  inspect(
    show(events),
    content="Legacy Shift down, Legacy 'A' down [Shift], Legacy Shift up, Legacy 'A' up",
  )
}

///|
test "legacy numpad without NumLock" {
  let press = (platform, num_lock) => {
    let keyboard = @input.Keyboard(platform~, mode=Legacy)
    tap(keyboard, "Numpad4", "", num_lock~) +
    "; " +
    tap(keyboard, "NumpadDecimal", "", num_lock~)
  }
  inspect(
    press(Windows, false),
    content="Legacy LeftArrow down, Legacy LeftArrow up; Legacy Delete down, Legacy Delete up",
  )
  inspect(
    press(Windows, true),
    content="Legacy Numpad4 down [NumLock], Legacy Numpad4 up [NumLock]; Legacy Decimal down [NumLock], Legacy Decimal up [NumLock]",
  )
  inspect(
    press(Linux, false),
    content="Legacy Numpad4 down, Legacy Numpad4 up; Legacy Decimal down, Legacy Decimal up",
  )
}

///|
test "commands" {
  inspect(show([@input.lock_screen()]), content="Legacy LockScreen down")
  inspect(
    show([@input.ctrl_alt_del(Windows)]),
    content="Legacy CtrlAltDel down",
  )
  inspect(
    show([@input.ctrl_alt_del(Linux)]),
    content="Legacy Delete press [Alt Control]",
  )
  // Typing them on an old Windows peer runs the command, once.
  let keyboard = @input.Keyboard(platform=Windows, mode=Legacy)
  inspect(
    tap(
      keyboard,
      "Delete",
      "Delete",
      modifiers=@input.Modifiers(ctrl=true, alt=true),
    ),
    content="Legacy CtrlAltDel down",
  )
  inspect(
    tap(keyboard, "KeyL", "l", modifiers=@input.Modifiers(meta=true)),
    content="Legacy LockScreen down",
  )
}

///|
test "losing focus releases everything, modifiers last" {
  let keyboard = @input.Keyboard(platform=Windows, mode=Map)
  let alt = @input.Modifiers(alt=true, shift=true)
  for code in ["AltLeft", "ShiftLeft", "KeyA", "KeyB"] {
    keyboard.event(
      @input.KeyInput(code, "", down=true, modifiers=alt, caps_lock=true),
    )
    |> ignore
  }
  inspect(
    show(keyboard.release_all()),
    content="Map #48 up, Map #30 up, Map #42 up, Map #56 up, Map #56 down, Map #56 up",
  )
  assert_eq(keyboard.release_all().length(), 0)
  // The real release arrives late, or not at all.
  assert_eq(
    keyboard.event(@input.KeyInput("KeyA", "a", down=false)).length(),
    0,
  )
}

///|
test "a modifier released elsewhere is released before the next key" {
  let keyboard = @input.Keyboard(platform=Windows, mode=Map)
  keyboard.event(
    @input.KeyInput(
      "AltLeft",
      "Alt",
      down=true,
      modifiers=@input.Modifiers(alt=true),
    ),
  )
  |> ignore
  // Alt+Tab went to the local system, which kept Alt's release.
  inspect(
    show(keyboard.event(@input.KeyInput("KeyA", "a", down=true))),
    content="Map #56 up, Map #30 down",
  )
}

///|
test "Command on a Mac hides releases" {
  let keyboard = @input.Keyboard(platform=Linux, mode=Map, on_mac=true)
  let meta = @input.Modifiers(meta=true)
  let events = keyboard.event(@input.KeyInput("KeyX", "x", down=true))
  events.append(
    keyboard.event(
      @input.KeyInput("MetaLeft", "Meta", down=true, modifiers=meta),
    ),
  )
  events.append(
    keyboard.event(@input.KeyInput("KeyC", "c", down=true, modifiers=meta)),
  )
  events.append(keyboard.event(@input.KeyInput("MetaLeft", "Meta", down=false)))
  inspect(
    show(events),
    content="Map #53 down, Map #133 down, Map #54 down, Map #54 up, Map #133 up, Map #53 up",
  )
}

///|
test "repeats pass, and changing mode releases" {
  let keyboard = @input.Keyboard(platform=Linux, mode=Map)
  let down = @input.KeyInput("KeyA", "a", down=true)
  inspect(
    show(keyboard.event(down) + keyboard.event(down)),
    content="Map #38 down, Map #38 down",
  )
  inspect(show(keyboard.set_mode(Legacy)), content="Map #38 up")
  inspect(show(keyboard.event(down)), content="Legacy 'a' down")
  assert_eq(keyboard.mode(), Legacy)
}
