///|
/// Virtual key codes fit in a byte; the ones above 0x7F are keys like Mission
/// Control, which viewers on a Mac send as they are.
const MAX_CODE : UInt32 = 0xFF

///|
const RETURN : UInt32 = 0x24

///|
const TAB : UInt32 = 0x30

///|
const BACKSPACE : UInt32 = 0x33

///|
fn key_code(name : String) -> UInt32? {
  match name {
    // `input` has no codes for the locks, because our viewer never sends them.
    "CapsLock" => Some(0x39)
    "NumLock" => Some(0x47)
    "AudioVolumeUp" => Some(0x48)
    "AudioVolumeDown" => Some(0x49)
    "AudioVolumeMute" => Some(0x4A)
    name => @input.key_code(name, MacOS)
  }
}

///|
/// The DOM's name for a named key. The rest are keys that no Mac has.
fn key_name(key : @proto.ControlKey) -> String? {
  let name = match key {
    Alt | Menu | Option => "AltLeft"
    RAlt => "AltRight"
    Control => "ControlLeft"
    RControl => "ControlRight"
    Shift => "ShiftLeft"
    RShift => "ShiftRight"
    Meta => "MetaLeft"
    RWin => "MetaRight"
    CapsLock => "CapsLock"
    Backspace => "Backspace"
    Return => "Enter"
    Space => "Space"
    Tab => "Tab"
    Escape => "Escape"
    Delete => "Delete"
    Insert | Help => "Insert"
    Home => "Home"
    End => "End"
    PageUp => "PageUp"
    PageDown => "PageDown"
    UpArrow => "ArrowUp"
    DownArrow => "ArrowDown"
    LeftArrow => "ArrowLeft"
    RightArrow => "ArrowRight"
    F1 => "F1"
    F2 => "F2"
    F3 => "F3"
    F4 => "F4"
    F5 => "F5"
    F6 => "F6"
    F7 => "F7"
    F8 => "F8"
    F9 => "F9"
    F10 => "F10"
    F11 => "F11"
    F12 => "F12"
    Apps => "ContextMenu"
    Snapshot | Print => "PrintScreen"
    Scroll => "ScrollLock"
    Pause => "Pause"
    Kana => "KanaMode"
    Hangul => "Lang1"
    Hanja => "Lang2"
    // The key in NumLock's place is Clear.
    Clear | NumLock => "NumLock"
    Numpad0 => "Numpad0"
    Numpad1 => "Numpad1"
    Numpad2 => "Numpad2"
    Numpad3 => "Numpad3"
    Numpad4 => "Numpad4"
    Numpad5 => "Numpad5"
    Numpad6 => "Numpad6"
    Numpad7 => "Numpad7"
    Numpad8 => "Numpad8"
    Numpad9 => "Numpad9"
    Decimal => "NumpadDecimal"
    Separator => "NumpadComma"
    Multiply => "NumpadMultiply"
    Add => "NumpadAdd"
    Subtract => "NumpadSubtract"
    Divide => "NumpadDivide"
    Equals => "NumpadEqual"
    NumpadEnter => "NumpadEnter"
    VolumeMute => "AudioVolumeMute"
    VolumeUp => "AudioVolumeUp"
    VolumeDown => "AudioVolumeDown"
    _ => return None
  }
  Some(name)
}

///|
/// The key with this character on a US keyboard, which macOS uses for shortcuts
/// when a layout has no Latin letters.
fn us_key(char : Char) -> UInt32? {
  let name = match char {
    'a'..<='z' => "Key\{char.to_ascii_uppercase()}"
    '0'..<='9' => "Digit\{char}"
    '-' => "Minus"
    '=' => "Equal"
    '[' => "BracketLeft"
    ']' => "BracketRight"
    '\\' => "Backslash"
    ';' => "Semicolon"
    '\'' => "Quote"
    ',' => "Comma"
    '.' => "Period"
    '/' => "Slash"
    '`' => "Backquote"
    ' ' => "Space"
    _ => return None
  }
  key_code(name)
}
