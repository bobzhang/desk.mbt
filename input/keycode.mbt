///|
const NONE : UInt32 = 0xFFFF

///|
/// Physical keys: DOM `code`, Windows scancode, Linux evdev code and macOS
/// virtual key code.
///
/// CapsLock and NumLock are absent on purpose: the peer learns their state from
/// each event's modifiers. PC keys that Macs lack use the codes macOS gives them
/// on a PC keyboard: Print Screen, Scroll Lock and Pause are F13 to F15, and
/// Insert is Help. Pause has no usable Windows scancode; see `Keyboard::event`.
let keys : Array[(String, UInt32, UInt32, UInt32)] = [
  ("Escape", 0x01, 1, 0x35),
  ("Digit1", 0x02, 2, 0x12),
  ("Digit2", 0x03, 3, 0x13),
  ("Digit3", 0x04, 4, 0x14),
  ("Digit4", 0x05, 5, 0x15),
  ("Digit5", 0x06, 6, 0x17),
  ("Digit6", 0x07, 7, 0x16),
  ("Digit7", 0x08, 8, 0x1A),
  ("Digit8", 0x09, 9, 0x1C),
  ("Digit9", 0x0A, 10, 0x19),
  ("Digit0", 0x0B, 11, 0x1D),
  ("Minus", 0x0C, 12, 0x1B),
  ("Equal", 0x0D, 13, 0x18),
  ("Backspace", 0x0E, 14, 0x33),
  ("Tab", 0x0F, 15, 0x30),
  ("KeyQ", 0x10, 16, 0x0C),
  ("KeyW", 0x11, 17, 0x0D),
  ("KeyE", 0x12, 18, 0x0E),
  ("KeyR", 0x13, 19, 0x0F),
  ("KeyT", 0x14, 20, 0x11),
  ("KeyY", 0x15, 21, 0x10),
  ("KeyU", 0x16, 22, 0x20),
  ("KeyI", 0x17, 23, 0x22),
  ("KeyO", 0x18, 24, 0x1F),
  ("KeyP", 0x19, 25, 0x23),
  ("KeyA", 0x1E, 30, 0x00),
  ("KeyS", 0x1F, 31, 0x01),
  ("KeyD", 0x20, 32, 0x02),
  ("KeyF", 0x21, 33, 0x03),
  ("KeyG", 0x22, 34, 0x05),
  ("KeyH", 0x23, 35, 0x04),
  ("KeyJ", 0x24, 36, 0x26),
  ("KeyK", 0x25, 37, 0x28),
  ("KeyL", 0x26, 38, 0x25),
  ("KeyZ", 0x2C, 44, 0x06),
  ("KeyX", 0x2D, 45, 0x07),
  ("KeyC", 0x2E, 46, 0x08),
  ("KeyV", 0x2F, 47, 0x09),
  ("KeyB", 0x30, 48, 0x0B),
  ("KeyN", 0x31, 49, 0x2D),
  ("KeyM", 0x32, 50, 0x2E),
  ("BracketLeft", 0x1A, 26, 0x21),
  ("BracketRight", 0x1B, 27, 0x1E),
  ("Enter", 0x1C, 28, 0x24),
  ("ControlLeft", 0x1D, 29, 0x3B),
  ("Semicolon", 0x27, 39, 0x29),
  ("Quote", 0x28, 40, 0x27),
  ("Backquote", 0x29, 41, 0x32),
  ("ShiftLeft", 0x2A, 42, 0x38),
  ("Backslash", 0x2B, 43, 0x2A),
  ("Comma", 0x33, 51, 0x2B),
  ("Period", 0x34, 52, 0x2F),
  ("Slash", 0x35, 53, 0x2C),
  ("ShiftRight", 0x36, 54, 0x3C),
  ("NumpadMultiply", 0x37, 55, 0x43),
  ("AltLeft", 0x38, 56, 0x3A),
  ("Space", 0x39, 57, 0x31),
  ("F1", 0x3B, 59, 0x7A),
  ("F2", 0x3C, 60, 0x78),
  ("F3", 0x3D, 61, 0x63),
  ("F4", 0x3E, 62, 0x76),
  ("F5", 0x3F, 63, 0x60),
  ("F6", 0x40, 64, 0x61),
  ("F7", 0x41, 65, 0x62),
  ("F8", 0x42, 66, 0x64),
  ("F9", 0x43, 67, 0x65),
  ("F10", 0x44, 68, 0x6D),
  ("ScrollLock", 0x46, 70, 0x6B),
  ("Numpad7", 0x47, 71, 0x59),
  ("Numpad8", 0x48, 72, 0x5B),
  ("Numpad9", 0x49, 73, 0x5C),
  ("NumpadSubtract", 0x4A, 74, 0x4E),
  ("Numpad4", 0x4B, 75, 0x56),
  ("Numpad5", 0x4C, 76, 0x57),
  ("Numpad6", 0x4D, 77, 0x58),
  ("NumpadAdd", 0x4E, 78, 0x45),
  ("Numpad1", 0x4F, 79, 0x53),
  ("Numpad2", 0x50, 80, 0x54),
  ("Numpad3", 0x51, 81, 0x55),
  ("Numpad0", 0x52, 82, 0x52),
  ("NumpadDecimal", 0x53, 83, 0x41),
  ("IntlBackslash", 0x56, 86, 0x0A),
  ("F11", 0x57, 87, 0x67),
  ("F12", 0x58, 88, 0x6F),
  ("F13", 0x64, 183, 0x69),
  ("F14", 0x65, 184, 0x6B),
  ("F15", 0x66, 185, 0x71),
  ("F16", 0x67, 186, 0x6A),
  ("F17", 0x68, 187, 0x40),
  ("F18", 0x69, 188, 0x4F),
  ("F19", 0x6A, 189, 0x50),
  ("F20", 0x6B, 190, 0x5A),
  ("F21", 0x6C, 191, NONE),
  ("F22", 0x6D, 192, NONE),
  ("F23", 0x6E, 193, NONE),
  ("F24", 0x76, 194, NONE),
  ("NumpadEqual", 0x59, 117, 0x51),
  ("NumpadComma", 0x7E, 121, 0x5F),
  ("KanaMode", 0x70, 93, 0x68),
  ("Lang2", 0x71, 123, 0x66),
  ("Lang1", 0x72, 122, 0x68),
  ("IntlRo", 0x73, 89, 0x5E),
  ("Convert", 0x79, 92, NONE),
  ("NonConvert", 0x7B, 94, NONE),
  ("IntlYen", 0x7D, 124, 0x5D),
  ("NumpadEnter", 0xE01C, 96, 0x4C),
  ("ControlRight", 0xE01D, 97, 0x3E),
  ("NumpadDivide", 0xE035, 98, 0x4B),
  ("PrintScreen", 0xE037, 99, 0x69),
  ("AltRight", 0xE038, 100, 0x3D),
  ("Home", 0xE047, 102, 0x73),
  ("ArrowUp", 0xE048, 103, 0x7E),
  ("PageUp", 0xE049, 104, 0x74),
  ("ArrowLeft", 0xE04B, 105, 0x7B),
  ("ArrowRight", 0xE04D, 106, 0x7C),
  ("End", 0xE04F, 107, 0x77),
  ("ArrowDown", 0xE050, 108, 0x7D),
  ("PageDown", 0xE051, 109, 0x79),
  ("Insert", 0xE052, 110, 0x72),
  ("Delete", 0xE053, 111, 0x75),
  ("Pause", 0x45, 119, 0x71),
  ("MetaLeft", 0xE05B, 125, 0x37),
  ("MetaRight", 0xE05C, 126, 0x36),
  ("ContextMenu", 0xE05D, 127, 0x6E),
]

///|
let key_index : Map[String, (UInt32, UInt32, UInt32)] = Map::from_array(
  keys.map(row => (row.0, (row.1, row.2, row.3))),
)

///|
/// The code a peer expects for a physical key in Map mode, if it has one.
/// Linux peers take X11 key codes, which are evdev codes plus 8.
pub fn key_code(code : String, platform : Platform) -> UInt32? {
  guard key_index.get(code) is Some((windows, evdev, mac)) else { return None }
  let value = match platform {
    Windows => windows
    Linux => evdev + 8
    MacOS => mac
    Android => NONE
  }
  if value == NONE {
    None
  } else {
    Some(value)
  }
}

///|
/// Whether NumLock changes what the key types; RustDesk's own list.
fn is_numpad(code : String) -> Bool {
  code.has_prefix("Numpad") &&
  !(code is ("NumpadEnter" | "NumpadEqual" | "NumpadComma"))
}

///|
/// Keys that carry the CapsLock state. RustDesk adds these six punctuation keys
/// because they are letters in some layouts.
fn is_letter(code : String) -> Bool {
  code.has_prefix("Key") ||
  code
  is ("BracketLeft"
  | "BracketRight"
  | "Semicolon"
  | "Quote"
  | "Comma"
  | "Period")
}

///|
fn is_modifier(code : String) -> Bool {
  code
  is ("ShiftLeft"
  | "ShiftRight"
  | "ControlLeft"
  | "ControlRight"
  | "AltLeft"
  | "AltRight"
  | "MetaLeft"
  | "MetaRight")
}

///|
/// The name Legacy mode gives a key. Without NumLock, a Windows peer gets the
/// numpad's navigation keys by name.
fn control_key(code : String, navigation~ : Bool) -> @proto.ControlKey? {
  let key : @proto.ControlKey = match code {
    "AltLeft" => Alt
    "AltRight" => RAlt
    "ControlLeft" => Control
    "ControlRight" => RControl
    "ShiftLeft" => Shift
    "ShiftRight" => RShift
    "MetaLeft" => Meta
    "MetaRight" => RWin
    "Backspace" => Backspace
    "Enter" => Return
    "Space" => Space
    "Tab" => Tab
    "Escape" => Escape
    "Delete" => Delete
    "Insert" => Insert
    "Home" => Home
    "End" => End
    "PageUp" => PageUp
    "PageDown" => PageDown
    "ArrowUp" => UpArrow
    "ArrowDown" => DownArrow
    "ArrowLeft" => LeftArrow
    "ArrowRight" => RightArrow
    "F1" => F1
    "F2" => F2
    "F3" => F3
    "F4" => F4
    "F5" => F5
    "F6" => F6
    "F7" => F7
    "F8" => F8
    "F9" => F9
    "F10" => F10
    "F11" => F11
    "F12" => F12
    "ContextMenu" => Apps
    "PrintScreen" => Snapshot
    "Pause" => Pause
    "KanaMode" => Kana
    "Lang1" => Hangul
    "Lang2" => Hanja
    "Convert" => Convert
    "NumpadEnter" => NumpadEnter
    "NumpadDivide" => Divide
    "NumpadMultiply" => Multiply
    "NumpadSubtract" => Subtract
    "NumpadAdd" => Add
    "NumpadEqual" => Equals
    "Numpad0" => if navigation { Insert } else { Numpad0 }
    "Numpad1" => if navigation { End } else { Numpad1 }
    "Numpad2" => if navigation { DownArrow } else { Numpad2 }
    "Numpad3" => if navigation { PageDown } else { Numpad3 }
    "Numpad4" => if navigation { LeftArrow } else { Numpad4 }
    "Numpad5" => if navigation { Clear } else { Numpad5 }
    "Numpad6" => if navigation { RightArrow } else { Numpad6 }
    "Numpad7" => if navigation { Home } else { Numpad7 }
    "Numpad8" => if navigation { UpArrow } else { Numpad8 }
    "Numpad9" => if navigation { PageUp } else { Numpad9 }
    "NumpadDecimal" => if navigation { Delete } else { Decimal }
    _ => return None
  }
  Some(key)
}

///|
/// The character on a US keyboard, for when the DOM reports none.
fn us_char(code : String) -> Char? {
  if code is [.. "Key", c] {
    return Some(c.to_ascii_lowercase())
  }
  if code is [.. "Digit", c] {
    return Some(c)
  }
  let char = match code {
    "Minus" => '-'
    "Equal" => '='
    "BracketLeft" => '['
    "BracketRight" => ']'
    "Semicolon" => ';'
    "Quote" => '\''
    "Backquote" => '`'
    "Backslash" => '\\'
    "Comma" => ','
    "Period" => '.'
    "Slash" => '/'
    _ => return None
  }
  Some(char)
}
