pub(all) enum Chroma {
  I420
  I444
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn Chroma::to_enum(self : Chroma) -> @lib.Enum {
  match self {
    Chroma::I420 => 0
    Chroma::I444 => 1
    Chroma::Unknown(value) => value
  }
}
pub fn Chroma::from_enum(i : @lib.Enum) -> Chroma {
  match i.0 {
    0 => Chroma::I420
    1 => Chroma::I444
    _ => Chroma::Unknown(i)
  }
}
pub impl Default for Chroma with fn default() -> Chroma {
  Chroma::I420
}
pub impl @lib.Sized for Chroma with fn size_of(self : Chroma) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for Chroma with fn from_json(json: Json, path: @json.JsonPath) -> Chroma raise {
  match json {
    String("I420") => Chroma::I420
    String("I444") => Chroma::I444
    Number(0, ..) => Chroma::I420
    Number(1, ..) => Chroma::I444
    Number(value, ..) =>
      if value.trunc() == value {
        Chroma::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for Chroma with fn to_json(self : Chroma) -> Json {
  match self {
    Chroma::I420 => "I420"
    Chroma::I444 => "I444"
    Chroma::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend Chroma with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Chroma with Eq::{not_equal}
pub extend Chroma with Debug::{to_repr}
pub extend Chroma with Default::{default}
pub extend Chroma with @lib.Sized::{size_of}
pub extend Chroma with ToJson::{to_json}
pub extend Chroma with @json.FromJson::{from_json}
pub(all) enum KeyboardMode {
  Legacy
  Map
  Translate
  Auto
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn KeyboardMode::to_enum(self : KeyboardMode) -> @lib.Enum {
  match self {
    KeyboardMode::Legacy => 0
    KeyboardMode::Map => 1
    KeyboardMode::Translate => 2
    KeyboardMode::Auto => 3
    KeyboardMode::Unknown(value) => value
  }
}
pub fn KeyboardMode::from_enum(i : @lib.Enum) -> KeyboardMode {
  match i.0 {
    0 => KeyboardMode::Legacy
    1 => KeyboardMode::Map
    2 => KeyboardMode::Translate
    3 => KeyboardMode::Auto
    _ => KeyboardMode::Unknown(i)
  }
}
pub impl Default for KeyboardMode with fn default() -> KeyboardMode {
  KeyboardMode::Legacy
}
pub impl @lib.Sized for KeyboardMode with fn size_of(self : KeyboardMode) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for KeyboardMode with fn from_json(json: Json, path: @json.JsonPath) -> KeyboardMode raise {
  match json {
    String("Legacy") => KeyboardMode::Legacy
    String("Map") => KeyboardMode::Map
    String("Translate") => KeyboardMode::Translate
    String("Auto") => KeyboardMode::Auto
    Number(0, ..) => KeyboardMode::Legacy
    Number(1, ..) => KeyboardMode::Map
    Number(2, ..) => KeyboardMode::Translate
    Number(3, ..) => KeyboardMode::Auto
    Number(value, ..) =>
      if value.trunc() == value {
        KeyboardMode::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for KeyboardMode with fn to_json(self : KeyboardMode) -> Json {
  match self {
    KeyboardMode::Legacy => "Legacy"
    KeyboardMode::Map => "Map"
    KeyboardMode::Translate => "Translate"
    KeyboardMode::Auto => "Auto"
    KeyboardMode::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend KeyboardMode with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend KeyboardMode with Eq::{not_equal}
pub extend KeyboardMode with Debug::{to_repr}
pub extend KeyboardMode with Default::{default}
pub extend KeyboardMode with @lib.Sized::{size_of}
pub extend KeyboardMode with ToJson::{to_json}
pub extend KeyboardMode with @json.FromJson::{from_json}
pub(all) enum ControlKey {
  Unknown
  Alt
  Backspace
  CapsLock
  Control
  Delete
  DownArrow
  End
  Escape
  F1
  F10
  F11
  F12
  F2
  F3
  F4
  F5
  F6
  F7
  F8
  F9
  Home
  LeftArrow
  Meta
  Option
  PageDown
  PageUp
  Return
  RightArrow
  Shift
  Space
  Tab
  UpArrow
  Numpad0
  Numpad1
  Numpad2
  Numpad3
  Numpad4
  Numpad5
  Numpad6
  Numpad7
  Numpad8
  Numpad9
  Cancel
  Clear
  Menu
  Pause
  Kana
  Hangul
  Junja
  Final
  Hanja
  Kanji
  Convert
  Select
  Print
  Execute
  Snapshot
  Insert
  Help
  Sleep
  Separator
  Scroll
  NumLock
  RWin
  Apps
  Multiply
  Add
  Subtract
  Decimal
  Divide
  Equals
  NumpadEnter
  RShift
  RControl
  RAlt
  VolumeMute
  VolumeUp
  VolumeDown
  Power
  CtrlAltDel
  LockScreen
  Unknown1(@lib.Enum)
} derive(Eq, Debug)
pub fn ControlKey::to_enum(self : ControlKey) -> @lib.Enum {
  match self {
    ControlKey::Unknown => 0
    ControlKey::Alt => 1
    ControlKey::Backspace => 2
    ControlKey::CapsLock => 3
    ControlKey::Control => 4
    ControlKey::Delete => 5
    ControlKey::DownArrow => 6
    ControlKey::End => 7
    ControlKey::Escape => 8
    ControlKey::F1 => 9
    ControlKey::F10 => 10
    ControlKey::F11 => 11
    ControlKey::F12 => 12
    ControlKey::F2 => 13
    ControlKey::F3 => 14
    ControlKey::F4 => 15
    ControlKey::F5 => 16
    ControlKey::F6 => 17
    ControlKey::F7 => 18
    ControlKey::F8 => 19
    ControlKey::F9 => 20
    ControlKey::Home => 21
    ControlKey::LeftArrow => 22
    ControlKey::Meta => 23
    ControlKey::Option => 24
    ControlKey::PageDown => 25
    ControlKey::PageUp => 26
    ControlKey::Return => 27
    ControlKey::RightArrow => 28
    ControlKey::Shift => 29
    ControlKey::Space => 30
    ControlKey::Tab => 31
    ControlKey::UpArrow => 32
    ControlKey::Numpad0 => 33
    ControlKey::Numpad1 => 34
    ControlKey::Numpad2 => 35
    ControlKey::Numpad3 => 36
    ControlKey::Numpad4 => 37
    ControlKey::Numpad5 => 38
    ControlKey::Numpad6 => 39
    ControlKey::Numpad7 => 40
    ControlKey::Numpad8 => 41
    ControlKey::Numpad9 => 42
    ControlKey::Cancel => 43
    ControlKey::Clear => 44
    ControlKey::Menu => 45
    ControlKey::Pause => 46
    ControlKey::Kana => 47
    ControlKey::Hangul => 48
    ControlKey::Junja => 49
    ControlKey::Final => 50
    ControlKey::Hanja => 51
    ControlKey::Kanji => 52
    ControlKey::Convert => 53
    ControlKey::Select => 54
    ControlKey::Print => 55
    ControlKey::Execute => 56
    ControlKey::Snapshot => 57
    ControlKey::Insert => 58
    ControlKey::Help => 59
    ControlKey::Sleep => 60
    ControlKey::Separator => 61
    ControlKey::Scroll => 62
    ControlKey::NumLock => 63
    ControlKey::RWin => 64
    ControlKey::Apps => 65
    ControlKey::Multiply => 66
    ControlKey::Add => 67
    ControlKey::Subtract => 68
    ControlKey::Decimal => 69
    ControlKey::Divide => 70
    ControlKey::Equals => 71
    ControlKey::NumpadEnter => 72
    ControlKey::RShift => 73
    ControlKey::RControl => 74
    ControlKey::RAlt => 75
    ControlKey::VolumeMute => 76
    ControlKey::VolumeUp => 77
    ControlKey::VolumeDown => 78
    ControlKey::Power => 79
    ControlKey::CtrlAltDel => 100
    ControlKey::LockScreen => 101
    ControlKey::Unknown1(value) => value
  }
}
pub fn ControlKey::from_enum(i : @lib.Enum) -> ControlKey {
  match i.0 {
    0 => ControlKey::Unknown
    1 => ControlKey::Alt
    2 => ControlKey::Backspace
    3 => ControlKey::CapsLock
    4 => ControlKey::Control
    5 => ControlKey::Delete
    6 => ControlKey::DownArrow
    7 => ControlKey::End
    8 => ControlKey::Escape
    9 => ControlKey::F1
    10 => ControlKey::F10
    11 => ControlKey::F11
    12 => ControlKey::F12
    13 => ControlKey::F2
    14 => ControlKey::F3
    15 => ControlKey::F4
    16 => ControlKey::F5
    17 => ControlKey::F6
    18 => ControlKey::F7
    19 => ControlKey::F8
    20 => ControlKey::F9
    21 => ControlKey::Home
    22 => ControlKey::LeftArrow
    23 => ControlKey::Meta
    24 => ControlKey::Option
    25 => ControlKey::PageDown
    26 => ControlKey::PageUp
    27 => ControlKey::Return
    28 => ControlKey::RightArrow
    29 => ControlKey::Shift
    30 => ControlKey::Space
    31 => ControlKey::Tab
    32 => ControlKey::UpArrow
    33 => ControlKey::Numpad0
    34 => ControlKey::Numpad1
    35 => ControlKey::Numpad2
    36 => ControlKey::Numpad3
    37 => ControlKey::Numpad4
    38 => ControlKey::Numpad5
    39 => ControlKey::Numpad6
    40 => ControlKey::Numpad7
    41 => ControlKey::Numpad8
    42 => ControlKey::Numpad9
    43 => ControlKey::Cancel
    44 => ControlKey::Clear
    45 => ControlKey::Menu
    46 => ControlKey::Pause
    47 => ControlKey::Kana
    48 => ControlKey::Hangul
    49 => ControlKey::Junja
    50 => ControlKey::Final
    51 => ControlKey::Hanja
    52 => ControlKey::Kanji
    53 => ControlKey::Convert
    54 => ControlKey::Select
    55 => ControlKey::Print
    56 => ControlKey::Execute
    57 => ControlKey::Snapshot
    58 => ControlKey::Insert
    59 => ControlKey::Help
    60 => ControlKey::Sleep
    61 => ControlKey::Separator
    62 => ControlKey::Scroll
    63 => ControlKey::NumLock
    64 => ControlKey::RWin
    65 => ControlKey::Apps
    66 => ControlKey::Multiply
    67 => ControlKey::Add
    68 => ControlKey::Subtract
    69 => ControlKey::Decimal
    70 => ControlKey::Divide
    71 => ControlKey::Equals
    72 => ControlKey::NumpadEnter
    73 => ControlKey::RShift
    74 => ControlKey::RControl
    75 => ControlKey::RAlt
    76 => ControlKey::VolumeMute
    77 => ControlKey::VolumeUp
    78 => ControlKey::VolumeDown
    79 => ControlKey::Power
    100 => ControlKey::CtrlAltDel
    101 => ControlKey::LockScreen
    _ => ControlKey::Unknown1(i)
  }
}
pub impl Default for ControlKey with fn default() -> ControlKey {
  ControlKey::Unknown
}
pub impl @lib.Sized for ControlKey with fn size_of(self : ControlKey) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for ControlKey with fn from_json(json: Json, path: @json.JsonPath) -> ControlKey raise {
  match json {
    String("Unknown") => ControlKey::Unknown
    String("Alt") => ControlKey::Alt
    String("Backspace") => ControlKey::Backspace
    String("CapsLock") => ControlKey::CapsLock
    String("Control") => ControlKey::Control
    String("Delete") => ControlKey::Delete
    String("DownArrow") => ControlKey::DownArrow
    String("End") => ControlKey::End
    String("Escape") => ControlKey::Escape
    String("F1") => ControlKey::F1
    String("F10") => ControlKey::F10
    String("F11") => ControlKey::F11
    String("F12") => ControlKey::F12
    String("F2") => ControlKey::F2
    String("F3") => ControlKey::F3
    String("F4") => ControlKey::F4
    String("F5") => ControlKey::F5
    String("F6") => ControlKey::F6
    String("F7") => ControlKey::F7
    String("F8") => ControlKey::F8
    String("F9") => ControlKey::F9
    String("Home") => ControlKey::Home
    String("LeftArrow") => ControlKey::LeftArrow
    String("Meta") => ControlKey::Meta
    String("Option") => ControlKey::Option
    String("PageDown") => ControlKey::PageDown
    String("PageUp") => ControlKey::PageUp
    String("Return") => ControlKey::Return
    String("RightArrow") => ControlKey::RightArrow
    String("Shift") => ControlKey::Shift
    String("Space") => ControlKey::Space
    String("Tab") => ControlKey::Tab
    String("UpArrow") => ControlKey::UpArrow
    String("Numpad0") => ControlKey::Numpad0
    String("Numpad1") => ControlKey::Numpad1
    String("Numpad2") => ControlKey::Numpad2
    String("Numpad3") => ControlKey::Numpad3
    String("Numpad4") => ControlKey::Numpad4
    String("Numpad5") => ControlKey::Numpad5
    String("Numpad6") => ControlKey::Numpad6
    String("Numpad7") => ControlKey::Numpad7
    String("Numpad8") => ControlKey::Numpad8
    String("Numpad9") => ControlKey::Numpad9
    String("Cancel") => ControlKey::Cancel
    String("Clear") => ControlKey::Clear
    String("Menu") => ControlKey::Menu
    String("Pause") => ControlKey::Pause
    String("Kana") => ControlKey::Kana
    String("Hangul") => ControlKey::Hangul
    String("Junja") => ControlKey::Junja
    String("Final") => ControlKey::Final
    String("Hanja") => ControlKey::Hanja
    String("Kanji") => ControlKey::Kanji
    String("Convert") => ControlKey::Convert
    String("Select") => ControlKey::Select
    String("Print") => ControlKey::Print
    String("Execute") => ControlKey::Execute
    String("Snapshot") => ControlKey::Snapshot
    String("Insert") => ControlKey::Insert
    String("Help") => ControlKey::Help
    String("Sleep") => ControlKey::Sleep
    String("Separator") => ControlKey::Separator
    String("Scroll") => ControlKey::Scroll
    String("NumLock") => ControlKey::NumLock
    String("RWin") => ControlKey::RWin
    String("Apps") => ControlKey::Apps
    String("Multiply") => ControlKey::Multiply
    String("Add") => ControlKey::Add
    String("Subtract") => ControlKey::Subtract
    String("Decimal") => ControlKey::Decimal
    String("Divide") => ControlKey::Divide
    String("Equals") => ControlKey::Equals
    String("NumpadEnter") => ControlKey::NumpadEnter
    String("RShift") => ControlKey::RShift
    String("RControl") => ControlKey::RControl
    String("RAlt") => ControlKey::RAlt
    String("VolumeMute") => ControlKey::VolumeMute
    String("VolumeUp") => ControlKey::VolumeUp
    String("VolumeDown") => ControlKey::VolumeDown
    String("Power") => ControlKey::Power
    String("CtrlAltDel") => ControlKey::CtrlAltDel
    String("LockScreen") => ControlKey::LockScreen
    Number(0, ..) => ControlKey::Unknown
    Number(1, ..) => ControlKey::Alt
    Number(2, ..) => ControlKey::Backspace
    Number(3, ..) => ControlKey::CapsLock
    Number(4, ..) => ControlKey::Control
    Number(5, ..) => ControlKey::Delete
    Number(6, ..) => ControlKey::DownArrow
    Number(7, ..) => ControlKey::End
    Number(8, ..) => ControlKey::Escape
    Number(9, ..) => ControlKey::F1
    Number(10, ..) => ControlKey::F10
    Number(11, ..) => ControlKey::F11
    Number(12, ..) => ControlKey::F12
    Number(13, ..) => ControlKey::F2
    Number(14, ..) => ControlKey::F3
    Number(15, ..) => ControlKey::F4
    Number(16, ..) => ControlKey::F5
    Number(17, ..) => ControlKey::F6
    Number(18, ..) => ControlKey::F7
    Number(19, ..) => ControlKey::F8
    Number(20, ..) => ControlKey::F9
    Number(21, ..) => ControlKey::Home
    Number(22, ..) => ControlKey::LeftArrow
    Number(23, ..) => ControlKey::Meta
    Number(24, ..) => ControlKey::Option
    Number(25, ..) => ControlKey::PageDown
    Number(26, ..) => ControlKey::PageUp
    Number(27, ..) => ControlKey::Return
    Number(28, ..) => ControlKey::RightArrow
    Number(29, ..) => ControlKey::Shift
    Number(30, ..) => ControlKey::Space
    Number(31, ..) => ControlKey::Tab
    Number(32, ..) => ControlKey::UpArrow
    Number(33, ..) => ControlKey::Numpad0
    Number(34, ..) => ControlKey::Numpad1
    Number(35, ..) => ControlKey::Numpad2
    Number(36, ..) => ControlKey::Numpad3
    Number(37, ..) => ControlKey::Numpad4
    Number(38, ..) => ControlKey::Numpad5
    Number(39, ..) => ControlKey::Numpad6
    Number(40, ..) => ControlKey::Numpad7
    Number(41, ..) => ControlKey::Numpad8
    Number(42, ..) => ControlKey::Numpad9
    Number(43, ..) => ControlKey::Cancel
    Number(44, ..) => ControlKey::Clear
    Number(45, ..) => ControlKey::Menu
    Number(46, ..) => ControlKey::Pause
    Number(47, ..) => ControlKey::Kana
    Number(48, ..) => ControlKey::Hangul
    Number(49, ..) => ControlKey::Junja
    Number(50, ..) => ControlKey::Final
    Number(51, ..) => ControlKey::Hanja
    Number(52, ..) => ControlKey::Kanji
    Number(53, ..) => ControlKey::Convert
    Number(54, ..) => ControlKey::Select
    Number(55, ..) => ControlKey::Print
    Number(56, ..) => ControlKey::Execute
    Number(57, ..) => ControlKey::Snapshot
    Number(58, ..) => ControlKey::Insert
    Number(59, ..) => ControlKey::Help
    Number(60, ..) => ControlKey::Sleep
    Number(61, ..) => ControlKey::Separator
    Number(62, ..) => ControlKey::Scroll
    Number(63, ..) => ControlKey::NumLock
    Number(64, ..) => ControlKey::RWin
    Number(65, ..) => ControlKey::Apps
    Number(66, ..) => ControlKey::Multiply
    Number(67, ..) => ControlKey::Add
    Number(68, ..) => ControlKey::Subtract
    Number(69, ..) => ControlKey::Decimal
    Number(70, ..) => ControlKey::Divide
    Number(71, ..) => ControlKey::Equals
    Number(72, ..) => ControlKey::NumpadEnter
    Number(73, ..) => ControlKey::RShift
    Number(74, ..) => ControlKey::RControl
    Number(75, ..) => ControlKey::RAlt
    Number(76, ..) => ControlKey::VolumeMute
    Number(77, ..) => ControlKey::VolumeUp
    Number(78, ..) => ControlKey::VolumeDown
    Number(79, ..) => ControlKey::Power
    Number(100, ..) => ControlKey::CtrlAltDel
    Number(101, ..) => ControlKey::LockScreen
    Number(value, ..) =>
      if value.trunc() == value {
        ControlKey::Unknown1(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for ControlKey with fn to_json(self : ControlKey) -> Json {
  match self {
    ControlKey::Unknown => "Unknown"
    ControlKey::Alt => "Alt"
    ControlKey::Backspace => "Backspace"
    ControlKey::CapsLock => "CapsLock"
    ControlKey::Control => "Control"
    ControlKey::Delete => "Delete"
    ControlKey::DownArrow => "DownArrow"
    ControlKey::End => "End"
    ControlKey::Escape => "Escape"
    ControlKey::F1 => "F1"
    ControlKey::F10 => "F10"
    ControlKey::F11 => "F11"
    ControlKey::F12 => "F12"
    ControlKey::F2 => "F2"
    ControlKey::F3 => "F3"
    ControlKey::F4 => "F4"
    ControlKey::F5 => "F5"
    ControlKey::F6 => "F6"
    ControlKey::F7 => "F7"
    ControlKey::F8 => "F8"
    ControlKey::F9 => "F9"
    ControlKey::Home => "Home"
    ControlKey::LeftArrow => "LeftArrow"
    ControlKey::Meta => "Meta"
    ControlKey::Option => "Option"
    ControlKey::PageDown => "PageDown"
    ControlKey::PageUp => "PageUp"
    ControlKey::Return => "Return"
    ControlKey::RightArrow => "RightArrow"
    ControlKey::Shift => "Shift"
    ControlKey::Space => "Space"
    ControlKey::Tab => "Tab"
    ControlKey::UpArrow => "UpArrow"
    ControlKey::Numpad0 => "Numpad0"
    ControlKey::Numpad1 => "Numpad1"
    ControlKey::Numpad2 => "Numpad2"
    ControlKey::Numpad3 => "Numpad3"
    ControlKey::Numpad4 => "Numpad4"
    ControlKey::Numpad5 => "Numpad5"
    ControlKey::Numpad6 => "Numpad6"
    ControlKey::Numpad7 => "Numpad7"
    ControlKey::Numpad8 => "Numpad8"
    ControlKey::Numpad9 => "Numpad9"
    ControlKey::Cancel => "Cancel"
    ControlKey::Clear => "Clear"
    ControlKey::Menu => "Menu"
    ControlKey::Pause => "Pause"
    ControlKey::Kana => "Kana"
    ControlKey::Hangul => "Hangul"
    ControlKey::Junja => "Junja"
    ControlKey::Final => "Final"
    ControlKey::Hanja => "Hanja"
    ControlKey::Kanji => "Kanji"
    ControlKey::Convert => "Convert"
    ControlKey::Select => "Select"
    ControlKey::Print => "Print"
    ControlKey::Execute => "Execute"
    ControlKey::Snapshot => "Snapshot"
    ControlKey::Insert => "Insert"
    ControlKey::Help => "Help"
    ControlKey::Sleep => "Sleep"
    ControlKey::Separator => "Separator"
    ControlKey::Scroll => "Scroll"
    ControlKey::NumLock => "NumLock"
    ControlKey::RWin => "RWin"
    ControlKey::Apps => "Apps"
    ControlKey::Multiply => "Multiply"
    ControlKey::Add => "Add"
    ControlKey::Subtract => "Subtract"
    ControlKey::Decimal => "Decimal"
    ControlKey::Divide => "Divide"
    ControlKey::Equals => "Equals"
    ControlKey::NumpadEnter => "NumpadEnter"
    ControlKey::RShift => "RShift"
    ControlKey::RControl => "RControl"
    ControlKey::RAlt => "RAlt"
    ControlKey::VolumeMute => "VolumeMute"
    ControlKey::VolumeUp => "VolumeUp"
    ControlKey::VolumeDown => "VolumeDown"
    ControlKey::Power => "Power"
    ControlKey::CtrlAltDel => "CtrlAltDel"
    ControlKey::LockScreen => "LockScreen"
    ControlKey::Unknown1(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend ControlKey with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ControlKey with Eq::{not_equal}
pub extend ControlKey with Debug::{to_repr}
pub extend ControlKey with Default::{default}
pub extend ControlKey with @lib.Sized::{size_of}
pub extend ControlKey with ToJson::{to_json}
pub extend ControlKey with @json.FromJson::{from_json}
pub(all) enum ClipboardFormat {
  Text
  Rtf
  Html
  ImageRgba
  ImagePng
  ImageSvg
  Special
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn ClipboardFormat::to_enum(self : ClipboardFormat) -> @lib.Enum {
  match self {
    ClipboardFormat::Text => 0
    ClipboardFormat::Rtf => 1
    ClipboardFormat::Html => 2
    ClipboardFormat::ImageRgba => 21
    ClipboardFormat::ImagePng => 22
    ClipboardFormat::ImageSvg => 23
    ClipboardFormat::Special => 31
    ClipboardFormat::Unknown(value) => value
  }
}
pub fn ClipboardFormat::from_enum(i : @lib.Enum) -> ClipboardFormat {
  match i.0 {
    0 => ClipboardFormat::Text
    1 => ClipboardFormat::Rtf
    2 => ClipboardFormat::Html
    21 => ClipboardFormat::ImageRgba
    22 => ClipboardFormat::ImagePng
    23 => ClipboardFormat::ImageSvg
    31 => ClipboardFormat::Special
    _ => ClipboardFormat::Unknown(i)
  }
}
pub impl Default for ClipboardFormat with fn default() -> ClipboardFormat {
  ClipboardFormat::Text
}
pub impl @lib.Sized for ClipboardFormat with fn size_of(self : ClipboardFormat) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for ClipboardFormat with fn from_json(json: Json, path: @json.JsonPath) -> ClipboardFormat raise {
  match json {
    String("Text") => ClipboardFormat::Text
    String("Rtf") => ClipboardFormat::Rtf
    String("Html") => ClipboardFormat::Html
    String("ImageRgba") => ClipboardFormat::ImageRgba
    String("ImagePng") => ClipboardFormat::ImagePng
    String("ImageSvg") => ClipboardFormat::ImageSvg
    String("Special") => ClipboardFormat::Special
    Number(0, ..) => ClipboardFormat::Text
    Number(1, ..) => ClipboardFormat::Rtf
    Number(2, ..) => ClipboardFormat::Html
    Number(21, ..) => ClipboardFormat::ImageRgba
    Number(22, ..) => ClipboardFormat::ImagePng
    Number(23, ..) => ClipboardFormat::ImageSvg
    Number(31, ..) => ClipboardFormat::Special
    Number(value, ..) =>
      if value.trunc() == value {
        ClipboardFormat::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for ClipboardFormat with fn to_json(self : ClipboardFormat) -> Json {
  match self {
    ClipboardFormat::Text => "Text"
    ClipboardFormat::Rtf => "Rtf"
    ClipboardFormat::Html => "Html"
    ClipboardFormat::ImageRgba => "ImageRgba"
    ClipboardFormat::ImagePng => "ImagePng"
    ClipboardFormat::ImageSvg => "ImageSvg"
    ClipboardFormat::Special => "Special"
    ClipboardFormat::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend ClipboardFormat with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ClipboardFormat with Eq::{not_equal}
pub extend ClipboardFormat with Debug::{to_repr}
pub extend ClipboardFormat with Default::{default}
pub extend ClipboardFormat with @lib.Sized::{size_of}
pub extend ClipboardFormat with ToJson::{to_json}
pub extend ClipboardFormat with @json.FromJson::{from_json}
pub(all) enum FileType {
  Dir
  DirLink
  DirDrive
  File
  FileLink
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn FileType::to_enum(self : FileType) -> @lib.Enum {
  match self {
    FileType::Dir => 0
    FileType::DirLink => 2
    FileType::DirDrive => 3
    FileType::File => 4
    FileType::FileLink => 5
    FileType::Unknown(value) => value
  }
}
pub fn FileType::from_enum(i : @lib.Enum) -> FileType {
  match i.0 {
    0 => FileType::Dir
    2 => FileType::DirLink
    3 => FileType::DirDrive
    4 => FileType::File
    5 => FileType::FileLink
    _ => FileType::Unknown(i)
  }
}
pub impl Default for FileType with fn default() -> FileType {
  FileType::Dir
}
pub impl @lib.Sized for FileType with fn size_of(self : FileType) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for FileType with fn from_json(json: Json, path: @json.JsonPath) -> FileType raise {
  match json {
    String("Dir") => FileType::Dir
    String("DirLink") => FileType::DirLink
    String("DirDrive") => FileType::DirDrive
    String("File") => FileType::File
    String("FileLink") => FileType::FileLink
    Number(0, ..) => FileType::Dir
    Number(2, ..) => FileType::DirLink
    Number(3, ..) => FileType::DirDrive
    Number(4, ..) => FileType::File
    Number(5, ..) => FileType::FileLink
    Number(value, ..) =>
      if value.trunc() == value {
        FileType::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for FileType with fn to_json(self : FileType) -> Json {
  match self {
    FileType::Dir => "Dir"
    FileType::DirLink => "DirLink"
    FileType::DirDrive => "DirDrive"
    FileType::File => "File"
    FileType::FileLink => "FileLink"
    FileType::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend FileType with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileType with Eq::{not_equal}
pub extend FileType with Debug::{to_repr}
pub extend FileType with Default::{default}
pub extend FileType with @lib.Sized::{size_of}
pub extend FileType with ToJson::{to_json}
pub extend FileType with @json.FromJson::{from_json}
pub(all) enum ImageQuality {
  NotSet
  Low
  Balanced
  Best
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn ImageQuality::to_enum(self : ImageQuality) -> @lib.Enum {
  match self {
    ImageQuality::NotSet => 0
    ImageQuality::Low => 2
    ImageQuality::Balanced => 3
    ImageQuality::Best => 4
    ImageQuality::Unknown(value) => value
  }
}
pub fn ImageQuality::from_enum(i : @lib.Enum) -> ImageQuality {
  match i.0 {
    0 => ImageQuality::NotSet
    2 => ImageQuality::Low
    3 => ImageQuality::Balanced
    4 => ImageQuality::Best
    _ => ImageQuality::Unknown(i)
  }
}
pub impl Default for ImageQuality with fn default() -> ImageQuality {
  ImageQuality::NotSet
}
pub impl @lib.Sized for ImageQuality with fn size_of(self : ImageQuality) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for ImageQuality with fn from_json(json: Json, path: @json.JsonPath) -> ImageQuality raise {
  match json {
    String("NotSet") => ImageQuality::NotSet
    String("Low") => ImageQuality::Low
    String("Balanced") => ImageQuality::Balanced
    String("Best") => ImageQuality::Best
    Number(0, ..) => ImageQuality::NotSet
    Number(2, ..) => ImageQuality::Low
    Number(3, ..) => ImageQuality::Balanced
    Number(4, ..) => ImageQuality::Best
    Number(value, ..) =>
      if value.trunc() == value {
        ImageQuality::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for ImageQuality with fn to_json(self : ImageQuality) -> Json {
  match self {
    ImageQuality::NotSet => "NotSet"
    ImageQuality::Low => "Low"
    ImageQuality::Balanced => "Balanced"
    ImageQuality::Best => "Best"
    ImageQuality::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend ImageQuality with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ImageQuality with Eq::{not_equal}
pub extend ImageQuality with Debug::{to_repr}
pub extend ImageQuality with Default::{default}
pub extend ImageQuality with @lib.Sized::{size_of}
pub extend ImageQuality with ToJson::{to_json}
pub extend ImageQuality with @json.FromJson::{from_json}
pub(all) struct EncodedVideoFrame {
  mut data : Bytes
  mut key : Bool
  mut pts : Int64
} derive(Eq, Debug)
pub impl @lib.Sized for EncodedVideoFrame with fn size_of(self) {
  let mut size = 0U
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.data))
  }
  if self.key != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.key))
  }
  if self.pts != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.pts))
  }
  size
}
pub impl Default for EncodedVideoFrame with fn default() -> EncodedVideoFrame {
  EncodedVideoFrame::{
    data : Default::default(),
    key : Default::default(),
    pts : Default::default(),
  }
}
#alias(new, deprecated)
pub fn EncodedVideoFrame::EncodedVideoFrame(data : Bytes, key : Bool, pts : Int64) -> EncodedVideoFrame {
  EncodedVideoFrame::{
    data,
    key,
    pts,
  }
}
pub impl @lib.Read for EncodedVideoFrame with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> EncodedVideoFrame raise {
  let msg : EncodedVideoFrame = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.data = reader |> @lib.read_bytes()
      (2, _) => msg.key = reader |> @lib.read_bool()
      (3, _) => msg.pts = reader |> @lib.read_int64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for EncodedVideoFrame with fn write(self: EncodedVideoFrame, writer : &@lib.Writer) -> Unit raise {
  if self.data != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.data)
  }
  if self.key != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.key)
  }
  if self.pts != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int64(self.pts)
  }
}
pub impl ToJson for EncodedVideoFrame with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  if self.key != Default::default() {
  json["key"] = ToJson::to_json(self.key)
  }
  if self.pts != Default::default() {
  json["pts"] = ToJson::to_json(self.pts)
  }
  Json::object(json)
}
pub impl @json.FromJson for EncodedVideoFrame with fn from_json(json: Json, path: @json.JsonPath) -> EncodedVideoFrame raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for EncodedVideoFrame"))
  }
  let message : EncodedVideoFrame = Default::default()
  for key, value in obj {
    match (key, value) {
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("key", value) => message.key = @json.from_json(value, path~)
      ("pts", value) => message.pts = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend EncodedVideoFrame with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend EncodedVideoFrame with Eq::{not_equal}
pub extend EncodedVideoFrame with Debug::{to_repr}
pub extend EncodedVideoFrame with Default::{default}
pub extend EncodedVideoFrame with @lib.Sized::{size_of}
pub extend EncodedVideoFrame with @lib.Read::{read, read_with_limit}
pub extend EncodedVideoFrame with @lib.Write::{write}
pub extend EncodedVideoFrame with ToJson::{to_json}
pub extend EncodedVideoFrame with @json.FromJson::{from_json}
pub(all) struct EncodedVideoFrames {
  mut frames : Array[EncodedVideoFrame]
} derive(Eq, Debug)
pub impl @lib.Sized for EncodedVideoFrames with fn size_of(self) {
  let mut size = 0U
  for s in self.frames {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}
pub impl Default for EncodedVideoFrames with fn default() -> EncodedVideoFrames {
  EncodedVideoFrames::{
    frames : [],
  }
}
#alias(new, deprecated)
pub fn EncodedVideoFrames::EncodedVideoFrames(frames : Array[EncodedVideoFrame]) -> EncodedVideoFrames {
  EncodedVideoFrames::{
    frames,
  }
}
pub impl @lib.Read for EncodedVideoFrames with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> EncodedVideoFrames raise {
  let msg : EncodedVideoFrames = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.frames.push((reader |> @lib.read_message() : EncodedVideoFrame))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for EncodedVideoFrames with fn write(self: EncodedVideoFrames, writer : &@lib.Writer) -> Unit raise {
  for item in self.frames {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for EncodedVideoFrames with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.frames != Default::default() {
  json["frames"] = ToJson::to_json(self.frames)
  }
  Json::object(json)
}
pub impl @json.FromJson for EncodedVideoFrames with fn from_json(json: Json, path: @json.JsonPath) -> EncodedVideoFrames raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for EncodedVideoFrames"))
  }
  let message : EncodedVideoFrames = Default::default()
  for key, value in obj {
    match (key, value) {
      ("frames", Array(value)) => message.frames = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend EncodedVideoFrames with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend EncodedVideoFrames with Eq::{not_equal}
pub extend EncodedVideoFrames with Debug::{to_repr}
pub extend EncodedVideoFrames with Default::{default}
pub extend EncodedVideoFrames with @lib.Sized::{size_of}
pub extend EncodedVideoFrames with @lib.Read::{read, read_with_limit}
pub extend EncodedVideoFrames with @lib.Write::{write}
pub extend EncodedVideoFrames with ToJson::{to_json}
pub extend EncodedVideoFrames with @json.FromJson::{from_json}
pub(all) struct RGB {
  mut compress : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for RGB with fn size_of(self) {
  let mut size = 0U
  if self.compress != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.compress))
  }
  size
}
pub impl Default for RGB with fn default() -> RGB {
  RGB::{
    compress : Default::default(),
  }
}
#alias(new, deprecated)
pub fn RGB::RGB(compress : Bool) -> RGB {
  RGB::{
    compress,
  }
}
pub impl @lib.Read for RGB with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> RGB raise {
  let msg : RGB = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.compress = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for RGB with fn write(self: RGB, writer : &@lib.Writer) -> Unit raise {
  if self.compress != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.compress)
  }
}
pub impl ToJson for RGB with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.compress != Default::default() {
  json["compress"] = ToJson::to_json(self.compress)
  }
  Json::object(json)
}
pub impl @json.FromJson for RGB with fn from_json(json: Json, path: @json.JsonPath) -> RGB raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for RGB"))
  }
  let message : RGB = Default::default()
  for key, value in obj {
    match (key, value) {
      ("compress", value) => message.compress = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend RGB with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend RGB with Eq::{not_equal}
pub extend RGB with Debug::{to_repr}
pub extend RGB with Default::{default}
pub extend RGB with @lib.Sized::{size_of}
pub extend RGB with @lib.Read::{read, read_with_limit}
pub extend RGB with @lib.Write::{write}
pub extend RGB with ToJson::{to_json}
pub extend RGB with @json.FromJson::{from_json}
pub(all) struct YUV {
  mut compress : Bool
  mut stride : Int
} derive(Eq, Debug)
pub impl @lib.Sized for YUV with fn size_of(self) {
  let mut size = 0U
  if self.compress != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.compress))
  }
  if self.stride != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.stride))
  }
  size
}
pub impl Default for YUV with fn default() -> YUV {
  YUV::{
    compress : Default::default(),
    stride : Default::default(),
  }
}
#alias(new, deprecated)
pub fn YUV::YUV(compress : Bool, stride : Int) -> YUV {
  YUV::{
    compress,
    stride,
  }
}
pub impl @lib.Read for YUV with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> YUV raise {
  let msg : YUV = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.compress = reader |> @lib.read_bool()
      (2, _) => msg.stride = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for YUV with fn write(self: YUV, writer : &@lib.Writer) -> Unit raise {
  if self.compress != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.compress)
  }
  if self.stride != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.stride)
  }
}
pub impl ToJson for YUV with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.compress != Default::default() {
  json["compress"] = ToJson::to_json(self.compress)
  }
  if self.stride != Default::default() {
  json["stride"] = ToJson::to_json(self.stride)
  }
  Json::object(json)
}
pub impl @json.FromJson for YUV with fn from_json(json: Json, path: @json.JsonPath) -> YUV raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for YUV"))
  }
  let message : YUV = Default::default()
  for key, value in obj {
    match (key, value) {
      ("compress", value) => message.compress = @json.from_json(value, path~)
      ("stride", value) => message.stride = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend YUV with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend YUV with Eq::{not_equal}
pub extend YUV with Debug::{to_repr}
pub extend YUV with Default::{default}
pub extend YUV with @lib.Sized::{size_of}
pub extend YUV with @lib.Read::{read, read_with_limit}
pub extend YUV with @lib.Write::{write}
pub extend YUV with ToJson::{to_json}
pub extend YUV with @json.FromJson::{from_json}
pub(all) struct VideoFrame {
  mut display : Int
  mut union : VideoFrame_Union
} derive(Eq, Debug)
pub(all) enum VideoFrame_Union {
  Vp9S(EncodedVideoFrames)
  Rgb(RGB)
  Yuv(YUV)
  H264S(EncodedVideoFrames)
  H265S(EncodedVideoFrames)
  Vp8S(EncodedVideoFrames)
  Av1S(EncodedVideoFrames)
  NotSet
} derive(Eq, Debug)
pub impl Default for VideoFrame_Union with fn default() -> VideoFrame_Union {
  NotSet
}
pub impl @json.FromJson for VideoFrame_Union with fn from_json(json: Json, path: @json.JsonPath) -> VideoFrame_Union raise {
  try { VideoFrame_Union::Vp9S(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::Rgb(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::Yuv(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::H264S(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::H265S(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::Vp8S(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { VideoFrame_Union::Av1S(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
VideoFrame_Union::NotSet
}
pub impl ToJson for VideoFrame_Union with fn to_json(self : VideoFrame_Union) -> Json {
  match self {
    VideoFrame_Union::Vp9S(v) => ToJson::to_json(v)
    VideoFrame_Union::Rgb(v) => ToJson::to_json(v)
    VideoFrame_Union::Yuv(v) => ToJson::to_json(v)
    VideoFrame_Union::H264S(v) => ToJson::to_json(v)
    VideoFrame_Union::H265S(v) => ToJson::to_json(v)
    VideoFrame_Union::Vp8S(v) => ToJson::to_json(v)
    VideoFrame_Union::Av1S(v) => ToJson::to_json(v)
    VideoFrame_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend VideoFrame_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend VideoFrame_Union with Eq::{not_equal}
pub extend VideoFrame_Union with Debug::{to_repr}
pub extend VideoFrame_Union with Default::{default}
pub extend VideoFrame_Union with ToJson::{to_json}
pub extend VideoFrame_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for VideoFrame with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(14U, @lib.size_of(self.display))
  }
  match self.union {
    Vp9S(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    Rgb(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    Yuv(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    H264S(v) => { size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v)) }
    H265S(v) => { size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v)) }
    Vp8S(v) => { size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v)) }
    Av1S(v) => { size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for VideoFrame with fn default() -> VideoFrame {
  VideoFrame::{
    display : Default::default(),
    union : VideoFrame_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn VideoFrame::VideoFrame(display : Int, union?: VideoFrame_Union = VideoFrame_Union::NotSet) -> VideoFrame {
  VideoFrame::{
    display,
    union,
  }
}
pub impl @lib.Read for VideoFrame with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> VideoFrame raise {
  let msg : VideoFrame = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (14, _) => msg.display = reader |> @lib.read_int32()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : EncodedVideoFrames) |> VideoFrame_Union::Vp9S
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : RGB) |> VideoFrame_Union::Rgb
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : YUV) |> VideoFrame_Union::Yuv
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : EncodedVideoFrames) |> VideoFrame_Union::H264S
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : EncodedVideoFrames) |> VideoFrame_Union::H265S
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : EncodedVideoFrames) |> VideoFrame_Union::Vp8S
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : EncodedVideoFrames) |> VideoFrame_Union::Av1S
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for VideoFrame with fn write(self: VideoFrame, writer : &@lib.Writer) -> Unit raise {
  if self.display != Default::default() {
  writer |> @lib.write_varint(112UL);
  writer |> @lib.write_int32(self.display)
  }
  match self.union {
    VideoFrame_Union::Vp9S(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::Rgb(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::Yuv(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::H264S(v) => {
      writer |> @lib.write_varint(82UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::H265S(v) => {
      writer |> @lib.write_varint(90UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::Vp8S(v) => {
      writer |> @lib.write_varint(98UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::Av1S(v) => {
      writer |> @lib.write_varint(106UL)
      writer |> @lib.write_message(v)
     }
    VideoFrame_Union::NotSet => ()
  }
}
pub impl ToJson for VideoFrame with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.display != Default::default() {
  json["display"] = ToJson::to_json(self.display)
  }
  match self.union {
    NotSet => ()
    Vp9S(v) => json["vp9s"] = ToJson::to_json(v)
    Rgb(v) => json["rgb"] = ToJson::to_json(v)
    Yuv(v) => json["yuv"] = ToJson::to_json(v)
    H264S(v) => json["h264s"] = ToJson::to_json(v)
    H265S(v) => json["h265s"] = ToJson::to_json(v)
    Vp8S(v) => json["vp8s"] = ToJson::to_json(v)
    Av1S(v) => json["av1s"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for VideoFrame with fn from_json(json: Json, path: @json.JsonPath) -> VideoFrame raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for VideoFrame"))
  }
  let message : VideoFrame = Default::default()
  for key, value in obj {
    match (key, value) {
      ("display", value) => message.display = @json.from_json(value, path~)
      ("vp9s", value) => message.union = @json.from_json(value, path~)
      ("rgb", value) => message.union = @json.from_json(value, path~)
      ("yuv", value) => message.union = @json.from_json(value, path~)
      ("h264s", value) => message.union = @json.from_json(value, path~)
      ("h265s", value) => message.union = @json.from_json(value, path~)
      ("vp8s", value) => message.union = @json.from_json(value, path~)
      ("av1s", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend VideoFrame with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend VideoFrame with Eq::{not_equal}
pub extend VideoFrame with Debug::{to_repr}
pub extend VideoFrame with Default::{default}
pub extend VideoFrame with @lib.Sized::{size_of}
pub extend VideoFrame with @lib.Read::{read, read_with_limit}
pub extend VideoFrame with @lib.Write::{write}
pub extend VideoFrame with ToJson::{to_json}
pub extend VideoFrame with @json.FromJson::{from_json}
pub(all) struct DisplayInfo {
  mut x : Int
  mut y : Int
  mut width : Int
  mut height : Int
  mut name : String
  mut online : Bool
  mut cursor_embedded : Bool
  mut original_resolution : Resolution?
  mut scale : Double
} derive(Eq, Debug)
pub impl @lib.Sized for DisplayInfo with fn size_of(self) {
  let mut size = 0U
  if self.x != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(@lib.SInt(self.x)))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.y)))
  }
  if self.width != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.width))
  }
  if self.height != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.height))
  }
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.name))
  }
  if self.online != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.online))
  }
  if self.cursor_embedded != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.cursor_embedded))
  }
  if self.original_resolution is Some(v) {
    size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
  }
  if self.scale != Default::default() {
    size += @lib.size_of_field(9U, 8U)
  }
  size
}
pub impl Default for DisplayInfo with fn default() -> DisplayInfo {
  DisplayInfo::{
    x : Default::default(),
    y : Default::default(),
    width : Default::default(),
    height : Default::default(),
    name : Default::default(),
    online : Default::default(),
    cursor_embedded : Default::default(),
    original_resolution : None,
    scale : Default::default(),
  }
}
#alias(new, deprecated)
pub fn DisplayInfo::DisplayInfo(x : Int, y : Int, width : Int, height : Int, name : String, online : Bool, cursor_embedded : Bool, original_resolution? : Resolution, scale : Double) -> DisplayInfo {
  DisplayInfo::{
    x,
    y,
    width,
    height,
    name,
    online,
    cursor_embedded,
    original_resolution,
    scale,
  }
}
pub impl @lib.Read for DisplayInfo with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> DisplayInfo raise {
  let msg : DisplayInfo = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.x = (reader |> @lib.read_sint32()).0
      (2, _) => msg.y = (reader |> @lib.read_sint32()).0
      (3, _) => msg.width = reader |> @lib.read_int32()
      (4, _) => msg.height = reader |> @lib.read_int32()
      (5, _) => msg.name = reader |> @lib.read_string()
      (6, _) => msg.online = reader |> @lib.read_bool()
      (7, _) => msg.cursor_embedded = reader |> @lib.read_bool()
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.original_resolution = (reader |> @lib.read_message() : Resolution) |> Some
      (9, _) => msg.scale = reader |> @lib.read_double()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for DisplayInfo with fn write(self: DisplayInfo, writer : &@lib.Writer) -> Unit raise {
  if self.x != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.y)
  }
  if self.width != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.height)
  }
  if self.name != Default::default() {
  writer |> @lib.write_varint(42UL);
  writer |> @lib.write_string(self.name)
  }
  if self.online != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_bool(self.online)
  }
  if self.cursor_embedded != Default::default() {
  writer |> @lib.write_varint(56UL);
  writer |> @lib.write_bool(self.cursor_embedded)
  }
  if self.original_resolution is Some(v) {
    writer |> @lib.write_varint(66UL);
    writer |> @lib.write_message(v)
  }
  if self.scale != Default::default() {
  writer |> @lib.write_varint(73UL);
  writer |> @lib.write_double(self.scale)
  }
}
pub impl ToJson for DisplayInfo with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  if self.width != Default::default() {
  json["width"] = ToJson::to_json(self.width)
  }
  if self.height != Default::default() {
  json["height"] = ToJson::to_json(self.height)
  }
  if self.name != Default::default() {
  json["name"] = ToJson::to_json(self.name)
  }
  if self.online != Default::default() {
  json["online"] = ToJson::to_json(self.online)
  }
  if self.cursor_embedded != Default::default() {
  json["cursorEmbedded"] = ToJson::to_json(self.cursor_embedded)
  }
  match self.original_resolution {
      Some(v) => json["originalResolution"] = ToJson::to_json(v)
      _ => ()
    }
  if self.scale != Default::default() {
  json["scale"] = ToJson::to_json(self.scale)
  }
  Json::object(json)
}
pub impl @json.FromJson for DisplayInfo with fn from_json(json: Json, path: @json.JsonPath) -> DisplayInfo raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for DisplayInfo"))
  }
  let message : DisplayInfo = Default::default()
  for key, value in obj {
    match (key, value) {
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      ("width", value) => message.width = @json.from_json(value, path~)
      ("height", value) => message.height = @json.from_json(value, path~)
      ("name", value) => message.name = @json.from_json(value, path~)
      ("online", value) => message.online = @json.from_json(value, path~)
      ("cursorEmbedded", value) => message.cursor_embedded = @json.from_json(value, path~)
      ("originalResolution", value) => message.original_resolution = Some(@json.from_json(value, path~))
      ("scale", value) => message.scale = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend DisplayInfo with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend DisplayInfo with Eq::{not_equal}
pub extend DisplayInfo with Debug::{to_repr}
pub extend DisplayInfo with Default::{default}
pub extend DisplayInfo with @lib.Sized::{size_of}
pub extend DisplayInfo with @lib.Read::{read, read_with_limit}
pub extend DisplayInfo with @lib.Write::{write}
pub extend DisplayInfo with ToJson::{to_json}
pub extend DisplayInfo with @json.FromJson::{from_json}
pub(all) struct PortForward {
  mut host : String
  mut port : Int
  mut multiplex : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for PortForward with fn size_of(self) {
  let mut size = 0U
  if self.host != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.host))
  }
  if self.port != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.port))
  }
  if self.multiplex != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.multiplex))
  }
  size
}
pub impl Default for PortForward with fn default() -> PortForward {
  PortForward::{
    host : Default::default(),
    port : Default::default(),
    multiplex : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForward::PortForward(host : String, port : Int, multiplex : Bool) -> PortForward {
  PortForward::{
    host,
    port,
    multiplex,
  }
}
pub impl @lib.Read for PortForward with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForward raise {
  let msg : PortForward = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.host = reader |> @lib.read_string()
      (2, _) => msg.port = reader |> @lib.read_int32()
      (3, _) => msg.multiplex = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForward with fn write(self: PortForward, writer : &@lib.Writer) -> Unit raise {
  if self.host != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.host)
  }
  if self.port != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.port)
  }
  if self.multiplex != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.multiplex)
  }
}
pub impl ToJson for PortForward with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.host != Default::default() {
  json["host"] = ToJson::to_json(self.host)
  }
  if self.port != Default::default() {
  json["port"] = ToJson::to_json(self.port)
  }
  if self.multiplex != Default::default() {
  json["multiplex"] = ToJson::to_json(self.multiplex)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForward with fn from_json(json: Json, path: @json.JsonPath) -> PortForward raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForward"))
  }
  let message : PortForward = Default::default()
  for key, value in obj {
    match (key, value) {
      ("host", value) => message.host = @json.from_json(value, path~)
      ("port", value) => message.port = @json.from_json(value, path~)
      ("multiplex", value) => message.multiplex = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForward with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForward with Eq::{not_equal}
pub extend PortForward with Debug::{to_repr}
pub extend PortForward with Default::{default}
pub extend PortForward with @lib.Sized::{size_of}
pub extend PortForward with @lib.Read::{read, read_with_limit}
pub extend PortForward with @lib.Write::{write}
pub extend PortForward with ToJson::{to_json}
pub extend PortForward with @json.FromJson::{from_json}
pub(all) struct FileTransfer {
  mut dir : String
  mut show_hidden : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransfer with fn size_of(self) {
  let mut size = 0U
  if self.dir != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.dir))
  }
  if self.show_hidden != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.show_hidden))
  }
  size
}
pub impl Default for FileTransfer with fn default() -> FileTransfer {
  FileTransfer::{
    dir : Default::default(),
    show_hidden : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransfer::FileTransfer(dir : String, show_hidden : Bool) -> FileTransfer {
  FileTransfer::{
    dir,
    show_hidden,
  }
}
pub impl @lib.Read for FileTransfer with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransfer raise {
  let msg : FileTransfer = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.dir = reader |> @lib.read_string()
      (2, _) => msg.show_hidden = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransfer with fn write(self: FileTransfer, writer : &@lib.Writer) -> Unit raise {
  if self.dir != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.dir)
  }
  if self.show_hidden != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.show_hidden)
  }
}
pub impl ToJson for FileTransfer with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.dir != Default::default() {
  json["dir"] = ToJson::to_json(self.dir)
  }
  if self.show_hidden != Default::default() {
  json["showHidden"] = ToJson::to_json(self.show_hidden)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransfer with fn from_json(json: Json, path: @json.JsonPath) -> FileTransfer raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransfer"))
  }
  let message : FileTransfer = Default::default()
  for key, value in obj {
    match (key, value) {
      ("dir", value) => message.dir = @json.from_json(value, path~)
      ("showHidden", value) => message.show_hidden = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransfer with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransfer with Eq::{not_equal}
pub extend FileTransfer with Debug::{to_repr}
pub extend FileTransfer with Default::{default}
pub extend FileTransfer with @lib.Sized::{size_of}
pub extend FileTransfer with @lib.Read::{read, read_with_limit}
pub extend FileTransfer with @lib.Write::{write}
pub extend FileTransfer with ToJson::{to_json}
pub extend FileTransfer with @json.FromJson::{from_json}
pub(all) struct ViewCamera {
} derive(Eq, Debug)
pub impl @lib.Sized for ViewCamera with fn size_of(_) {
  0
}
pub impl Default for ViewCamera with fn default() -> ViewCamera {
  ViewCamera::{
  }
}
#alias(new, deprecated)
pub fn ViewCamera::ViewCamera() -> ViewCamera {
  ViewCamera::{
  }
}
pub impl @lib.Read for ViewCamera with fn read_with_limit(_) -> ViewCamera noraise {
  Default::default()
}
pub impl @lib.Write for ViewCamera with fn write(_, _) -> Unit noraise {
}
pub impl ToJson for ViewCamera with fn to_json(_) {
  {}
}
pub impl @json.FromJson for ViewCamera with fn from_json(_, _) -> ViewCamera noraise {
  Default::default()
}
#deprecated("Use `==` instead")
pub extend ViewCamera with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ViewCamera with Eq::{not_equal}
pub extend ViewCamera with Debug::{to_repr}
pub extend ViewCamera with Default::{default}
pub extend ViewCamera with @lib.Sized::{size_of}
pub extend ViewCamera with @lib.Read::{read, read_with_limit}
pub extend ViewCamera with @lib.Write::{write}
pub extend ViewCamera with ToJson::{to_json}
pub extend ViewCamera with @json.FromJson::{from_json}
pub(all) struct OSLogin {
  mut username : String
  mut password : String
} derive(Eq, Debug)
pub impl @lib.Sized for OSLogin with fn size_of(self) {
  let mut size = 0U
  if self.username != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.username))
  }
  if self.password != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.password))
  }
  size
}
pub impl Default for OSLogin with fn default() -> OSLogin {
  OSLogin::{
    username : Default::default(),
    password : Default::default(),
  }
}
#alias(new, deprecated)
pub fn OSLogin::OSLogin(username : String, password : String) -> OSLogin {
  OSLogin::{
    username,
    password,
  }
}
pub impl @lib.Read for OSLogin with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> OSLogin raise {
  let msg : OSLogin = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.password = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for OSLogin with fn write(self: OSLogin, writer : &@lib.Writer) -> Unit raise {
  if self.username != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.password)
  }
}
pub impl ToJson for OSLogin with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.username != Default::default() {
  json["username"] = ToJson::to_json(self.username)
  }
  if self.password != Default::default() {
  json["password"] = ToJson::to_json(self.password)
  }
  Json::object(json)
}
pub impl @json.FromJson for OSLogin with fn from_json(json: Json, path: @json.JsonPath) -> OSLogin raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for OSLogin"))
  }
  let message : OSLogin = Default::default()
  for key, value in obj {
    match (key, value) {
      ("username", value) => message.username = @json.from_json(value, path~)
      ("password", value) => message.password = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend OSLogin with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend OSLogin with Eq::{not_equal}
pub extend OSLogin with Debug::{to_repr}
pub extend OSLogin with Default::{default}
pub extend OSLogin with @lib.Sized::{size_of}
pub extend OSLogin with @lib.Read::{read, read_with_limit}
pub extend OSLogin with @lib.Write::{write}
pub extend OSLogin with ToJson::{to_json}
pub extend OSLogin with @json.FromJson::{from_json}
pub(all) struct LoginRequest {
  mut username : String
  mut password : Bytes
  mut my_id : String
  mut my_name : String
  mut option : OptionMessage?
  mut video_ack_required : Bool
  mut session_id : UInt64
  mut version : String
  mut os_login : OSLogin?
  mut my_platform : String
  mut hwid : Bytes
  mut avatar : String
  mut trusted_device_v2_token : Bytes
  mut trusted_device_v2_supported : Bool
  mut union : LoginRequest_Union
} derive(Eq, Debug)
pub(all) enum LoginRequest_Union {
  FileTransfer(FileTransfer)
  PortForward(PortForward)
  ViewCamera(ViewCamera)
  Terminal(Terminal)
  NotSet
} derive(Eq, Debug)
pub impl Default for LoginRequest_Union with fn default() -> LoginRequest_Union {
  NotSet
}
pub impl @json.FromJson for LoginRequest_Union with fn from_json(json: Json, path: @json.JsonPath) -> LoginRequest_Union raise {
  try { LoginRequest_Union::FileTransfer(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { LoginRequest_Union::PortForward(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { LoginRequest_Union::ViewCamera(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { LoginRequest_Union::Terminal(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
LoginRequest_Union::NotSet
}
pub impl ToJson for LoginRequest_Union with fn to_json(self : LoginRequest_Union) -> Json {
  match self {
    LoginRequest_Union::FileTransfer(v) => ToJson::to_json(v)
    LoginRequest_Union::PortForward(v) => ToJson::to_json(v)
    LoginRequest_Union::ViewCamera(v) => ToJson::to_json(v)
    LoginRequest_Union::Terminal(v) => ToJson::to_json(v)
    LoginRequest_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend LoginRequest_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend LoginRequest_Union with Eq::{not_equal}
pub extend LoginRequest_Union with Debug::{to_repr}
pub extend LoginRequest_Union with Default::{default}
pub extend LoginRequest_Union with ToJson::{to_json}
pub extend LoginRequest_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for LoginRequest with fn size_of(self) {
  let mut size = 0U
  if self.username != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.username))
  }
  if self.password != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.password))
  }
  if self.my_id != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.my_id))
  }
  if self.my_name != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.my_name))
  }
  if self.option is Some(v) {
    size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
  }
  if self.video_ack_required != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.video_ack_required))
  }
  if self.session_id != Default::default() {
    size += @lib.size_of_field(10U, @lib.size_of(self.session_id))
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(11U, @lib.size_of(self.version))
  }
  if self.os_login is Some(v) {
    size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v))
  }
  if self.my_platform != Default::default() {
    size += @lib.size_of_length_delimited_field(13U, @lib.size_of(self.my_platform))
  }
  if self.hwid != Default::default() {
    size += @lib.size_of_length_delimited_field(14U, @lib.size_of(self.hwid))
  }
  if self.avatar != Default::default() {
    size += @lib.size_of_length_delimited_field(17U, @lib.size_of(self.avatar))
  }
  if self.trusted_device_v2_token != Default::default() {
    size += @lib.size_of_length_delimited_field(18U, @lib.size_of(self.trusted_device_v2_token))
  }
  if self.trusted_device_v2_supported != Default::default() {
    size += @lib.size_of_field(19U, @lib.size_of(self.trusted_device_v2_supported))
  }
  match self.union {
    FileTransfer(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    PortForward(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    ViewCamera(v) => { size += @lib.size_of_length_delimited_field(15U, @lib.size_of(v)) }
    Terminal(v) => { size += @lib.size_of_length_delimited_field(16U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for LoginRequest with fn default() -> LoginRequest {
  LoginRequest::{
    username : Default::default(),
    password : Default::default(),
    my_id : Default::default(),
    my_name : Default::default(),
    option : None,
    video_ack_required : Default::default(),
    session_id : Default::default(),
    version : Default::default(),
    os_login : None,
    my_platform : Default::default(),
    hwid : Default::default(),
    avatar : Default::default(),
    trusted_device_v2_token : Default::default(),
    trusted_device_v2_supported : Default::default(),
    union : LoginRequest_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn LoginRequest::LoginRequest(username : String, password : Bytes, my_id : String, my_name : String, option? : OptionMessage, video_ack_required : Bool, session_id : UInt64, version : String, os_login? : OSLogin, my_platform : String, hwid : Bytes, avatar : String, trusted_device_v2_token : Bytes, trusted_device_v2_supported : Bool, union?: LoginRequest_Union = LoginRequest_Union::NotSet) -> LoginRequest {
  LoginRequest::{
    username,
    password,
    my_id,
    my_name,
    option,
    video_ack_required,
    session_id,
    version,
    os_login,
    my_platform,
    hwid,
    avatar,
    trusted_device_v2_token,
    trusted_device_v2_supported,
    union,
  }
}
pub impl @lib.Read for LoginRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> LoginRequest raise {
  let msg : LoginRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.password = reader |> @lib.read_bytes()
      (4, _) => msg.my_id = reader |> @lib.read_string()
      (5, _) => msg.my_name = reader |> @lib.read_string()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.option = (reader |> @lib.read_message() : OptionMessage) |> Some
      (9, _) => msg.video_ack_required = reader |> @lib.read_bool()
      (10, _) => msg.session_id = reader |> @lib.read_uint64()
      (11, _) => msg.version = reader |> @lib.read_string()
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.os_login = (reader |> @lib.read_message() : OSLogin) |> Some
      (13, _) => msg.my_platform = reader |> @lib.read_string()
      (14, _) => msg.hwid = reader |> @lib.read_bytes()
      (17, _) => msg.avatar = reader |> @lib.read_string()
      (18, _) => msg.trusted_device_v2_token = reader |> @lib.read_bytes()
      (19, _) => msg.trusted_device_v2_supported = reader |> @lib.read_bool()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransfer) |> LoginRequest_Union::FileTransfer
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForward) |> LoginRequest_Union::PortForward
      (15, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ViewCamera) |> LoginRequest_Union::ViewCamera
      (16, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Terminal) |> LoginRequest_Union::Terminal
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for LoginRequest with fn write(self: LoginRequest, writer : &@lib.Writer) -> Unit raise {
  if self.username != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.password)
  }
  if self.my_id != Default::default() {
  writer |> @lib.write_varint(34UL);
  writer |> @lib.write_string(self.my_id)
  }
  if self.my_name != Default::default() {
  writer |> @lib.write_varint(42UL);
  writer |> @lib.write_string(self.my_name)
  }
  if self.option is Some(v) {
    writer |> @lib.write_varint(50UL);
    writer |> @lib.write_message(v)
  }
  if self.video_ack_required != Default::default() {
  writer |> @lib.write_varint(72UL);
  writer |> @lib.write_bool(self.video_ack_required)
  }
  if self.session_id != Default::default() {
  writer |> @lib.write_varint(80UL);
  writer |> @lib.write_uint64(self.session_id)
  }
  if self.version != Default::default() {
  writer |> @lib.write_varint(90UL);
  writer |> @lib.write_string(self.version)
  }
  if self.os_login is Some(v) {
    writer |> @lib.write_varint(98UL);
    writer |> @lib.write_message(v)
  }
  if self.my_platform != Default::default() {
  writer |> @lib.write_varint(106UL);
  writer |> @lib.write_string(self.my_platform)
  }
  if self.hwid != Default::default() {
  writer |> @lib.write_varint(114UL);
  writer |> @lib.write_bytes(self.hwid)
  }
  if self.avatar != Default::default() {
  writer |> @lib.write_varint(138UL);
  writer |> @lib.write_string(self.avatar)
  }
  if self.trusted_device_v2_token != Default::default() {
  writer |> @lib.write_varint(146UL);
  writer |> @lib.write_bytes(self.trusted_device_v2_token)
  }
  if self.trusted_device_v2_supported != Default::default() {
  writer |> @lib.write_varint(152UL);
  writer |> @lib.write_bool(self.trusted_device_v2_supported)
  }
  match self.union {
    LoginRequest_Union::FileTransfer(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    LoginRequest_Union::PortForward(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    LoginRequest_Union::ViewCamera(v) => {
      writer |> @lib.write_varint(122UL)
      writer |> @lib.write_message(v)
     }
    LoginRequest_Union::Terminal(v) => {
      writer |> @lib.write_varint(130UL)
      writer |> @lib.write_message(v)
     }
    LoginRequest_Union::NotSet => ()
  }
}
pub impl ToJson for LoginRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.username != Default::default() {
  json["username"] = ToJson::to_json(self.username)
  }
  if self.password != Default::default() {
  json["password"] = Json(@lib.base64_encode(self.password))
  }
  if self.my_id != Default::default() {
  json["myId"] = ToJson::to_json(self.my_id)
  }
  if self.my_name != Default::default() {
  json["myName"] = ToJson::to_json(self.my_name)
  }
  match self.option {
      Some(v) => json["option"] = ToJson::to_json(v)
      _ => ()
    }
  if self.video_ack_required != Default::default() {
  json["videoAckRequired"] = ToJson::to_json(self.video_ack_required)
  }
  if self.session_id != Default::default() {
  json["sessionId"] = ToJson::to_json(self.session_id)
  }
  if self.version != Default::default() {
  json["version"] = ToJson::to_json(self.version)
  }
  match self.os_login {
      Some(v) => json["osLogin"] = ToJson::to_json(v)
      _ => ()
    }
  if self.my_platform != Default::default() {
  json["myPlatform"] = ToJson::to_json(self.my_platform)
  }
  if self.hwid != Default::default() {
  json["hwid"] = Json(@lib.base64_encode(self.hwid))
  }
  if self.avatar != Default::default() {
  json["avatar"] = ToJson::to_json(self.avatar)
  }
  if self.trusted_device_v2_token != Default::default() {
  json["trustedDeviceV2Token"] = Json(@lib.base64_encode(self.trusted_device_v2_token))
  }
  if self.trusted_device_v2_supported != Default::default() {
  json["trustedDeviceV2Supported"] = ToJson::to_json(self.trusted_device_v2_supported)
  }
  match self.union {
    NotSet => ()
    FileTransfer(v) => json["fileTransfer"] = ToJson::to_json(v)
    PortForward(v) => json["portForward"] = ToJson::to_json(v)
    ViewCamera(v) => json["viewCamera"] = ToJson::to_json(v)
    Terminal(v) => json["terminal"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for LoginRequest with fn from_json(json: Json, path: @json.JsonPath) -> LoginRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for LoginRequest"))
  }
  let message : LoginRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("username", value) => message.username = @json.from_json(value, path~)
      ("password", String(value)) => message.password = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("myId", value) => message.my_id = @json.from_json(value, path~)
      ("myName", value) => message.my_name = @json.from_json(value, path~)
      ("option", value) => message.option = Some(@json.from_json(value, path~))
      ("videoAckRequired", value) => message.video_ack_required = @json.from_json(value, path~)
      ("sessionId", value) => message.session_id = @json.from_json(value, path~)
      ("version", value) => message.version = @json.from_json(value, path~)
      ("osLogin", value) => message.os_login = Some(@json.from_json(value, path~))
      ("myPlatform", value) => message.my_platform = @json.from_json(value, path~)
      ("hwid", String(value)) => message.hwid = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("avatar", value) => message.avatar = @json.from_json(value, path~)
      ("trustedDeviceV2Token", String(value)) => message.trusted_device_v2_token = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("trustedDeviceV2Supported", value) => message.trusted_device_v2_supported = @json.from_json(value, path~)
      ("fileTransfer", value) => message.union = @json.from_json(value, path~)
      ("portForward", value) => message.union = @json.from_json(value, path~)
      ("viewCamera", value) => message.union = @json.from_json(value, path~)
      ("terminal", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend LoginRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend LoginRequest with Eq::{not_equal}
pub extend LoginRequest with Debug::{to_repr}
pub extend LoginRequest with Default::{default}
pub extend LoginRequest with @lib.Sized::{size_of}
pub extend LoginRequest with @lib.Read::{read, read_with_limit}
pub extend LoginRequest with @lib.Write::{write}
pub extend LoginRequest with ToJson::{to_json}
pub extend LoginRequest with @json.FromJson::{from_json}
pub(all) struct Terminal {
  mut service_id : String
} derive(Eq, Debug)
pub impl @lib.Sized for Terminal with fn size_of(self) {
  let mut size = 0U
  if self.service_id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.service_id))
  }
  size
}
pub impl Default for Terminal with fn default() -> Terminal {
  Terminal::{
    service_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Terminal::Terminal(service_id : String) -> Terminal {
  Terminal::{
    service_id,
  }
}
pub impl @lib.Read for Terminal with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Terminal raise {
  let msg : Terminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.service_id = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Terminal with fn write(self: Terminal, writer : &@lib.Writer) -> Unit raise {
  if self.service_id != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.service_id)
  }
}
pub impl ToJson for Terminal with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.service_id != Default::default() {
  json["serviceId"] = ToJson::to_json(self.service_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for Terminal with fn from_json(json: Json, path: @json.JsonPath) -> Terminal raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Terminal"))
  }
  let message : Terminal = Default::default()
  for key, value in obj {
    match (key, value) {
      ("serviceId", value) => message.service_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Terminal with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Terminal with Eq::{not_equal}
pub extend Terminal with Debug::{to_repr}
pub extend Terminal with Default::{default}
pub extend Terminal with @lib.Sized::{size_of}
pub extend Terminal with @lib.Read::{read, read_with_limit}
pub extend Terminal with @lib.Write::{write}
pub extend Terminal with ToJson::{to_json}
pub extend Terminal with @json.FromJson::{from_json}
pub(all) struct Auth2FA {
  mut code : String
  mut hwid : Bytes
  mut trust_this_device : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for Auth2FA with fn size_of(self) {
  let mut size = 0U
  if self.code != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.code))
  }
  if self.hwid != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.hwid))
  }
  if self.trust_this_device != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.trust_this_device))
  }
  size
}
pub impl Default for Auth2FA with fn default() -> Auth2FA {
  Auth2FA::{
    code : Default::default(),
    hwid : Default::default(),
    trust_this_device : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Auth2FA::Auth2FA(code : String, hwid : Bytes, trust_this_device : Bool) -> Auth2FA {
  Auth2FA::{
    code,
    hwid,
    trust_this_device,
  }
}
pub impl @lib.Read for Auth2FA with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Auth2FA raise {
  let msg : Auth2FA = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.code = reader |> @lib.read_string()
      (2, _) => msg.hwid = reader |> @lib.read_bytes()
      (3, _) => msg.trust_this_device = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Auth2FA with fn write(self: Auth2FA, writer : &@lib.Writer) -> Unit raise {
  if self.code != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.code)
  }
  if self.hwid != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.hwid)
  }
  if self.trust_this_device != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.trust_this_device)
  }
}
pub impl ToJson for Auth2FA with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.code != Default::default() {
  json["code"] = ToJson::to_json(self.code)
  }
  if self.hwid != Default::default() {
  json["hwid"] = Json(@lib.base64_encode(self.hwid))
  }
  if self.trust_this_device != Default::default() {
  json["trustThisDevice"] = ToJson::to_json(self.trust_this_device)
  }
  Json::object(json)
}
pub impl @json.FromJson for Auth2FA with fn from_json(json: Json, path: @json.JsonPath) -> Auth2FA raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Auth2FA"))
  }
  let message : Auth2FA = Default::default()
  for key, value in obj {
    match (key, value) {
      ("code", value) => message.code = @json.from_json(value, path~)
      ("hwid", String(value)) => message.hwid = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("trustThisDevice", value) => message.trust_this_device = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Auth2FA with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Auth2FA with Eq::{not_equal}
pub extend Auth2FA with Debug::{to_repr}
pub extend Auth2FA with Default::{default}
pub extend Auth2FA with @lib.Sized::{size_of}
pub extend Auth2FA with @lib.Read::{read, read_with_limit}
pub extend Auth2FA with @lib.Write::{write}
pub extend Auth2FA with ToJson::{to_json}
pub extend Auth2FA with @json.FromJson::{from_json}
pub(all) struct ChatMessage {
  mut text : String
} derive(Eq, Debug)
pub impl @lib.Sized for ChatMessage with fn size_of(self) {
  let mut size = 0U
  if self.text != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.text))
  }
  size
}
pub impl Default for ChatMessage with fn default() -> ChatMessage {
  ChatMessage::{
    text : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ChatMessage::ChatMessage(text : String) -> ChatMessage {
  ChatMessage::{
    text,
  }
}
pub impl @lib.Read for ChatMessage with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ChatMessage raise {
  let msg : ChatMessage = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.text = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ChatMessage with fn write(self: ChatMessage, writer : &@lib.Writer) -> Unit raise {
  if self.text != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.text)
  }
}
pub impl ToJson for ChatMessage with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.text != Default::default() {
  json["text"] = ToJson::to_json(self.text)
  }
  Json::object(json)
}
pub impl @json.FromJson for ChatMessage with fn from_json(json: Json, path: @json.JsonPath) -> ChatMessage raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ChatMessage"))
  }
  let message : ChatMessage = Default::default()
  for key, value in obj {
    match (key, value) {
      ("text", value) => message.text = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ChatMessage with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ChatMessage with Eq::{not_equal}
pub extend ChatMessage with Debug::{to_repr}
pub extend ChatMessage with Default::{default}
pub extend ChatMessage with @lib.Sized::{size_of}
pub extend ChatMessage with @lib.Read::{read, read_with_limit}
pub extend ChatMessage with @lib.Write::{write}
pub extend ChatMessage with ToJson::{to_json}
pub extend ChatMessage with @json.FromJson::{from_json}
pub(all) struct Features {
  mut privacy_mode : Bool
  mut terminal : Bool
  mut port_forward_mux : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for Features with fn size_of(self) {
  let mut size = 0U
  if self.privacy_mode != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.privacy_mode))
  }
  if self.terminal != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.terminal))
  }
  if self.port_forward_mux != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.port_forward_mux))
  }
  size
}
pub impl Default for Features with fn default() -> Features {
  Features::{
    privacy_mode : Default::default(),
    terminal : Default::default(),
    port_forward_mux : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Features::Features(privacy_mode : Bool, terminal : Bool, port_forward_mux : Bool) -> Features {
  Features::{
    privacy_mode,
    terminal,
    port_forward_mux,
  }
}
pub impl @lib.Read for Features with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Features raise {
  let msg : Features = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.privacy_mode = reader |> @lib.read_bool()
      (2, _) => msg.terminal = reader |> @lib.read_bool()
      (3, _) => msg.port_forward_mux = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Features with fn write(self: Features, writer : &@lib.Writer) -> Unit raise {
  if self.privacy_mode != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.privacy_mode)
  }
  if self.terminal != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.terminal)
  }
  if self.port_forward_mux != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.port_forward_mux)
  }
}
pub impl ToJson for Features with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.privacy_mode != Default::default() {
  json["privacyMode"] = ToJson::to_json(self.privacy_mode)
  }
  if self.terminal != Default::default() {
  json["terminal"] = ToJson::to_json(self.terminal)
  }
  if self.port_forward_mux != Default::default() {
  json["portForwardMux"] = ToJson::to_json(self.port_forward_mux)
  }
  Json::object(json)
}
pub impl @json.FromJson for Features with fn from_json(json: Json, path: @json.JsonPath) -> Features raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Features"))
  }
  let message : Features = Default::default()
  for key, value in obj {
    match (key, value) {
      ("privacyMode", value) => message.privacy_mode = @json.from_json(value, path~)
      ("terminal", value) => message.terminal = @json.from_json(value, path~)
      ("portForwardMux", value) => message.port_forward_mux = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Features with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Features with Eq::{not_equal}
pub extend Features with Debug::{to_repr}
pub extend Features with Default::{default}
pub extend Features with @lib.Sized::{size_of}
pub extend Features with @lib.Read::{read, read_with_limit}
pub extend Features with @lib.Write::{write}
pub extend Features with ToJson::{to_json}
pub extend Features with @json.FromJson::{from_json}
pub(all) struct CodecAbility {
  mut vp8 : Bool
  mut vp9 : Bool
  mut av1 : Bool
  mut h264 : Bool
  mut h265 : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for CodecAbility with fn size_of(self) {
  let mut size = 0U
  if self.vp8 != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.vp8))
  }
  if self.vp9 != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.vp9))
  }
  if self.av1 != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.av1))
  }
  if self.h264 != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.h264))
  }
  if self.h265 != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.h265))
  }
  size
}
pub impl Default for CodecAbility with fn default() -> CodecAbility {
  CodecAbility::{
    vp8 : Default::default(),
    vp9 : Default::default(),
    av1 : Default::default(),
    h264 : Default::default(),
    h265 : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CodecAbility::CodecAbility(vp8 : Bool, vp9 : Bool, av1 : Bool, h264 : Bool, h265 : Bool) -> CodecAbility {
  CodecAbility::{
    vp8,
    vp9,
    av1,
    h264,
    h265,
  }
}
pub impl @lib.Read for CodecAbility with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CodecAbility raise {
  let msg : CodecAbility = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.vp8 = reader |> @lib.read_bool()
      (2, _) => msg.vp9 = reader |> @lib.read_bool()
      (3, _) => msg.av1 = reader |> @lib.read_bool()
      (4, _) => msg.h264 = reader |> @lib.read_bool()
      (5, _) => msg.h265 = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CodecAbility with fn write(self: CodecAbility, writer : &@lib.Writer) -> Unit raise {
  if self.vp8 != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.vp8)
  }
  if self.vp9 != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.vp9)
  }
  if self.av1 != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.av1)
  }
  if self.h264 != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_bool(self.h264)
  }
  if self.h265 != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_bool(self.h265)
  }
}
pub impl ToJson for CodecAbility with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.vp8 != Default::default() {
  json["vp8"] = ToJson::to_json(self.vp8)
  }
  if self.vp9 != Default::default() {
  json["vp9"] = ToJson::to_json(self.vp9)
  }
  if self.av1 != Default::default() {
  json["av1"] = ToJson::to_json(self.av1)
  }
  if self.h264 != Default::default() {
  json["h264"] = ToJson::to_json(self.h264)
  }
  if self.h265 != Default::default() {
  json["h265"] = ToJson::to_json(self.h265)
  }
  Json::object(json)
}
pub impl @json.FromJson for CodecAbility with fn from_json(json: Json, path: @json.JsonPath) -> CodecAbility raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CodecAbility"))
  }
  let message : CodecAbility = Default::default()
  for key, value in obj {
    match (key, value) {
      ("vp8", value) => message.vp8 = @json.from_json(value, path~)
      ("vp9", value) => message.vp9 = @json.from_json(value, path~)
      ("av1", value) => message.av1 = @json.from_json(value, path~)
      ("h264", value) => message.h264 = @json.from_json(value, path~)
      ("h265", value) => message.h265 = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CodecAbility with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CodecAbility with Eq::{not_equal}
pub extend CodecAbility with Debug::{to_repr}
pub extend CodecAbility with Default::{default}
pub extend CodecAbility with @lib.Sized::{size_of}
pub extend CodecAbility with @lib.Read::{read, read_with_limit}
pub extend CodecAbility with @lib.Write::{write}
pub extend CodecAbility with ToJson::{to_json}
pub extend CodecAbility with @json.FromJson::{from_json}
pub(all) struct SupportedEncoding {
  mut h264 : Bool
  mut h265 : Bool
  mut vp8 : Bool
  mut av1 : Bool
  mut i444 : CodecAbility?
} derive(Eq, Debug)
pub impl @lib.Sized for SupportedEncoding with fn size_of(self) {
  let mut size = 0U
  if self.h264 != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.h264))
  }
  if self.h265 != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.h265))
  }
  if self.vp8 != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.vp8))
  }
  if self.av1 != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.av1))
  }
  if self.i444 is Some(v) {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
  }
  size
}
pub impl Default for SupportedEncoding with fn default() -> SupportedEncoding {
  SupportedEncoding::{
    h264 : Default::default(),
    h265 : Default::default(),
    vp8 : Default::default(),
    av1 : Default::default(),
    i444 : None,
  }
}
#alias(new, deprecated)
pub fn SupportedEncoding::SupportedEncoding(h264 : Bool, h265 : Bool, vp8 : Bool, av1 : Bool, i444? : CodecAbility) -> SupportedEncoding {
  SupportedEncoding::{
    h264,
    h265,
    vp8,
    av1,
    i444,
  }
}
pub impl @lib.Read for SupportedEncoding with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SupportedEncoding raise {
  let msg : SupportedEncoding = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.h264 = reader |> @lib.read_bool()
      (2, _) => msg.h265 = reader |> @lib.read_bool()
      (3, _) => msg.vp8 = reader |> @lib.read_bool()
      (4, _) => msg.av1 = reader |> @lib.read_bool()
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.i444 = (reader |> @lib.read_message() : CodecAbility) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SupportedEncoding with fn write(self: SupportedEncoding, writer : &@lib.Writer) -> Unit raise {
  if self.h264 != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.h264)
  }
  if self.h265 != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.h265)
  }
  if self.vp8 != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.vp8)
  }
  if self.av1 != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_bool(self.av1)
  }
  if self.i444 is Some(v) {
    writer |> @lib.write_varint(42UL);
    writer |> @lib.write_message(v)
  }
}
pub impl ToJson for SupportedEncoding with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.h264 != Default::default() {
  json["h264"] = ToJson::to_json(self.h264)
  }
  if self.h265 != Default::default() {
  json["h265"] = ToJson::to_json(self.h265)
  }
  if self.vp8 != Default::default() {
  json["vp8"] = ToJson::to_json(self.vp8)
  }
  if self.av1 != Default::default() {
  json["av1"] = ToJson::to_json(self.av1)
  }
  match self.i444 {
      Some(v) => json["i444"] = ToJson::to_json(v)
      _ => ()
    }
  Json::object(json)
}
pub impl @json.FromJson for SupportedEncoding with fn from_json(json: Json, path: @json.JsonPath) -> SupportedEncoding raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SupportedEncoding"))
  }
  let message : SupportedEncoding = Default::default()
  for key, value in obj {
    match (key, value) {
      ("h264", value) => message.h264 = @json.from_json(value, path~)
      ("h265", value) => message.h265 = @json.from_json(value, path~)
      ("vp8", value) => message.vp8 = @json.from_json(value, path~)
      ("av1", value) => message.av1 = @json.from_json(value, path~)
      ("i444", value) => message.i444 = Some(@json.from_json(value, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SupportedEncoding with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SupportedEncoding with Eq::{not_equal}
pub extend SupportedEncoding with Debug::{to_repr}
pub extend SupportedEncoding with Default::{default}
pub extend SupportedEncoding with @lib.Sized::{size_of}
pub extend SupportedEncoding with @lib.Read::{read, read_with_limit}
pub extend SupportedEncoding with @lib.Write::{write}
pub extend SupportedEncoding with ToJson::{to_json}
pub extend SupportedEncoding with @json.FromJson::{from_json}
pub(all) struct PeerInfo {
  mut username : String
  mut hostname : String
  mut platform : String
  mut displays : Array[DisplayInfo]
  mut current_display : Int
  mut sas_enabled : Bool
  mut version : String
  mut features : Features?
  mut encoding : SupportedEncoding?
  mut resolutions : SupportedResolutions?
  mut platform_additions : String
  mut windows_sessions : WindowsSessions?
} derive(Eq, Debug)
pub impl @lib.Sized for PeerInfo with fn size_of(self) {
  let mut size = 0U
  if self.username != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.username))
  }
  if self.hostname != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.hostname))
  }
  if self.platform != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.platform))
  }
  for s in self.displays {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(s))
  }
  if self.current_display != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.current_display))
  }
  if self.sas_enabled != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.sas_enabled))
  }
  if self.version != Default::default() {
    size += @lib.size_of_length_delimited_field(7U, @lib.size_of(self.version))
  }
  if self.features is Some(v) {
    size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
  }
  if self.encoding is Some(v) {
    size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
  }
  if self.resolutions is Some(v) {
    size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v))
  }
  if self.platform_additions != Default::default() {
    size += @lib.size_of_length_delimited_field(12U, @lib.size_of(self.platform_additions))
  }
  if self.windows_sessions is Some(v) {
    size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
  }
  size
}
pub impl Default for PeerInfo with fn default() -> PeerInfo {
  PeerInfo::{
    username : Default::default(),
    hostname : Default::default(),
    platform : Default::default(),
    displays : [],
    current_display : Default::default(),
    sas_enabled : Default::default(),
    version : Default::default(),
    features : None,
    encoding : None,
    resolutions : None,
    platform_additions : Default::default(),
    windows_sessions : None,
  }
}
#alias(new, deprecated)
pub fn PeerInfo::PeerInfo(username : String, hostname : String, platform : String, displays : Array[DisplayInfo], current_display : Int, sas_enabled : Bool, version : String, features? : Features, encoding? : SupportedEncoding, resolutions? : SupportedResolutions, platform_additions : String, windows_sessions? : WindowsSessions) -> PeerInfo {
  PeerInfo::{
    username,
    hostname,
    platform,
    displays,
    current_display,
    sas_enabled,
    version,
    features,
    encoding,
    resolutions,
    platform_additions,
    windows_sessions,
  }
}
pub impl @lib.Read for PeerInfo with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PeerInfo raise {
  let msg : PeerInfo = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.hostname = reader |> @lib.read_string()
      (3, _) => msg.platform = reader |> @lib.read_string()
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.displays.push((reader |> @lib.read_message() : DisplayInfo))
      (5, _) => msg.current_display = reader |> @lib.read_int32()
      (6, _) => msg.sas_enabled = reader |> @lib.read_bool()
      (7, _) => msg.version = reader |> @lib.read_string()
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.features = (reader |> @lib.read_message() : Features) |> Some
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.encoding = (reader |> @lib.read_message() : SupportedEncoding) |> Some
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.resolutions = (reader |> @lib.read_message() : SupportedResolutions) |> Some
      (12, _) => msg.platform_additions = reader |> @lib.read_string()
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.windows_sessions = (reader |> @lib.read_message() : WindowsSessions) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PeerInfo with fn write(self: PeerInfo, writer : &@lib.Writer) -> Unit raise {
  if self.username != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.username)
  }
  if self.hostname != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.hostname)
  }
  if self.platform != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.platform)
  }
  for item in self.displays {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_message(item)
  }
  if self.current_display != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_int32(self.current_display)
  }
  if self.sas_enabled != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_bool(self.sas_enabled)
  }
  if self.version != Default::default() {
  writer |> @lib.write_varint(58UL);
  writer |> @lib.write_string(self.version)
  }
  if self.features is Some(v) {
    writer |> @lib.write_varint(74UL);
    writer |> @lib.write_message(v)
  }
  if self.encoding is Some(v) {
    writer |> @lib.write_varint(82UL);
    writer |> @lib.write_message(v)
  }
  if self.resolutions is Some(v) {
    writer |> @lib.write_varint(90UL);
    writer |> @lib.write_message(v)
  }
  if self.platform_additions != Default::default() {
  writer |> @lib.write_varint(98UL);
  writer |> @lib.write_string(self.platform_additions)
  }
  if self.windows_sessions is Some(v) {
    writer |> @lib.write_varint(106UL);
    writer |> @lib.write_message(v)
  }
}
pub impl ToJson for PeerInfo with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.username != Default::default() {
  json["username"] = ToJson::to_json(self.username)
  }
  if self.hostname != Default::default() {
  json["hostname"] = ToJson::to_json(self.hostname)
  }
  if self.platform != Default::default() {
  json["platform"] = ToJson::to_json(self.platform)
  }
  if self.displays != Default::default() {
  json["displays"] = ToJson::to_json(self.displays)
  }
  if self.current_display != Default::default() {
  json["currentDisplay"] = ToJson::to_json(self.current_display)
  }
  if self.sas_enabled != Default::default() {
  json["sasEnabled"] = ToJson::to_json(self.sas_enabled)
  }
  if self.version != Default::default() {
  json["version"] = ToJson::to_json(self.version)
  }
  match self.features {
      Some(v) => json["features"] = ToJson::to_json(v)
      _ => ()
    }
  match self.encoding {
      Some(v) => json["encoding"] = ToJson::to_json(v)
      _ => ()
    }
  match self.resolutions {
      Some(v) => json["resolutions"] = ToJson::to_json(v)
      _ => ()
    }
  if self.platform_additions != Default::default() {
  json["platformAdditions"] = ToJson::to_json(self.platform_additions)
  }
  match self.windows_sessions {
      Some(v) => json["windowsSessions"] = ToJson::to_json(v)
      _ => ()
    }
  Json::object(json)
}
pub impl @json.FromJson for PeerInfo with fn from_json(json: Json, path: @json.JsonPath) -> PeerInfo raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PeerInfo"))
  }
  let message : PeerInfo = Default::default()
  for key, value in obj {
    match (key, value) {
      ("username", value) => message.username = @json.from_json(value, path~)
      ("hostname", value) => message.hostname = @json.from_json(value, path~)
      ("platform", value) => message.platform = @json.from_json(value, path~)
      ("displays", Array(value)) => message.displays = value.map(v => 
@json.from_json(v, path~))
      ("currentDisplay", value) => message.current_display = @json.from_json(value, path~)
      ("sasEnabled", value) => message.sas_enabled = @json.from_json(value, path~)
      ("version", value) => message.version = @json.from_json(value, path~)
      ("features", value) => message.features = Some(@json.from_json(value, path~))
      ("encoding", value) => message.encoding = Some(@json.from_json(value, path~))
      ("resolutions", value) => message.resolutions = Some(@json.from_json(value, path~))
      ("platformAdditions", value) => message.platform_additions = @json.from_json(value, path~)
      ("windowsSessions", value) => message.windows_sessions = Some(@json.from_json(value, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PeerInfo with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PeerInfo with Eq::{not_equal}
pub extend PeerInfo with Debug::{to_repr}
pub extend PeerInfo with Default::{default}
pub extend PeerInfo with @lib.Sized::{size_of}
pub extend PeerInfo with @lib.Read::{read, read_with_limit}
pub extend PeerInfo with @lib.Write::{write}
pub extend PeerInfo with ToJson::{to_json}
pub extend PeerInfo with @json.FromJson::{from_json}
pub(all) struct WindowsSession {
  mut sid : UInt
  mut name : String
} derive(Eq, Debug)
pub impl @lib.Sized for WindowsSession with fn size_of(self) {
  let mut size = 0U
  if self.sid != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.sid))
  }
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.name))
  }
  size
}
pub impl Default for WindowsSession with fn default() -> WindowsSession {
  WindowsSession::{
    sid : Default::default(),
    name : Default::default(),
  }
}
#alias(new, deprecated)
pub fn WindowsSession::WindowsSession(sid : UInt, name : String) -> WindowsSession {
  WindowsSession::{
    sid,
    name,
  }
}
pub impl @lib.Read for WindowsSession with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> WindowsSession raise {
  let msg : WindowsSession = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.sid = reader |> @lib.read_uint32()
      (2, _) => msg.name = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for WindowsSession with fn write(self: WindowsSession, writer : &@lib.Writer) -> Unit raise {
  if self.sid != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_uint32(self.sid)
  }
  if self.name != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.name)
  }
}
pub impl ToJson for WindowsSession with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.sid != Default::default() {
  json["sid"] = ToJson::to_json(self.sid)
  }
  if self.name != Default::default() {
  json["name"] = ToJson::to_json(self.name)
  }
  Json::object(json)
}
pub impl @json.FromJson for WindowsSession with fn from_json(json: Json, path: @json.JsonPath) -> WindowsSession raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for WindowsSession"))
  }
  let message : WindowsSession = Default::default()
  for key, value in obj {
    match (key, value) {
      ("sid", value) => message.sid = @json.from_json(value, path~)
      ("name", value) => message.name = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend WindowsSession with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend WindowsSession with Eq::{not_equal}
pub extend WindowsSession with Debug::{to_repr}
pub extend WindowsSession with Default::{default}
pub extend WindowsSession with @lib.Sized::{size_of}
pub extend WindowsSession with @lib.Read::{read, read_with_limit}
pub extend WindowsSession with @lib.Write::{write}
pub extend WindowsSession with ToJson::{to_json}
pub extend WindowsSession with @json.FromJson::{from_json}
pub(all) struct LoginResponse {
  mut enable_trusted_devices : Bool
  mut trusted_device_v2_supported : Bool
  mut trusted_device_v2_token : Bytes
  mut union : LoginResponse_Union
} derive(Eq, Debug)
pub(all) enum LoginResponse_Union {
  Error(String)
  PeerInfo(PeerInfo)
  NotSet
} derive(Eq, Debug)
pub impl Default for LoginResponse_Union with fn default() -> LoginResponse_Union {
  NotSet
}
pub impl @json.FromJson for LoginResponse_Union with fn from_json(json: Json, path: @json.JsonPath) -> LoginResponse_Union raise {
  try { LoginResponse_Union::Error(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { LoginResponse_Union::PeerInfo(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
LoginResponse_Union::NotSet
}
pub impl ToJson for LoginResponse_Union with fn to_json(self : LoginResponse_Union) -> Json {
  match self {
    LoginResponse_Union::Error(v) => ToJson::to_json(v)
    LoginResponse_Union::PeerInfo(v) => ToJson::to_json(v)
    LoginResponse_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend LoginResponse_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend LoginResponse_Union with Eq::{not_equal}
pub extend LoginResponse_Union with Debug::{to_repr}
pub extend LoginResponse_Union with Default::{default}
pub extend LoginResponse_Union with ToJson::{to_json}
pub extend LoginResponse_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for LoginResponse with fn size_of(self) {
  let mut size = 0U
  if self.enable_trusted_devices != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.enable_trusted_devices))
  }
  if self.trusted_device_v2_supported != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.trusted_device_v2_supported))
  }
  if self.trusted_device_v2_token != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.trusted_device_v2_token))
  }
  match self.union {
    Error(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    PeerInfo(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for LoginResponse with fn default() -> LoginResponse {
  LoginResponse::{
    enable_trusted_devices : Default::default(),
    trusted_device_v2_supported : Default::default(),
    trusted_device_v2_token : Default::default(),
    union : LoginResponse_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn LoginResponse::LoginResponse(enable_trusted_devices : Bool, trusted_device_v2_supported : Bool, trusted_device_v2_token : Bytes, union?: LoginResponse_Union = LoginResponse_Union::NotSet) -> LoginResponse {
  LoginResponse::{
    enable_trusted_devices,
    trusted_device_v2_supported,
    trusted_device_v2_token,
    union,
  }
}
pub impl @lib.Read for LoginResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> LoginResponse raise {
  let msg : LoginResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, _) => msg.enable_trusted_devices = reader |> @lib.read_bool()
      (4, _) => msg.trusted_device_v2_supported = reader |> @lib.read_bool()
      (5, _) => msg.trusted_device_v2_token = reader |> @lib.read_bytes()
      (1, _) => msg.union = reader |> @lib.read_string() |> LoginResponse_Union::Error
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PeerInfo) |> LoginResponse_Union::PeerInfo
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for LoginResponse with fn write(self: LoginResponse, writer : &@lib.Writer) -> Unit raise {
  if self.enable_trusted_devices != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.enable_trusted_devices)
  }
  if self.trusted_device_v2_supported != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_bool(self.trusted_device_v2_supported)
  }
  if self.trusted_device_v2_token != Default::default() {
  writer |> @lib.write_varint(42UL);
  writer |> @lib.write_bytes(self.trusted_device_v2_token)
  }
  match self.union {
    LoginResponse_Union::Error(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_string(v)
     }
    LoginResponse_Union::PeerInfo(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    LoginResponse_Union::NotSet => ()
  }
}
pub impl ToJson for LoginResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.enable_trusted_devices != Default::default() {
  json["enableTrustedDevices"] = ToJson::to_json(self.enable_trusted_devices)
  }
  if self.trusted_device_v2_supported != Default::default() {
  json["trustedDeviceV2Supported"] = ToJson::to_json(self.trusted_device_v2_supported)
  }
  if self.trusted_device_v2_token != Default::default() {
  json["trustedDeviceV2Token"] = Json(@lib.base64_encode(self.trusted_device_v2_token))
  }
  match self.union {
    NotSet => ()
    Error(v) => json["error"] = ToJson::to_json(v)
    PeerInfo(v) => json["peerInfo"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for LoginResponse with fn from_json(json: Json, path: @json.JsonPath) -> LoginResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for LoginResponse"))
  }
  let message : LoginResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("enableTrustedDevices", value) => message.enable_trusted_devices = @json.from_json(value, path~)
      ("trustedDeviceV2Supported", value) => message.trusted_device_v2_supported = @json.from_json(value, path~)
      ("trustedDeviceV2Token", String(value)) => message.trusted_device_v2_token = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("error", value) => message.union = @json.from_json(value, path~)
      ("peerInfo", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend LoginResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend LoginResponse with Eq::{not_equal}
pub extend LoginResponse with Debug::{to_repr}
pub extend LoginResponse with Default::{default}
pub extend LoginResponse with @lib.Sized::{size_of}
pub extend LoginResponse with @lib.Read::{read, read_with_limit}
pub extend LoginResponse with @lib.Write::{write}
pub extend LoginResponse with ToJson::{to_json}
pub extend LoginResponse with @json.FromJson::{from_json}
pub(all) struct TouchScaleUpdate {
  mut scale : Int
} derive(Eq, Debug)
pub impl @lib.Sized for TouchScaleUpdate with fn size_of(self) {
  let mut size = 0U
  if self.scale != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.scale))
  }
  size
}
pub impl Default for TouchScaleUpdate with fn default() -> TouchScaleUpdate {
  TouchScaleUpdate::{
    scale : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TouchScaleUpdate::TouchScaleUpdate(scale : Int) -> TouchScaleUpdate {
  TouchScaleUpdate::{
    scale,
  }
}
pub impl @lib.Read for TouchScaleUpdate with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TouchScaleUpdate raise {
  let msg : TouchScaleUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.scale = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TouchScaleUpdate with fn write(self: TouchScaleUpdate, writer : &@lib.Writer) -> Unit raise {
  if self.scale != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.scale)
  }
}
pub impl ToJson for TouchScaleUpdate with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.scale != Default::default() {
  json["scale"] = ToJson::to_json(self.scale)
  }
  Json::object(json)
}
pub impl @json.FromJson for TouchScaleUpdate with fn from_json(json: Json, path: @json.JsonPath) -> TouchScaleUpdate raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TouchScaleUpdate"))
  }
  let message : TouchScaleUpdate = Default::default()
  for key, value in obj {
    match (key, value) {
      ("scale", value) => message.scale = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TouchScaleUpdate with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchScaleUpdate with Eq::{not_equal}
pub extend TouchScaleUpdate with Debug::{to_repr}
pub extend TouchScaleUpdate with Default::{default}
pub extend TouchScaleUpdate with @lib.Sized::{size_of}
pub extend TouchScaleUpdate with @lib.Read::{read, read_with_limit}
pub extend TouchScaleUpdate with @lib.Write::{write}
pub extend TouchScaleUpdate with ToJson::{to_json}
pub extend TouchScaleUpdate with @json.FromJson::{from_json}
pub(all) struct TouchPanStart {
  mut x : Int
  mut y : Int
} derive(Eq, Debug)
pub impl @lib.Sized for TouchPanStart with fn size_of(self) {
  let mut size = 0U
  if self.x != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.x))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.y))
  }
  size
}
pub impl Default for TouchPanStart with fn default() -> TouchPanStart {
  TouchPanStart::{
    x : Default::default(),
    y : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TouchPanStart::TouchPanStart(x : Int, y : Int) -> TouchPanStart {
  TouchPanStart::{
    x,
    y,
  }
}
pub impl @lib.Read for TouchPanStart with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TouchPanStart raise {
  let msg : TouchPanStart = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.x = reader |> @lib.read_int32()
      (2, _) => msg.y = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TouchPanStart with fn write(self: TouchPanStart, writer : &@lib.Writer) -> Unit raise {
  if self.x != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.y)
  }
}
pub impl ToJson for TouchPanStart with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  Json::object(json)
}
pub impl @json.FromJson for TouchPanStart with fn from_json(json: Json, path: @json.JsonPath) -> TouchPanStart raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TouchPanStart"))
  }
  let message : TouchPanStart = Default::default()
  for key, value in obj {
    match (key, value) {
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TouchPanStart with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchPanStart with Eq::{not_equal}
pub extend TouchPanStart with Debug::{to_repr}
pub extend TouchPanStart with Default::{default}
pub extend TouchPanStart with @lib.Sized::{size_of}
pub extend TouchPanStart with @lib.Read::{read, read_with_limit}
pub extend TouchPanStart with @lib.Write::{write}
pub extend TouchPanStart with ToJson::{to_json}
pub extend TouchPanStart with @json.FromJson::{from_json}
pub(all) struct TouchPanUpdate {
  mut x : Int
  mut y : Int
} derive(Eq, Debug)
pub impl @lib.Sized for TouchPanUpdate with fn size_of(self) {
  let mut size = 0U
  if self.x != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.x))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.y))
  }
  size
}
pub impl Default for TouchPanUpdate with fn default() -> TouchPanUpdate {
  TouchPanUpdate::{
    x : Default::default(),
    y : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TouchPanUpdate::TouchPanUpdate(x : Int, y : Int) -> TouchPanUpdate {
  TouchPanUpdate::{
    x,
    y,
  }
}
pub impl @lib.Read for TouchPanUpdate with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TouchPanUpdate raise {
  let msg : TouchPanUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.x = reader |> @lib.read_int32()
      (2, _) => msg.y = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TouchPanUpdate with fn write(self: TouchPanUpdate, writer : &@lib.Writer) -> Unit raise {
  if self.x != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.y)
  }
}
pub impl ToJson for TouchPanUpdate with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  Json::object(json)
}
pub impl @json.FromJson for TouchPanUpdate with fn from_json(json: Json, path: @json.JsonPath) -> TouchPanUpdate raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TouchPanUpdate"))
  }
  let message : TouchPanUpdate = Default::default()
  for key, value in obj {
    match (key, value) {
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TouchPanUpdate with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchPanUpdate with Eq::{not_equal}
pub extend TouchPanUpdate with Debug::{to_repr}
pub extend TouchPanUpdate with Default::{default}
pub extend TouchPanUpdate with @lib.Sized::{size_of}
pub extend TouchPanUpdate with @lib.Read::{read, read_with_limit}
pub extend TouchPanUpdate with @lib.Write::{write}
pub extend TouchPanUpdate with ToJson::{to_json}
pub extend TouchPanUpdate with @json.FromJson::{from_json}
pub(all) struct TouchPanEnd {
  mut x : Int
  mut y : Int
} derive(Eq, Debug)
pub impl @lib.Sized for TouchPanEnd with fn size_of(self) {
  let mut size = 0U
  if self.x != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.x))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.y))
  }
  size
}
pub impl Default for TouchPanEnd with fn default() -> TouchPanEnd {
  TouchPanEnd::{
    x : Default::default(),
    y : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TouchPanEnd::TouchPanEnd(x : Int, y : Int) -> TouchPanEnd {
  TouchPanEnd::{
    x,
    y,
  }
}
pub impl @lib.Read for TouchPanEnd with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TouchPanEnd raise {
  let msg : TouchPanEnd = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.x = reader |> @lib.read_int32()
      (2, _) => msg.y = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TouchPanEnd with fn write(self: TouchPanEnd, writer : &@lib.Writer) -> Unit raise {
  if self.x != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.y)
  }
}
pub impl ToJson for TouchPanEnd with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  Json::object(json)
}
pub impl @json.FromJson for TouchPanEnd with fn from_json(json: Json, path: @json.JsonPath) -> TouchPanEnd raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TouchPanEnd"))
  }
  let message : TouchPanEnd = Default::default()
  for key, value in obj {
    match (key, value) {
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TouchPanEnd with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchPanEnd with Eq::{not_equal}
pub extend TouchPanEnd with Debug::{to_repr}
pub extend TouchPanEnd with Default::{default}
pub extend TouchPanEnd with @lib.Sized::{size_of}
pub extend TouchPanEnd with @lib.Read::{read, read_with_limit}
pub extend TouchPanEnd with @lib.Write::{write}
pub extend TouchPanEnd with ToJson::{to_json}
pub extend TouchPanEnd with @json.FromJson::{from_json}
pub(all) struct TouchEvent {
  mut union : TouchEvent_Union
} derive(Eq, Debug)
pub(all) enum TouchEvent_Union {
  ScaleUpdate(TouchScaleUpdate)
  PanStart(TouchPanStart)
  PanUpdate(TouchPanUpdate)
  PanEnd(TouchPanEnd)
  NotSet
} derive(Eq, Debug)
pub impl Default for TouchEvent_Union with fn default() -> TouchEvent_Union {
  NotSet
}
pub impl @json.FromJson for TouchEvent_Union with fn from_json(json: Json, path: @json.JsonPath) -> TouchEvent_Union raise {
  try { TouchEvent_Union::ScaleUpdate(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TouchEvent_Union::PanStart(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TouchEvent_Union::PanUpdate(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TouchEvent_Union::PanEnd(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
TouchEvent_Union::NotSet
}
pub impl ToJson for TouchEvent_Union with fn to_json(self : TouchEvent_Union) -> Json {
  match self {
    TouchEvent_Union::ScaleUpdate(v) => ToJson::to_json(v)
    TouchEvent_Union::PanStart(v) => ToJson::to_json(v)
    TouchEvent_Union::PanUpdate(v) => ToJson::to_json(v)
    TouchEvent_Union::PanEnd(v) => ToJson::to_json(v)
    TouchEvent_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend TouchEvent_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchEvent_Union with Eq::{not_equal}
pub extend TouchEvent_Union with Debug::{to_repr}
pub extend TouchEvent_Union with Default::{default}
pub extend TouchEvent_Union with ToJson::{to_json}
pub extend TouchEvent_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for TouchEvent with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ScaleUpdate(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    PanStart(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    PanUpdate(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    PanEnd(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for TouchEvent with fn default() -> TouchEvent {
  TouchEvent::{
    union : TouchEvent_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn TouchEvent::TouchEvent(union?: TouchEvent_Union = TouchEvent_Union::NotSet) -> TouchEvent {
  TouchEvent::{
    union,
  }
}
pub impl @lib.Read for TouchEvent with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TouchEvent raise {
  let msg : TouchEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TouchScaleUpdate) |> TouchEvent_Union::ScaleUpdate
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TouchPanStart) |> TouchEvent_Union::PanStart
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TouchPanUpdate) |> TouchEvent_Union::PanUpdate
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TouchPanEnd) |> TouchEvent_Union::PanEnd
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TouchEvent with fn write(self: TouchEvent, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    TouchEvent_Union::ScaleUpdate(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    TouchEvent_Union::PanStart(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    TouchEvent_Union::PanUpdate(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    TouchEvent_Union::PanEnd(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    TouchEvent_Union::NotSet => ()
  }
}
pub impl ToJson for TouchEvent with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    ScaleUpdate(v) => json["scaleUpdate"] = ToJson::to_json(v)
    PanStart(v) => json["panStart"] = ToJson::to_json(v)
    PanUpdate(v) => json["panUpdate"] = ToJson::to_json(v)
    PanEnd(v) => json["panEnd"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for TouchEvent with fn from_json(json: Json, path: @json.JsonPath) -> TouchEvent raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TouchEvent"))
  }
  let message : TouchEvent = Default::default()
  for key, value in obj {
    match (key, value) {
      ("scaleUpdate", value) => message.union = @json.from_json(value, path~)
      ("panStart", value) => message.union = @json.from_json(value, path~)
      ("panUpdate", value) => message.union = @json.from_json(value, path~)
      ("panEnd", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TouchEvent with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TouchEvent with Eq::{not_equal}
pub extend TouchEvent with Debug::{to_repr}
pub extend TouchEvent with Default::{default}
pub extend TouchEvent with @lib.Sized::{size_of}
pub extend TouchEvent with @lib.Read::{read, read_with_limit}
pub extend TouchEvent with @lib.Write::{write}
pub extend TouchEvent with ToJson::{to_json}
pub extend TouchEvent with @json.FromJson::{from_json}
pub(all) struct PointerDeviceEvent {
  mut modifiers : Array[ControlKey]
  mut union : PointerDeviceEvent_Union
} derive(Eq, Debug)
pub(all) enum PointerDeviceEvent_Union {
  TouchEvent(TouchEvent)
  NotSet
} derive(Eq, Debug)
pub impl Default for PointerDeviceEvent_Union with fn default() -> PointerDeviceEvent_Union {
  NotSet
}
pub impl @json.FromJson for PointerDeviceEvent_Union with fn from_json(json: Json, path: @json.JsonPath) -> PointerDeviceEvent_Union raise {
  try { PointerDeviceEvent_Union::TouchEvent(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
PointerDeviceEvent_Union::NotSet
}
pub impl ToJson for PointerDeviceEvent_Union with fn to_json(self : PointerDeviceEvent_Union) -> Json {
  match self {
    PointerDeviceEvent_Union::TouchEvent(v) => ToJson::to_json(v)
    PointerDeviceEvent_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend PointerDeviceEvent_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PointerDeviceEvent_Union with Eq::{not_equal}
pub extend PointerDeviceEvent_Union with Debug::{to_repr}
pub extend PointerDeviceEvent_Union with Default::{default}
pub extend PointerDeviceEvent_Union with ToJson::{to_json}
pub extend PointerDeviceEvent_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for PointerDeviceEvent with fn size_of(self) {
  let mut size = 0U
  if !self.modifiers.is_empty() {
    size += @lib.size_of_length_delimited_field(2U, self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  match self.union {
    TouchEvent(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for PointerDeviceEvent with fn default() -> PointerDeviceEvent {
  PointerDeviceEvent::{
    modifiers : [],
    union : PointerDeviceEvent_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn PointerDeviceEvent::PointerDeviceEvent(modifiers : Array[ControlKey], union?: PointerDeviceEvent_Union = PointerDeviceEvent_Union::NotSet) -> PointerDeviceEvent {
  PointerDeviceEvent::{
    modifiers,
    union,
  }
}
pub impl @lib.Read for PointerDeviceEvent with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PointerDeviceEvent raise {
  let msg : PointerDeviceEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { let packed = reader |> @lib.read_packed(@lib.read_enum, None); for item in packed { msg.modifiers.push(ControlKey::from_enum(item)) } }
      (2, @lib.WIRE_TYPE_VARINT) => msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TouchEvent) |> PointerDeviceEvent_Union::TouchEvent
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PointerDeviceEvent with fn write(self: PointerDeviceEvent, writer : &@lib.Writer) -> Unit raise {
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(18UL)
    let size = self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.modifiers {
        writer |> @lib.write_enum(item.to_enum())
    }
  }
  match self.union {
    PointerDeviceEvent_Union::TouchEvent(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    PointerDeviceEvent_Union::NotSet => ()
  }
}
pub impl ToJson for PointerDeviceEvent with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.modifiers != Default::default() {
  json["modifiers"] = ToJson::to_json(self.modifiers)
  }
  match self.union {
    NotSet => ()
    TouchEvent(v) => json["touchEvent"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for PointerDeviceEvent with fn from_json(json: Json, path: @json.JsonPath) -> PointerDeviceEvent raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PointerDeviceEvent"))
  }
  let message : PointerDeviceEvent = Default::default()
  for key, value in obj {
    match (key, value) {
      ("modifiers", Array(value)) => message.modifiers = value.map(v => 
@json.from_json(v, path~))
      ("touchEvent", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PointerDeviceEvent with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PointerDeviceEvent with Eq::{not_equal}
pub extend PointerDeviceEvent with Debug::{to_repr}
pub extend PointerDeviceEvent with Default::{default}
pub extend PointerDeviceEvent with @lib.Sized::{size_of}
pub extend PointerDeviceEvent with @lib.Read::{read, read_with_limit}
pub extend PointerDeviceEvent with @lib.Write::{write}
pub extend PointerDeviceEvent with ToJson::{to_json}
pub extend PointerDeviceEvent with @json.FromJson::{from_json}
pub(all) struct MouseEvent {
  mut mask : Int
  mut x : Int
  mut y : Int
  mut modifiers : Array[ControlKey]
} derive(Eq, Debug)
pub impl @lib.Sized for MouseEvent with fn size_of(self) {
  let mut size = 0U
  if self.mask != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.mask))
  }
  if self.x != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.x)))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(@lib.SInt(self.y)))
  }
  if !self.modifiers.is_empty() {
    size += @lib.size_of_length_delimited_field(4U, self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  size
}
pub impl Default for MouseEvent with fn default() -> MouseEvent {
  MouseEvent::{
    mask : Default::default(),
    x : Default::default(),
    y : Default::default(),
    modifiers : [],
  }
}
#alias(new, deprecated)
pub fn MouseEvent::MouseEvent(mask : Int, x : Int, y : Int, modifiers : Array[ControlKey]) -> MouseEvent {
  MouseEvent::{
    mask,
    x,
    y,
    modifiers,
  }
}
pub impl @lib.Read for MouseEvent with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> MouseEvent raise {
  let msg : MouseEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.mask = reader |> @lib.read_int32()
      (2, _) => msg.x = (reader |> @lib.read_sint32()).0
      (3, _) => msg.y = (reader |> @lib.read_sint32()).0
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { let packed = reader |> @lib.read_packed(@lib.read_enum, None); for item in packed { msg.modifiers.push(ControlKey::from_enum(item)) } }
      (4, @lib.WIRE_TYPE_VARINT) => msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for MouseEvent with fn write(self: MouseEvent, writer : &@lib.Writer) -> Unit raise {
  if self.mask != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.mask)
  }
  if self.x != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_sint32(self.y)
  }
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(34UL)
    let size = self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.modifiers {
        writer |> @lib.write_enum(item.to_enum())
    }
  }
}
pub impl ToJson for MouseEvent with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.mask != Default::default() {
  json["mask"] = ToJson::to_json(self.mask)
  }
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  if self.modifiers != Default::default() {
  json["modifiers"] = ToJson::to_json(self.modifiers)
  }
  Json::object(json)
}
pub impl @json.FromJson for MouseEvent with fn from_json(json: Json, path: @json.JsonPath) -> MouseEvent raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for MouseEvent"))
  }
  let message : MouseEvent = Default::default()
  for key, value in obj {
    match (key, value) {
      ("mask", value) => message.mask = @json.from_json(value, path~)
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      ("modifiers", Array(value)) => message.modifiers = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend MouseEvent with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend MouseEvent with Eq::{not_equal}
pub extend MouseEvent with Debug::{to_repr}
pub extend MouseEvent with Default::{default}
pub extend MouseEvent with @lib.Sized::{size_of}
pub extend MouseEvent with @lib.Read::{read, read_with_limit}
pub extend MouseEvent with @lib.Write::{write}
pub extend MouseEvent with ToJson::{to_json}
pub extend MouseEvent with @json.FromJson::{from_json}
pub(all) struct KeyEvent {
  mut down : Bool
  mut press : Bool
  mut modifiers : Array[ControlKey]
  mut mode : KeyboardMode 
  mut union : KeyEvent_Union
} derive(Eq, Debug)
pub(all) enum KeyEvent_Union {
  ControlKey(ControlKey)
  Chr(UInt)
  Unicode(UInt)
  Seq(String)
  Win2WinHotkey(UInt)
  NotSet
} derive(Eq, Debug)
pub impl Default for KeyEvent_Union with fn default() -> KeyEvent_Union {
  NotSet
}
pub impl @json.FromJson for KeyEvent_Union with fn from_json(json: Json, path: @json.JsonPath) -> KeyEvent_Union raise {
  try { KeyEvent_Union::ControlKey(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { KeyEvent_Union::Chr(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { KeyEvent_Union::Unicode(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { KeyEvent_Union::Seq(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { KeyEvent_Union::Win2WinHotkey(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
KeyEvent_Union::NotSet
}
pub impl ToJson for KeyEvent_Union with fn to_json(self : KeyEvent_Union) -> Json {
  match self {
    KeyEvent_Union::ControlKey(v) => ToJson::to_json(v)
    KeyEvent_Union::Chr(v) => ToJson::to_json(v)
    KeyEvent_Union::Unicode(v) => ToJson::to_json(v)
    KeyEvent_Union::Seq(v) => ToJson::to_json(v)
    KeyEvent_Union::Win2WinHotkey(v) => ToJson::to_json(v)
    KeyEvent_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend KeyEvent_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend KeyEvent_Union with Eq::{not_equal}
pub extend KeyEvent_Union with Debug::{to_repr}
pub extend KeyEvent_Union with Default::{default}
pub extend KeyEvent_Union with ToJson::{to_json}
pub extend KeyEvent_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for KeyEvent with fn size_of(self) {
  let mut size = 0U
  if self.down != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.down))
  }
  if self.press != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.press))
  }
  if !self.modifiers.is_empty() {
    size += @lib.size_of_length_delimited_field(8U, self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  if self.mode != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.mode))
  }
  match self.union {
    ControlKey(v) => { size += @lib.size_of_field(3U, @lib.size_of(v)) }
    Chr(v) => { size += @lib.size_of_field(4U, @lib.size_of(v)) }
    Unicode(v) => { size += @lib.size_of_field(5U, @lib.size_of(v)) }
    Seq(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    Win2WinHotkey(v) => { size += @lib.size_of_field(7U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for KeyEvent with fn default() -> KeyEvent {
  KeyEvent::{
    down : Default::default(),
    press : Default::default(),
    modifiers : [],
    mode : Default::default(),
    union : KeyEvent_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn KeyEvent::KeyEvent(down : Bool, press : Bool, modifiers : Array[ControlKey], mode : KeyboardMode, union?: KeyEvent_Union = KeyEvent_Union::NotSet) -> KeyEvent {
  KeyEvent::{
    down,
    press,
    modifiers,
    mode,
    union,
  }
}
pub impl @lib.Read for KeyEvent with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> KeyEvent raise {
  let msg : KeyEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.down = reader |> @lib.read_bool()
      (2, _) => msg.press = reader |> @lib.read_bool()
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { let packed = reader |> @lib.read_packed(@lib.read_enum, None); for item in packed { msg.modifiers.push(ControlKey::from_enum(item)) } }
      (8, @lib.WIRE_TYPE_VARINT) => msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      (9, _) => msg.mode = reader |> @lib.read_enum() |> KeyboardMode::from_enum
      (3, _) => msg.union = reader |> @lib.read_enum() |> ControlKey::from_enum |> KeyEvent_Union::ControlKey
      (4, _) => msg.union = reader |> @lib.read_uint32() |> KeyEvent_Union::Chr
      (5, _) => msg.union = reader |> @lib.read_uint32() |> KeyEvent_Union::Unicode
      (6, _) => msg.union = reader |> @lib.read_string() |> KeyEvent_Union::Seq
      (7, _) => msg.union = reader |> @lib.read_uint32() |> KeyEvent_Union::Win2WinHotkey
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for KeyEvent with fn write(self: KeyEvent, writer : &@lib.Writer) -> Unit raise {
  if self.down != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.down)
  }
  if self.press != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.press)
  }
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(66UL)
    let size = self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.modifiers {
        writer |> @lib.write_enum(item.to_enum())
    }
  }
  if self.mode != Default::default() {
  writer |> @lib.write_varint(72UL);
  writer |> @lib.write_enum(self.mode.to_enum())
  }
  match self.union {
    KeyEvent_Union::ControlKey(v) => {
      writer |> @lib.write_varint(24UL)
      writer |> @lib.write_enum(v.to_enum())
     }
    KeyEvent_Union::Chr(v) => {
      writer |> @lib.write_varint(32UL)
      writer |> @lib.write_uint32(v)
     }
    KeyEvent_Union::Unicode(v) => {
      writer |> @lib.write_varint(40UL)
      writer |> @lib.write_uint32(v)
     }
    KeyEvent_Union::Seq(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_string(v)
     }
    KeyEvent_Union::Win2WinHotkey(v) => {
      writer |> @lib.write_varint(56UL)
      writer |> @lib.write_uint32(v)
     }
    KeyEvent_Union::NotSet => ()
  }
}
pub impl ToJson for KeyEvent with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.down != Default::default() {
  json["down"] = ToJson::to_json(self.down)
  }
  if self.press != Default::default() {
  json["press"] = ToJson::to_json(self.press)
  }
  if self.modifiers != Default::default() {
  json["modifiers"] = ToJson::to_json(self.modifiers)
  }
  if self.mode != Default::default() {
  json["mode"] = ToJson::to_json(self.mode)
  }
  match self.union {
    NotSet => ()
    ControlKey(v) => json["controlKey"] = ToJson::to_json(v)
    Chr(v) => json["chr"] = ToJson::to_json(v)
    Unicode(v) => json["unicode"] = ToJson::to_json(v)
    Seq(v) => json["seq"] = ToJson::to_json(v)
    Win2WinHotkey(v) => json["win2winHotkey"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for KeyEvent with fn from_json(json: Json, path: @json.JsonPath) -> KeyEvent raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for KeyEvent"))
  }
  let message : KeyEvent = Default::default()
  for key, value in obj {
    match (key, value) {
      ("down", value) => message.down = @json.from_json(value, path~)
      ("press", value) => message.press = @json.from_json(value, path~)
      ("modifiers", Array(value)) => message.modifiers = value.map(v => 
@json.from_json(v, path~))
      ("mode", value) => message.mode = @json.from_json(value, path~)
      ("controlKey", value) => message.union = @json.from_json(value, path~)
      ("chr", value) => message.union = @json.from_json(value, path~)
      ("unicode", value) => message.union = @json.from_json(value, path~)
      ("seq", value) => message.union = @json.from_json(value, path~)
      ("win2winHotkey", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend KeyEvent with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend KeyEvent with Eq::{not_equal}
pub extend KeyEvent with Debug::{to_repr}
pub extend KeyEvent with Default::{default}
pub extend KeyEvent with @lib.Sized::{size_of}
pub extend KeyEvent with @lib.Read::{read, read_with_limit}
pub extend KeyEvent with @lib.Write::{write}
pub extend KeyEvent with ToJson::{to_json}
pub extend KeyEvent with @json.FromJson::{from_json}
pub(all) struct CursorData {
  mut id : UInt64
  mut hotx : Int
  mut hoty : Int
  mut width : Int
  mut height : Int
  mut colors : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for CursorData with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.hotx != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.hotx)))
  }
  if self.hoty != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(@lib.SInt(self.hoty)))
  }
  if self.width != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.width))
  }
  if self.height != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.height))
  }
  if self.colors != Default::default() {
    size += @lib.size_of_length_delimited_field(6U, @lib.size_of(self.colors))
  }
  size
}
pub impl Default for CursorData with fn default() -> CursorData {
  CursorData::{
    id : Default::default(),
    hotx : Default::default(),
    hoty : Default::default(),
    width : Default::default(),
    height : Default::default(),
    colors : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CursorData::CursorData(id : UInt64, hotx : Int, hoty : Int, width : Int, height : Int, colors : Bytes) -> CursorData {
  CursorData::{
    id,
    hotx,
    hoty,
    width,
    height,
    colors,
  }
}
pub impl @lib.Read for CursorData with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CursorData raise {
  let msg : CursorData = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_uint64()
      (2, _) => msg.hotx = (reader |> @lib.read_sint32()).0
      (3, _) => msg.hoty = (reader |> @lib.read_sint32()).0
      (4, _) => msg.width = reader |> @lib.read_int32()
      (5, _) => msg.height = reader |> @lib.read_int32()
      (6, _) => msg.colors = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CursorData with fn write(self: CursorData, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_uint64(self.id)
  }
  if self.hotx != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.hotx)
  }
  if self.hoty != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_sint32(self.hoty)
  }
  if self.width != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_int32(self.height)
  }
  if self.colors != Default::default() {
  writer |> @lib.write_varint(50UL);
  writer |> @lib.write_bytes(self.colors)
  }
}
pub impl ToJson for CursorData with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.hotx != Default::default() {
  json["hotx"] = ToJson::to_json(self.hotx)
  }
  if self.hoty != Default::default() {
  json["hoty"] = ToJson::to_json(self.hoty)
  }
  if self.width != Default::default() {
  json["width"] = ToJson::to_json(self.width)
  }
  if self.height != Default::default() {
  json["height"] = ToJson::to_json(self.height)
  }
  if self.colors != Default::default() {
  json["colors"] = Json(@lib.base64_encode(self.colors))
  }
  Json::object(json)
}
pub impl @json.FromJson for CursorData with fn from_json(json: Json, path: @json.JsonPath) -> CursorData raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CursorData"))
  }
  let message : CursorData = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("hotx", value) => message.hotx = @json.from_json(value, path~)
      ("hoty", value) => message.hoty = @json.from_json(value, path~)
      ("width", value) => message.width = @json.from_json(value, path~)
      ("height", value) => message.height = @json.from_json(value, path~)
      ("colors", String(value)) => message.colors = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CursorData with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CursorData with Eq::{not_equal}
pub extend CursorData with Debug::{to_repr}
pub extend CursorData with Default::{default}
pub extend CursorData with @lib.Sized::{size_of}
pub extend CursorData with @lib.Read::{read, read_with_limit}
pub extend CursorData with @lib.Write::{write}
pub extend CursorData with ToJson::{to_json}
pub extend CursorData with @json.FromJson::{from_json}
pub(all) struct CursorPosition {
  mut x : Int
  mut y : Int
} derive(Eq, Debug)
pub impl @lib.Sized for CursorPosition with fn size_of(self) {
  let mut size = 0U
  if self.x != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(@lib.SInt(self.x)))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.y)))
  }
  size
}
pub impl Default for CursorPosition with fn default() -> CursorPosition {
  CursorPosition::{
    x : Default::default(),
    y : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CursorPosition::CursorPosition(x : Int, y : Int) -> CursorPosition {
  CursorPosition::{
    x,
    y,
  }
}
pub impl @lib.Read for CursorPosition with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CursorPosition raise {
  let msg : CursorPosition = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.x = (reader |> @lib.read_sint32()).0
      (2, _) => msg.y = (reader |> @lib.read_sint32()).0
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CursorPosition with fn write(self: CursorPosition, writer : &@lib.Writer) -> Unit raise {
  if self.x != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.y)
  }
}
pub impl ToJson for CursorPosition with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  Json::object(json)
}
pub impl @json.FromJson for CursorPosition with fn from_json(json: Json, path: @json.JsonPath) -> CursorPosition raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CursorPosition"))
  }
  let message : CursorPosition = Default::default()
  for key, value in obj {
    match (key, value) {
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CursorPosition with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CursorPosition with Eq::{not_equal}
pub extend CursorPosition with Debug::{to_repr}
pub extend CursorPosition with Default::{default}
pub extend CursorPosition with @lib.Sized::{size_of}
pub extend CursorPosition with @lib.Read::{read, read_with_limit}
pub extend CursorPosition with @lib.Write::{write}
pub extend CursorPosition with ToJson::{to_json}
pub extend CursorPosition with @json.FromJson::{from_json}
pub(all) struct Hash {
  mut salt : String
  mut challenge : String
} derive(Eq, Debug)
pub impl @lib.Sized for Hash with fn size_of(self) {
  let mut size = 0U
  if self.salt != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.salt))
  }
  if self.challenge != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.challenge))
  }
  size
}
pub impl Default for Hash with fn default() -> Hash {
  Hash::{
    salt : Default::default(),
    challenge : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Hash::Hash(salt : String, challenge : String) -> Hash {
  Hash::{
    salt,
    challenge,
  }
}
pub impl @lib.Read for Hash with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Hash raise {
  let msg : Hash = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.salt = reader |> @lib.read_string()
      (2, _) => msg.challenge = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Hash with fn write(self: Hash, writer : &@lib.Writer) -> Unit raise {
  if self.salt != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.salt)
  }
  if self.challenge != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.challenge)
  }
}
pub impl ToJson for Hash with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.salt != Default::default() {
  json["salt"] = ToJson::to_json(self.salt)
  }
  if self.challenge != Default::default() {
  json["challenge"] = ToJson::to_json(self.challenge)
  }
  Json::object(json)
}
pub impl @json.FromJson for Hash with fn from_json(json: Json, path: @json.JsonPath) -> Hash raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Hash"))
  }
  let message : Hash = Default::default()
  for key, value in obj {
    match (key, value) {
      ("salt", value) => message.salt = @json.from_json(value, path~)
      ("challenge", value) => message.challenge = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Hash with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Hash with Eq::{not_equal}
pub extend Hash with Debug::{to_repr}
pub extend Hash with Default::{default}
pub extend Hash with @lib.Sized::{size_of}
pub extend Hash with @lib.Read::{read, read_with_limit}
pub extend Hash with @lib.Write::{write}
pub extend Hash with ToJson::{to_json}
pub extend Hash with @json.FromJson::{from_json}
pub(all) struct Clipboard {
  mut compress : Bool
  mut content : Bytes
  mut width : Int
  mut height : Int
  mut format : ClipboardFormat 
  mut special_name : String
} derive(Eq, Debug)
pub impl @lib.Sized for Clipboard with fn size_of(self) {
  let mut size = 0U
  if self.compress != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.compress))
  }
  if self.content != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.content))
  }
  if self.width != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.width))
  }
  if self.height != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.height))
  }
  if self.format != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.format))
  }
  if self.special_name != Default::default() {
    size += @lib.size_of_length_delimited_field(6U, @lib.size_of(self.special_name))
  }
  size
}
pub impl Default for Clipboard with fn default() -> Clipboard {
  Clipboard::{
    compress : Default::default(),
    content : Default::default(),
    width : Default::default(),
    height : Default::default(),
    format : Default::default(),
    special_name : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Clipboard::Clipboard(compress : Bool, content : Bytes, width : Int, height : Int, format : ClipboardFormat, special_name : String) -> Clipboard {
  Clipboard::{
    compress,
    content,
    width,
    height,
    format,
    special_name,
  }
}
pub impl @lib.Read for Clipboard with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Clipboard raise {
  let msg : Clipboard = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.compress = reader |> @lib.read_bool()
      (2, _) => msg.content = reader |> @lib.read_bytes()
      (3, _) => msg.width = reader |> @lib.read_int32()
      (4, _) => msg.height = reader |> @lib.read_int32()
      (5, _) => msg.format = reader |> @lib.read_enum() |> ClipboardFormat::from_enum
      (6, _) => msg.special_name = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Clipboard with fn write(self: Clipboard, writer : &@lib.Writer) -> Unit raise {
  if self.compress != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.compress)
  }
  if self.content != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.content)
  }
  if self.width != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.height)
  }
  if self.format != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_enum(self.format.to_enum())
  }
  if self.special_name != Default::default() {
  writer |> @lib.write_varint(50UL);
  writer |> @lib.write_string(self.special_name)
  }
}
pub impl ToJson for Clipboard with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.compress != Default::default() {
  json["compress"] = ToJson::to_json(self.compress)
  }
  if self.content != Default::default() {
  json["content"] = Json(@lib.base64_encode(self.content))
  }
  if self.width != Default::default() {
  json["width"] = ToJson::to_json(self.width)
  }
  if self.height != Default::default() {
  json["height"] = ToJson::to_json(self.height)
  }
  if self.format != Default::default() {
  json["format"] = ToJson::to_json(self.format)
  }
  if self.special_name != Default::default() {
  json["specialName"] = ToJson::to_json(self.special_name)
  }
  Json::object(json)
}
pub impl @json.FromJson for Clipboard with fn from_json(json: Json, path: @json.JsonPath) -> Clipboard raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Clipboard"))
  }
  let message : Clipboard = Default::default()
  for key, value in obj {
    match (key, value) {
      ("compress", value) => message.compress = @json.from_json(value, path~)
      ("content", String(value)) => message.content = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("width", value) => message.width = @json.from_json(value, path~)
      ("height", value) => message.height = @json.from_json(value, path~)
      ("format", value) => message.format = @json.from_json(value, path~)
      ("specialName", value) => message.special_name = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Clipboard with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Clipboard with Eq::{not_equal}
pub extend Clipboard with Debug::{to_repr}
pub extend Clipboard with Default::{default}
pub extend Clipboard with @lib.Sized::{size_of}
pub extend Clipboard with @lib.Read::{read, read_with_limit}
pub extend Clipboard with @lib.Write::{write}
pub extend Clipboard with ToJson::{to_json}
pub extend Clipboard with @json.FromJson::{from_json}
pub(all) struct MultiClipboards {
  mut clipboards : Array[Clipboard]
} derive(Eq, Debug)
pub impl @lib.Sized for MultiClipboards with fn size_of(self) {
  let mut size = 0U
  for s in self.clipboards {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}
pub impl Default for MultiClipboards with fn default() -> MultiClipboards {
  MultiClipboards::{
    clipboards : [],
  }
}
#alias(new, deprecated)
pub fn MultiClipboards::MultiClipboards(clipboards : Array[Clipboard]) -> MultiClipboards {
  MultiClipboards::{
    clipboards,
  }
}
pub impl @lib.Read for MultiClipboards with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> MultiClipboards raise {
  let msg : MultiClipboards = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.clipboards.push((reader |> @lib.read_message() : Clipboard))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for MultiClipboards with fn write(self: MultiClipboards, writer : &@lib.Writer) -> Unit raise {
  for item in self.clipboards {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for MultiClipboards with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.clipboards != Default::default() {
  json["clipboards"] = ToJson::to_json(self.clipboards)
  }
  Json::object(json)
}
pub impl @json.FromJson for MultiClipboards with fn from_json(json: Json, path: @json.JsonPath) -> MultiClipboards raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for MultiClipboards"))
  }
  let message : MultiClipboards = Default::default()
  for key, value in obj {
    match (key, value) {
      ("clipboards", Array(value)) => message.clipboards = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend MultiClipboards with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend MultiClipboards with Eq::{not_equal}
pub extend MultiClipboards with Debug::{to_repr}
pub extend MultiClipboards with Default::{default}
pub extend MultiClipboards with @lib.Sized::{size_of}
pub extend MultiClipboards with @lib.Read::{read, read_with_limit}
pub extend MultiClipboards with @lib.Write::{write}
pub extend MultiClipboards with ToJson::{to_json}
pub extend MultiClipboards with @json.FromJson::{from_json}
pub(all) struct FileEntry {
  mut entry_type : FileType 
  mut name : String
  mut is_hidden : Bool
  mut size : UInt64
  mut modified_time : UInt64
} derive(Eq, Debug)
pub impl @lib.Sized for FileEntry with fn size_of(self) {
  let mut size = 0U
  if self.entry_type != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.entry_type))
  }
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.name))
  }
  if self.is_hidden != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.is_hidden))
  }
  if self.size != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.size))
  }
  if self.modified_time != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.modified_time))
  }
  size
}
pub impl Default for FileEntry with fn default() -> FileEntry {
  FileEntry::{
    entry_type : Default::default(),
    name : Default::default(),
    is_hidden : Default::default(),
    size : Default::default(),
    modified_time : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileEntry::FileEntry(entry_type : FileType, name : String, is_hidden : Bool, size : UInt64, modified_time : UInt64) -> FileEntry {
  FileEntry::{
    entry_type,
    name,
    is_hidden,
    size,
    modified_time,
  }
}
pub impl @lib.Read for FileEntry with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileEntry raise {
  let msg : FileEntry = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.entry_type = reader |> @lib.read_enum() |> FileType::from_enum
      (2, _) => msg.name = reader |> @lib.read_string()
      (3, _) => msg.is_hidden = reader |> @lib.read_bool()
      (4, _) => msg.size = reader |> @lib.read_uint64()
      (5, _) => msg.modified_time = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileEntry with fn write(self: FileEntry, writer : &@lib.Writer) -> Unit raise {
  if self.entry_type != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_enum(self.entry_type.to_enum())
  }
  if self.name != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.name)
  }
  if self.is_hidden != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.is_hidden)
  }
  if self.size != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint64(self.size)
  }
  if self.modified_time != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_uint64(self.modified_time)
  }
}
pub impl ToJson for FileEntry with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.entry_type != Default::default() {
  json["entryType"] = ToJson::to_json(self.entry_type)
  }
  if self.name != Default::default() {
  json["name"] = ToJson::to_json(self.name)
  }
  if self.is_hidden != Default::default() {
  json["isHidden"] = ToJson::to_json(self.is_hidden)
  }
  if self.size != Default::default() {
  json["size"] = ToJson::to_json(self.size)
  }
  if self.modified_time != Default::default() {
  json["modifiedTime"] = ToJson::to_json(self.modified_time)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileEntry with fn from_json(json: Json, path: @json.JsonPath) -> FileEntry raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileEntry"))
  }
  let message : FileEntry = Default::default()
  for key, value in obj {
    match (key, value) {
      ("entryType", value) => message.entry_type = @json.from_json(value, path~)
      ("name", value) => message.name = @json.from_json(value, path~)
      ("isHidden", value) => message.is_hidden = @json.from_json(value, path~)
      ("size", value) => message.size = @json.from_json(value, path~)
      ("modifiedTime", value) => message.modified_time = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileEntry with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileEntry with Eq::{not_equal}
pub extend FileEntry with Debug::{to_repr}
pub extend FileEntry with Default::{default}
pub extend FileEntry with @lib.Sized::{size_of}
pub extend FileEntry with @lib.Read::{read, read_with_limit}
pub extend FileEntry with @lib.Write::{write}
pub extend FileEntry with ToJson::{to_json}
pub extend FileEntry with @json.FromJson::{from_json}
pub(all) struct FileDirectory {
  mut id : Int
  mut path : String
  mut entries : Array[FileEntry]
} derive(Eq, Debug)
pub impl @lib.Sized for FileDirectory with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  for s in self.entries {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(s))
  }
  size
}
pub impl Default for FileDirectory with fn default() -> FileDirectory {
  FileDirectory::{
    id : Default::default(),
    path : Default::default(),
    entries : [],
  }
}
#alias(new, deprecated)
pub fn FileDirectory::FileDirectory(id : Int, path : String, entries : Array[FileEntry]) -> FileDirectory {
  FileDirectory::{
    id,
    path,
    entries,
  }
}
pub impl @lib.Read for FileDirectory with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileDirectory raise {
  let msg : FileDirectory = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.entries.push((reader |> @lib.read_message() : FileEntry))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileDirectory with fn write(self: FileDirectory, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  for item in self.entries {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for FileDirectory with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.entries != Default::default() {
  json["entries"] = ToJson::to_json(self.entries)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileDirectory with fn from_json(json: Json, path: @json.JsonPath) -> FileDirectory raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileDirectory"))
  }
  let message : FileDirectory = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("entries", Array(value)) => message.entries = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileDirectory with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileDirectory with Eq::{not_equal}
pub extend FileDirectory with Debug::{to_repr}
pub extend FileDirectory with Default::{default}
pub extend FileDirectory with @lib.Sized::{size_of}
pub extend FileDirectory with @lib.Read::{read, read_with_limit}
pub extend FileDirectory with @lib.Write::{write}
pub extend FileDirectory with ToJson::{to_json}
pub extend FileDirectory with @json.FromJson::{from_json}
pub(all) struct ReadDir {
  mut path : String
  mut include_hidden : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for ReadDir with fn size_of(self) {
  let mut size = 0U
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.path))
  }
  if self.include_hidden != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.include_hidden))
  }
  size
}
pub impl Default for ReadDir with fn default() -> ReadDir {
  ReadDir::{
    path : Default::default(),
    include_hidden : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ReadDir::ReadDir(path : String, include_hidden : Bool) -> ReadDir {
  ReadDir::{
    path,
    include_hidden,
  }
}
pub impl @lib.Read for ReadDir with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ReadDir raise {
  let msg : ReadDir = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.path = reader |> @lib.read_string()
      (2, _) => msg.include_hidden = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ReadDir with fn write(self: ReadDir, writer : &@lib.Writer) -> Unit raise {
  if self.path != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.include_hidden)
  }
}
pub impl ToJson for ReadDir with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.include_hidden != Default::default() {
  json["includeHidden"] = ToJson::to_json(self.include_hidden)
  }
  Json::object(json)
}
pub impl @json.FromJson for ReadDir with fn from_json(json: Json, path: @json.JsonPath) -> ReadDir raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ReadDir"))
  }
  let message : ReadDir = Default::default()
  for key, value in obj {
    match (key, value) {
      ("path", value) => message.path = @json.from_json(value, path~)
      ("includeHidden", value) => message.include_hidden = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ReadDir with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ReadDir with Eq::{not_equal}
pub extend ReadDir with Debug::{to_repr}
pub extend ReadDir with Default::{default}
pub extend ReadDir with @lib.Sized::{size_of}
pub extend ReadDir with @lib.Read::{read, read_with_limit}
pub extend ReadDir with @lib.Write::{write}
pub extend ReadDir with ToJson::{to_json}
pub extend ReadDir with @json.FromJson::{from_json}
pub(all) struct ReadEmptyDirs {
  mut path : String
  mut include_hidden : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for ReadEmptyDirs with fn size_of(self) {
  let mut size = 0U
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.path))
  }
  if self.include_hidden != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.include_hidden))
  }
  size
}
pub impl Default for ReadEmptyDirs with fn default() -> ReadEmptyDirs {
  ReadEmptyDirs::{
    path : Default::default(),
    include_hidden : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ReadEmptyDirs::ReadEmptyDirs(path : String, include_hidden : Bool) -> ReadEmptyDirs {
  ReadEmptyDirs::{
    path,
    include_hidden,
  }
}
pub impl @lib.Read for ReadEmptyDirs with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ReadEmptyDirs raise {
  let msg : ReadEmptyDirs = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.path = reader |> @lib.read_string()
      (2, _) => msg.include_hidden = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ReadEmptyDirs with fn write(self: ReadEmptyDirs, writer : &@lib.Writer) -> Unit raise {
  if self.path != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.include_hidden)
  }
}
pub impl ToJson for ReadEmptyDirs with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.include_hidden != Default::default() {
  json["includeHidden"] = ToJson::to_json(self.include_hidden)
  }
  Json::object(json)
}
pub impl @json.FromJson for ReadEmptyDirs with fn from_json(json: Json, path: @json.JsonPath) -> ReadEmptyDirs raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ReadEmptyDirs"))
  }
  let message : ReadEmptyDirs = Default::default()
  for key, value in obj {
    match (key, value) {
      ("path", value) => message.path = @json.from_json(value, path~)
      ("includeHidden", value) => message.include_hidden = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ReadEmptyDirs with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ReadEmptyDirs with Eq::{not_equal}
pub extend ReadEmptyDirs with Debug::{to_repr}
pub extend ReadEmptyDirs with Default::{default}
pub extend ReadEmptyDirs with @lib.Sized::{size_of}
pub extend ReadEmptyDirs with @lib.Read::{read, read_with_limit}
pub extend ReadEmptyDirs with @lib.Write::{write}
pub extend ReadEmptyDirs with ToJson::{to_json}
pub extend ReadEmptyDirs with @json.FromJson::{from_json}
pub(all) struct ReadEmptyDirsResponse {
  mut path : String
  mut empty_dirs : Array[FileDirectory]
} derive(Eq, Debug)
pub impl @lib.Sized for ReadEmptyDirsResponse with fn size_of(self) {
  let mut size = 0U
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.path))
  }
  for s in self.empty_dirs {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  size
}
pub impl Default for ReadEmptyDirsResponse with fn default() -> ReadEmptyDirsResponse {
  ReadEmptyDirsResponse::{
    path : Default::default(),
    empty_dirs : [],
  }
}
#alias(new, deprecated)
pub fn ReadEmptyDirsResponse::ReadEmptyDirsResponse(path : String, empty_dirs : Array[FileDirectory]) -> ReadEmptyDirsResponse {
  ReadEmptyDirsResponse::{
    path,
    empty_dirs,
  }
}
pub impl @lib.Read for ReadEmptyDirsResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ReadEmptyDirsResponse raise {
  let msg : ReadEmptyDirsResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.path = reader |> @lib.read_string()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.empty_dirs.push((reader |> @lib.read_message() : FileDirectory))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ReadEmptyDirsResponse with fn write(self: ReadEmptyDirsResponse, writer : &@lib.Writer) -> Unit raise {
  if self.path != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.path)
  }
  for item in self.empty_dirs {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for ReadEmptyDirsResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.empty_dirs != Default::default() {
  json["emptyDirs"] = ToJson::to_json(self.empty_dirs)
  }
  Json::object(json)
}
pub impl @json.FromJson for ReadEmptyDirsResponse with fn from_json(json: Json, path: @json.JsonPath) -> ReadEmptyDirsResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ReadEmptyDirsResponse"))
  }
  let message : ReadEmptyDirsResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("path", value) => message.path = @json.from_json(value, path~)
      ("emptyDirs", Array(value)) => message.empty_dirs = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ReadEmptyDirsResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ReadEmptyDirsResponse with Eq::{not_equal}
pub extend ReadEmptyDirsResponse with Debug::{to_repr}
pub extend ReadEmptyDirsResponse with Default::{default}
pub extend ReadEmptyDirsResponse with @lib.Sized::{size_of}
pub extend ReadEmptyDirsResponse with @lib.Read::{read, read_with_limit}
pub extend ReadEmptyDirsResponse with @lib.Write::{write}
pub extend ReadEmptyDirsResponse with ToJson::{to_json}
pub extend ReadEmptyDirsResponse with @json.FromJson::{from_json}
pub(all) struct ReadAllFiles {
  mut id : Int
  mut path : String
  mut include_hidden : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for ReadAllFiles with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  if self.include_hidden != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.include_hidden))
  }
  size
}
pub impl Default for ReadAllFiles with fn default() -> ReadAllFiles {
  ReadAllFiles::{
    id : Default::default(),
    path : Default::default(),
    include_hidden : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ReadAllFiles::ReadAllFiles(id : Int, path : String, include_hidden : Bool) -> ReadAllFiles {
  ReadAllFiles::{
    id,
    path,
    include_hidden,
  }
}
pub impl @lib.Read for ReadAllFiles with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ReadAllFiles raise {
  let msg : ReadAllFiles = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.include_hidden = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ReadAllFiles with fn write(self: ReadAllFiles, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.include_hidden)
  }
}
pub impl ToJson for ReadAllFiles with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.include_hidden != Default::default() {
  json["includeHidden"] = ToJson::to_json(self.include_hidden)
  }
  Json::object(json)
}
pub impl @json.FromJson for ReadAllFiles with fn from_json(json: Json, path: @json.JsonPath) -> ReadAllFiles raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ReadAllFiles"))
  }
  let message : ReadAllFiles = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("includeHidden", value) => message.include_hidden = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ReadAllFiles with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ReadAllFiles with Eq::{not_equal}
pub extend ReadAllFiles with Debug::{to_repr}
pub extend ReadAllFiles with Default::{default}
pub extend ReadAllFiles with @lib.Sized::{size_of}
pub extend ReadAllFiles with @lib.Read::{read, read_with_limit}
pub extend ReadAllFiles with @lib.Write::{write}
pub extend ReadAllFiles with ToJson::{to_json}
pub extend ReadAllFiles with @json.FromJson::{from_json}
pub(all) struct FileRename {
  mut id : Int
  mut path : String
  mut new_name : String
} derive(Eq, Debug)
pub impl @lib.Sized for FileRename with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  if self.new_name != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.new_name))
  }
  size
}
pub impl Default for FileRename with fn default() -> FileRename {
  FileRename::{
    id : Default::default(),
    path : Default::default(),
    new_name : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileRename::FileRename(id : Int, path : String, new_name : String) -> FileRename {
  FileRename::{
    id,
    path,
    new_name,
  }
}
pub impl @lib.Read for FileRename with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileRename raise {
  let msg : FileRename = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.new_name = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileRename with fn write(self: FileRename, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  if self.new_name != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.new_name)
  }
}
pub impl ToJson for FileRename with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.new_name != Default::default() {
  json["newName"] = ToJson::to_json(self.new_name)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileRename with fn from_json(json: Json, path: @json.JsonPath) -> FileRename raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileRename"))
  }
  let message : FileRename = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("newName", value) => message.new_name = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileRename with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileRename with Eq::{not_equal}
pub extend FileRename with Debug::{to_repr}
pub extend FileRename with Default::{default}
pub extend FileRename with @lib.Sized::{size_of}
pub extend FileRename with @lib.Read::{read, read_with_limit}
pub extend FileRename with @lib.Write::{write}
pub extend FileRename with ToJson::{to_json}
pub extend FileRename with @json.FromJson::{from_json}
pub(all) struct FileAction {
  mut union : FileAction_Union
} derive(Eq, Debug)
pub(all) enum FileAction_Union {
  ReadDir(ReadDir)
  Send(FileTransferSendRequest)
  Receive(FileTransferReceiveRequest)
  Create(FileDirCreate)
  RemoveDir(FileRemoveDir)
  RemoveFile(FileRemoveFile)
  AllFiles(ReadAllFiles)
  Cancel(FileTransferCancel)
  SendConfirm(FileTransferSendConfirmRequest)
  Rename(FileRename)
  ReadEmptyDirs(ReadEmptyDirs)
  NotSet
} derive(Eq, Debug)
pub impl Default for FileAction_Union with fn default() -> FileAction_Union {
  NotSet
}
pub impl @json.FromJson for FileAction_Union with fn from_json(json: Json, path: @json.JsonPath) -> FileAction_Union raise {
  try { FileAction_Union::ReadDir(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::Send(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::Receive(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::Create(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::RemoveDir(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::RemoveFile(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::AllFiles(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::Cancel(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::SendConfirm(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::Rename(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileAction_Union::ReadEmptyDirs(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
FileAction_Union::NotSet
}
pub impl ToJson for FileAction_Union with fn to_json(self : FileAction_Union) -> Json {
  match self {
    FileAction_Union::ReadDir(v) => ToJson::to_json(v)
    FileAction_Union::Send(v) => ToJson::to_json(v)
    FileAction_Union::Receive(v) => ToJson::to_json(v)
    FileAction_Union::Create(v) => ToJson::to_json(v)
    FileAction_Union::RemoveDir(v) => ToJson::to_json(v)
    FileAction_Union::RemoveFile(v) => ToJson::to_json(v)
    FileAction_Union::AllFiles(v) => ToJson::to_json(v)
    FileAction_Union::Cancel(v) => ToJson::to_json(v)
    FileAction_Union::SendConfirm(v) => ToJson::to_json(v)
    FileAction_Union::Rename(v) => ToJson::to_json(v)
    FileAction_Union::ReadEmptyDirs(v) => ToJson::to_json(v)
    FileAction_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend FileAction_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileAction_Union with Eq::{not_equal}
pub extend FileAction_Union with Debug::{to_repr}
pub extend FileAction_Union with Default::{default}
pub extend FileAction_Union with ToJson::{to_json}
pub extend FileAction_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for FileAction with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ReadDir(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    Send(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    Receive(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    Create(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    RemoveDir(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    RemoveFile(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    AllFiles(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    Cancel(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    SendConfirm(v) => { size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v)) }
    Rename(v) => { size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v)) }
    ReadEmptyDirs(v) => { size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for FileAction with fn default() -> FileAction {
  FileAction::{
    union : FileAction_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn FileAction::FileAction(union?: FileAction_Union = FileAction_Union::NotSet) -> FileAction {
  FileAction::{
    union,
  }
}
pub impl @lib.Read for FileAction with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileAction raise {
  let msg : FileAction = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ReadDir) |> FileAction_Union::ReadDir
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferSendRequest) |> FileAction_Union::Send
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferReceiveRequest) |> FileAction_Union::Receive
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileDirCreate) |> FileAction_Union::Create
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileRemoveDir) |> FileAction_Union::RemoveDir
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileRemoveFile) |> FileAction_Union::RemoveFile
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ReadAllFiles) |> FileAction_Union::AllFiles
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferCancel) |> FileAction_Union::Cancel
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferSendConfirmRequest) |> FileAction_Union::SendConfirm
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileRename) |> FileAction_Union::Rename
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ReadEmptyDirs) |> FileAction_Union::ReadEmptyDirs
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileAction with fn write(self: FileAction, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    FileAction_Union::ReadDir(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::Send(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::Receive(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::Create(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::RemoveDir(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::RemoveFile(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::AllFiles(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::Cancel(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::SendConfirm(v) => {
      writer |> @lib.write_varint(74UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::Rename(v) => {
      writer |> @lib.write_varint(82UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::ReadEmptyDirs(v) => {
      writer |> @lib.write_varint(90UL)
      writer |> @lib.write_message(v)
     }
    FileAction_Union::NotSet => ()
  }
}
pub impl ToJson for FileAction with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    ReadDir(v) => json["readDir"] = ToJson::to_json(v)
    Send(v) => json["send"] = ToJson::to_json(v)
    Receive(v) => json["receive"] = ToJson::to_json(v)
    Create(v) => json["create"] = ToJson::to_json(v)
    RemoveDir(v) => json["removeDir"] = ToJson::to_json(v)
    RemoveFile(v) => json["removeFile"] = ToJson::to_json(v)
    AllFiles(v) => json["allFiles"] = ToJson::to_json(v)
    Cancel(v) => json["cancel"] = ToJson::to_json(v)
    SendConfirm(v) => json["sendConfirm"] = ToJson::to_json(v)
    Rename(v) => json["rename"] = ToJson::to_json(v)
    ReadEmptyDirs(v) => json["readEmptyDirs"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileAction with fn from_json(json: Json, path: @json.JsonPath) -> FileAction raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileAction"))
  }
  let message : FileAction = Default::default()
  for key, value in obj {
    match (key, value) {
      ("readDir", value) => message.union = @json.from_json(value, path~)
      ("send", value) => message.union = @json.from_json(value, path~)
      ("receive", value) => message.union = @json.from_json(value, path~)
      ("create", value) => message.union = @json.from_json(value, path~)
      ("removeDir", value) => message.union = @json.from_json(value, path~)
      ("removeFile", value) => message.union = @json.from_json(value, path~)
      ("allFiles", value) => message.union = @json.from_json(value, path~)
      ("cancel", value) => message.union = @json.from_json(value, path~)
      ("sendConfirm", value) => message.union = @json.from_json(value, path~)
      ("rename", value) => message.union = @json.from_json(value, path~)
      ("readEmptyDirs", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileAction with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileAction with Eq::{not_equal}
pub extend FileAction with Debug::{to_repr}
pub extend FileAction with Default::{default}
pub extend FileAction with @lib.Sized::{size_of}
pub extend FileAction with @lib.Read::{read, read_with_limit}
pub extend FileAction with @lib.Write::{write}
pub extend FileAction with ToJson::{to_json}
pub extend FileAction with @json.FromJson::{from_json}
pub(all) struct FileTransferCancel {
  mut id : Int
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferCancel with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  size
}
pub impl Default for FileTransferCancel with fn default() -> FileTransferCancel {
  FileTransferCancel::{
    id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferCancel::FileTransferCancel(id : Int) -> FileTransferCancel {
  FileTransferCancel::{
    id,
  }
}
pub impl @lib.Read for FileTransferCancel with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferCancel raise {
  let msg : FileTransferCancel = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferCancel with fn write(self: FileTransferCancel, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
}
pub impl ToJson for FileTransferCancel with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferCancel with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferCancel raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferCancel"))
  }
  let message : FileTransferCancel = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferCancel with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferCancel with Eq::{not_equal}
pub extend FileTransferCancel with Debug::{to_repr}
pub extend FileTransferCancel with Default::{default}
pub extend FileTransferCancel with @lib.Sized::{size_of}
pub extend FileTransferCancel with @lib.Read::{read, read_with_limit}
pub extend FileTransferCancel with @lib.Write::{write}
pub extend FileTransferCancel with ToJson::{to_json}
pub extend FileTransferCancel with @json.FromJson::{from_json}
pub(all) struct FileResponse {
  mut union : FileResponse_Union
} derive(Eq, Debug)
pub(all) enum FileResponse_Union {
  Dir(FileDirectory)
  Block(FileTransferBlock)
  Error(FileTransferError)
  Done(FileTransferDone)
  Digest(FileTransferDigest)
  EmptyDirs(ReadEmptyDirsResponse)
  NotSet
} derive(Eq, Debug)
pub impl Default for FileResponse_Union with fn default() -> FileResponse_Union {
  NotSet
}
pub impl @json.FromJson for FileResponse_Union with fn from_json(json: Json, path: @json.JsonPath) -> FileResponse_Union raise {
  try { FileResponse_Union::Dir(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileResponse_Union::Block(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileResponse_Union::Error(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileResponse_Union::Done(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileResponse_Union::Digest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileResponse_Union::EmptyDirs(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
FileResponse_Union::NotSet
}
pub impl ToJson for FileResponse_Union with fn to_json(self : FileResponse_Union) -> Json {
  match self {
    FileResponse_Union::Dir(v) => ToJson::to_json(v)
    FileResponse_Union::Block(v) => ToJson::to_json(v)
    FileResponse_Union::Error(v) => ToJson::to_json(v)
    FileResponse_Union::Done(v) => ToJson::to_json(v)
    FileResponse_Union::Digest(v) => ToJson::to_json(v)
    FileResponse_Union::EmptyDirs(v) => ToJson::to_json(v)
    FileResponse_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend FileResponse_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileResponse_Union with Eq::{not_equal}
pub extend FileResponse_Union with Debug::{to_repr}
pub extend FileResponse_Union with Default::{default}
pub extend FileResponse_Union with ToJson::{to_json}
pub extend FileResponse_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for FileResponse with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Dir(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    Block(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    Error(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    Done(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    Digest(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    EmptyDirs(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for FileResponse with fn default() -> FileResponse {
  FileResponse::{
    union : FileResponse_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn FileResponse::FileResponse(union?: FileResponse_Union = FileResponse_Union::NotSet) -> FileResponse {
  FileResponse::{
    union,
  }
}
pub impl @lib.Read for FileResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileResponse raise {
  let msg : FileResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileDirectory) |> FileResponse_Union::Dir
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferBlock) |> FileResponse_Union::Block
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferError) |> FileResponse_Union::Error
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferDone) |> FileResponse_Union::Done
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileTransferDigest) |> FileResponse_Union::Digest
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ReadEmptyDirsResponse) |> FileResponse_Union::EmptyDirs
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileResponse with fn write(self: FileResponse, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    FileResponse_Union::Dir(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::Block(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::Error(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::Done(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::Digest(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::EmptyDirs(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    FileResponse_Union::NotSet => ()
  }
}
pub impl ToJson for FileResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Dir(v) => json["dir"] = ToJson::to_json(v)
    Block(v) => json["block"] = ToJson::to_json(v)
    Error(v) => json["error"] = ToJson::to_json(v)
    Done(v) => json["done"] = ToJson::to_json(v)
    Digest(v) => json["digest"] = ToJson::to_json(v)
    EmptyDirs(v) => json["emptyDirs"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileResponse with fn from_json(json: Json, path: @json.JsonPath) -> FileResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileResponse"))
  }
  let message : FileResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("dir", value) => message.union = @json.from_json(value, path~)
      ("block", value) => message.union = @json.from_json(value, path~)
      ("error", value) => message.union = @json.from_json(value, path~)
      ("done", value) => message.union = @json.from_json(value, path~)
      ("digest", value) => message.union = @json.from_json(value, path~)
      ("emptyDirs", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileResponse with Eq::{not_equal}
pub extend FileResponse with Debug::{to_repr}
pub extend FileResponse with Default::{default}
pub extend FileResponse with @lib.Sized::{size_of}
pub extend FileResponse with @lib.Read::{read, read_with_limit}
pub extend FileResponse with @lib.Write::{write}
pub extend FileResponse with ToJson::{to_json}
pub extend FileResponse with @json.FromJson::{from_json}
pub(all) struct FileTransferDigest {
  mut id : Int
  mut file_num : Int
  mut last_modified : UInt64
  mut file_size : UInt64
  mut is_upload : Bool
  mut is_identical : Bool
  mut transferred_size : UInt64
  mut is_resume : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferDigest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  if self.last_modified != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.last_modified))
  }
  if self.file_size != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.file_size))
  }
  if self.is_upload != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.is_upload))
  }
  if self.is_identical != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.is_identical))
  }
  if self.transferred_size != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.transferred_size))
  }
  if self.is_resume != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.is_resume))
  }
  size
}
pub impl Default for FileTransferDigest with fn default() -> FileTransferDigest {
  FileTransferDigest::{
    id : Default::default(),
    file_num : Default::default(),
    last_modified : Default::default(),
    file_size : Default::default(),
    is_upload : Default::default(),
    is_identical : Default::default(),
    transferred_size : Default::default(),
    is_resume : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferDigest::FileTransferDigest(id : Int, file_num : Int, last_modified : UInt64, file_size : UInt64, is_upload : Bool, is_identical : Bool, transferred_size : UInt64, is_resume : Bool) -> FileTransferDigest {
  FileTransferDigest::{
    id,
    file_num,
    last_modified,
    file_size,
    is_upload,
    is_identical,
    transferred_size,
    is_resume,
  }
}
pub impl @lib.Read for FileTransferDigest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferDigest raise {
  let msg : FileTransferDigest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      (3, _) => msg.last_modified = reader |> @lib.read_uint64()
      (4, _) => msg.file_size = reader |> @lib.read_uint64()
      (5, _) => msg.is_upload = reader |> @lib.read_bool()
      (6, _) => msg.is_identical = reader |> @lib.read_bool()
      (7, _) => msg.transferred_size = reader |> @lib.read_uint64()
      (8, _) => msg.is_resume = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferDigest with fn write(self: FileTransferDigest, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.file_num)
  }
  if self.last_modified != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_uint64(self.last_modified)
  }
  if self.file_size != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint64(self.file_size)
  }
  if self.is_upload != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_bool(self.is_upload)
  }
  if self.is_identical != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_bool(self.is_identical)
  }
  if self.transferred_size != Default::default() {
  writer |> @lib.write_varint(56UL);
  writer |> @lib.write_uint64(self.transferred_size)
  }
  if self.is_resume != Default::default() {
  writer |> @lib.write_varint(64UL);
  writer |> @lib.write_bool(self.is_resume)
  }
}
pub impl ToJson for FileTransferDigest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  if self.last_modified != Default::default() {
  json["lastModified"] = ToJson::to_json(self.last_modified)
  }
  if self.file_size != Default::default() {
  json["fileSize"] = ToJson::to_json(self.file_size)
  }
  if self.is_upload != Default::default() {
  json["isUpload"] = ToJson::to_json(self.is_upload)
  }
  if self.is_identical != Default::default() {
  json["isIdentical"] = ToJson::to_json(self.is_identical)
  }
  if self.transferred_size != Default::default() {
  json["transferredSize"] = ToJson::to_json(self.transferred_size)
  }
  if self.is_resume != Default::default() {
  json["isResume"] = ToJson::to_json(self.is_resume)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferDigest with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferDigest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferDigest"))
  }
  let message : FileTransferDigest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("lastModified", value) => message.last_modified = @json.from_json(value, path~)
      ("fileSize", value) => message.file_size = @json.from_json(value, path~)
      ("isUpload", value) => message.is_upload = @json.from_json(value, path~)
      ("isIdentical", value) => message.is_identical = @json.from_json(value, path~)
      ("transferredSize", value) => message.transferred_size = @json.from_json(value, path~)
      ("isResume", value) => message.is_resume = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferDigest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferDigest with Eq::{not_equal}
pub extend FileTransferDigest with Debug::{to_repr}
pub extend FileTransferDigest with Default::{default}
pub extend FileTransferDigest with @lib.Sized::{size_of}
pub extend FileTransferDigest with @lib.Read::{read, read_with_limit}
pub extend FileTransferDigest with @lib.Write::{write}
pub extend FileTransferDigest with ToJson::{to_json}
pub extend FileTransferDigest with @json.FromJson::{from_json}
pub(all) struct FileTransferBlock {
  mut id : Int
  mut file_num : Int
  mut data : Bytes
  mut compressed : Bool
  mut blk_id : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferBlock with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.data))
  }
  if self.compressed != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.compressed))
  }
  if self.blk_id != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.blk_id))
  }
  size
}
pub impl Default for FileTransferBlock with fn default() -> FileTransferBlock {
  FileTransferBlock::{
    id : Default::default(),
    file_num : Default::default(),
    data : Default::default(),
    compressed : Default::default(),
    blk_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferBlock::FileTransferBlock(id : Int, file_num : Int, data : Bytes, compressed : Bool, blk_id : UInt) -> FileTransferBlock {
  FileTransferBlock::{
    id,
    file_num,
    data,
    compressed,
    blk_id,
  }
}
pub impl @lib.Read for FileTransferBlock with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferBlock raise {
  let msg : FileTransferBlock = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      (3, _) => msg.data = reader |> @lib.read_bytes()
      (4, _) => msg.compressed = reader |> @lib.read_bool()
      (5, _) => msg.blk_id = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferBlock with fn write(self: FileTransferBlock, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.file_num)
  }
  if self.data != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_bytes(self.data)
  }
  if self.compressed != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_bool(self.compressed)
  }
  if self.blk_id != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_uint32(self.blk_id)
  }
}
pub impl ToJson for FileTransferBlock with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  if self.compressed != Default::default() {
  json["compressed"] = ToJson::to_json(self.compressed)
  }
  if self.blk_id != Default::default() {
  json["blkId"] = ToJson::to_json(self.blk_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferBlock with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferBlock raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferBlock"))
  }
  let message : FileTransferBlock = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("compressed", value) => message.compressed = @json.from_json(value, path~)
      ("blkId", value) => message.blk_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferBlock with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferBlock with Eq::{not_equal}
pub extend FileTransferBlock with Debug::{to_repr}
pub extend FileTransferBlock with Default::{default}
pub extend FileTransferBlock with @lib.Sized::{size_of}
pub extend FileTransferBlock with @lib.Read::{read, read_with_limit}
pub extend FileTransferBlock with @lib.Write::{write}
pub extend FileTransferBlock with ToJson::{to_json}
pub extend FileTransferBlock with @json.FromJson::{from_json}
pub(all) struct FileTransferError {
  mut id : Int
  mut error : String
  mut file_num : Int
  mut skipped : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferError with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.error != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.error))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  if self.skipped != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.skipped))
  }
  size
}
pub impl Default for FileTransferError with fn default() -> FileTransferError {
  FileTransferError::{
    id : Default::default(),
    error : Default::default(),
    file_num : Default::default(),
    skipped : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferError::FileTransferError(id : Int, error : String, file_num : Int, skipped : Bool) -> FileTransferError {
  FileTransferError::{
    id,
    error,
    file_num,
    skipped,
  }
}
pub impl @lib.Read for FileTransferError with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferError raise {
  let msg : FileTransferError = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.error = reader |> @lib.read_string()
      (3, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      (4, _) => msg.skipped = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferError with fn write(self: FileTransferError, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.error != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.error)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_sint32(self.file_num)
  }
  if self.skipped != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_bool(self.skipped)
  }
}
pub impl ToJson for FileTransferError with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.error != Default::default() {
  json["error"] = ToJson::to_json(self.error)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  if self.skipped != Default::default() {
  json["skipped"] = ToJson::to_json(self.skipped)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferError with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferError raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferError"))
  }
  let message : FileTransferError = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("error", value) => message.error = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("skipped", value) => message.skipped = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferError with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferError with Eq::{not_equal}
pub extend FileTransferError with Debug::{to_repr}
pub extend FileTransferError with Default::{default}
pub extend FileTransferError with @lib.Sized::{size_of}
pub extend FileTransferError with @lib.Read::{read, read_with_limit}
pub extend FileTransferError with @lib.Write::{write}
pub extend FileTransferError with ToJson::{to_json}
pub extend FileTransferError with @json.FromJson::{from_json}
pub(all) enum FileTransferSendRequest_FileType {
  Generic
  Printer
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn FileTransferSendRequest_FileType::to_enum(self : FileTransferSendRequest_FileType) -> @lib.Enum {
  match self {
    FileTransferSendRequest_FileType::Generic => 0
    FileTransferSendRequest_FileType::Printer => 1
    FileTransferSendRequest_FileType::Unknown(value) => value
  }
}
pub fn FileTransferSendRequest_FileType::from_enum(i : @lib.Enum) -> FileTransferSendRequest_FileType {
  match i.0 {
    0 => FileTransferSendRequest_FileType::Generic
    1 => FileTransferSendRequest_FileType::Printer
    _ => FileTransferSendRequest_FileType::Unknown(i)
  }
}
pub impl Default for FileTransferSendRequest_FileType with fn default() -> FileTransferSendRequest_FileType {
  FileTransferSendRequest_FileType::Generic
}
pub impl @lib.Sized for FileTransferSendRequest_FileType with fn size_of(self : FileTransferSendRequest_FileType) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for FileTransferSendRequest_FileType with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferSendRequest_FileType raise {
  match json {
    String("Generic") => FileTransferSendRequest_FileType::Generic
    String("Printer") => FileTransferSendRequest_FileType::Printer
    Number(0, ..) => FileTransferSendRequest_FileType::Generic
    Number(1, ..) => FileTransferSendRequest_FileType::Printer
    Number(value, ..) =>
      if value.trunc() == value {
        FileTransferSendRequest_FileType::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for FileTransferSendRequest_FileType with fn to_json(self : FileTransferSendRequest_FileType) -> Json {
  match self {
    FileTransferSendRequest_FileType::Generic => "Generic"
    FileTransferSendRequest_FileType::Printer => "Printer"
    FileTransferSendRequest_FileType::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend FileTransferSendRequest_FileType with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferSendRequest_FileType with Eq::{not_equal}
pub extend FileTransferSendRequest_FileType with Debug::{to_repr}
pub extend FileTransferSendRequest_FileType with Default::{default}
pub extend FileTransferSendRequest_FileType with @lib.Sized::{size_of}
pub extend FileTransferSendRequest_FileType with ToJson::{to_json}
pub extend FileTransferSendRequest_FileType with @json.FromJson::{from_json}
pub(all) struct FileTransferSendRequest {
  mut id : Int
  mut path : String
  mut include_hidden : Bool
  mut file_num : Int
  mut file_type : FileTransferSendRequest_FileType 
  mut skip_unreadable : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferSendRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  if self.include_hidden != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.include_hidden))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.file_num))
  }
  if self.file_type != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.file_type))
  }
  if self.skip_unreadable != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.skip_unreadable))
  }
  size
}
pub impl Default for FileTransferSendRequest with fn default() -> FileTransferSendRequest {
  FileTransferSendRequest::{
    id : Default::default(),
    path : Default::default(),
    include_hidden : Default::default(),
    file_num : Default::default(),
    file_type : Default::default(),
    skip_unreadable : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferSendRequest::FileTransferSendRequest(id : Int, path : String, include_hidden : Bool, file_num : Int, file_type : FileTransferSendRequest_FileType, skip_unreadable : Bool) -> FileTransferSendRequest {
  FileTransferSendRequest::{
    id,
    path,
    include_hidden,
    file_num,
    file_type,
    skip_unreadable,
  }
}
pub impl @lib.Read for FileTransferSendRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferSendRequest raise {
  let msg : FileTransferSendRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.include_hidden = reader |> @lib.read_bool()
      (4, _) => msg.file_num = reader |> @lib.read_int32()
      (5, _) => msg.file_type = reader |> @lib.read_enum() |> FileTransferSendRequest_FileType::from_enum
      (6, _) => msg.skip_unreadable = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferSendRequest with fn write(self: FileTransferSendRequest, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.include_hidden)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.file_num)
  }
  if self.file_type != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_enum(self.file_type.to_enum())
  }
  if self.skip_unreadable != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_bool(self.skip_unreadable)
  }
}
pub impl ToJson for FileTransferSendRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.include_hidden != Default::default() {
  json["includeHidden"] = ToJson::to_json(self.include_hidden)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  if self.file_type != Default::default() {
  json["fileType"] = ToJson::to_json(self.file_type)
  }
  if self.skip_unreadable != Default::default() {
  json["skipUnreadable"] = ToJson::to_json(self.skip_unreadable)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferSendRequest with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferSendRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferSendRequest"))
  }
  let message : FileTransferSendRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("includeHidden", value) => message.include_hidden = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("fileType", value) => message.file_type = @json.from_json(value, path~)
      ("skipUnreadable", value) => message.skip_unreadable = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferSendRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferSendRequest with Eq::{not_equal}
pub extend FileTransferSendRequest with Debug::{to_repr}
pub extend FileTransferSendRequest with Default::{default}
pub extend FileTransferSendRequest with @lib.Sized::{size_of}
pub extend FileTransferSendRequest with @lib.Read::{read, read_with_limit}
pub extend FileTransferSendRequest with @lib.Write::{write}
pub extend FileTransferSendRequest with ToJson::{to_json}
pub extend FileTransferSendRequest with @json.FromJson::{from_json}
pub(all) struct FileTransferSendConfirmRequest {
  mut id : Int
  mut file_num : Int
  mut union : FileTransferSendConfirmRequest_Union
} derive(Eq, Debug)
pub(all) enum FileTransferSendConfirmRequest_Union {
  Skip(Bool)
  OffsetBlk(UInt)
  NotSet
} derive(Eq, Debug)
pub impl Default for FileTransferSendConfirmRequest_Union with fn default() -> FileTransferSendConfirmRequest_Union {
  NotSet
}
pub impl @json.FromJson for FileTransferSendConfirmRequest_Union with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferSendConfirmRequest_Union raise {
  try { FileTransferSendConfirmRequest_Union::Skip(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { FileTransferSendConfirmRequest_Union::OffsetBlk(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
FileTransferSendConfirmRequest_Union::NotSet
}
pub impl ToJson for FileTransferSendConfirmRequest_Union with fn to_json(self : FileTransferSendConfirmRequest_Union) -> Json {
  match self {
    FileTransferSendConfirmRequest_Union::Skip(v) => ToJson::to_json(v)
    FileTransferSendConfirmRequest_Union::OffsetBlk(v) => ToJson::to_json(v)
    FileTransferSendConfirmRequest_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend FileTransferSendConfirmRequest_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferSendConfirmRequest_Union with Eq::{not_equal}
pub extend FileTransferSendConfirmRequest_Union with Debug::{to_repr}
pub extend FileTransferSendConfirmRequest_Union with Default::{default}
pub extend FileTransferSendConfirmRequest_Union with ToJson::{to_json}
pub extend FileTransferSendConfirmRequest_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for FileTransferSendConfirmRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  match self.union {
    Skip(v) => { size += @lib.size_of_field(3U, @lib.size_of(v)) }
    OffsetBlk(v) => { size += @lib.size_of_field(4U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for FileTransferSendConfirmRequest with fn default() -> FileTransferSendConfirmRequest {
  FileTransferSendConfirmRequest::{
    id : Default::default(),
    file_num : Default::default(),
    union : FileTransferSendConfirmRequest_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn FileTransferSendConfirmRequest::FileTransferSendConfirmRequest(id : Int, file_num : Int, union?: FileTransferSendConfirmRequest_Union = FileTransferSendConfirmRequest_Union::NotSet) -> FileTransferSendConfirmRequest {
  FileTransferSendConfirmRequest::{
    id,
    file_num,
    union,
  }
}
pub impl @lib.Read for FileTransferSendConfirmRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferSendConfirmRequest raise {
  let msg : FileTransferSendConfirmRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      (3, _) => msg.union = reader |> @lib.read_bool() |> FileTransferSendConfirmRequest_Union::Skip
      (4, _) => msg.union = reader |> @lib.read_uint32() |> FileTransferSendConfirmRequest_Union::OffsetBlk
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferSendConfirmRequest with fn write(self: FileTransferSendConfirmRequest, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.file_num)
  }
  match self.union {
    FileTransferSendConfirmRequest_Union::Skip(v) => {
      writer |> @lib.write_varint(24UL)
      writer |> @lib.write_bool(v)
     }
    FileTransferSendConfirmRequest_Union::OffsetBlk(v) => {
      writer |> @lib.write_varint(32UL)
      writer |> @lib.write_uint32(v)
     }
    FileTransferSendConfirmRequest_Union::NotSet => ()
  }
}
pub impl ToJson for FileTransferSendConfirmRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  match self.union {
    NotSet => ()
    Skip(v) => json["skip"] = ToJson::to_json(v)
    OffsetBlk(v) => json["offsetBlk"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferSendConfirmRequest with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferSendConfirmRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferSendConfirmRequest"))
  }
  let message : FileTransferSendConfirmRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("skip", value) => message.union = @json.from_json(value, path~)
      ("offsetBlk", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferSendConfirmRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferSendConfirmRequest with Eq::{not_equal}
pub extend FileTransferSendConfirmRequest with Debug::{to_repr}
pub extend FileTransferSendConfirmRequest with Default::{default}
pub extend FileTransferSendConfirmRequest with @lib.Sized::{size_of}
pub extend FileTransferSendConfirmRequest with @lib.Read::{read, read_with_limit}
pub extend FileTransferSendConfirmRequest with @lib.Write::{write}
pub extend FileTransferSendConfirmRequest with ToJson::{to_json}
pub extend FileTransferSendConfirmRequest with @json.FromJson::{from_json}
pub(all) struct FileTransferDone {
  mut id : Int
  mut file_num : Int
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferDone with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  size
}
pub impl Default for FileTransferDone with fn default() -> FileTransferDone {
  FileTransferDone::{
    id : Default::default(),
    file_num : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferDone::FileTransferDone(id : Int, file_num : Int) -> FileTransferDone {
  FileTransferDone::{
    id,
    file_num,
  }
}
pub impl @lib.Read for FileTransferDone with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferDone raise {
  let msg : FileTransferDone = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferDone with fn write(self: FileTransferDone, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.file_num)
  }
}
pub impl ToJson for FileTransferDone with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferDone with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferDone raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferDone"))
  }
  let message : FileTransferDone = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferDone with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferDone with Eq::{not_equal}
pub extend FileTransferDone with Debug::{to_repr}
pub extend FileTransferDone with Default::{default}
pub extend FileTransferDone with @lib.Sized::{size_of}
pub extend FileTransferDone with @lib.Read::{read, read_with_limit}
pub extend FileTransferDone with @lib.Write::{write}
pub extend FileTransferDone with ToJson::{to_json}
pub extend FileTransferDone with @json.FromJson::{from_json}
pub(all) struct FileTransferReceiveRequest {
  mut id : Int
  mut path : String
  mut files : Array[FileEntry]
  mut file_num : Int
  mut total_size : UInt64
} derive(Eq, Debug)
pub impl @lib.Sized for FileTransferReceiveRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  for s in self.files {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(s))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.file_num))
  }
  if self.total_size != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.total_size))
  }
  size
}
pub impl Default for FileTransferReceiveRequest with fn default() -> FileTransferReceiveRequest {
  FileTransferReceiveRequest::{
    id : Default::default(),
    path : Default::default(),
    files : [],
    file_num : Default::default(),
    total_size : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileTransferReceiveRequest::FileTransferReceiveRequest(id : Int, path : String, files : Array[FileEntry], file_num : Int, total_size : UInt64) -> FileTransferReceiveRequest {
  FileTransferReceiveRequest::{
    id,
    path,
    files,
    file_num,
    total_size,
  }
}
pub impl @lib.Read for FileTransferReceiveRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileTransferReceiveRequest raise {
  let msg : FileTransferReceiveRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.files.push((reader |> @lib.read_message() : FileEntry))
      (4, _) => msg.file_num = reader |> @lib.read_int32()
      (5, _) => msg.total_size = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileTransferReceiveRequest with fn write(self: FileTransferReceiveRequest, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  for item in self.files {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_message(item)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.file_num)
  }
  if self.total_size != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_uint64(self.total_size)
  }
}
pub impl ToJson for FileTransferReceiveRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.files != Default::default() {
  json["files"] = ToJson::to_json(self.files)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  if self.total_size != Default::default() {
  json["totalSize"] = ToJson::to_json(self.total_size)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileTransferReceiveRequest with fn from_json(json: Json, path: @json.JsonPath) -> FileTransferReceiveRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileTransferReceiveRequest"))
  }
  let message : FileTransferReceiveRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("files", Array(value)) => message.files = value.map(v => 
@json.from_json(v, path~))
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      ("totalSize", value) => message.total_size = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileTransferReceiveRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileTransferReceiveRequest with Eq::{not_equal}
pub extend FileTransferReceiveRequest with Debug::{to_repr}
pub extend FileTransferReceiveRequest with Default::{default}
pub extend FileTransferReceiveRequest with @lib.Sized::{size_of}
pub extend FileTransferReceiveRequest with @lib.Read::{read, read_with_limit}
pub extend FileTransferReceiveRequest with @lib.Write::{write}
pub extend FileTransferReceiveRequest with ToJson::{to_json}
pub extend FileTransferReceiveRequest with @json.FromJson::{from_json}
pub(all) struct FileRemoveDir {
  mut id : Int
  mut path : String
  mut recursive : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for FileRemoveDir with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  if self.recursive != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.recursive))
  }
  size
}
pub impl Default for FileRemoveDir with fn default() -> FileRemoveDir {
  FileRemoveDir::{
    id : Default::default(),
    path : Default::default(),
    recursive : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileRemoveDir::FileRemoveDir(id : Int, path : String, recursive : Bool) -> FileRemoveDir {
  FileRemoveDir::{
    id,
    path,
    recursive,
  }
}
pub impl @lib.Read for FileRemoveDir with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileRemoveDir raise {
  let msg : FileRemoveDir = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.recursive = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileRemoveDir with fn write(self: FileRemoveDir, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  if self.recursive != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.recursive)
  }
}
pub impl ToJson for FileRemoveDir with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.recursive != Default::default() {
  json["recursive"] = ToJson::to_json(self.recursive)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileRemoveDir with fn from_json(json: Json, path: @json.JsonPath) -> FileRemoveDir raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileRemoveDir"))
  }
  let message : FileRemoveDir = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("recursive", value) => message.recursive = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileRemoveDir with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileRemoveDir with Eq::{not_equal}
pub extend FileRemoveDir with Debug::{to_repr}
pub extend FileRemoveDir with Default::{default}
pub extend FileRemoveDir with @lib.Sized::{size_of}
pub extend FileRemoveDir with @lib.Read::{read, read_with_limit}
pub extend FileRemoveDir with @lib.Write::{write}
pub extend FileRemoveDir with ToJson::{to_json}
pub extend FileRemoveDir with @json.FromJson::{from_json}
pub(all) struct FileRemoveFile {
  mut id : Int
  mut path : String
  mut file_num : Int
} derive(Eq, Debug)
pub impl @lib.Sized for FileRemoveFile with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  size
}
pub impl Default for FileRemoveFile with fn default() -> FileRemoveFile {
  FileRemoveFile::{
    id : Default::default(),
    path : Default::default(),
    file_num : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileRemoveFile::FileRemoveFile(id : Int, path : String, file_num : Int) -> FileRemoveFile {
  FileRemoveFile::{
    id,
    path,
    file_num,
  }
}
pub impl @lib.Read for FileRemoveFile with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileRemoveFile raise {
  let msg : FileRemoveFile = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileRemoveFile with fn write(self: FileRemoveFile, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
  if self.file_num != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_sint32(self.file_num)
  }
}
pub impl ToJson for FileRemoveFile with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  if self.file_num != Default::default() {
  json["fileNum"] = ToJson::to_json(self.file_num)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileRemoveFile with fn from_json(json: Json, path: @json.JsonPath) -> FileRemoveFile raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileRemoveFile"))
  }
  let message : FileRemoveFile = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      ("fileNum", value) => message.file_num = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileRemoveFile with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileRemoveFile with Eq::{not_equal}
pub extend FileRemoveFile with Debug::{to_repr}
pub extend FileRemoveFile with Default::{default}
pub extend FileRemoveFile with @lib.Sized::{size_of}
pub extend FileRemoveFile with @lib.Read::{read, read_with_limit}
pub extend FileRemoveFile with @lib.Write::{write}
pub extend FileRemoveFile with ToJson::{to_json}
pub extend FileRemoveFile with @json.FromJson::{from_json}
pub(all) struct FileDirCreate {
  mut id : Int
  mut path : String
} derive(Eq, Debug)
pub impl @lib.Sized for FileDirCreate with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.path != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.path))
  }
  size
}
pub impl Default for FileDirCreate with fn default() -> FileDirCreate {
  FileDirCreate::{
    id : Default::default(),
    path : Default::default(),
  }
}
#alias(new, deprecated)
pub fn FileDirCreate::FileDirCreate(id : Int, path : String) -> FileDirCreate {
  FileDirCreate::{
    id,
    path,
  }
}
pub impl @lib.Read for FileDirCreate with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> FileDirCreate raise {
  let msg : FileDirCreate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for FileDirCreate with fn write(self: FileDirCreate, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.path)
  }
}
pub impl ToJson for FileDirCreate with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.path != Default::default() {
  json["path"] = ToJson::to_json(self.path)
  }
  Json::object(json)
}
pub impl @json.FromJson for FileDirCreate with fn from_json(json: Json, path: @json.JsonPath) -> FileDirCreate raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for FileDirCreate"))
  }
  let message : FileDirCreate = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("path", value) => message.path = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend FileDirCreate with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend FileDirCreate with Eq::{not_equal}
pub extend FileDirCreate with Debug::{to_repr}
pub extend FileDirCreate with Default::{default}
pub extend FileDirCreate with @lib.Sized::{size_of}
pub extend FileDirCreate with @lib.Read::{read, read_with_limit}
pub extend FileDirCreate with @lib.Write::{write}
pub extend FileDirCreate with ToJson::{to_json}
pub extend FileDirCreate with @json.FromJson::{from_json}
pub(all) struct CliprdrMonitorReady {
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrMonitorReady with fn size_of(_) {
  0
}
pub impl Default for CliprdrMonitorReady with fn default() -> CliprdrMonitorReady {
  CliprdrMonitorReady::{
  }
}
#alias(new, deprecated)
pub fn CliprdrMonitorReady::CliprdrMonitorReady() -> CliprdrMonitorReady {
  CliprdrMonitorReady::{
  }
}
pub impl @lib.Read for CliprdrMonitorReady with fn read_with_limit(_) -> CliprdrMonitorReady noraise {
  Default::default()
}
pub impl @lib.Write for CliprdrMonitorReady with fn write(_, _) -> Unit noraise {
}
pub impl ToJson for CliprdrMonitorReady with fn to_json(_) {
  {}
}
pub impl @json.FromJson for CliprdrMonitorReady with fn from_json(_, _) -> CliprdrMonitorReady noraise {
  Default::default()
}
#deprecated("Use `==` instead")
pub extend CliprdrMonitorReady with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrMonitorReady with Eq::{not_equal}
pub extend CliprdrMonitorReady with Debug::{to_repr}
pub extend CliprdrMonitorReady with Default::{default}
pub extend CliprdrMonitorReady with @lib.Sized::{size_of}
pub extend CliprdrMonitorReady with @lib.Read::{read, read_with_limit}
pub extend CliprdrMonitorReady with @lib.Write::{write}
pub extend CliprdrMonitorReady with ToJson::{to_json}
pub extend CliprdrMonitorReady with @json.FromJson::{from_json}
pub(all) struct CliprdrFormat {
  mut id : Int
  mut format : String
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrFormat with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.id))
  }
  if self.format != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.format))
  }
  size
}
pub impl Default for CliprdrFormat with fn default() -> CliprdrFormat {
  CliprdrFormat::{
    id : Default::default(),
    format : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrFormat::CliprdrFormat(id : Int, format : String) -> CliprdrFormat {
  CliprdrFormat::{
    id,
    format,
  }
}
pub impl @lib.Read for CliprdrFormat with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrFormat raise {
  let msg : CliprdrFormat = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.id = reader |> @lib.read_int32()
      (3, _) => msg.format = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrFormat with fn write(self: CliprdrFormat, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.id)
  }
  if self.format != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.format)
  }
}
pub impl ToJson for CliprdrFormat with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.format != Default::default() {
  json["format"] = ToJson::to_json(self.format)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrFormat with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrFormat raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrFormat"))
  }
  let message : CliprdrFormat = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("format", value) => message.format = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrFormat with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrFormat with Eq::{not_equal}
pub extend CliprdrFormat with Debug::{to_repr}
pub extend CliprdrFormat with Default::{default}
pub extend CliprdrFormat with @lib.Sized::{size_of}
pub extend CliprdrFormat with @lib.Read::{read, read_with_limit}
pub extend CliprdrFormat with @lib.Write::{write}
pub extend CliprdrFormat with ToJson::{to_json}
pub extend CliprdrFormat with @json.FromJson::{from_json}
pub(all) struct CliprdrServerFormatList {
  mut formats : Array[CliprdrFormat]
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrServerFormatList with fn size_of(self) {
  let mut size = 0U
  for s in self.formats {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  size
}
pub impl Default for CliprdrServerFormatList with fn default() -> CliprdrServerFormatList {
  CliprdrServerFormatList::{
    formats : [],
  }
}
#alias(new, deprecated)
pub fn CliprdrServerFormatList::CliprdrServerFormatList(formats : Array[CliprdrFormat]) -> CliprdrServerFormatList {
  CliprdrServerFormatList::{
    formats,
  }
}
pub impl @lib.Read for CliprdrServerFormatList with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrServerFormatList raise {
  let msg : CliprdrServerFormatList = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.formats.push((reader |> @lib.read_message() : CliprdrFormat))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrServerFormatList with fn write(self: CliprdrServerFormatList, writer : &@lib.Writer) -> Unit raise {
  for item in self.formats {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for CliprdrServerFormatList with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.formats != Default::default() {
  json["formats"] = ToJson::to_json(self.formats)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrServerFormatList with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrServerFormatList raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrServerFormatList"))
  }
  let message : CliprdrServerFormatList = Default::default()
  for key, value in obj {
    match (key, value) {
      ("formats", Array(value)) => message.formats = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatList with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatList with Eq::{not_equal}
pub extend CliprdrServerFormatList with Debug::{to_repr}
pub extend CliprdrServerFormatList with Default::{default}
pub extend CliprdrServerFormatList with @lib.Sized::{size_of}
pub extend CliprdrServerFormatList with @lib.Read::{read, read_with_limit}
pub extend CliprdrServerFormatList with @lib.Write::{write}
pub extend CliprdrServerFormatList with ToJson::{to_json}
pub extend CliprdrServerFormatList with @json.FromJson::{from_json}
pub(all) struct CliprdrServerFormatListResponse {
  mut msg_flags : Int
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrServerFormatListResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.msg_flags))
  }
  size
}
pub impl Default for CliprdrServerFormatListResponse with fn default() -> CliprdrServerFormatListResponse {
  CliprdrServerFormatListResponse::{
    msg_flags : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrServerFormatListResponse::CliprdrServerFormatListResponse(msg_flags : Int) -> CliprdrServerFormatListResponse {
  CliprdrServerFormatListResponse::{
    msg_flags,
  }
}
pub impl @lib.Read for CliprdrServerFormatListResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrServerFormatListResponse raise {
  let msg : CliprdrServerFormatListResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.msg_flags = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrServerFormatListResponse with fn write(self: CliprdrServerFormatListResponse, writer : &@lib.Writer) -> Unit raise {
  if self.msg_flags != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.msg_flags)
  }
}
pub impl ToJson for CliprdrServerFormatListResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.msg_flags != Default::default() {
  json["msgFlags"] = ToJson::to_json(self.msg_flags)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrServerFormatListResponse with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrServerFormatListResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrServerFormatListResponse"))
  }
  let message : CliprdrServerFormatListResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("msgFlags", value) => message.msg_flags = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatListResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatListResponse with Eq::{not_equal}
pub extend CliprdrServerFormatListResponse with Debug::{to_repr}
pub extend CliprdrServerFormatListResponse with Default::{default}
pub extend CliprdrServerFormatListResponse with @lib.Sized::{size_of}
pub extend CliprdrServerFormatListResponse with @lib.Read::{read, read_with_limit}
pub extend CliprdrServerFormatListResponse with @lib.Write::{write}
pub extend CliprdrServerFormatListResponse with ToJson::{to_json}
pub extend CliprdrServerFormatListResponse with @json.FromJson::{from_json}
pub(all) struct CliprdrServerFormatDataRequest {
  mut requested_format_id : Int
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrServerFormatDataRequest with fn size_of(self) {
  let mut size = 0U
  if self.requested_format_id != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.requested_format_id))
  }
  size
}
pub impl Default for CliprdrServerFormatDataRequest with fn default() -> CliprdrServerFormatDataRequest {
  CliprdrServerFormatDataRequest::{
    requested_format_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrServerFormatDataRequest::CliprdrServerFormatDataRequest(requested_format_id : Int) -> CliprdrServerFormatDataRequest {
  CliprdrServerFormatDataRequest::{
    requested_format_id,
  }
}
pub impl @lib.Read for CliprdrServerFormatDataRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrServerFormatDataRequest raise {
  let msg : CliprdrServerFormatDataRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.requested_format_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrServerFormatDataRequest with fn write(self: CliprdrServerFormatDataRequest, writer : &@lib.Writer) -> Unit raise {
  if self.requested_format_id != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.requested_format_id)
  }
}
pub impl ToJson for CliprdrServerFormatDataRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.requested_format_id != Default::default() {
  json["requestedFormatId"] = ToJson::to_json(self.requested_format_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrServerFormatDataRequest with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrServerFormatDataRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrServerFormatDataRequest"))
  }
  let message : CliprdrServerFormatDataRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("requestedFormatId", value) => message.requested_format_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatDataRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatDataRequest with Eq::{not_equal}
pub extend CliprdrServerFormatDataRequest with Debug::{to_repr}
pub extend CliprdrServerFormatDataRequest with Default::{default}
pub extend CliprdrServerFormatDataRequest with @lib.Sized::{size_of}
pub extend CliprdrServerFormatDataRequest with @lib.Read::{read, read_with_limit}
pub extend CliprdrServerFormatDataRequest with @lib.Write::{write}
pub extend CliprdrServerFormatDataRequest with ToJson::{to_json}
pub extend CliprdrServerFormatDataRequest with @json.FromJson::{from_json}
pub(all) struct CliprdrServerFormatDataResponse {
  mut msg_flags : Int
  mut format_data : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrServerFormatDataResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.msg_flags))
  }
  if self.format_data != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.format_data))
  }
  size
}
pub impl Default for CliprdrServerFormatDataResponse with fn default() -> CliprdrServerFormatDataResponse {
  CliprdrServerFormatDataResponse::{
    msg_flags : Default::default(),
    format_data : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrServerFormatDataResponse::CliprdrServerFormatDataResponse(msg_flags : Int, format_data : Bytes) -> CliprdrServerFormatDataResponse {
  CliprdrServerFormatDataResponse::{
    msg_flags,
    format_data,
  }
}
pub impl @lib.Read for CliprdrServerFormatDataResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrServerFormatDataResponse raise {
  let msg : CliprdrServerFormatDataResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.msg_flags = reader |> @lib.read_int32()
      (3, _) => msg.format_data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrServerFormatDataResponse with fn write(self: CliprdrServerFormatDataResponse, writer : &@lib.Writer) -> Unit raise {
  if self.msg_flags != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.msg_flags)
  }
  if self.format_data != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_bytes(self.format_data)
  }
}
pub impl ToJson for CliprdrServerFormatDataResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.msg_flags != Default::default() {
  json["msgFlags"] = ToJson::to_json(self.msg_flags)
  }
  if self.format_data != Default::default() {
  json["formatData"] = Json(@lib.base64_encode(self.format_data))
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrServerFormatDataResponse with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrServerFormatDataResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrServerFormatDataResponse"))
  }
  let message : CliprdrServerFormatDataResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("msgFlags", value) => message.msg_flags = @json.from_json(value, path~)
      ("formatData", String(value)) => message.format_data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatDataResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatDataResponse with Eq::{not_equal}
pub extend CliprdrServerFormatDataResponse with Debug::{to_repr}
pub extend CliprdrServerFormatDataResponse with Default::{default}
pub extend CliprdrServerFormatDataResponse with @lib.Sized::{size_of}
pub extend CliprdrServerFormatDataResponse with @lib.Read::{read, read_with_limit}
pub extend CliprdrServerFormatDataResponse with @lib.Write::{write}
pub extend CliprdrServerFormatDataResponse with ToJson::{to_json}
pub extend CliprdrServerFormatDataResponse with @json.FromJson::{from_json}
pub(all) struct CliprdrFileContentsRequest {
  mut stream_id : Int
  mut list_index : Int
  mut dw_flags : Int
  mut n_position_low : Int
  mut n_position_high : Int
  mut cb_requested : Int
  mut have_clip_data_id : Bool
  mut clip_data_id : Int
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrFileContentsRequest with fn size_of(self) {
  let mut size = 0U
  if self.stream_id != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.stream_id))
  }
  if self.list_index != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.list_index))
  }
  if self.dw_flags != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.dw_flags))
  }
  if self.n_position_low != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.n_position_low))
  }
  if self.n_position_high != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.n_position_high))
  }
  if self.cb_requested != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.cb_requested))
  }
  if self.have_clip_data_id != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.have_clip_data_id))
  }
  if self.clip_data_id != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.clip_data_id))
  }
  size
}
pub impl Default for CliprdrFileContentsRequest with fn default() -> CliprdrFileContentsRequest {
  CliprdrFileContentsRequest::{
    stream_id : Default::default(),
    list_index : Default::default(),
    dw_flags : Default::default(),
    n_position_low : Default::default(),
    n_position_high : Default::default(),
    cb_requested : Default::default(),
    have_clip_data_id : Default::default(),
    clip_data_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrFileContentsRequest::CliprdrFileContentsRequest(stream_id : Int, list_index : Int, dw_flags : Int, n_position_low : Int, n_position_high : Int, cb_requested : Int, have_clip_data_id : Bool, clip_data_id : Int) -> CliprdrFileContentsRequest {
  CliprdrFileContentsRequest::{
    stream_id,
    list_index,
    dw_flags,
    n_position_low,
    n_position_high,
    cb_requested,
    have_clip_data_id,
    clip_data_id,
  }
}
pub impl @lib.Read for CliprdrFileContentsRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrFileContentsRequest raise {
  let msg : CliprdrFileContentsRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.stream_id = reader |> @lib.read_int32()
      (3, _) => msg.list_index = reader |> @lib.read_int32()
      (4, _) => msg.dw_flags = reader |> @lib.read_int32()
      (5, _) => msg.n_position_low = reader |> @lib.read_int32()
      (6, _) => msg.n_position_high = reader |> @lib.read_int32()
      (7, _) => msg.cb_requested = reader |> @lib.read_int32()
      (8, _) => msg.have_clip_data_id = reader |> @lib.read_bool()
      (9, _) => msg.clip_data_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrFileContentsRequest with fn write(self: CliprdrFileContentsRequest, writer : &@lib.Writer) -> Unit raise {
  if self.stream_id != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.stream_id)
  }
  if self.list_index != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.list_index)
  }
  if self.dw_flags != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.dw_flags)
  }
  if self.n_position_low != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_int32(self.n_position_low)
  }
  if self.n_position_high != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_int32(self.n_position_high)
  }
  if self.cb_requested != Default::default() {
  writer |> @lib.write_varint(56UL);
  writer |> @lib.write_int32(self.cb_requested)
  }
  if self.have_clip_data_id != Default::default() {
  writer |> @lib.write_varint(64UL);
  writer |> @lib.write_bool(self.have_clip_data_id)
  }
  if self.clip_data_id != Default::default() {
  writer |> @lib.write_varint(72UL);
  writer |> @lib.write_int32(self.clip_data_id)
  }
}
pub impl ToJson for CliprdrFileContentsRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.stream_id != Default::default() {
  json["streamId"] = ToJson::to_json(self.stream_id)
  }
  if self.list_index != Default::default() {
  json["listIndex"] = ToJson::to_json(self.list_index)
  }
  if self.dw_flags != Default::default() {
  json["dwFlags"] = ToJson::to_json(self.dw_flags)
  }
  if self.n_position_low != Default::default() {
  json["nPositionLow"] = ToJson::to_json(self.n_position_low)
  }
  if self.n_position_high != Default::default() {
  json["nPositionHigh"] = ToJson::to_json(self.n_position_high)
  }
  if self.cb_requested != Default::default() {
  json["cbRequested"] = ToJson::to_json(self.cb_requested)
  }
  if self.have_clip_data_id != Default::default() {
  json["haveClipDataId"] = ToJson::to_json(self.have_clip_data_id)
  }
  if self.clip_data_id != Default::default() {
  json["clipDataId"] = ToJson::to_json(self.clip_data_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrFileContentsRequest with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrFileContentsRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrFileContentsRequest"))
  }
  let message : CliprdrFileContentsRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("streamId", value) => message.stream_id = @json.from_json(value, path~)
      ("listIndex", value) => message.list_index = @json.from_json(value, path~)
      ("dwFlags", value) => message.dw_flags = @json.from_json(value, path~)
      ("nPositionLow", value) => message.n_position_low = @json.from_json(value, path~)
      ("nPositionHigh", value) => message.n_position_high = @json.from_json(value, path~)
      ("cbRequested", value) => message.cb_requested = @json.from_json(value, path~)
      ("haveClipDataId", value) => message.have_clip_data_id = @json.from_json(value, path~)
      ("clipDataId", value) => message.clip_data_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrFileContentsRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrFileContentsRequest with Eq::{not_equal}
pub extend CliprdrFileContentsRequest with Debug::{to_repr}
pub extend CliprdrFileContentsRequest with Default::{default}
pub extend CliprdrFileContentsRequest with @lib.Sized::{size_of}
pub extend CliprdrFileContentsRequest with @lib.Read::{read, read_with_limit}
pub extend CliprdrFileContentsRequest with @lib.Write::{write}
pub extend CliprdrFileContentsRequest with ToJson::{to_json}
pub extend CliprdrFileContentsRequest with @json.FromJson::{from_json}
pub(all) struct CliprdrFileContentsResponse {
  mut msg_flags : Int
  mut stream_id : Int
  mut requested_data : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrFileContentsResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.msg_flags))
  }
  if self.stream_id != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.stream_id))
  }
  if self.requested_data != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.requested_data))
  }
  size
}
pub impl Default for CliprdrFileContentsResponse with fn default() -> CliprdrFileContentsResponse {
  CliprdrFileContentsResponse::{
    msg_flags : Default::default(),
    stream_id : Default::default(),
    requested_data : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrFileContentsResponse::CliprdrFileContentsResponse(msg_flags : Int, stream_id : Int, requested_data : Bytes) -> CliprdrFileContentsResponse {
  CliprdrFileContentsResponse::{
    msg_flags,
    stream_id,
    requested_data,
  }
}
pub impl @lib.Read for CliprdrFileContentsResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrFileContentsResponse raise {
  let msg : CliprdrFileContentsResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, _) => msg.msg_flags = reader |> @lib.read_int32()
      (4, _) => msg.stream_id = reader |> @lib.read_int32()
      (5, _) => msg.requested_data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrFileContentsResponse with fn write(self: CliprdrFileContentsResponse, writer : &@lib.Writer) -> Unit raise {
  if self.msg_flags != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.msg_flags)
  }
  if self.stream_id != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.stream_id)
  }
  if self.requested_data != Default::default() {
  writer |> @lib.write_varint(42UL);
  writer |> @lib.write_bytes(self.requested_data)
  }
}
pub impl ToJson for CliprdrFileContentsResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.msg_flags != Default::default() {
  json["msgFlags"] = ToJson::to_json(self.msg_flags)
  }
  if self.stream_id != Default::default() {
  json["streamId"] = ToJson::to_json(self.stream_id)
  }
  if self.requested_data != Default::default() {
  json["requestedData"] = Json(@lib.base64_encode(self.requested_data))
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrFileContentsResponse with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrFileContentsResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrFileContentsResponse"))
  }
  let message : CliprdrFileContentsResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("msgFlags", value) => message.msg_flags = @json.from_json(value, path~)
      ("streamId", value) => message.stream_id = @json.from_json(value, path~)
      ("requestedData", String(value)) => message.requested_data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrFileContentsResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrFileContentsResponse with Eq::{not_equal}
pub extend CliprdrFileContentsResponse with Debug::{to_repr}
pub extend CliprdrFileContentsResponse with Default::{default}
pub extend CliprdrFileContentsResponse with @lib.Sized::{size_of}
pub extend CliprdrFileContentsResponse with @lib.Read::{read, read_with_limit}
pub extend CliprdrFileContentsResponse with @lib.Write::{write}
pub extend CliprdrFileContentsResponse with ToJson::{to_json}
pub extend CliprdrFileContentsResponse with @json.FromJson::{from_json}
pub(all) struct CliprdrTryEmpty {
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrTryEmpty with fn size_of(_) {
  0
}
pub impl Default for CliprdrTryEmpty with fn default() -> CliprdrTryEmpty {
  CliprdrTryEmpty::{
  }
}
#alias(new, deprecated)
pub fn CliprdrTryEmpty::CliprdrTryEmpty() -> CliprdrTryEmpty {
  CliprdrTryEmpty::{
  }
}
pub impl @lib.Read for CliprdrTryEmpty with fn read_with_limit(_) -> CliprdrTryEmpty noraise {
  Default::default()
}
pub impl @lib.Write for CliprdrTryEmpty with fn write(_, _) -> Unit noraise {
}
pub impl ToJson for CliprdrTryEmpty with fn to_json(_) {
  {}
}
pub impl @json.FromJson for CliprdrTryEmpty with fn from_json(_, _) -> CliprdrTryEmpty noraise {
  Default::default()
}
#deprecated("Use `==` instead")
pub extend CliprdrTryEmpty with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrTryEmpty with Eq::{not_equal}
pub extend CliprdrTryEmpty with Debug::{to_repr}
pub extend CliprdrTryEmpty with Default::{default}
pub extend CliprdrTryEmpty with @lib.Sized::{size_of}
pub extend CliprdrTryEmpty with @lib.Read::{read, read_with_limit}
pub extend CliprdrTryEmpty with @lib.Write::{write}
pub extend CliprdrTryEmpty with ToJson::{to_json}
pub extend CliprdrTryEmpty with @json.FromJson::{from_json}
pub(all) struct CliprdrFile {
  mut name : String
  mut size : UInt64
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrFile with fn size_of(self) {
  let mut size = 0U
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.name))
  }
  if self.size != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.size))
  }
  size
}
pub impl Default for CliprdrFile with fn default() -> CliprdrFile {
  CliprdrFile::{
    name : Default::default(),
    size : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CliprdrFile::CliprdrFile(name : String, size : UInt64) -> CliprdrFile {
  CliprdrFile::{
    name,
    size,
  }
}
pub impl @lib.Read for CliprdrFile with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrFile raise {
  let msg : CliprdrFile = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.name = reader |> @lib.read_string()
      (2, _) => msg.size = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrFile with fn write(self: CliprdrFile, writer : &@lib.Writer) -> Unit raise {
  if self.name != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.name)
  }
  if self.size != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint64(self.size)
  }
}
pub impl ToJson for CliprdrFile with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.name != Default::default() {
  json["name"] = ToJson::to_json(self.name)
  }
  if self.size != Default::default() {
  json["size"] = ToJson::to_json(self.size)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrFile with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrFile raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrFile"))
  }
  let message : CliprdrFile = Default::default()
  for key, value in obj {
    match (key, value) {
      ("name", value) => message.name = @json.from_json(value, path~)
      ("size", value) => message.size = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrFile with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrFile with Eq::{not_equal}
pub extend CliprdrFile with Debug::{to_repr}
pub extend CliprdrFile with Default::{default}
pub extend CliprdrFile with @lib.Sized::{size_of}
pub extend CliprdrFile with @lib.Read::{read, read_with_limit}
pub extend CliprdrFile with @lib.Write::{write}
pub extend CliprdrFile with ToJson::{to_json}
pub extend CliprdrFile with @json.FromJson::{from_json}
pub(all) struct CliprdrFiles {
  mut files : Array[CliprdrFile]
} derive(Eq, Debug)
pub impl @lib.Sized for CliprdrFiles with fn size_of(self) {
  let mut size = 0U
  for s in self.files {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}
pub impl Default for CliprdrFiles with fn default() -> CliprdrFiles {
  CliprdrFiles::{
    files : [],
  }
}
#alias(new, deprecated)
pub fn CliprdrFiles::CliprdrFiles(files : Array[CliprdrFile]) -> CliprdrFiles {
  CliprdrFiles::{
    files,
  }
}
pub impl @lib.Read for CliprdrFiles with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CliprdrFiles raise {
  let msg : CliprdrFiles = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.files.push((reader |> @lib.read_message() : CliprdrFile))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CliprdrFiles with fn write(self: CliprdrFiles, writer : &@lib.Writer) -> Unit raise {
  for item in self.files {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for CliprdrFiles with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.files != Default::default() {
  json["files"] = ToJson::to_json(self.files)
  }
  Json::object(json)
}
pub impl @json.FromJson for CliprdrFiles with fn from_json(json: Json, path: @json.JsonPath) -> CliprdrFiles raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CliprdrFiles"))
  }
  let message : CliprdrFiles = Default::default()
  for key, value in obj {
    match (key, value) {
      ("files", Array(value)) => message.files = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CliprdrFiles with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CliprdrFiles with Eq::{not_equal}
pub extend CliprdrFiles with Debug::{to_repr}
pub extend CliprdrFiles with Default::{default}
pub extend CliprdrFiles with @lib.Sized::{size_of}
pub extend CliprdrFiles with @lib.Read::{read, read_with_limit}
pub extend CliprdrFiles with @lib.Write::{write}
pub extend CliprdrFiles with ToJson::{to_json}
pub extend CliprdrFiles with @json.FromJson::{from_json}
pub(all) struct Cliprdr {
  mut union : Cliprdr_Union
} derive(Eq, Debug)
pub(all) enum Cliprdr_Union {
  Ready(CliprdrMonitorReady)
  FormatList(CliprdrServerFormatList)
  FormatListResponse(CliprdrServerFormatListResponse)
  FormatDataRequest(CliprdrServerFormatDataRequest)
  FormatDataResponse(CliprdrServerFormatDataResponse)
  FileContentsRequest(CliprdrFileContentsRequest)
  FileContentsResponse(CliprdrFileContentsResponse)
  TryEmpty(CliprdrTryEmpty)
  Files(CliprdrFiles)
  NotSet
} derive(Eq, Debug)
pub impl Default for Cliprdr_Union with fn default() -> Cliprdr_Union {
  NotSet
}
pub impl @json.FromJson for Cliprdr_Union with fn from_json(json: Json, path: @json.JsonPath) -> Cliprdr_Union raise {
  try { Cliprdr_Union::Ready(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FormatList(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FormatListResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FormatDataRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FormatDataResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FileContentsRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::FileContentsResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::TryEmpty(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Cliprdr_Union::Files(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
Cliprdr_Union::NotSet
}
pub impl ToJson for Cliprdr_Union with fn to_json(self : Cliprdr_Union) -> Json {
  match self {
    Cliprdr_Union::Ready(v) => ToJson::to_json(v)
    Cliprdr_Union::FormatList(v) => ToJson::to_json(v)
    Cliprdr_Union::FormatListResponse(v) => ToJson::to_json(v)
    Cliprdr_Union::FormatDataRequest(v) => ToJson::to_json(v)
    Cliprdr_Union::FormatDataResponse(v) => ToJson::to_json(v)
    Cliprdr_Union::FileContentsRequest(v) => ToJson::to_json(v)
    Cliprdr_Union::FileContentsResponse(v) => ToJson::to_json(v)
    Cliprdr_Union::TryEmpty(v) => ToJson::to_json(v)
    Cliprdr_Union::Files(v) => ToJson::to_json(v)
    Cliprdr_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend Cliprdr_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Cliprdr_Union with Eq::{not_equal}
pub extend Cliprdr_Union with Debug::{to_repr}
pub extend Cliprdr_Union with Default::{default}
pub extend Cliprdr_Union with ToJson::{to_json}
pub extend Cliprdr_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for Cliprdr with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Ready(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    FormatList(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    FormatListResponse(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    FormatDataRequest(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    FormatDataResponse(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    FileContentsRequest(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    FileContentsResponse(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    TryEmpty(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    Files(v) => { size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for Cliprdr with fn default() -> Cliprdr {
  Cliprdr::{
    union : Cliprdr_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn Cliprdr::Cliprdr(union?: Cliprdr_Union = Cliprdr_Union::NotSet) -> Cliprdr {
  Cliprdr::{
    union,
  }
}
pub impl @lib.Read for Cliprdr with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Cliprdr raise {
  let msg : Cliprdr = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrMonitorReady) |> Cliprdr_Union::Ready
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrServerFormatList) |> Cliprdr_Union::FormatList
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrServerFormatListResponse) |> Cliprdr_Union::FormatListResponse
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrServerFormatDataRequest) |> Cliprdr_Union::FormatDataRequest
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrServerFormatDataResponse) |> Cliprdr_Union::FormatDataResponse
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrFileContentsRequest) |> Cliprdr_Union::FileContentsRequest
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrFileContentsResponse) |> Cliprdr_Union::FileContentsResponse
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrTryEmpty) |> Cliprdr_Union::TryEmpty
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CliprdrFiles) |> Cliprdr_Union::Files
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Cliprdr with fn write(self: Cliprdr, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    Cliprdr_Union::Ready(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FormatList(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FormatListResponse(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FormatDataRequest(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FormatDataResponse(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FileContentsRequest(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::FileContentsResponse(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::TryEmpty(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::Files(v) => {
      writer |> @lib.write_varint(74UL)
      writer |> @lib.write_message(v)
     }
    Cliprdr_Union::NotSet => ()
  }
}
pub impl ToJson for Cliprdr with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Ready(v) => json["ready"] = ToJson::to_json(v)
    FormatList(v) => json["formatList"] = ToJson::to_json(v)
    FormatListResponse(v) => json["formatListResponse"] = ToJson::to_json(v)
    FormatDataRequest(v) => json["formatDataRequest"] = ToJson::to_json(v)
    FormatDataResponse(v) => json["formatDataResponse"] = ToJson::to_json(v)
    FileContentsRequest(v) => json["fileContentsRequest"] = ToJson::to_json(v)
    FileContentsResponse(v) => json["fileContentsResponse"] = ToJson::to_json(v)
    TryEmpty(v) => json["tryEmpty"] = ToJson::to_json(v)
    Files(v) => json["files"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for Cliprdr with fn from_json(json: Json, path: @json.JsonPath) -> Cliprdr raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Cliprdr"))
  }
  let message : Cliprdr = Default::default()
  for key, value in obj {
    match (key, value) {
      ("ready", value) => message.union = @json.from_json(value, path~)
      ("formatList", value) => message.union = @json.from_json(value, path~)
      ("formatListResponse", value) => message.union = @json.from_json(value, path~)
      ("formatDataRequest", value) => message.union = @json.from_json(value, path~)
      ("formatDataResponse", value) => message.union = @json.from_json(value, path~)
      ("fileContentsRequest", value) => message.union = @json.from_json(value, path~)
      ("fileContentsResponse", value) => message.union = @json.from_json(value, path~)
      ("tryEmpty", value) => message.union = @json.from_json(value, path~)
      ("files", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Cliprdr with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Cliprdr with Eq::{not_equal}
pub extend Cliprdr with Debug::{to_repr}
pub extend Cliprdr with Default::{default}
pub extend Cliprdr with @lib.Sized::{size_of}
pub extend Cliprdr with @lib.Read::{read, read_with_limit}
pub extend Cliprdr with @lib.Write::{write}
pub extend Cliprdr with ToJson::{to_json}
pub extend Cliprdr with @json.FromJson::{from_json}
pub(all) struct Resolution {
  mut width : Int
  mut height : Int
} derive(Eq, Debug)
pub impl @lib.Sized for Resolution with fn size_of(self) {
  let mut size = 0U
  if self.width != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.width))
  }
  if self.height != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.height))
  }
  size
}
pub impl Default for Resolution with fn default() -> Resolution {
  Resolution::{
    width : Default::default(),
    height : Default::default(),
  }
}
#alias(new, deprecated)
pub fn Resolution::Resolution(width : Int, height : Int) -> Resolution {
  Resolution::{
    width,
    height,
  }
}
pub impl @lib.Read for Resolution with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Resolution raise {
  let msg : Resolution = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.width = reader |> @lib.read_int32()
      (2, _) => msg.height = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Resolution with fn write(self: Resolution, writer : &@lib.Writer) -> Unit raise {
  if self.width != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.height)
  }
}
pub impl ToJson for Resolution with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.width != Default::default() {
  json["width"] = ToJson::to_json(self.width)
  }
  if self.height != Default::default() {
  json["height"] = ToJson::to_json(self.height)
  }
  Json::object(json)
}
pub impl @json.FromJson for Resolution with fn from_json(json: Json, path: @json.JsonPath) -> Resolution raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Resolution"))
  }
  let message : Resolution = Default::default()
  for key, value in obj {
    match (key, value) {
      ("width", value) => message.width = @json.from_json(value, path~)
      ("height", value) => message.height = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Resolution with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Resolution with Eq::{not_equal}
pub extend Resolution with Debug::{to_repr}
pub extend Resolution with Default::{default}
pub extend Resolution with @lib.Sized::{size_of}
pub extend Resolution with @lib.Read::{read, read_with_limit}
pub extend Resolution with @lib.Write::{write}
pub extend Resolution with ToJson::{to_json}
pub extend Resolution with @json.FromJson::{from_json}
pub(all) struct DisplayResolution {
  mut display : Int
  mut resolution : Resolution?
} derive(Eq, Debug)
pub impl @lib.Sized for DisplayResolution with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.display))
  }
  if self.resolution is Some(v) {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
  }
  size
}
pub impl Default for DisplayResolution with fn default() -> DisplayResolution {
  DisplayResolution::{
    display : Default::default(),
    resolution : None,
  }
}
#alias(new, deprecated)
pub fn DisplayResolution::DisplayResolution(display : Int, resolution? : Resolution) -> DisplayResolution {
  DisplayResolution::{
    display,
    resolution,
  }
}
pub impl @lib.Read for DisplayResolution with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> DisplayResolution raise {
  let msg : DisplayResolution = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.resolution = (reader |> @lib.read_message() : Resolution) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for DisplayResolution with fn write(self: DisplayResolution, writer : &@lib.Writer) -> Unit raise {
  if self.display != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.display)
  }
  if self.resolution is Some(v) {
    writer |> @lib.write_varint(18UL);
    writer |> @lib.write_message(v)
  }
}
pub impl ToJson for DisplayResolution with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.display != Default::default() {
  json["display"] = ToJson::to_json(self.display)
  }
  match self.resolution {
      Some(v) => json["resolution"] = ToJson::to_json(v)
      _ => ()
    }
  Json::object(json)
}
pub impl @json.FromJson for DisplayResolution with fn from_json(json: Json, path: @json.JsonPath) -> DisplayResolution raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for DisplayResolution"))
  }
  let message : DisplayResolution = Default::default()
  for key, value in obj {
    match (key, value) {
      ("display", value) => message.display = @json.from_json(value, path~)
      ("resolution", value) => message.resolution = Some(@json.from_json(value, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend DisplayResolution with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend DisplayResolution with Eq::{not_equal}
pub extend DisplayResolution with Debug::{to_repr}
pub extend DisplayResolution with Default::{default}
pub extend DisplayResolution with @lib.Sized::{size_of}
pub extend DisplayResolution with @lib.Read::{read, read_with_limit}
pub extend DisplayResolution with @lib.Write::{write}
pub extend DisplayResolution with ToJson::{to_json}
pub extend DisplayResolution with @json.FromJson::{from_json}
pub(all) struct SupportedResolutions {
  mut resolutions : Array[Resolution]
} derive(Eq, Debug)
pub impl @lib.Sized for SupportedResolutions with fn size_of(self) {
  let mut size = 0U
  for s in self.resolutions {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}
pub impl Default for SupportedResolutions with fn default() -> SupportedResolutions {
  SupportedResolutions::{
    resolutions : [],
  }
}
#alias(new, deprecated)
pub fn SupportedResolutions::SupportedResolutions(resolutions : Array[Resolution]) -> SupportedResolutions {
  SupportedResolutions::{
    resolutions,
  }
}
pub impl @lib.Read for SupportedResolutions with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SupportedResolutions raise {
  let msg : SupportedResolutions = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.resolutions.push((reader |> @lib.read_message() : Resolution))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SupportedResolutions with fn write(self: SupportedResolutions, writer : &@lib.Writer) -> Unit raise {
  for item in self.resolutions {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}
pub impl ToJson for SupportedResolutions with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.resolutions != Default::default() {
  json["resolutions"] = ToJson::to_json(self.resolutions)
  }
  Json::object(json)
}
pub impl @json.FromJson for SupportedResolutions with fn from_json(json: Json, path: @json.JsonPath) -> SupportedResolutions raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SupportedResolutions"))
  }
  let message : SupportedResolutions = Default::default()
  for key, value in obj {
    match (key, value) {
      ("resolutions", Array(value)) => message.resolutions = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SupportedResolutions with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SupportedResolutions with Eq::{not_equal}
pub extend SupportedResolutions with Debug::{to_repr}
pub extend SupportedResolutions with Default::{default}
pub extend SupportedResolutions with @lib.Sized::{size_of}
pub extend SupportedResolutions with @lib.Read::{read, read_with_limit}
pub extend SupportedResolutions with @lib.Write::{write}
pub extend SupportedResolutions with ToJson::{to_json}
pub extend SupportedResolutions with @json.FromJson::{from_json}
pub(all) struct SwitchDisplay {
  mut display : Int
  mut x : Int
  mut y : Int
  mut width : Int
  mut height : Int
  mut cursor_embedded : Bool
  mut resolutions : SupportedResolutions?
  mut original_resolution : Resolution?
} derive(Eq, Debug)
pub impl @lib.Sized for SwitchDisplay with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.display))
  }
  if self.x != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.x)))
  }
  if self.y != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(@lib.SInt(self.y)))
  }
  if self.width != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.width))
  }
  if self.height != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.height))
  }
  if self.cursor_embedded != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.cursor_embedded))
  }
  if self.resolutions is Some(v) {
    size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
  }
  if self.original_resolution is Some(v) {
    size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
  }
  size
}
pub impl Default for SwitchDisplay with fn default() -> SwitchDisplay {
  SwitchDisplay::{
    display : Default::default(),
    x : Default::default(),
    y : Default::default(),
    width : Default::default(),
    height : Default::default(),
    cursor_embedded : Default::default(),
    resolutions : None,
    original_resolution : None,
  }
}
#alias(new, deprecated)
pub fn SwitchDisplay::SwitchDisplay(display : Int, x : Int, y : Int, width : Int, height : Int, cursor_embedded : Bool, resolutions? : SupportedResolutions, original_resolution? : Resolution) -> SwitchDisplay {
  SwitchDisplay::{
    display,
    x,
    y,
    width,
    height,
    cursor_embedded,
    resolutions,
    original_resolution,
  }
}
pub impl @lib.Read for SwitchDisplay with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SwitchDisplay raise {
  let msg : SwitchDisplay = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, _) => msg.x = (reader |> @lib.read_sint32()).0
      (3, _) => msg.y = (reader |> @lib.read_sint32()).0
      (4, _) => msg.width = reader |> @lib.read_int32()
      (5, _) => msg.height = reader |> @lib.read_int32()
      (6, _) => msg.cursor_embedded = reader |> @lib.read_bool()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.resolutions = (reader |> @lib.read_message() : SupportedResolutions) |> Some
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.original_resolution = (reader |> @lib.read_message() : Resolution) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SwitchDisplay with fn write(self: SwitchDisplay, writer : &@lib.Writer) -> Unit raise {
  if self.display != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.display)
  }
  if self.x != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_sint32(self.y)
  }
  if self.width != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_int32(self.height)
  }
  if self.cursor_embedded != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_bool(self.cursor_embedded)
  }
  if self.resolutions is Some(v) {
    writer |> @lib.write_varint(58UL);
    writer |> @lib.write_message(v)
  }
  if self.original_resolution is Some(v) {
    writer |> @lib.write_varint(66UL);
    writer |> @lib.write_message(v)
  }
}
pub impl ToJson for SwitchDisplay with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.display != Default::default() {
  json["display"] = ToJson::to_json(self.display)
  }
  if self.x != Default::default() {
  json["x"] = ToJson::to_json(self.x)
  }
  if self.y != Default::default() {
  json["y"] = ToJson::to_json(self.y)
  }
  if self.width != Default::default() {
  json["width"] = ToJson::to_json(self.width)
  }
  if self.height != Default::default() {
  json["height"] = ToJson::to_json(self.height)
  }
  if self.cursor_embedded != Default::default() {
  json["cursorEmbedded"] = ToJson::to_json(self.cursor_embedded)
  }
  match self.resolutions {
      Some(v) => json["resolutions"] = ToJson::to_json(v)
      _ => ()
    }
  match self.original_resolution {
      Some(v) => json["originalResolution"] = ToJson::to_json(v)
      _ => ()
    }
  Json::object(json)
}
pub impl @json.FromJson for SwitchDisplay with fn from_json(json: Json, path: @json.JsonPath) -> SwitchDisplay raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SwitchDisplay"))
  }
  let message : SwitchDisplay = Default::default()
  for key, value in obj {
    match (key, value) {
      ("display", value) => message.display = @json.from_json(value, path~)
      ("x", value) => message.x = @json.from_json(value, path~)
      ("y", value) => message.y = @json.from_json(value, path~)
      ("width", value) => message.width = @json.from_json(value, path~)
      ("height", value) => message.height = @json.from_json(value, path~)
      ("cursorEmbedded", value) => message.cursor_embedded = @json.from_json(value, path~)
      ("resolutions", value) => message.resolutions = Some(@json.from_json(value, path~))
      ("originalResolution", value) => message.original_resolution = Some(@json.from_json(value, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SwitchDisplay with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SwitchDisplay with Eq::{not_equal}
pub extend SwitchDisplay with Debug::{to_repr}
pub extend SwitchDisplay with Default::{default}
pub extend SwitchDisplay with @lib.Sized::{size_of}
pub extend SwitchDisplay with @lib.Read::{read, read_with_limit}
pub extend SwitchDisplay with @lib.Write::{write}
pub extend SwitchDisplay with ToJson::{to_json}
pub extend SwitchDisplay with @json.FromJson::{from_json}
pub(all) struct CaptureDisplays {
  mut add : Array[Int]
  mut sub : Array[Int]
  mut set : Array[Int]
} derive(Eq, Debug)
pub impl @lib.Sized for CaptureDisplays with fn size_of(self) {
  let mut size = 0U
  if !self.add.is_empty() {
    size += @lib.size_of_length_delimited_field(1U, self.add.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  if !self.sub.is_empty() {
    size += @lib.size_of_length_delimited_field(2U, self.sub.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  if !self.set.is_empty() {
    size += @lib.size_of_length_delimited_field(3U, self.set.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  size
}
pub impl Default for CaptureDisplays with fn default() -> CaptureDisplays {
  CaptureDisplays::{
    add : [],
    sub : [],
    set : [],
  }
}
#alias(new, deprecated)
pub fn CaptureDisplays::CaptureDisplays(add : Array[Int], sub : Array[Int], set : Array[Int]) -> CaptureDisplays {
  CaptureDisplays::{
    add,
    sub,
    set,
  }
}
pub impl @lib.Read for CaptureDisplays with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CaptureDisplays raise {
  let msg : CaptureDisplays = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { msg.add.push_iter((reader |> @lib.read_packed(@lib.read_int32, None)).iter()) }
      (1, @lib.WIRE_TYPE_VARINT) => msg.add.push(reader |> @lib.read_int32())
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { msg.sub.push_iter((reader |> @lib.read_packed(@lib.read_int32, None)).iter()) }
      (2, @lib.WIRE_TYPE_VARINT) => msg.sub.push(reader |> @lib.read_int32())
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { msg.set.push_iter((reader |> @lib.read_packed(@lib.read_int32, None)).iter()) }
      (3, @lib.WIRE_TYPE_VARINT) => msg.set.push(reader |> @lib.read_int32())
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CaptureDisplays with fn write(self: CaptureDisplays, writer : &@lib.Writer) -> Unit raise {
  if !self.add.is_empty() {
    writer |> @lib.write_varint(10UL)
    let size = self.add.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.add {
        writer |> @lib.write_int32(item)
    }
  }
  if !self.sub.is_empty() {
    writer |> @lib.write_varint(18UL)
    let size = self.sub.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.sub {
        writer |> @lib.write_int32(item)
    }
  }
  if !self.set.is_empty() {
    writer |> @lib.write_varint(26UL)
    let size = self.set.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.set {
        writer |> @lib.write_int32(item)
    }
  }
}
pub impl ToJson for CaptureDisplays with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.add != Default::default() {
  json["add"] = ToJson::to_json(self.add)
  }
  if self.sub != Default::default() {
  json["sub"] = ToJson::to_json(self.sub)
  }
  if self.set != Default::default() {
  json["set"] = ToJson::to_json(self.set)
  }
  Json::object(json)
}
pub impl @json.FromJson for CaptureDisplays with fn from_json(json: Json, path: @json.JsonPath) -> CaptureDisplays raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CaptureDisplays"))
  }
  let message : CaptureDisplays = Default::default()
  for key, value in obj {
    match (key, value) {
      ("add", Array(value)) => message.add = value.map(v => 
@json.from_json(v, path~))
      ("sub", Array(value)) => message.sub = value.map(v => 
@json.from_json(v, path~))
      ("set", Array(value)) => message.set = value.map(v => 
@json.from_json(v, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CaptureDisplays with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CaptureDisplays with Eq::{not_equal}
pub extend CaptureDisplays with Debug::{to_repr}
pub extend CaptureDisplays with Default::{default}
pub extend CaptureDisplays with @lib.Sized::{size_of}
pub extend CaptureDisplays with @lib.Read::{read, read_with_limit}
pub extend CaptureDisplays with @lib.Write::{write}
pub extend CaptureDisplays with ToJson::{to_json}
pub extend CaptureDisplays with @json.FromJson::{from_json}
pub(all) struct ToggleVirtualDisplay {
  mut display : Int
  mut on : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for ToggleVirtualDisplay with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.display))
  }
  if self.on != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.on))
  }
  size
}
pub impl Default for ToggleVirtualDisplay with fn default() -> ToggleVirtualDisplay {
  ToggleVirtualDisplay::{
    display : Default::default(),
    on : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ToggleVirtualDisplay::ToggleVirtualDisplay(display : Int, on : Bool) -> ToggleVirtualDisplay {
  ToggleVirtualDisplay::{
    display,
    on,
  }
}
pub impl @lib.Read for ToggleVirtualDisplay with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ToggleVirtualDisplay raise {
  let msg : ToggleVirtualDisplay = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, _) => msg.on = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ToggleVirtualDisplay with fn write(self: ToggleVirtualDisplay, writer : &@lib.Writer) -> Unit raise {
  if self.display != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.display)
  }
  if self.on != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.on)
  }
}
pub impl ToJson for ToggleVirtualDisplay with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.display != Default::default() {
  json["display"] = ToJson::to_json(self.display)
  }
  if self.on != Default::default() {
  json["on"] = ToJson::to_json(self.on)
  }
  Json::object(json)
}
pub impl @json.FromJson for ToggleVirtualDisplay with fn from_json(json: Json, path: @json.JsonPath) -> ToggleVirtualDisplay raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ToggleVirtualDisplay"))
  }
  let message : ToggleVirtualDisplay = Default::default()
  for key, value in obj {
    match (key, value) {
      ("display", value) => message.display = @json.from_json(value, path~)
      ("on", value) => message.on = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ToggleVirtualDisplay with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ToggleVirtualDisplay with Eq::{not_equal}
pub extend ToggleVirtualDisplay with Debug::{to_repr}
pub extend ToggleVirtualDisplay with Default::{default}
pub extend ToggleVirtualDisplay with @lib.Sized::{size_of}
pub extend ToggleVirtualDisplay with @lib.Read::{read, read_with_limit}
pub extend ToggleVirtualDisplay with @lib.Write::{write}
pub extend ToggleVirtualDisplay with ToJson::{to_json}
pub extend ToggleVirtualDisplay with @json.FromJson::{from_json}
pub(all) struct TogglePrivacyMode {
  mut impl_key : String
  mut on : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for TogglePrivacyMode with fn size_of(self) {
  let mut size = 0U
  if self.impl_key != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.impl_key))
  }
  if self.on != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.on))
  }
  size
}
pub impl Default for TogglePrivacyMode with fn default() -> TogglePrivacyMode {
  TogglePrivacyMode::{
    impl_key : Default::default(),
    on : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TogglePrivacyMode::TogglePrivacyMode(impl_key : String, on : Bool) -> TogglePrivacyMode {
  TogglePrivacyMode::{
    impl_key,
    on,
  }
}
pub impl @lib.Read for TogglePrivacyMode with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TogglePrivacyMode raise {
  let msg : TogglePrivacyMode = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.impl_key = reader |> @lib.read_string()
      (2, _) => msg.on = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TogglePrivacyMode with fn write(self: TogglePrivacyMode, writer : &@lib.Writer) -> Unit raise {
  if self.impl_key != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.impl_key)
  }
  if self.on != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.on)
  }
}
pub impl ToJson for TogglePrivacyMode with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.impl_key != Default::default() {
  json["implKey"] = ToJson::to_json(self.impl_key)
  }
  if self.on != Default::default() {
  json["on"] = ToJson::to_json(self.on)
  }
  Json::object(json)
}
pub impl @json.FromJson for TogglePrivacyMode with fn from_json(json: Json, path: @json.JsonPath) -> TogglePrivacyMode raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TogglePrivacyMode"))
  }
  let message : TogglePrivacyMode = Default::default()
  for key, value in obj {
    match (key, value) {
      ("implKey", value) => message.impl_key = @json.from_json(value, path~)
      ("on", value) => message.on = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TogglePrivacyMode with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TogglePrivacyMode with Eq::{not_equal}
pub extend TogglePrivacyMode with Debug::{to_repr}
pub extend TogglePrivacyMode with Default::{default}
pub extend TogglePrivacyMode with @lib.Sized::{size_of}
pub extend TogglePrivacyMode with @lib.Read::{read, read_with_limit}
pub extend TogglePrivacyMode with @lib.Write::{write}
pub extend TogglePrivacyMode with ToJson::{to_json}
pub extend TogglePrivacyMode with @json.FromJson::{from_json}
pub(all) enum PermissionInfo_Permission {
  Keyboard
  Clipboard
  Audio
  File
  Restart
  Recording
  BlockInput
  PrivacyMode
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn PermissionInfo_Permission::to_enum(self : PermissionInfo_Permission) -> @lib.Enum {
  match self {
    PermissionInfo_Permission::Keyboard => 0
    PermissionInfo_Permission::Clipboard => 2
    PermissionInfo_Permission::Audio => 3
    PermissionInfo_Permission::File => 4
    PermissionInfo_Permission::Restart => 5
    PermissionInfo_Permission::Recording => 6
    PermissionInfo_Permission::BlockInput => 7
    PermissionInfo_Permission::PrivacyMode => 8
    PermissionInfo_Permission::Unknown(value) => value
  }
}
pub fn PermissionInfo_Permission::from_enum(i : @lib.Enum) -> PermissionInfo_Permission {
  match i.0 {
    0 => PermissionInfo_Permission::Keyboard
    2 => PermissionInfo_Permission::Clipboard
    3 => PermissionInfo_Permission::Audio
    4 => PermissionInfo_Permission::File
    5 => PermissionInfo_Permission::Restart
    6 => PermissionInfo_Permission::Recording
    7 => PermissionInfo_Permission::BlockInput
    8 => PermissionInfo_Permission::PrivacyMode
    _ => PermissionInfo_Permission::Unknown(i)
  }
}
pub impl Default for PermissionInfo_Permission with fn default() -> PermissionInfo_Permission {
  PermissionInfo_Permission::Keyboard
}
pub impl @lib.Sized for PermissionInfo_Permission with fn size_of(self : PermissionInfo_Permission) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for PermissionInfo_Permission with fn from_json(json: Json, path: @json.JsonPath) -> PermissionInfo_Permission raise {
  match json {
    String("Keyboard") => PermissionInfo_Permission::Keyboard
    String("Clipboard") => PermissionInfo_Permission::Clipboard
    String("Audio") => PermissionInfo_Permission::Audio
    String("File") => PermissionInfo_Permission::File
    String("Restart") => PermissionInfo_Permission::Restart
    String("Recording") => PermissionInfo_Permission::Recording
    String("BlockInput") => PermissionInfo_Permission::BlockInput
    String("PrivacyMode") => PermissionInfo_Permission::PrivacyMode
    Number(0, ..) => PermissionInfo_Permission::Keyboard
    Number(2, ..) => PermissionInfo_Permission::Clipboard
    Number(3, ..) => PermissionInfo_Permission::Audio
    Number(4, ..) => PermissionInfo_Permission::File
    Number(5, ..) => PermissionInfo_Permission::Restart
    Number(6, ..) => PermissionInfo_Permission::Recording
    Number(7, ..) => PermissionInfo_Permission::BlockInput
    Number(8, ..) => PermissionInfo_Permission::PrivacyMode
    Number(value, ..) =>
      if value.trunc() == value {
        PermissionInfo_Permission::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for PermissionInfo_Permission with fn to_json(self : PermissionInfo_Permission) -> Json {
  match self {
    PermissionInfo_Permission::Keyboard => "Keyboard"
    PermissionInfo_Permission::Clipboard => "Clipboard"
    PermissionInfo_Permission::Audio => "Audio"
    PermissionInfo_Permission::File => "File"
    PermissionInfo_Permission::Restart => "Restart"
    PermissionInfo_Permission::Recording => "Recording"
    PermissionInfo_Permission::BlockInput => "BlockInput"
    PermissionInfo_Permission::PrivacyMode => "PrivacyMode"
    PermissionInfo_Permission::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend PermissionInfo_Permission with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PermissionInfo_Permission with Eq::{not_equal}
pub extend PermissionInfo_Permission with Debug::{to_repr}
pub extend PermissionInfo_Permission with Default::{default}
pub extend PermissionInfo_Permission with @lib.Sized::{size_of}
pub extend PermissionInfo_Permission with ToJson::{to_json}
pub extend PermissionInfo_Permission with @json.FromJson::{from_json}
pub(all) struct PermissionInfo {
  mut permission : PermissionInfo_Permission 
  mut enabled : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for PermissionInfo with fn size_of(self) {
  let mut size = 0U
  if self.permission != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.permission))
  }
  if self.enabled != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.enabled))
  }
  size
}
pub impl Default for PermissionInfo with fn default() -> PermissionInfo {
  PermissionInfo::{
    permission : Default::default(),
    enabled : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PermissionInfo::PermissionInfo(permission : PermissionInfo_Permission, enabled : Bool) -> PermissionInfo {
  PermissionInfo::{
    permission,
    enabled,
  }
}
pub impl @lib.Read for PermissionInfo with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PermissionInfo raise {
  let msg : PermissionInfo = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.permission = reader |> @lib.read_enum() |> PermissionInfo_Permission::from_enum
      (2, _) => msg.enabled = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PermissionInfo with fn write(self: PermissionInfo, writer : &@lib.Writer) -> Unit raise {
  if self.permission != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_enum(self.permission.to_enum())
  }
  if self.enabled != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.enabled)
  }
}
pub impl ToJson for PermissionInfo with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.permission != Default::default() {
  json["permission"] = ToJson::to_json(self.permission)
  }
  if self.enabled != Default::default() {
  json["enabled"] = ToJson::to_json(self.enabled)
  }
  Json::object(json)
}
pub impl @json.FromJson for PermissionInfo with fn from_json(json: Json, path: @json.JsonPath) -> PermissionInfo raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PermissionInfo"))
  }
  let message : PermissionInfo = Default::default()
  for key, value in obj {
    match (key, value) {
      ("permission", value) => message.permission = @json.from_json(value, path~)
      ("enabled", value) => message.enabled = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PermissionInfo with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PermissionInfo with Eq::{not_equal}
pub extend PermissionInfo with Debug::{to_repr}
pub extend PermissionInfo with Default::{default}
pub extend PermissionInfo with @lib.Sized::{size_of}
pub extend PermissionInfo with @lib.Read::{read, read_with_limit}
pub extend PermissionInfo with @lib.Write::{write}
pub extend PermissionInfo with ToJson::{to_json}
pub extend PermissionInfo with @json.FromJson::{from_json}
pub(all) enum SupportedDecoding_PreferCodec {
  Auto
  VP9
  H264
  H265
  VP8
  AV1
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn SupportedDecoding_PreferCodec::to_enum(self : SupportedDecoding_PreferCodec) -> @lib.Enum {
  match self {
    SupportedDecoding_PreferCodec::Auto => 0
    SupportedDecoding_PreferCodec::VP9 => 1
    SupportedDecoding_PreferCodec::H264 => 2
    SupportedDecoding_PreferCodec::H265 => 3
    SupportedDecoding_PreferCodec::VP8 => 4
    SupportedDecoding_PreferCodec::AV1 => 5
    SupportedDecoding_PreferCodec::Unknown(value) => value
  }
}
pub fn SupportedDecoding_PreferCodec::from_enum(i : @lib.Enum) -> SupportedDecoding_PreferCodec {
  match i.0 {
    0 => SupportedDecoding_PreferCodec::Auto
    1 => SupportedDecoding_PreferCodec::VP9
    2 => SupportedDecoding_PreferCodec::H264
    3 => SupportedDecoding_PreferCodec::H265
    4 => SupportedDecoding_PreferCodec::VP8
    5 => SupportedDecoding_PreferCodec::AV1
    _ => SupportedDecoding_PreferCodec::Unknown(i)
  }
}
pub impl Default for SupportedDecoding_PreferCodec with fn default() -> SupportedDecoding_PreferCodec {
  SupportedDecoding_PreferCodec::Auto
}
pub impl @lib.Sized for SupportedDecoding_PreferCodec with fn size_of(self : SupportedDecoding_PreferCodec) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for SupportedDecoding_PreferCodec with fn from_json(json: Json, path: @json.JsonPath) -> SupportedDecoding_PreferCodec raise {
  match json {
    String("Auto") => SupportedDecoding_PreferCodec::Auto
    String("VP9") => SupportedDecoding_PreferCodec::VP9
    String("H264") => SupportedDecoding_PreferCodec::H264
    String("H265") => SupportedDecoding_PreferCodec::H265
    String("VP8") => SupportedDecoding_PreferCodec::VP8
    String("AV1") => SupportedDecoding_PreferCodec::AV1
    Number(0, ..) => SupportedDecoding_PreferCodec::Auto
    Number(1, ..) => SupportedDecoding_PreferCodec::VP9
    Number(2, ..) => SupportedDecoding_PreferCodec::H264
    Number(3, ..) => SupportedDecoding_PreferCodec::H265
    Number(4, ..) => SupportedDecoding_PreferCodec::VP8
    Number(5, ..) => SupportedDecoding_PreferCodec::AV1
    Number(value, ..) =>
      if value.trunc() == value {
        SupportedDecoding_PreferCodec::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for SupportedDecoding_PreferCodec with fn to_json(self : SupportedDecoding_PreferCodec) -> Json {
  match self {
    SupportedDecoding_PreferCodec::Auto => "Auto"
    SupportedDecoding_PreferCodec::VP9 => "VP9"
    SupportedDecoding_PreferCodec::H264 => "H264"
    SupportedDecoding_PreferCodec::H265 => "H265"
    SupportedDecoding_PreferCodec::VP8 => "VP8"
    SupportedDecoding_PreferCodec::AV1 => "AV1"
    SupportedDecoding_PreferCodec::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend SupportedDecoding_PreferCodec with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SupportedDecoding_PreferCodec with Eq::{not_equal}
pub extend SupportedDecoding_PreferCodec with Debug::{to_repr}
pub extend SupportedDecoding_PreferCodec with Default::{default}
pub extend SupportedDecoding_PreferCodec with @lib.Sized::{size_of}
pub extend SupportedDecoding_PreferCodec with ToJson::{to_json}
pub extend SupportedDecoding_PreferCodec with @json.FromJson::{from_json}
pub(all) struct SupportedDecoding {
  mut ability_vp9 : Int
  mut ability_h264 : Int
  mut ability_h265 : Int
  mut prefer : SupportedDecoding_PreferCodec 
  mut ability_vp8 : Int
  mut ability_av1 : Int
  mut i444 : CodecAbility?
  mut prefer_chroma : Chroma 
} derive(Eq, Debug)
pub impl @lib.Sized for SupportedDecoding with fn size_of(self) {
  let mut size = 0U
  if self.ability_vp9 != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.ability_vp9))
  }
  if self.ability_h264 != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.ability_h264))
  }
  if self.ability_h265 != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.ability_h265))
  }
  if self.prefer != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.prefer))
  }
  if self.ability_vp8 != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.ability_vp8))
  }
  if self.ability_av1 != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.ability_av1))
  }
  if self.i444 is Some(v) {
    size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
  }
  if self.prefer_chroma != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.prefer_chroma))
  }
  size
}
pub impl Default for SupportedDecoding with fn default() -> SupportedDecoding {
  SupportedDecoding::{
    ability_vp9 : Default::default(),
    ability_h264 : Default::default(),
    ability_h265 : Default::default(),
    prefer : Default::default(),
    ability_vp8 : Default::default(),
    ability_av1 : Default::default(),
    i444 : None,
    prefer_chroma : Default::default(),
  }
}
#alias(new, deprecated)
pub fn SupportedDecoding::SupportedDecoding(ability_vp9 : Int, ability_h264 : Int, ability_h265 : Int, prefer : SupportedDecoding_PreferCodec, ability_vp8 : Int, ability_av1 : Int, i444? : CodecAbility, prefer_chroma : Chroma) -> SupportedDecoding {
  SupportedDecoding::{
    ability_vp9,
    ability_h264,
    ability_h265,
    prefer,
    ability_vp8,
    ability_av1,
    i444,
    prefer_chroma,
  }
}
pub impl @lib.Read for SupportedDecoding with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SupportedDecoding raise {
  let msg : SupportedDecoding = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.ability_vp9 = reader |> @lib.read_int32()
      (2, _) => msg.ability_h264 = reader |> @lib.read_int32()
      (3, _) => msg.ability_h265 = reader |> @lib.read_int32()
      (4, _) => msg.prefer = reader |> @lib.read_enum() |> SupportedDecoding_PreferCodec::from_enum
      (5, _) => msg.ability_vp8 = reader |> @lib.read_int32()
      (6, _) => msg.ability_av1 = reader |> @lib.read_int32()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.i444 = (reader |> @lib.read_message() : CodecAbility) |> Some
      (8, _) => msg.prefer_chroma = reader |> @lib.read_enum() |> Chroma::from_enum
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SupportedDecoding with fn write(self: SupportedDecoding, writer : &@lib.Writer) -> Unit raise {
  if self.ability_vp9 != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.ability_vp9)
  }
  if self.ability_h264 != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.ability_h264)
  }
  if self.ability_h265 != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.ability_h265)
  }
  if self.prefer != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_enum(self.prefer.to_enum())
  }
  if self.ability_vp8 != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_int32(self.ability_vp8)
  }
  if self.ability_av1 != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_int32(self.ability_av1)
  }
  if self.i444 is Some(v) {
    writer |> @lib.write_varint(58UL);
    writer |> @lib.write_message(v)
  }
  if self.prefer_chroma != Default::default() {
  writer |> @lib.write_varint(64UL);
  writer |> @lib.write_enum(self.prefer_chroma.to_enum())
  }
}
pub impl ToJson for SupportedDecoding with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.ability_vp9 != Default::default() {
  json["abilityVp9"] = ToJson::to_json(self.ability_vp9)
  }
  if self.ability_h264 != Default::default() {
  json["abilityH264"] = ToJson::to_json(self.ability_h264)
  }
  if self.ability_h265 != Default::default() {
  json["abilityH265"] = ToJson::to_json(self.ability_h265)
  }
  if self.prefer != Default::default() {
  json["prefer"] = ToJson::to_json(self.prefer)
  }
  if self.ability_vp8 != Default::default() {
  json["abilityVp8"] = ToJson::to_json(self.ability_vp8)
  }
  if self.ability_av1 != Default::default() {
  json["abilityAv1"] = ToJson::to_json(self.ability_av1)
  }
  match self.i444 {
      Some(v) => json["i444"] = ToJson::to_json(v)
      _ => ()
    }
  if self.prefer_chroma != Default::default() {
  json["preferChroma"] = ToJson::to_json(self.prefer_chroma)
  }
  Json::object(json)
}
pub impl @json.FromJson for SupportedDecoding with fn from_json(json: Json, path: @json.JsonPath) -> SupportedDecoding raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SupportedDecoding"))
  }
  let message : SupportedDecoding = Default::default()
  for key, value in obj {
    match (key, value) {
      ("abilityVp9", value) => message.ability_vp9 = @json.from_json(value, path~)
      ("abilityH264", value) => message.ability_h264 = @json.from_json(value, path~)
      ("abilityH265", value) => message.ability_h265 = @json.from_json(value, path~)
      ("prefer", value) => message.prefer = @json.from_json(value, path~)
      ("abilityVp8", value) => message.ability_vp8 = @json.from_json(value, path~)
      ("abilityAv1", value) => message.ability_av1 = @json.from_json(value, path~)
      ("i444", value) => message.i444 = Some(@json.from_json(value, path~))
      ("preferChroma", value) => message.prefer_chroma = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SupportedDecoding with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SupportedDecoding with Eq::{not_equal}
pub extend SupportedDecoding with Debug::{to_repr}
pub extend SupportedDecoding with Default::{default}
pub extend SupportedDecoding with @lib.Sized::{size_of}
pub extend SupportedDecoding with @lib.Read::{read, read_with_limit}
pub extend SupportedDecoding with @lib.Write::{write}
pub extend SupportedDecoding with ToJson::{to_json}
pub extend SupportedDecoding with @json.FromJson::{from_json}
pub(all) enum OptionMessage_BoolOption {
  NotSet
  No
  Yes
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn OptionMessage_BoolOption::to_enum(self : OptionMessage_BoolOption) -> @lib.Enum {
  match self {
    OptionMessage_BoolOption::NotSet => 0
    OptionMessage_BoolOption::No => 1
    OptionMessage_BoolOption::Yes => 2
    OptionMessage_BoolOption::Unknown(value) => value
  }
}
pub fn OptionMessage_BoolOption::from_enum(i : @lib.Enum) -> OptionMessage_BoolOption {
  match i.0 {
    0 => OptionMessage_BoolOption::NotSet
    1 => OptionMessage_BoolOption::No
    2 => OptionMessage_BoolOption::Yes
    _ => OptionMessage_BoolOption::Unknown(i)
  }
}
pub impl Default for OptionMessage_BoolOption with fn default() -> OptionMessage_BoolOption {
  OptionMessage_BoolOption::NotSet
}
pub impl @lib.Sized for OptionMessage_BoolOption with fn size_of(self : OptionMessage_BoolOption) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for OptionMessage_BoolOption with fn from_json(json: Json, path: @json.JsonPath) -> OptionMessage_BoolOption raise {
  match json {
    String("NotSet") => OptionMessage_BoolOption::NotSet
    String("No") => OptionMessage_BoolOption::No
    String("Yes") => OptionMessage_BoolOption::Yes
    Number(0, ..) => OptionMessage_BoolOption::NotSet
    Number(1, ..) => OptionMessage_BoolOption::No
    Number(2, ..) => OptionMessage_BoolOption::Yes
    Number(value, ..) =>
      if value.trunc() == value {
        OptionMessage_BoolOption::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for OptionMessage_BoolOption with fn to_json(self : OptionMessage_BoolOption) -> Json {
  match self {
    OptionMessage_BoolOption::NotSet => "NotSet"
    OptionMessage_BoolOption::No => "No"
    OptionMessage_BoolOption::Yes => "Yes"
    OptionMessage_BoolOption::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend OptionMessage_BoolOption with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend OptionMessage_BoolOption with Eq::{not_equal}
pub extend OptionMessage_BoolOption with Debug::{to_repr}
pub extend OptionMessage_BoolOption with Default::{default}
pub extend OptionMessage_BoolOption with @lib.Sized::{size_of}
pub extend OptionMessage_BoolOption with ToJson::{to_json}
pub extend OptionMessage_BoolOption with @json.FromJson::{from_json}
pub(all) struct OptionMessage {
  mut image_quality : ImageQuality 
  mut lock_after_session_end : OptionMessage_BoolOption 
  mut show_remote_cursor : OptionMessage_BoolOption 
  mut privacy_mode : OptionMessage_BoolOption 
  mut block_input : OptionMessage_BoolOption 
  mut custom_image_quality : Int
  mut disable_audio : OptionMessage_BoolOption 
  mut disable_clipboard : OptionMessage_BoolOption 
  mut enable_file_transfer : OptionMessage_BoolOption 
  mut supported_decoding : SupportedDecoding?
  mut custom_fps : Int
  mut disable_keyboard : OptionMessage_BoolOption 
  mut follow_remote_cursor : OptionMessage_BoolOption 
  mut follow_remote_window : OptionMessage_BoolOption 
  mut disable_camera : OptionMessage_BoolOption 
  mut terminal_persistent : OptionMessage_BoolOption 
  mut show_my_cursor : OptionMessage_BoolOption 
} derive(Eq, Debug)
pub impl @lib.Sized for OptionMessage with fn size_of(self) {
  let mut size = 0U
  if self.image_quality != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.image_quality))
  }
  if self.lock_after_session_end != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.lock_after_session_end))
  }
  if self.show_remote_cursor != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.show_remote_cursor))
  }
  if self.privacy_mode != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.privacy_mode))
  }
  if self.block_input != Default::default() {
    size += @lib.size_of_field(5U, @lib.size_of(self.block_input))
  }
  if self.custom_image_quality != Default::default() {
    size += @lib.size_of_field(6U, @lib.size_of(self.custom_image_quality))
  }
  if self.disable_audio != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.disable_audio))
  }
  if self.disable_clipboard != Default::default() {
    size += @lib.size_of_field(8U, @lib.size_of(self.disable_clipboard))
  }
  if self.enable_file_transfer != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.enable_file_transfer))
  }
  if self.supported_decoding is Some(v) {
    size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
  }
  if self.custom_fps != Default::default() {
    size += @lib.size_of_field(11U, @lib.size_of(self.custom_fps))
  }
  if self.disable_keyboard != Default::default() {
    size += @lib.size_of_field(12U, @lib.size_of(self.disable_keyboard))
  }
  if self.follow_remote_cursor != Default::default() {
    size += @lib.size_of_field(15U, @lib.size_of(self.follow_remote_cursor))
  }
  if self.follow_remote_window != Default::default() {
    size += @lib.size_of_field(16U, @lib.size_of(self.follow_remote_window))
  }
  if self.disable_camera != Default::default() {
    size += @lib.size_of_field(17U, @lib.size_of(self.disable_camera))
  }
  if self.terminal_persistent != Default::default() {
    size += @lib.size_of_field(18U, @lib.size_of(self.terminal_persistent))
  }
  if self.show_my_cursor != Default::default() {
    size += @lib.size_of_field(19U, @lib.size_of(self.show_my_cursor))
  }
  size
}
pub impl Default for OptionMessage with fn default() -> OptionMessage {
  OptionMessage::{
    image_quality : Default::default(),
    lock_after_session_end : Default::default(),
    show_remote_cursor : Default::default(),
    privacy_mode : Default::default(),
    block_input : Default::default(),
    custom_image_quality : Default::default(),
    disable_audio : Default::default(),
    disable_clipboard : Default::default(),
    enable_file_transfer : Default::default(),
    supported_decoding : None,
    custom_fps : Default::default(),
    disable_keyboard : Default::default(),
    follow_remote_cursor : Default::default(),
    follow_remote_window : Default::default(),
    disable_camera : Default::default(),
    terminal_persistent : Default::default(),
    show_my_cursor : Default::default(),
  }
}
#alias(new, deprecated)
pub fn OptionMessage::OptionMessage(image_quality : ImageQuality, lock_after_session_end : OptionMessage_BoolOption, show_remote_cursor : OptionMessage_BoolOption, privacy_mode : OptionMessage_BoolOption, block_input : OptionMessage_BoolOption, custom_image_quality : Int, disable_audio : OptionMessage_BoolOption, disable_clipboard : OptionMessage_BoolOption, enable_file_transfer : OptionMessage_BoolOption, supported_decoding? : SupportedDecoding, custom_fps : Int, disable_keyboard : OptionMessage_BoolOption, follow_remote_cursor : OptionMessage_BoolOption, follow_remote_window : OptionMessage_BoolOption, disable_camera : OptionMessage_BoolOption, terminal_persistent : OptionMessage_BoolOption, show_my_cursor : OptionMessage_BoolOption) -> OptionMessage {
  OptionMessage::{
    image_quality,
    lock_after_session_end,
    show_remote_cursor,
    privacy_mode,
    block_input,
    custom_image_quality,
    disable_audio,
    disable_clipboard,
    enable_file_transfer,
    supported_decoding,
    custom_fps,
    disable_keyboard,
    follow_remote_cursor,
    follow_remote_window,
    disable_camera,
    terminal_persistent,
    show_my_cursor,
  }
}
pub impl @lib.Read for OptionMessage with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> OptionMessage raise {
  let msg : OptionMessage = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.image_quality = reader |> @lib.read_enum() |> ImageQuality::from_enum
      (2, _) => msg.lock_after_session_end = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (3, _) => msg.show_remote_cursor = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (4, _) => msg.privacy_mode = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (5, _) => msg.block_input = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (6, _) => msg.custom_image_quality = reader |> @lib.read_int32()
      (7, _) => msg.disable_audio = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (8, _) => msg.disable_clipboard = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (9, _) => msg.enable_file_transfer = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.supported_decoding = (reader |> @lib.read_message() : SupportedDecoding) |> Some
      (11, _) => msg.custom_fps = reader |> @lib.read_int32()
      (12, _) => msg.disable_keyboard = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (15, _) => msg.follow_remote_cursor = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (16, _) => msg.follow_remote_window = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (17, _) => msg.disable_camera = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (18, _) => msg.terminal_persistent = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      (19, _) => msg.show_my_cursor = reader |> @lib.read_enum() |> OptionMessage_BoolOption::from_enum
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for OptionMessage with fn write(self: OptionMessage, writer : &@lib.Writer) -> Unit raise {
  if self.image_quality != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_enum(self.image_quality.to_enum())
  }
  if self.lock_after_session_end != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_enum(self.lock_after_session_end.to_enum())
  }
  if self.show_remote_cursor != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_enum(self.show_remote_cursor.to_enum())
  }
  if self.privacy_mode != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_enum(self.privacy_mode.to_enum())
  }
  if self.block_input != Default::default() {
  writer |> @lib.write_varint(40UL);
  writer |> @lib.write_enum(self.block_input.to_enum())
  }
  if self.custom_image_quality != Default::default() {
  writer |> @lib.write_varint(48UL);
  writer |> @lib.write_int32(self.custom_image_quality)
  }
  if self.disable_audio != Default::default() {
  writer |> @lib.write_varint(56UL);
  writer |> @lib.write_enum(self.disable_audio.to_enum())
  }
  if self.disable_clipboard != Default::default() {
  writer |> @lib.write_varint(64UL);
  writer |> @lib.write_enum(self.disable_clipboard.to_enum())
  }
  if self.enable_file_transfer != Default::default() {
  writer |> @lib.write_varint(72UL);
  writer |> @lib.write_enum(self.enable_file_transfer.to_enum())
  }
  if self.supported_decoding is Some(v) {
    writer |> @lib.write_varint(82UL);
    writer |> @lib.write_message(v)
  }
  if self.custom_fps != Default::default() {
  writer |> @lib.write_varint(88UL);
  writer |> @lib.write_int32(self.custom_fps)
  }
  if self.disable_keyboard != Default::default() {
  writer |> @lib.write_varint(96UL);
  writer |> @lib.write_enum(self.disable_keyboard.to_enum())
  }
  if self.follow_remote_cursor != Default::default() {
  writer |> @lib.write_varint(120UL);
  writer |> @lib.write_enum(self.follow_remote_cursor.to_enum())
  }
  if self.follow_remote_window != Default::default() {
  writer |> @lib.write_varint(128UL);
  writer |> @lib.write_enum(self.follow_remote_window.to_enum())
  }
  if self.disable_camera != Default::default() {
  writer |> @lib.write_varint(136UL);
  writer |> @lib.write_enum(self.disable_camera.to_enum())
  }
  if self.terminal_persistent != Default::default() {
  writer |> @lib.write_varint(144UL);
  writer |> @lib.write_enum(self.terminal_persistent.to_enum())
  }
  if self.show_my_cursor != Default::default() {
  writer |> @lib.write_varint(152UL);
  writer |> @lib.write_enum(self.show_my_cursor.to_enum())
  }
}
pub impl ToJson for OptionMessage with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.image_quality != Default::default() {
  json["imageQuality"] = ToJson::to_json(self.image_quality)
  }
  if self.lock_after_session_end != Default::default() {
  json["lockAfterSessionEnd"] = ToJson::to_json(self.lock_after_session_end)
  }
  if self.show_remote_cursor != Default::default() {
  json["showRemoteCursor"] = ToJson::to_json(self.show_remote_cursor)
  }
  if self.privacy_mode != Default::default() {
  json["privacyMode"] = ToJson::to_json(self.privacy_mode)
  }
  if self.block_input != Default::default() {
  json["blockInput"] = ToJson::to_json(self.block_input)
  }
  if self.custom_image_quality != Default::default() {
  json["customImageQuality"] = ToJson::to_json(self.custom_image_quality)
  }
  if self.disable_audio != Default::default() {
  json["disableAudio"] = ToJson::to_json(self.disable_audio)
  }
  if self.disable_clipboard != Default::default() {
  json["disableClipboard"] = ToJson::to_json(self.disable_clipboard)
  }
  if self.enable_file_transfer != Default::default() {
  json["enableFileTransfer"] = ToJson::to_json(self.enable_file_transfer)
  }
  match self.supported_decoding {
      Some(v) => json["supportedDecoding"] = ToJson::to_json(v)
      _ => ()
    }
  if self.custom_fps != Default::default() {
  json["customFps"] = ToJson::to_json(self.custom_fps)
  }
  if self.disable_keyboard != Default::default() {
  json["disableKeyboard"] = ToJson::to_json(self.disable_keyboard)
  }
  if self.follow_remote_cursor != Default::default() {
  json["followRemoteCursor"] = ToJson::to_json(self.follow_remote_cursor)
  }
  if self.follow_remote_window != Default::default() {
  json["followRemoteWindow"] = ToJson::to_json(self.follow_remote_window)
  }
  if self.disable_camera != Default::default() {
  json["disableCamera"] = ToJson::to_json(self.disable_camera)
  }
  if self.terminal_persistent != Default::default() {
  json["terminalPersistent"] = ToJson::to_json(self.terminal_persistent)
  }
  if self.show_my_cursor != Default::default() {
  json["showMyCursor"] = ToJson::to_json(self.show_my_cursor)
  }
  Json::object(json)
}
pub impl @json.FromJson for OptionMessage with fn from_json(json: Json, path: @json.JsonPath) -> OptionMessage raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for OptionMessage"))
  }
  let message : OptionMessage = Default::default()
  for key, value in obj {
    match (key, value) {
      ("imageQuality", value) => message.image_quality = @json.from_json(value, path~)
      ("lockAfterSessionEnd", value) => message.lock_after_session_end = @json.from_json(value, path~)
      ("showRemoteCursor", value) => message.show_remote_cursor = @json.from_json(value, path~)
      ("privacyMode", value) => message.privacy_mode = @json.from_json(value, path~)
      ("blockInput", value) => message.block_input = @json.from_json(value, path~)
      ("customImageQuality", value) => message.custom_image_quality = @json.from_json(value, path~)
      ("disableAudio", value) => message.disable_audio = @json.from_json(value, path~)
      ("disableClipboard", value) => message.disable_clipboard = @json.from_json(value, path~)
      ("enableFileTransfer", value) => message.enable_file_transfer = @json.from_json(value, path~)
      ("supportedDecoding", value) => message.supported_decoding = Some(@json.from_json(value, path~))
      ("customFps", value) => message.custom_fps = @json.from_json(value, path~)
      ("disableKeyboard", value) => message.disable_keyboard = @json.from_json(value, path~)
      ("followRemoteCursor", value) => message.follow_remote_cursor = @json.from_json(value, path~)
      ("followRemoteWindow", value) => message.follow_remote_window = @json.from_json(value, path~)
      ("disableCamera", value) => message.disable_camera = @json.from_json(value, path~)
      ("terminalPersistent", value) => message.terminal_persistent = @json.from_json(value, path~)
      ("showMyCursor", value) => message.show_my_cursor = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend OptionMessage with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend OptionMessage with Eq::{not_equal}
pub extend OptionMessage with Debug::{to_repr}
pub extend OptionMessage with Default::{default}
pub extend OptionMessage with @lib.Sized::{size_of}
pub extend OptionMessage with @lib.Read::{read, read_with_limit}
pub extend OptionMessage with @lib.Write::{write}
pub extend OptionMessage with ToJson::{to_json}
pub extend OptionMessage with @json.FromJson::{from_json}
pub(all) struct TestDelay {
  mut time : Int64
  mut from_client : Bool
  mut last_delay : UInt
  mut target_bitrate : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for TestDelay with fn size_of(self) {
  let mut size = 0U
  if self.time != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.time))
  }
  if self.from_client != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.from_client))
  }
  if self.last_delay != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.last_delay))
  }
  if self.target_bitrate != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.target_bitrate))
  }
  size
}
pub impl Default for TestDelay with fn default() -> TestDelay {
  TestDelay::{
    time : Default::default(),
    from_client : Default::default(),
    last_delay : Default::default(),
    target_bitrate : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TestDelay::TestDelay(time : Int64, from_client : Bool, last_delay : UInt, target_bitrate : UInt) -> TestDelay {
  TestDelay::{
    time,
    from_client,
    last_delay,
    target_bitrate,
  }
}
pub impl @lib.Read for TestDelay with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TestDelay raise {
  let msg : TestDelay = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.time = reader |> @lib.read_int64()
      (2, _) => msg.from_client = reader |> @lib.read_bool()
      (3, _) => msg.last_delay = reader |> @lib.read_uint32()
      (4, _) => msg.target_bitrate = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TestDelay with fn write(self: TestDelay, writer : &@lib.Writer) -> Unit raise {
  if self.time != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int64(self.time)
  }
  if self.from_client != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.from_client)
  }
  if self.last_delay != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_uint32(self.last_delay)
  }
  if self.target_bitrate != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint32(self.target_bitrate)
  }
}
pub impl ToJson for TestDelay with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.time != Default::default() {
  json["time"] = ToJson::to_json(self.time)
  }
  if self.from_client != Default::default() {
  json["fromClient"] = ToJson::to_json(self.from_client)
  }
  if self.last_delay != Default::default() {
  json["lastDelay"] = ToJson::to_json(self.last_delay)
  }
  if self.target_bitrate != Default::default() {
  json["targetBitrate"] = ToJson::to_json(self.target_bitrate)
  }
  Json::object(json)
}
pub impl @json.FromJson for TestDelay with fn from_json(json: Json, path: @json.JsonPath) -> TestDelay raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TestDelay"))
  }
  let message : TestDelay = Default::default()
  for key, value in obj {
    match (key, value) {
      ("time", value) => message.time = @json.from_json(value, path~)
      ("fromClient", value) => message.from_client = @json.from_json(value, path~)
      ("lastDelay", value) => message.last_delay = @json.from_json(value, path~)
      ("targetBitrate", value) => message.target_bitrate = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TestDelay with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TestDelay with Eq::{not_equal}
pub extend TestDelay with Debug::{to_repr}
pub extend TestDelay with Default::{default}
pub extend TestDelay with @lib.Sized::{size_of}
pub extend TestDelay with @lib.Read::{read, read_with_limit}
pub extend TestDelay with @lib.Write::{write}
pub extend TestDelay with ToJson::{to_json}
pub extend TestDelay with @json.FromJson::{from_json}
pub(all) struct PublicKey {
  mut asymmetric_value : Bytes
  mut symmetric_value : Bytes
  mut kx_version : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for PublicKey with fn size_of(self) {
  let mut size = 0U
  if self.asymmetric_value != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.asymmetric_value))
  }
  if self.symmetric_value != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.symmetric_value))
  }
  if self.kx_version != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.kx_version))
  }
  size
}
pub impl Default for PublicKey with fn default() -> PublicKey {
  PublicKey::{
    asymmetric_value : Default::default(),
    symmetric_value : Default::default(),
    kx_version : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PublicKey::PublicKey(asymmetric_value : Bytes, symmetric_value : Bytes, kx_version : UInt) -> PublicKey {
  PublicKey::{
    asymmetric_value,
    symmetric_value,
    kx_version,
  }
}
pub impl @lib.Read for PublicKey with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PublicKey raise {
  let msg : PublicKey = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.asymmetric_value = reader |> @lib.read_bytes()
      (2, _) => msg.symmetric_value = reader |> @lib.read_bytes()
      (3, _) => msg.kx_version = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PublicKey with fn write(self: PublicKey, writer : &@lib.Writer) -> Unit raise {
  if self.asymmetric_value != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.asymmetric_value)
  }
  if self.symmetric_value != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.symmetric_value)
  }
  if self.kx_version != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_uint32(self.kx_version)
  }
}
pub impl ToJson for PublicKey with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.asymmetric_value != Default::default() {
  json["asymmetricValue"] = Json(@lib.base64_encode(self.asymmetric_value))
  }
  if self.symmetric_value != Default::default() {
  json["symmetricValue"] = Json(@lib.base64_encode(self.symmetric_value))
  }
  if self.kx_version != Default::default() {
  json["kxVersion"] = ToJson::to_json(self.kx_version)
  }
  Json::object(json)
}
pub impl @json.FromJson for PublicKey with fn from_json(json: Json, path: @json.JsonPath) -> PublicKey raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PublicKey"))
  }
  let message : PublicKey = Default::default()
  for key, value in obj {
    match (key, value) {
      ("asymmetricValue", String(value)) => message.asymmetric_value = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("symmetricValue", String(value)) => message.symmetric_value = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("kxVersion", value) => message.kx_version = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PublicKey with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PublicKey with Eq::{not_equal}
pub extend PublicKey with Debug::{to_repr}
pub extend PublicKey with Default::{default}
pub extend PublicKey with @lib.Sized::{size_of}
pub extend PublicKey with @lib.Read::{read, read_with_limit}
pub extend PublicKey with @lib.Write::{write}
pub extend PublicKey with ToJson::{to_json}
pub extend PublicKey with @json.FromJson::{from_json}
pub(all) struct SignedId {
  mut id : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for SignedId with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  size
}
pub impl Default for SignedId with fn default() -> SignedId {
  SignedId::{
    id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn SignedId::SignedId(id : Bytes) -> SignedId {
  SignedId::{
    id,
  }
}
pub impl @lib.Read for SignedId with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SignedId raise {
  let msg : SignedId = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SignedId with fn write(self: SignedId, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.id)
  }
}
pub impl ToJson for SignedId with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = Json(@lib.base64_encode(self.id))
  }
  Json::object(json)
}
pub impl @json.FromJson for SignedId with fn from_json(json: Json, path: @json.JsonPath) -> SignedId raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SignedId"))
  }
  let message : SignedId = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", String(value)) => message.id = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SignedId with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SignedId with Eq::{not_equal}
pub extend SignedId with Debug::{to_repr}
pub extend SignedId with Default::{default}
pub extend SignedId with @lib.Sized::{size_of}
pub extend SignedId with @lib.Read::{read, read_with_limit}
pub extend SignedId with @lib.Write::{write}
pub extend SignedId with ToJson::{to_json}
pub extend SignedId with @json.FromJson::{from_json}
pub(all) struct AudioFormat {
  mut sample_rate : UInt
  mut channels : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for AudioFormat with fn size_of(self) {
  let mut size = 0U
  if self.sample_rate != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.sample_rate))
  }
  if self.channels != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.channels))
  }
  size
}
pub impl Default for AudioFormat with fn default() -> AudioFormat {
  AudioFormat::{
    sample_rate : Default::default(),
    channels : Default::default(),
  }
}
#alias(new, deprecated)
pub fn AudioFormat::AudioFormat(sample_rate : UInt, channels : UInt) -> AudioFormat {
  AudioFormat::{
    sample_rate,
    channels,
  }
}
pub impl @lib.Read for AudioFormat with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> AudioFormat raise {
  let msg : AudioFormat = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.sample_rate = reader |> @lib.read_uint32()
      (2, _) => msg.channels = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for AudioFormat with fn write(self: AudioFormat, writer : &@lib.Writer) -> Unit raise {
  if self.sample_rate != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_uint32(self.sample_rate)
  }
  if self.channels != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint32(self.channels)
  }
}
pub impl ToJson for AudioFormat with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.sample_rate != Default::default() {
  json["sampleRate"] = ToJson::to_json(self.sample_rate)
  }
  if self.channels != Default::default() {
  json["channels"] = ToJson::to_json(self.channels)
  }
  Json::object(json)
}
pub impl @json.FromJson for AudioFormat with fn from_json(json: Json, path: @json.JsonPath) -> AudioFormat raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for AudioFormat"))
  }
  let message : AudioFormat = Default::default()
  for key, value in obj {
    match (key, value) {
      ("sampleRate", value) => message.sample_rate = @json.from_json(value, path~)
      ("channels", value) => message.channels = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend AudioFormat with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend AudioFormat with Eq::{not_equal}
pub extend AudioFormat with Debug::{to_repr}
pub extend AudioFormat with Default::{default}
pub extend AudioFormat with @lib.Sized::{size_of}
pub extend AudioFormat with @lib.Read::{read, read_with_limit}
pub extend AudioFormat with @lib.Write::{write}
pub extend AudioFormat with ToJson::{to_json}
pub extend AudioFormat with @json.FromJson::{from_json}
pub(all) struct AudioFrame {
  mut data : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for AudioFrame with fn size_of(self) {
  let mut size = 0U
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.data))
  }
  size
}
pub impl Default for AudioFrame with fn default() -> AudioFrame {
  AudioFrame::{
    data : Default::default(),
  }
}
#alias(new, deprecated)
pub fn AudioFrame::AudioFrame(data : Bytes) -> AudioFrame {
  AudioFrame::{
    data,
  }
}
pub impl @lib.Read for AudioFrame with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> AudioFrame raise {
  let msg : AudioFrame = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for AudioFrame with fn write(self: AudioFrame, writer : &@lib.Writer) -> Unit raise {
  if self.data != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.data)
  }
}
pub impl ToJson for AudioFrame with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  Json::object(json)
}
pub impl @json.FromJson for AudioFrame with fn from_json(json: Json, path: @json.JsonPath) -> AudioFrame raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for AudioFrame"))
  }
  let message : AudioFrame = Default::default()
  for key, value in obj {
    match (key, value) {
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend AudioFrame with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend AudioFrame with Eq::{not_equal}
pub extend AudioFrame with Debug::{to_repr}
pub extend AudioFrame with Default::{default}
pub extend AudioFrame with @lib.Sized::{size_of}
pub extend AudioFrame with @lib.Read::{read, read_with_limit}
pub extend AudioFrame with @lib.Write::{write}
pub extend AudioFrame with ToJson::{to_json}
pub extend AudioFrame with @json.FromJson::{from_json}
pub(all) struct MessageBox {
  mut msgtype : String
  mut title : String
  mut text : String
  mut link : String
} derive(Eq, Debug)
pub impl @lib.Sized for MessageBox with fn size_of(self) {
  let mut size = 0U
  if self.msgtype != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.msgtype))
  }
  if self.title != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.title))
  }
  if self.text != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.text))
  }
  if self.link != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.link))
  }
  size
}
pub impl Default for MessageBox with fn default() -> MessageBox {
  MessageBox::{
    msgtype : Default::default(),
    title : Default::default(),
    text : Default::default(),
    link : Default::default(),
  }
}
#alias(new, deprecated)
pub fn MessageBox::MessageBox(msgtype : String, title : String, text : String, link : String) -> MessageBox {
  MessageBox::{
    msgtype,
    title,
    text,
    link,
  }
}
pub impl @lib.Read for MessageBox with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> MessageBox raise {
  let msg : MessageBox = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.msgtype = reader |> @lib.read_string()
      (2, _) => msg.title = reader |> @lib.read_string()
      (3, _) => msg.text = reader |> @lib.read_string()
      (4, _) => msg.link = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for MessageBox with fn write(self: MessageBox, writer : &@lib.Writer) -> Unit raise {
  if self.msgtype != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.msgtype)
  }
  if self.title != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.title)
  }
  if self.text != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.text)
  }
  if self.link != Default::default() {
  writer |> @lib.write_varint(34UL);
  writer |> @lib.write_string(self.link)
  }
}
pub impl ToJson for MessageBox with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.msgtype != Default::default() {
  json["msgtype"] = ToJson::to_json(self.msgtype)
  }
  if self.title != Default::default() {
  json["title"] = ToJson::to_json(self.title)
  }
  if self.text != Default::default() {
  json["text"] = ToJson::to_json(self.text)
  }
  if self.link != Default::default() {
  json["link"] = ToJson::to_json(self.link)
  }
  Json::object(json)
}
pub impl @json.FromJson for MessageBox with fn from_json(json: Json, path: @json.JsonPath) -> MessageBox raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for MessageBox"))
  }
  let message : MessageBox = Default::default()
  for key, value in obj {
    match (key, value) {
      ("msgtype", value) => message.msgtype = @json.from_json(value, path~)
      ("title", value) => message.title = @json.from_json(value, path~)
      ("text", value) => message.text = @json.from_json(value, path~)
      ("link", value) => message.link = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend MessageBox with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend MessageBox with Eq::{not_equal}
pub extend MessageBox with Debug::{to_repr}
pub extend MessageBox with Default::{default}
pub extend MessageBox with @lib.Sized::{size_of}
pub extend MessageBox with @lib.Read::{read, read_with_limit}
pub extend MessageBox with @lib.Write::{write}
pub extend MessageBox with ToJson::{to_json}
pub extend MessageBox with @json.FromJson::{from_json}
pub(all) enum BackNotification_BlockInputState {
  BlkStateUnknown
  BlkOnSucceeded
  BlkOnFailed
  BlkOffSucceeded
  BlkOffFailed
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn BackNotification_BlockInputState::to_enum(self : BackNotification_BlockInputState) -> @lib.Enum {
  match self {
    BackNotification_BlockInputState::BlkStateUnknown => 0
    BackNotification_BlockInputState::BlkOnSucceeded => 2
    BackNotification_BlockInputState::BlkOnFailed => 3
    BackNotification_BlockInputState::BlkOffSucceeded => 4
    BackNotification_BlockInputState::BlkOffFailed => 5
    BackNotification_BlockInputState::Unknown(value) => value
  }
}
pub fn BackNotification_BlockInputState::from_enum(i : @lib.Enum) -> BackNotification_BlockInputState {
  match i.0 {
    0 => BackNotification_BlockInputState::BlkStateUnknown
    2 => BackNotification_BlockInputState::BlkOnSucceeded
    3 => BackNotification_BlockInputState::BlkOnFailed
    4 => BackNotification_BlockInputState::BlkOffSucceeded
    5 => BackNotification_BlockInputState::BlkOffFailed
    _ => BackNotification_BlockInputState::Unknown(i)
  }
}
pub impl Default for BackNotification_BlockInputState with fn default() -> BackNotification_BlockInputState {
  BackNotification_BlockInputState::BlkStateUnknown
}
pub impl @lib.Sized for BackNotification_BlockInputState with fn size_of(self : BackNotification_BlockInputState) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for BackNotification_BlockInputState with fn from_json(json: Json, path: @json.JsonPath) -> BackNotification_BlockInputState raise {
  match json {
    String("BlkStateUnknown") => BackNotification_BlockInputState::BlkStateUnknown
    String("BlkOnSucceeded") => BackNotification_BlockInputState::BlkOnSucceeded
    String("BlkOnFailed") => BackNotification_BlockInputState::BlkOnFailed
    String("BlkOffSucceeded") => BackNotification_BlockInputState::BlkOffSucceeded
    String("BlkOffFailed") => BackNotification_BlockInputState::BlkOffFailed
    Number(0, ..) => BackNotification_BlockInputState::BlkStateUnknown
    Number(2, ..) => BackNotification_BlockInputState::BlkOnSucceeded
    Number(3, ..) => BackNotification_BlockInputState::BlkOnFailed
    Number(4, ..) => BackNotification_BlockInputState::BlkOffSucceeded
    Number(5, ..) => BackNotification_BlockInputState::BlkOffFailed
    Number(value, ..) =>
      if value.trunc() == value {
        BackNotification_BlockInputState::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for BackNotification_BlockInputState with fn to_json(self : BackNotification_BlockInputState) -> Json {
  match self {
    BackNotification_BlockInputState::BlkStateUnknown => "BlkStateUnknown"
    BackNotification_BlockInputState::BlkOnSucceeded => "BlkOnSucceeded"
    BackNotification_BlockInputState::BlkOnFailed => "BlkOnFailed"
    BackNotification_BlockInputState::BlkOffSucceeded => "BlkOffSucceeded"
    BackNotification_BlockInputState::BlkOffFailed => "BlkOffFailed"
    BackNotification_BlockInputState::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend BackNotification_BlockInputState with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend BackNotification_BlockInputState with Eq::{not_equal}
pub extend BackNotification_BlockInputState with Debug::{to_repr}
pub extend BackNotification_BlockInputState with Default::{default}
pub extend BackNotification_BlockInputState with @lib.Sized::{size_of}
pub extend BackNotification_BlockInputState with ToJson::{to_json}
pub extend BackNotification_BlockInputState with @json.FromJson::{from_json}
pub(all) enum BackNotification_PrivacyModeState {
  PrvStateUnknown
  PrvOnByOther
  PrvNotSupported
  PrvOnSucceeded
  PrvOnFailedDenied
  PrvOnFailedPlugin
  PrvOnFailed
  PrvOffSucceeded
  PrvOffByPeer
  PrvOffFailed
  PrvOffUnknown
  Unknown(@lib.Enum)
} derive(Eq, Debug)
pub fn BackNotification_PrivacyModeState::to_enum(self : BackNotification_PrivacyModeState) -> @lib.Enum {
  match self {
    BackNotification_PrivacyModeState::PrvStateUnknown => 0
    BackNotification_PrivacyModeState::PrvOnByOther => 2
    BackNotification_PrivacyModeState::PrvNotSupported => 3
    BackNotification_PrivacyModeState::PrvOnSucceeded => 4
    BackNotification_PrivacyModeState::PrvOnFailedDenied => 5
    BackNotification_PrivacyModeState::PrvOnFailedPlugin => 6
    BackNotification_PrivacyModeState::PrvOnFailed => 7
    BackNotification_PrivacyModeState::PrvOffSucceeded => 8
    BackNotification_PrivacyModeState::PrvOffByPeer => 9
    BackNotification_PrivacyModeState::PrvOffFailed => 10
    BackNotification_PrivacyModeState::PrvOffUnknown => 11
    BackNotification_PrivacyModeState::Unknown(value) => value
  }
}
pub fn BackNotification_PrivacyModeState::from_enum(i : @lib.Enum) -> BackNotification_PrivacyModeState {
  match i.0 {
    0 => BackNotification_PrivacyModeState::PrvStateUnknown
    2 => BackNotification_PrivacyModeState::PrvOnByOther
    3 => BackNotification_PrivacyModeState::PrvNotSupported
    4 => BackNotification_PrivacyModeState::PrvOnSucceeded
    5 => BackNotification_PrivacyModeState::PrvOnFailedDenied
    6 => BackNotification_PrivacyModeState::PrvOnFailedPlugin
    7 => BackNotification_PrivacyModeState::PrvOnFailed
    8 => BackNotification_PrivacyModeState::PrvOffSucceeded
    9 => BackNotification_PrivacyModeState::PrvOffByPeer
    10 => BackNotification_PrivacyModeState::PrvOffFailed
    11 => BackNotification_PrivacyModeState::PrvOffUnknown
    _ => BackNotification_PrivacyModeState::Unknown(i)
  }
}
pub impl Default for BackNotification_PrivacyModeState with fn default() -> BackNotification_PrivacyModeState {
  BackNotification_PrivacyModeState::PrvStateUnknown
}
pub impl @lib.Sized for BackNotification_PrivacyModeState with fn size_of(self : BackNotification_PrivacyModeState) {
  @lib.Sized::size_of(self.to_enum())
}
pub impl @json.FromJson for BackNotification_PrivacyModeState with fn from_json(json: Json, path: @json.JsonPath) -> BackNotification_PrivacyModeState raise {
  match json {
    String("PrvStateUnknown") => BackNotification_PrivacyModeState::PrvStateUnknown
    String("PrvOnByOther") => BackNotification_PrivacyModeState::PrvOnByOther
    String("PrvNotSupported") => BackNotification_PrivacyModeState::PrvNotSupported
    String("PrvOnSucceeded") => BackNotification_PrivacyModeState::PrvOnSucceeded
    String("PrvOnFailedDenied") => BackNotification_PrivacyModeState::PrvOnFailedDenied
    String("PrvOnFailedPlugin") => BackNotification_PrivacyModeState::PrvOnFailedPlugin
    String("PrvOnFailed") => BackNotification_PrivacyModeState::PrvOnFailed
    String("PrvOffSucceeded") => BackNotification_PrivacyModeState::PrvOffSucceeded
    String("PrvOffByPeer") => BackNotification_PrivacyModeState::PrvOffByPeer
    String("PrvOffFailed") => BackNotification_PrivacyModeState::PrvOffFailed
    String("PrvOffUnknown") => BackNotification_PrivacyModeState::PrvOffUnknown
    Number(0, ..) => BackNotification_PrivacyModeState::PrvStateUnknown
    Number(2, ..) => BackNotification_PrivacyModeState::PrvOnByOther
    Number(3, ..) => BackNotification_PrivacyModeState::PrvNotSupported
    Number(4, ..) => BackNotification_PrivacyModeState::PrvOnSucceeded
    Number(5, ..) => BackNotification_PrivacyModeState::PrvOnFailedDenied
    Number(6, ..) => BackNotification_PrivacyModeState::PrvOnFailedPlugin
    Number(7, ..) => BackNotification_PrivacyModeState::PrvOnFailed
    Number(8, ..) => BackNotification_PrivacyModeState::PrvOffSucceeded
    Number(9, ..) => BackNotification_PrivacyModeState::PrvOffByPeer
    Number(10, ..) => BackNotification_PrivacyModeState::PrvOffFailed
    Number(11, ..) => BackNotification_PrivacyModeState::PrvOffUnknown
    Number(value, ..) =>
      if value.trunc() == value {
        BackNotification_PrivacyModeState::Unknown(@lib.Enum(value.to_uint()))
      } else {
        raise @json.JsonDecodeError((path, "Expected an integer number or string for enum"))
      }
    _ =>  raise @json.JsonDecodeError((path, "Expected a number or string for enum"))
  }
}
pub impl ToJson for BackNotification_PrivacyModeState with fn to_json(self : BackNotification_PrivacyModeState) -> Json {
  match self {
    BackNotification_PrivacyModeState::PrvStateUnknown => "PrvStateUnknown"
    BackNotification_PrivacyModeState::PrvOnByOther => "PrvOnByOther"
    BackNotification_PrivacyModeState::PrvNotSupported => "PrvNotSupported"
    BackNotification_PrivacyModeState::PrvOnSucceeded => "PrvOnSucceeded"
    BackNotification_PrivacyModeState::PrvOnFailedDenied => "PrvOnFailedDenied"
    BackNotification_PrivacyModeState::PrvOnFailedPlugin => "PrvOnFailedPlugin"
    BackNotification_PrivacyModeState::PrvOnFailed => "PrvOnFailed"
    BackNotification_PrivacyModeState::PrvOffSucceeded => "PrvOffSucceeded"
    BackNotification_PrivacyModeState::PrvOffByPeer => "PrvOffByPeer"
    BackNotification_PrivacyModeState::PrvOffFailed => "PrvOffFailed"
    BackNotification_PrivacyModeState::PrvOffUnknown => "PrvOffUnknown"
    BackNotification_PrivacyModeState::Unknown(value) => Json(value.0)
  }
}
#deprecated("Use `==` instead")
pub extend BackNotification_PrivacyModeState with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend BackNotification_PrivacyModeState with Eq::{not_equal}
pub extend BackNotification_PrivacyModeState with Debug::{to_repr}
pub extend BackNotification_PrivacyModeState with Default::{default}
pub extend BackNotification_PrivacyModeState with @lib.Sized::{size_of}
pub extend BackNotification_PrivacyModeState with ToJson::{to_json}
pub extend BackNotification_PrivacyModeState with @json.FromJson::{from_json}
pub(all) struct BackNotification {
  mut details : String
  mut impl_key : String
  mut union : BackNotification_Union
} derive(Eq, Debug)
pub(all) enum BackNotification_Union {
  PrivacyModeState(BackNotification_PrivacyModeState)
  BlockInputState(BackNotification_BlockInputState)
  NotSet
} derive(Eq, Debug)
pub impl Default for BackNotification_Union with fn default() -> BackNotification_Union {
  NotSet
}
pub impl @json.FromJson for BackNotification_Union with fn from_json(json: Json, path: @json.JsonPath) -> BackNotification_Union raise {
  try { BackNotification_Union::PrivacyModeState(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { BackNotification_Union::BlockInputState(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
BackNotification_Union::NotSet
}
pub impl ToJson for BackNotification_Union with fn to_json(self : BackNotification_Union) -> Json {
  match self {
    BackNotification_Union::PrivacyModeState(v) => ToJson::to_json(v)
    BackNotification_Union::BlockInputState(v) => ToJson::to_json(v)
    BackNotification_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend BackNotification_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend BackNotification_Union with Eq::{not_equal}
pub extend BackNotification_Union with Debug::{to_repr}
pub extend BackNotification_Union with Default::{default}
pub extend BackNotification_Union with ToJson::{to_json}
pub extend BackNotification_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for BackNotification with fn size_of(self) {
  let mut size = 0U
  if self.details != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.details))
  }
  if self.impl_key != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.impl_key))
  }
  match self.union {
    PrivacyModeState(v) => { size += @lib.size_of_field(1U, @lib.size_of(v)) }
    BlockInputState(v) => { size += @lib.size_of_field(2U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for BackNotification with fn default() -> BackNotification {
  BackNotification::{
    details : Default::default(),
    impl_key : Default::default(),
    union : BackNotification_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn BackNotification::BackNotification(details : String, impl_key : String, union?: BackNotification_Union = BackNotification_Union::NotSet) -> BackNotification {
  BackNotification::{
    details,
    impl_key,
    union,
  }
}
pub impl @lib.Read for BackNotification with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> BackNotification raise {
  let msg : BackNotification = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, _) => msg.details = reader |> @lib.read_string()
      (4, _) => msg.impl_key = reader |> @lib.read_string()
      (1, _) => msg.union = reader |> @lib.read_enum() |> BackNotification_PrivacyModeState::from_enum |> BackNotification_Union::PrivacyModeState
      (2, _) => msg.union = reader |> @lib.read_enum() |> BackNotification_BlockInputState::from_enum |> BackNotification_Union::BlockInputState
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for BackNotification with fn write(self: BackNotification, writer : &@lib.Writer) -> Unit raise {
  if self.details != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.details)
  }
  if self.impl_key != Default::default() {
  writer |> @lib.write_varint(34UL);
  writer |> @lib.write_string(self.impl_key)
  }
  match self.union {
    BackNotification_Union::PrivacyModeState(v) => {
      writer |> @lib.write_varint(8UL)
      writer |> @lib.write_enum(v.to_enum())
     }
    BackNotification_Union::BlockInputState(v) => {
      writer |> @lib.write_varint(16UL)
      writer |> @lib.write_enum(v.to_enum())
     }
    BackNotification_Union::NotSet => ()
  }
}
pub impl ToJson for BackNotification with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.details != Default::default() {
  json["details"] = ToJson::to_json(self.details)
  }
  if self.impl_key != Default::default() {
  json["implKey"] = ToJson::to_json(self.impl_key)
  }
  match self.union {
    NotSet => ()
    PrivacyModeState(v) => json["privacyModeState"] = ToJson::to_json(v)
    BlockInputState(v) => json["blockInputState"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for BackNotification with fn from_json(json: Json, path: @json.JsonPath) -> BackNotification raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for BackNotification"))
  }
  let message : BackNotification = Default::default()
  for key, value in obj {
    match (key, value) {
      ("details", value) => message.details = @json.from_json(value, path~)
      ("implKey", value) => message.impl_key = @json.from_json(value, path~)
      ("privacyModeState", value) => message.union = @json.from_json(value, path~)
      ("blockInputState", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend BackNotification with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend BackNotification with Eq::{not_equal}
pub extend BackNotification with Debug::{to_repr}
pub extend BackNotification with Default::{default}
pub extend BackNotification with @lib.Sized::{size_of}
pub extend BackNotification with @lib.Read::{read, read_with_limit}
pub extend BackNotification with @lib.Write::{write}
pub extend BackNotification with ToJson::{to_json}
pub extend BackNotification with @json.FromJson::{from_json}
pub(all) struct ElevationRequestWithLogon {
  mut username : String
  mut password : String
} derive(Eq, Debug)
pub impl @lib.Sized for ElevationRequestWithLogon with fn size_of(self) {
  let mut size = 0U
  if self.username != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.username))
  }
  if self.password != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.password))
  }
  size
}
pub impl Default for ElevationRequestWithLogon with fn default() -> ElevationRequestWithLogon {
  ElevationRequestWithLogon::{
    username : Default::default(),
    password : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ElevationRequestWithLogon::ElevationRequestWithLogon(username : String, password : String) -> ElevationRequestWithLogon {
  ElevationRequestWithLogon::{
    username,
    password,
  }
}
pub impl @lib.Read for ElevationRequestWithLogon with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ElevationRequestWithLogon raise {
  let msg : ElevationRequestWithLogon = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.password = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ElevationRequestWithLogon with fn write(self: ElevationRequestWithLogon, writer : &@lib.Writer) -> Unit raise {
  if self.username != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.password)
  }
}
pub impl ToJson for ElevationRequestWithLogon with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.username != Default::default() {
  json["username"] = ToJson::to_json(self.username)
  }
  if self.password != Default::default() {
  json["password"] = ToJson::to_json(self.password)
  }
  Json::object(json)
}
pub impl @json.FromJson for ElevationRequestWithLogon with fn from_json(json: Json, path: @json.JsonPath) -> ElevationRequestWithLogon raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ElevationRequestWithLogon"))
  }
  let message : ElevationRequestWithLogon = Default::default()
  for key, value in obj {
    match (key, value) {
      ("username", value) => message.username = @json.from_json(value, path~)
      ("password", value) => message.password = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ElevationRequestWithLogon with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ElevationRequestWithLogon with Eq::{not_equal}
pub extend ElevationRequestWithLogon with Debug::{to_repr}
pub extend ElevationRequestWithLogon with Default::{default}
pub extend ElevationRequestWithLogon with @lib.Sized::{size_of}
pub extend ElevationRequestWithLogon with @lib.Read::{read, read_with_limit}
pub extend ElevationRequestWithLogon with @lib.Write::{write}
pub extend ElevationRequestWithLogon with ToJson::{to_json}
pub extend ElevationRequestWithLogon with @json.FromJson::{from_json}
pub(all) struct ElevationRequest {
  mut union : ElevationRequest_Union
} derive(Eq, Debug)
pub(all) enum ElevationRequest_Union {
  Direct(Bool)
  Logon(ElevationRequestWithLogon)
  NotSet
} derive(Eq, Debug)
pub impl Default for ElevationRequest_Union with fn default() -> ElevationRequest_Union {
  NotSet
}
pub impl @json.FromJson for ElevationRequest_Union with fn from_json(json: Json, path: @json.JsonPath) -> ElevationRequest_Union raise {
  try { ElevationRequest_Union::Direct(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { ElevationRequest_Union::Logon(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
ElevationRequest_Union::NotSet
}
pub impl ToJson for ElevationRequest_Union with fn to_json(self : ElevationRequest_Union) -> Json {
  match self {
    ElevationRequest_Union::Direct(v) => ToJson::to_json(v)
    ElevationRequest_Union::Logon(v) => ToJson::to_json(v)
    ElevationRequest_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend ElevationRequest_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ElevationRequest_Union with Eq::{not_equal}
pub extend ElevationRequest_Union with Debug::{to_repr}
pub extend ElevationRequest_Union with Default::{default}
pub extend ElevationRequest_Union with ToJson::{to_json}
pub extend ElevationRequest_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for ElevationRequest with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Direct(v) => { size += @lib.size_of_field(1U, @lib.size_of(v)) }
    Logon(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for ElevationRequest with fn default() -> ElevationRequest {
  ElevationRequest::{
    union : ElevationRequest_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn ElevationRequest::ElevationRequest(union?: ElevationRequest_Union = ElevationRequest_Union::NotSet) -> ElevationRequest {
  ElevationRequest::{
    union,
  }
}
pub impl @lib.Read for ElevationRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ElevationRequest raise {
  let msg : ElevationRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.union = reader |> @lib.read_bool() |> ElevationRequest_Union::Direct
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ElevationRequestWithLogon) |> ElevationRequest_Union::Logon
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ElevationRequest with fn write(self: ElevationRequest, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    ElevationRequest_Union::Direct(v) => {
      writer |> @lib.write_varint(8UL)
      writer |> @lib.write_bool(v)
     }
    ElevationRequest_Union::Logon(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    ElevationRequest_Union::NotSet => ()
  }
}
pub impl ToJson for ElevationRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Direct(v) => json["direct"] = ToJson::to_json(v)
    Logon(v) => json["logon"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for ElevationRequest with fn from_json(json: Json, path: @json.JsonPath) -> ElevationRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ElevationRequest"))
  }
  let message : ElevationRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("direct", value) => message.union = @json.from_json(value, path~)
      ("logon", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ElevationRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ElevationRequest with Eq::{not_equal}
pub extend ElevationRequest with Debug::{to_repr}
pub extend ElevationRequest with Default::{default}
pub extend ElevationRequest with @lib.Sized::{size_of}
pub extend ElevationRequest with @lib.Read::{read, read_with_limit}
pub extend ElevationRequest with @lib.Write::{write}
pub extend ElevationRequest with ToJson::{to_json}
pub extend ElevationRequest with @json.FromJson::{from_json}
pub(all) struct SwitchSidesRequest {
  mut uuid : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for SwitchSidesRequest with fn size_of(self) {
  let mut size = 0U
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.uuid))
  }
  size
}
pub impl Default for SwitchSidesRequest with fn default() -> SwitchSidesRequest {
  SwitchSidesRequest::{
    uuid : Default::default(),
  }
}
#alias(new, deprecated)
pub fn SwitchSidesRequest::SwitchSidesRequest(uuid : Bytes) -> SwitchSidesRequest {
  SwitchSidesRequest::{
    uuid,
  }
}
pub impl @lib.Read for SwitchSidesRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SwitchSidesRequest raise {
  let msg : SwitchSidesRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.uuid = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SwitchSidesRequest with fn write(self: SwitchSidesRequest, writer : &@lib.Writer) -> Unit raise {
  if self.uuid != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.uuid)
  }
}
pub impl ToJson for SwitchSidesRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.uuid != Default::default() {
  json["uuid"] = Json(@lib.base64_encode(self.uuid))
  }
  Json::object(json)
}
pub impl @json.FromJson for SwitchSidesRequest with fn from_json(json: Json, path: @json.JsonPath) -> SwitchSidesRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SwitchSidesRequest"))
  }
  let message : SwitchSidesRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("uuid", String(value)) => message.uuid = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SwitchSidesRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SwitchSidesRequest with Eq::{not_equal}
pub extend SwitchSidesRequest with Debug::{to_repr}
pub extend SwitchSidesRequest with Default::{default}
pub extend SwitchSidesRequest with @lib.Sized::{size_of}
pub extend SwitchSidesRequest with @lib.Read::{read, read_with_limit}
pub extend SwitchSidesRequest with @lib.Write::{write}
pub extend SwitchSidesRequest with ToJson::{to_json}
pub extend SwitchSidesRequest with @json.FromJson::{from_json}
pub(all) struct SwitchSidesResponse {
  mut uuid : Bytes
  mut lr : LoginRequest?
} derive(Eq, Debug)
pub impl @lib.Sized for SwitchSidesResponse with fn size_of(self) {
  let mut size = 0U
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.uuid))
  }
  if self.lr is Some(v) {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
  }
  size
}
pub impl Default for SwitchSidesResponse with fn default() -> SwitchSidesResponse {
  SwitchSidesResponse::{
    uuid : Default::default(),
    lr : None,
  }
}
#alias(new, deprecated)
pub fn SwitchSidesResponse::SwitchSidesResponse(uuid : Bytes, lr? : LoginRequest) -> SwitchSidesResponse {
  SwitchSidesResponse::{
    uuid,
    lr,
  }
}
pub impl @lib.Read for SwitchSidesResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> SwitchSidesResponse raise {
  let msg : SwitchSidesResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.uuid = reader |> @lib.read_bytes()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.lr = (reader |> @lib.read_message() : LoginRequest) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for SwitchSidesResponse with fn write(self: SwitchSidesResponse, writer : &@lib.Writer) -> Unit raise {
  if self.uuid != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_bytes(self.uuid)
  }
  if self.lr is Some(v) {
    writer |> @lib.write_varint(18UL);
    writer |> @lib.write_message(v)
  }
}
pub impl ToJson for SwitchSidesResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.uuid != Default::default() {
  json["uuid"] = Json(@lib.base64_encode(self.uuid))
  }
  match self.lr {
      Some(v) => json["lr"] = ToJson::to_json(v)
      _ => ()
    }
  Json::object(json)
}
pub impl @json.FromJson for SwitchSidesResponse with fn from_json(json: Json, path: @json.JsonPath) -> SwitchSidesResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for SwitchSidesResponse"))
  }
  let message : SwitchSidesResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("uuid", String(value)) => message.uuid = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("lr", value) => message.lr = Some(@json.from_json(value, path~))
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend SwitchSidesResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SwitchSidesResponse with Eq::{not_equal}
pub extend SwitchSidesResponse with Debug::{to_repr}
pub extend SwitchSidesResponse with Default::{default}
pub extend SwitchSidesResponse with @lib.Sized::{size_of}
pub extend SwitchSidesResponse with @lib.Read::{read, read_with_limit}
pub extend SwitchSidesResponse with @lib.Write::{write}
pub extend SwitchSidesResponse with ToJson::{to_json}
pub extend SwitchSidesResponse with @json.FromJson::{from_json}
pub(all) struct SwitchBack {
} derive(Eq, Debug)
pub impl @lib.Sized for SwitchBack with fn size_of(_) {
  0
}
pub impl Default for SwitchBack with fn default() -> SwitchBack {
  SwitchBack::{
  }
}
#alias(new, deprecated)
pub fn SwitchBack::SwitchBack() -> SwitchBack {
  SwitchBack::{
  }
}
pub impl @lib.Read for SwitchBack with fn read_with_limit(_) -> SwitchBack noraise {
  Default::default()
}
pub impl @lib.Write for SwitchBack with fn write(_, _) -> Unit noraise {
}
pub impl ToJson for SwitchBack with fn to_json(_) {
  {}
}
pub impl @json.FromJson for SwitchBack with fn from_json(_, _) -> SwitchBack noraise {
  Default::default()
}
#deprecated("Use `==` instead")
pub extend SwitchBack with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend SwitchBack with Eq::{not_equal}
pub extend SwitchBack with Debug::{to_repr}
pub extend SwitchBack with Default::{default}
pub extend SwitchBack with @lib.Sized::{size_of}
pub extend SwitchBack with @lib.Read::{read, read_with_limit}
pub extend SwitchBack with @lib.Write::{write}
pub extend SwitchBack with ToJson::{to_json}
pub extend SwitchBack with @json.FromJson::{from_json}
pub(all) struct PluginRequest {
  mut id : String
  mut content : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for PluginRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.content != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.content))
  }
  size
}
pub impl Default for PluginRequest with fn default() -> PluginRequest {
  PluginRequest::{
    id : Default::default(),
    content : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PluginRequest::PluginRequest(id : String, content : Bytes) -> PluginRequest {
  PluginRequest::{
    id,
    content,
  }
}
pub impl @lib.Read for PluginRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PluginRequest raise {
  let msg : PluginRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.content = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PluginRequest with fn write(self: PluginRequest, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.id)
  }
  if self.content != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.content)
  }
}
pub impl ToJson for PluginRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.content != Default::default() {
  json["content"] = Json(@lib.base64_encode(self.content))
  }
  Json::object(json)
}
pub impl @json.FromJson for PluginRequest with fn from_json(json: Json, path: @json.JsonPath) -> PluginRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PluginRequest"))
  }
  let message : PluginRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("content", String(value)) => message.content = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PluginRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PluginRequest with Eq::{not_equal}
pub extend PluginRequest with Debug::{to_repr}
pub extend PluginRequest with Default::{default}
pub extend PluginRequest with @lib.Sized::{size_of}
pub extend PluginRequest with @lib.Read::{read, read_with_limit}
pub extend PluginRequest with @lib.Write::{write}
pub extend PluginRequest with ToJson::{to_json}
pub extend PluginRequest with @json.FromJson::{from_json}
pub(all) struct PluginFailure {
  mut id : String
  mut name : String
  mut msg : String
} derive(Eq, Debug)
pub impl @lib.Sized for PluginFailure with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  if self.name != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.name))
  }
  if self.msg != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.msg))
  }
  size
}
pub impl Default for PluginFailure with fn default() -> PluginFailure {
  PluginFailure::{
    id : Default::default(),
    name : Default::default(),
    msg : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PluginFailure::PluginFailure(id : String, name : String, msg : String) -> PluginFailure {
  PluginFailure::{
    id,
    name,
    msg,
  }
}
pub impl @lib.Read for PluginFailure with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PluginFailure raise {
  let msg : PluginFailure = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_string()
      (2, _) => msg.name = reader |> @lib.read_string()
      (3, _) => msg.msg = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PluginFailure with fn write(self: PluginFailure, writer : &@lib.Writer) -> Unit raise {
  if self.id != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.id)
  }
  if self.name != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.name)
  }
  if self.msg != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.msg)
  }
}
pub impl ToJson for PluginFailure with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.id != Default::default() {
  json["id"] = ToJson::to_json(self.id)
  }
  if self.name != Default::default() {
  json["name"] = ToJson::to_json(self.name)
  }
  if self.msg != Default::default() {
  json["msg"] = ToJson::to_json(self.msg)
  }
  Json::object(json)
}
pub impl @json.FromJson for PluginFailure with fn from_json(json: Json, path: @json.JsonPath) -> PluginFailure raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PluginFailure"))
  }
  let message : PluginFailure = Default::default()
  for key, value in obj {
    match (key, value) {
      ("id", value) => message.id = @json.from_json(value, path~)
      ("name", value) => message.name = @json.from_json(value, path~)
      ("msg", value) => message.msg = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PluginFailure with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PluginFailure with Eq::{not_equal}
pub extend PluginFailure with Debug::{to_repr}
pub extend PluginFailure with Default::{default}
pub extend PluginFailure with @lib.Sized::{size_of}
pub extend PluginFailure with @lib.Read::{read, read_with_limit}
pub extend PluginFailure with @lib.Write::{write}
pub extend PluginFailure with ToJson::{to_json}
pub extend PluginFailure with @json.FromJson::{from_json}
pub(all) struct WindowsSessions {
  mut sessions : Array[WindowsSession]
  mut current_sid : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for WindowsSessions with fn size_of(self) {
  let mut size = 0U
  for s in self.sessions {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  if self.current_sid != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.current_sid))
  }
  size
}
pub impl Default for WindowsSessions with fn default() -> WindowsSessions {
  WindowsSessions::{
    sessions : [],
    current_sid : Default::default(),
  }
}
#alias(new, deprecated)
pub fn WindowsSessions::WindowsSessions(sessions : Array[WindowsSession], current_sid : UInt) -> WindowsSessions {
  WindowsSessions::{
    sessions,
    current_sid,
  }
}
pub impl @lib.Read for WindowsSessions with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> WindowsSessions raise {
  let msg : WindowsSessions = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.sessions.push((reader |> @lib.read_message() : WindowsSession))
      (2, _) => msg.current_sid = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for WindowsSessions with fn write(self: WindowsSessions, writer : &@lib.Writer) -> Unit raise {
  for item in self.sessions {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
  if self.current_sid != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint32(self.current_sid)
  }
}
pub impl ToJson for WindowsSessions with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.sessions != Default::default() {
  json["sessions"] = ToJson::to_json(self.sessions)
  }
  if self.current_sid != Default::default() {
  json["currentSid"] = ToJson::to_json(self.current_sid)
  }
  Json::object(json)
}
pub impl @json.FromJson for WindowsSessions with fn from_json(json: Json, path: @json.JsonPath) -> WindowsSessions raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for WindowsSessions"))
  }
  let message : WindowsSessions = Default::default()
  for key, value in obj {
    match (key, value) {
      ("sessions", Array(value)) => message.sessions = value.map(v => 
@json.from_json(v, path~))
      ("currentSid", value) => message.current_sid = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend WindowsSessions with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend WindowsSessions with Eq::{not_equal}
pub extend WindowsSessions with Debug::{to_repr}
pub extend WindowsSessions with Default::{default}
pub extend WindowsSessions with @lib.Sized::{size_of}
pub extend WindowsSessions with @lib.Read::{read, read_with_limit}
pub extend WindowsSessions with @lib.Write::{write}
pub extend WindowsSessions with ToJson::{to_json}
pub extend WindowsSessions with @json.FromJson::{from_json}
pub(all) struct MessageQuery {
  mut switch_display : Int
} derive(Eq, Debug)
pub impl @lib.Sized for MessageQuery with fn size_of(self) {
  let mut size = 0U
  if self.switch_display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.switch_display))
  }
  size
}
pub impl Default for MessageQuery with fn default() -> MessageQuery {
  MessageQuery::{
    switch_display : Default::default(),
  }
}
#alias(new, deprecated)
pub fn MessageQuery::MessageQuery(switch_display : Int) -> MessageQuery {
  MessageQuery::{
    switch_display,
  }
}
pub impl @lib.Read for MessageQuery with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> MessageQuery raise {
  let msg : MessageQuery = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.switch_display = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for MessageQuery with fn write(self: MessageQuery, writer : &@lib.Writer) -> Unit raise {
  if self.switch_display != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.switch_display)
  }
}
pub impl ToJson for MessageQuery with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.switch_display != Default::default() {
  json["switchDisplay"] = ToJson::to_json(self.switch_display)
  }
  Json::object(json)
}
pub impl @json.FromJson for MessageQuery with fn from_json(json: Json, path: @json.JsonPath) -> MessageQuery raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for MessageQuery"))
  }
  let message : MessageQuery = Default::default()
  for key, value in obj {
    match (key, value) {
      ("switchDisplay", value) => message.switch_display = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend MessageQuery with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend MessageQuery with Eq::{not_equal}
pub extend MessageQuery with Debug::{to_repr}
pub extend MessageQuery with Default::{default}
pub extend MessageQuery with @lib.Sized::{size_of}
pub extend MessageQuery with @lib.Read::{read, read_with_limit}
pub extend MessageQuery with @lib.Write::{write}
pub extend MessageQuery with ToJson::{to_json}
pub extend MessageQuery with @json.FromJson::{from_json}
pub(all) struct Misc {
  mut union : Misc_Union
} derive(Eq, Debug)
pub(all) enum Misc_Union {
  ChatMessage(ChatMessage)
  SwitchDisplay(SwitchDisplay)
  PermissionInfo(PermissionInfo)
  Option(OptionMessage)
  AudioFormat(AudioFormat)
  CloseReason(String)
  RefreshVideo(Bool)
  VideoReceived(Bool)
  BackNotification(BackNotification)
  RestartRemoteDevice(Bool)
  Uac(Bool)
  ForegroundWindowElevated(Bool)
  StopService(Bool)
  ElevationRequest(ElevationRequest)
  ElevationResponse(String)
  PortableServiceRunning(Bool)
  SwitchSidesRequest(SwitchSidesRequest)
  SwitchBack(SwitchBack)
  ChangeResolution(Resolution)
  PluginRequest(PluginRequest)
  PluginFailure(PluginFailure)
  FullSpeedFps(UInt)
  AutoAdjustFps(UInt)
  ClientRecordStatus(Bool)
  CaptureDisplays(CaptureDisplays)
  RefreshVideoDisplay(Int)
  ToggleVirtualDisplay(ToggleVirtualDisplay)
  TogglePrivacyMode(TogglePrivacyMode)
  SupportedEncoding(SupportedEncoding)
  SelectedSid(UInt)
  ChangeDisplayResolution(DisplayResolution)
  MessageQuery(MessageQuery)
  FollowCurrentDisplay(Int)
  RequestCursorData(UInt64)
  NotSet
} derive(Eq, Debug)
pub impl Default for Misc_Union with fn default() -> Misc_Union {
  NotSet
}
pub impl @json.FromJson for Misc_Union with fn from_json(json: Json, path: @json.JsonPath) -> Misc_Union raise {
  try { Misc_Union::ChatMessage(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::SwitchDisplay(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::PermissionInfo(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::Option(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::AudioFormat(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::CloseReason(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::RefreshVideo(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::VideoReceived(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::BackNotification(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::RestartRemoteDevice(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::Uac(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ForegroundWindowElevated(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::StopService(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ElevationRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ElevationResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::PortableServiceRunning(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::SwitchSidesRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::SwitchBack(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ChangeResolution(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::PluginRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::PluginFailure(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::FullSpeedFps(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::AutoAdjustFps(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ClientRecordStatus(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::CaptureDisplays(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::RefreshVideoDisplay(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ToggleVirtualDisplay(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::TogglePrivacyMode(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::SupportedEncoding(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::SelectedSid(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::ChangeDisplayResolution(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::MessageQuery(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::FollowCurrentDisplay(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Misc_Union::RequestCursorData(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
Misc_Union::NotSet
}
pub impl ToJson for Misc_Union with fn to_json(self : Misc_Union) -> Json {
  match self {
    Misc_Union::ChatMessage(v) => ToJson::to_json(v)
    Misc_Union::SwitchDisplay(v) => ToJson::to_json(v)
    Misc_Union::PermissionInfo(v) => ToJson::to_json(v)
    Misc_Union::Option(v) => ToJson::to_json(v)
    Misc_Union::AudioFormat(v) => ToJson::to_json(v)
    Misc_Union::CloseReason(v) => ToJson::to_json(v)
    Misc_Union::RefreshVideo(v) => ToJson::to_json(v)
    Misc_Union::VideoReceived(v) => ToJson::to_json(v)
    Misc_Union::BackNotification(v) => ToJson::to_json(v)
    Misc_Union::RestartRemoteDevice(v) => ToJson::to_json(v)
    Misc_Union::Uac(v) => ToJson::to_json(v)
    Misc_Union::ForegroundWindowElevated(v) => ToJson::to_json(v)
    Misc_Union::StopService(v) => ToJson::to_json(v)
    Misc_Union::ElevationRequest(v) => ToJson::to_json(v)
    Misc_Union::ElevationResponse(v) => ToJson::to_json(v)
    Misc_Union::PortableServiceRunning(v) => ToJson::to_json(v)
    Misc_Union::SwitchSidesRequest(v) => ToJson::to_json(v)
    Misc_Union::SwitchBack(v) => ToJson::to_json(v)
    Misc_Union::ChangeResolution(v) => ToJson::to_json(v)
    Misc_Union::PluginRequest(v) => ToJson::to_json(v)
    Misc_Union::PluginFailure(v) => ToJson::to_json(v)
    Misc_Union::FullSpeedFps(v) => ToJson::to_json(v)
    Misc_Union::AutoAdjustFps(v) => ToJson::to_json(v)
    Misc_Union::ClientRecordStatus(v) => ToJson::to_json(v)
    Misc_Union::CaptureDisplays(v) => ToJson::to_json(v)
    Misc_Union::RefreshVideoDisplay(v) => ToJson::to_json(v)
    Misc_Union::ToggleVirtualDisplay(v) => ToJson::to_json(v)
    Misc_Union::TogglePrivacyMode(v) => ToJson::to_json(v)
    Misc_Union::SupportedEncoding(v) => ToJson::to_json(v)
    Misc_Union::SelectedSid(v) => ToJson::to_json(v)
    Misc_Union::ChangeDisplayResolution(v) => ToJson::to_json(v)
    Misc_Union::MessageQuery(v) => ToJson::to_json(v)
    Misc_Union::FollowCurrentDisplay(v) => ToJson::to_json(v)
    Misc_Union::RequestCursorData(v) => ToJson::to_json(v)
    Misc_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend Misc_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Misc_Union with Eq::{not_equal}
pub extend Misc_Union with Debug::{to_repr}
pub extend Misc_Union with Default::{default}
pub extend Misc_Union with ToJson::{to_json}
pub extend Misc_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for Misc with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ChatMessage(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    SwitchDisplay(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    PermissionInfo(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    Option(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    AudioFormat(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    CloseReason(v) => { size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v)) }
    RefreshVideo(v) => { size += @lib.size_of_field(10U, @lib.size_of(v)) }
    VideoReceived(v) => { size += @lib.size_of_field(12U, @lib.size_of(v)) }
    BackNotification(v) => { size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v)) }
    RestartRemoteDevice(v) => { size += @lib.size_of_field(14U, @lib.size_of(v)) }
    Uac(v) => { size += @lib.size_of_field(15U, @lib.size_of(v)) }
    ForegroundWindowElevated(v) => { size += @lib.size_of_field(16U, @lib.size_of(v)) }
    StopService(v) => { size += @lib.size_of_field(17U, @lib.size_of(v)) }
    ElevationRequest(v) => { size += @lib.size_of_length_delimited_field(18U, @lib.size_of(v)) }
    ElevationResponse(v) => { size += @lib.size_of_length_delimited_field(19U, @lib.size_of(v)) }
    PortableServiceRunning(v) => { size += @lib.size_of_field(20U, @lib.size_of(v)) }
    SwitchSidesRequest(v) => { size += @lib.size_of_length_delimited_field(21U, @lib.size_of(v)) }
    SwitchBack(v) => { size += @lib.size_of_length_delimited_field(22U, @lib.size_of(v)) }
    ChangeResolution(v) => { size += @lib.size_of_length_delimited_field(24U, @lib.size_of(v)) }
    PluginRequest(v) => { size += @lib.size_of_length_delimited_field(25U, @lib.size_of(v)) }
    PluginFailure(v) => { size += @lib.size_of_length_delimited_field(26U, @lib.size_of(v)) }
    FullSpeedFps(v) => { size += @lib.size_of_field(27U, @lib.size_of(v)) }
    AutoAdjustFps(v) => { size += @lib.size_of_field(28U, @lib.size_of(v)) }
    ClientRecordStatus(v) => { size += @lib.size_of_field(29U, @lib.size_of(v)) }
    CaptureDisplays(v) => { size += @lib.size_of_length_delimited_field(30U, @lib.size_of(v)) }
    RefreshVideoDisplay(v) => { size += @lib.size_of_field(31U, @lib.size_of(v)) }
    ToggleVirtualDisplay(v) => { size += @lib.size_of_length_delimited_field(32U, @lib.size_of(v)) }
    TogglePrivacyMode(v) => { size += @lib.size_of_length_delimited_field(33U, @lib.size_of(v)) }
    SupportedEncoding(v) => { size += @lib.size_of_length_delimited_field(34U, @lib.size_of(v)) }
    SelectedSid(v) => { size += @lib.size_of_field(35U, @lib.size_of(v)) }
    ChangeDisplayResolution(v) => { size += @lib.size_of_length_delimited_field(36U, @lib.size_of(v)) }
    MessageQuery(v) => { size += @lib.size_of_length_delimited_field(37U, @lib.size_of(v)) }
    FollowCurrentDisplay(v) => { size += @lib.size_of_field(38U, @lib.size_of(v)) }
    RequestCursorData(v) => { size += @lib.size_of_field(39U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for Misc with fn default() -> Misc {
  Misc::{
    union : Misc_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn Misc::Misc(union?: Misc_Union = Misc_Union::NotSet) -> Misc {
  Misc::{
    union,
  }
}
pub impl @lib.Read for Misc with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Misc raise {
  let msg : Misc = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ChatMessage) |> Misc_Union::ChatMessage
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SwitchDisplay) |> Misc_Union::SwitchDisplay
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PermissionInfo) |> Misc_Union::PermissionInfo
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : OptionMessage) |> Misc_Union::Option
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : AudioFormat) |> Misc_Union::AudioFormat
      (9, _) => msg.union = reader |> @lib.read_string() |> Misc_Union::CloseReason
      (10, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::RefreshVideo
      (12, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::VideoReceived
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : BackNotification) |> Misc_Union::BackNotification
      (14, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::RestartRemoteDevice
      (15, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::Uac
      (16, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::ForegroundWindowElevated
      (17, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::StopService
      (18, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ElevationRequest) |> Misc_Union::ElevationRequest
      (19, _) => msg.union = reader |> @lib.read_string() |> Misc_Union::ElevationResponse
      (20, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::PortableServiceRunning
      (21, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SwitchSidesRequest) |> Misc_Union::SwitchSidesRequest
      (22, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SwitchBack) |> Misc_Union::SwitchBack
      (24, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Resolution) |> Misc_Union::ChangeResolution
      (25, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PluginRequest) |> Misc_Union::PluginRequest
      (26, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PluginFailure) |> Misc_Union::PluginFailure
      (27, _) => msg.union = reader |> @lib.read_uint32() |> Misc_Union::FullSpeedFps
      (28, _) => msg.union = reader |> @lib.read_uint32() |> Misc_Union::AutoAdjustFps
      (29, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::ClientRecordStatus
      (30, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CaptureDisplays) |> Misc_Union::CaptureDisplays
      (31, _) => msg.union = reader |> @lib.read_int32() |> Misc_Union::RefreshVideoDisplay
      (32, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ToggleVirtualDisplay) |> Misc_Union::ToggleVirtualDisplay
      (33, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TogglePrivacyMode) |> Misc_Union::TogglePrivacyMode
      (34, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SupportedEncoding) |> Misc_Union::SupportedEncoding
      (35, _) => msg.union = reader |> @lib.read_uint32() |> Misc_Union::SelectedSid
      (36, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : DisplayResolution) |> Misc_Union::ChangeDisplayResolution
      (37, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : MessageQuery) |> Misc_Union::MessageQuery
      (38, _) => msg.union = reader |> @lib.read_int32() |> Misc_Union::FollowCurrentDisplay
      (39, _) => msg.union = reader |> @lib.read_uint64() |> Misc_Union::RequestCursorData
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Misc with fn write(self: Misc, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    Misc_Union::ChatMessage(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::SwitchDisplay(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::PermissionInfo(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::Option(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::AudioFormat(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::CloseReason(v) => {
      writer |> @lib.write_varint(74UL)
      writer |> @lib.write_string(v)
     }
    Misc_Union::RefreshVideo(v) => {
      writer |> @lib.write_varint(80UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::VideoReceived(v) => {
      writer |> @lib.write_varint(96UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::BackNotification(v) => {
      writer |> @lib.write_varint(106UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::RestartRemoteDevice(v) => {
      writer |> @lib.write_varint(112UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::Uac(v) => {
      writer |> @lib.write_varint(120UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::ForegroundWindowElevated(v) => {
      writer |> @lib.write_varint(128UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::StopService(v) => {
      writer |> @lib.write_varint(136UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::ElevationRequest(v) => {
      writer |> @lib.write_varint(146UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::ElevationResponse(v) => {
      writer |> @lib.write_varint(154UL)
      writer |> @lib.write_string(v)
     }
    Misc_Union::PortableServiceRunning(v) => {
      writer |> @lib.write_varint(160UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::SwitchSidesRequest(v) => {
      writer |> @lib.write_varint(170UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::SwitchBack(v) => {
      writer |> @lib.write_varint(178UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::ChangeResolution(v) => {
      writer |> @lib.write_varint(194UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::PluginRequest(v) => {
      writer |> @lib.write_varint(202UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::PluginFailure(v) => {
      writer |> @lib.write_varint(210UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::FullSpeedFps(v) => {
      writer |> @lib.write_varint(216UL)
      writer |> @lib.write_uint32(v)
     }
    Misc_Union::AutoAdjustFps(v) => {
      writer |> @lib.write_varint(224UL)
      writer |> @lib.write_uint32(v)
     }
    Misc_Union::ClientRecordStatus(v) => {
      writer |> @lib.write_varint(232UL)
      writer |> @lib.write_bool(v)
     }
    Misc_Union::CaptureDisplays(v) => {
      writer |> @lib.write_varint(242UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::RefreshVideoDisplay(v) => {
      writer |> @lib.write_varint(248UL)
      writer |> @lib.write_int32(v)
     }
    Misc_Union::ToggleVirtualDisplay(v) => {
      writer |> @lib.write_varint(258UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::TogglePrivacyMode(v) => {
      writer |> @lib.write_varint(266UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::SupportedEncoding(v) => {
      writer |> @lib.write_varint(274UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::SelectedSid(v) => {
      writer |> @lib.write_varint(280UL)
      writer |> @lib.write_uint32(v)
     }
    Misc_Union::ChangeDisplayResolution(v) => {
      writer |> @lib.write_varint(290UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::MessageQuery(v) => {
      writer |> @lib.write_varint(298UL)
      writer |> @lib.write_message(v)
     }
    Misc_Union::FollowCurrentDisplay(v) => {
      writer |> @lib.write_varint(304UL)
      writer |> @lib.write_int32(v)
     }
    Misc_Union::RequestCursorData(v) => {
      writer |> @lib.write_varint(312UL)
      writer |> @lib.write_uint64(v)
     }
    Misc_Union::NotSet => ()
  }
}
pub impl ToJson for Misc with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    ChatMessage(v) => json["chatMessage"] = ToJson::to_json(v)
    SwitchDisplay(v) => json["switchDisplay"] = ToJson::to_json(v)
    PermissionInfo(v) => json["permissionInfo"] = ToJson::to_json(v)
    Option(v) => json["option"] = ToJson::to_json(v)
    AudioFormat(v) => json["audioFormat"] = ToJson::to_json(v)
    CloseReason(v) => json["closeReason"] = ToJson::to_json(v)
    RefreshVideo(v) => json["refreshVideo"] = ToJson::to_json(v)
    VideoReceived(v) => json["videoReceived"] = ToJson::to_json(v)
    BackNotification(v) => json["backNotification"] = ToJson::to_json(v)
    RestartRemoteDevice(v) => json["restartRemoteDevice"] = ToJson::to_json(v)
    Uac(v) => json["uac"] = ToJson::to_json(v)
    ForegroundWindowElevated(v) => json["foregroundWindowElevated"] = ToJson::to_json(v)
    StopService(v) => json["stopService"] = ToJson::to_json(v)
    ElevationRequest(v) => json["elevationRequest"] = ToJson::to_json(v)
    ElevationResponse(v) => json["elevationResponse"] = ToJson::to_json(v)
    PortableServiceRunning(v) => json["portableServiceRunning"] = ToJson::to_json(v)
    SwitchSidesRequest(v) => json["switchSidesRequest"] = ToJson::to_json(v)
    SwitchBack(v) => json["switchBack"] = ToJson::to_json(v)
    ChangeResolution(v) => json["changeResolution"] = ToJson::to_json(v)
    PluginRequest(v) => json["pluginRequest"] = ToJson::to_json(v)
    PluginFailure(v) => json["pluginFailure"] = ToJson::to_json(v)
    FullSpeedFps(v) => json["fullSpeedFps"] = ToJson::to_json(v)
    AutoAdjustFps(v) => json["autoAdjustFps"] = ToJson::to_json(v)
    ClientRecordStatus(v) => json["clientRecordStatus"] = ToJson::to_json(v)
    CaptureDisplays(v) => json["captureDisplays"] = ToJson::to_json(v)
    RefreshVideoDisplay(v) => json["refreshVideoDisplay"] = ToJson::to_json(v)
    ToggleVirtualDisplay(v) => json["toggleVirtualDisplay"] = ToJson::to_json(v)
    TogglePrivacyMode(v) => json["togglePrivacyMode"] = ToJson::to_json(v)
    SupportedEncoding(v) => json["supportedEncoding"] = ToJson::to_json(v)
    SelectedSid(v) => json["selectedSid"] = ToJson::to_json(v)
    ChangeDisplayResolution(v) => json["changeDisplayResolution"] = ToJson::to_json(v)
    MessageQuery(v) => json["messageQuery"] = ToJson::to_json(v)
    FollowCurrentDisplay(v) => json["followCurrentDisplay"] = ToJson::to_json(v)
    RequestCursorData(v) => json["requestCursorData"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for Misc with fn from_json(json: Json, path: @json.JsonPath) -> Misc raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Misc"))
  }
  let message : Misc = Default::default()
  for key, value in obj {
    match (key, value) {
      ("chatMessage", value) => message.union = @json.from_json(value, path~)
      ("switchDisplay", value) => message.union = @json.from_json(value, path~)
      ("permissionInfo", value) => message.union = @json.from_json(value, path~)
      ("option", value) => message.union = @json.from_json(value, path~)
      ("audioFormat", value) => message.union = @json.from_json(value, path~)
      ("closeReason", value) => message.union = @json.from_json(value, path~)
      ("refreshVideo", value) => message.union = @json.from_json(value, path~)
      ("videoReceived", value) => message.union = @json.from_json(value, path~)
      ("backNotification", value) => message.union = @json.from_json(value, path~)
      ("restartRemoteDevice", value) => message.union = @json.from_json(value, path~)
      ("uac", value) => message.union = @json.from_json(value, path~)
      ("foregroundWindowElevated", value) => message.union = @json.from_json(value, path~)
      ("stopService", value) => message.union = @json.from_json(value, path~)
      ("elevationRequest", value) => message.union = @json.from_json(value, path~)
      ("elevationResponse", value) => message.union = @json.from_json(value, path~)
      ("portableServiceRunning", value) => message.union = @json.from_json(value, path~)
      ("switchSidesRequest", value) => message.union = @json.from_json(value, path~)
      ("switchBack", value) => message.union = @json.from_json(value, path~)
      ("changeResolution", value) => message.union = @json.from_json(value, path~)
      ("pluginRequest", value) => message.union = @json.from_json(value, path~)
      ("pluginFailure", value) => message.union = @json.from_json(value, path~)
      ("fullSpeedFps", value) => message.union = @json.from_json(value, path~)
      ("autoAdjustFps", value) => message.union = @json.from_json(value, path~)
      ("clientRecordStatus", value) => message.union = @json.from_json(value, path~)
      ("captureDisplays", value) => message.union = @json.from_json(value, path~)
      ("refreshVideoDisplay", value) => message.union = @json.from_json(value, path~)
      ("toggleVirtualDisplay", value) => message.union = @json.from_json(value, path~)
      ("togglePrivacyMode", value) => message.union = @json.from_json(value, path~)
      ("supportedEncoding", value) => message.union = @json.from_json(value, path~)
      ("selectedSid", value) => message.union = @json.from_json(value, path~)
      ("changeDisplayResolution", value) => message.union = @json.from_json(value, path~)
      ("messageQuery", value) => message.union = @json.from_json(value, path~)
      ("followCurrentDisplay", value) => message.union = @json.from_json(value, path~)
      ("requestCursorData", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Misc with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Misc with Eq::{not_equal}
pub extend Misc with Debug::{to_repr}
pub extend Misc with Default::{default}
pub extend Misc with @lib.Sized::{size_of}
pub extend Misc with @lib.Read::{read, read_with_limit}
pub extend Misc with @lib.Write::{write}
pub extend Misc with ToJson::{to_json}
pub extend Misc with @json.FromJson::{from_json}
pub(all) struct VoiceCallRequest {
  mut req_timestamp : Int64
  mut is_connect : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for VoiceCallRequest with fn size_of(self) {
  let mut size = 0U
  if self.req_timestamp != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.req_timestamp))
  }
  if self.is_connect != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.is_connect))
  }
  size
}
pub impl Default for VoiceCallRequest with fn default() -> VoiceCallRequest {
  VoiceCallRequest::{
    req_timestamp : Default::default(),
    is_connect : Default::default(),
  }
}
#alias(new, deprecated)
pub fn VoiceCallRequest::VoiceCallRequest(req_timestamp : Int64, is_connect : Bool) -> VoiceCallRequest {
  VoiceCallRequest::{
    req_timestamp,
    is_connect,
  }
}
pub impl @lib.Read for VoiceCallRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> VoiceCallRequest raise {
  let msg : VoiceCallRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.req_timestamp = reader |> @lib.read_int64()
      (2, _) => msg.is_connect = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for VoiceCallRequest with fn write(self: VoiceCallRequest, writer : &@lib.Writer) -> Unit raise {
  if self.req_timestamp != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int64(self.req_timestamp)
  }
  if self.is_connect != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.is_connect)
  }
}
pub impl ToJson for VoiceCallRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.req_timestamp != Default::default() {
  json["reqTimestamp"] = ToJson::to_json(self.req_timestamp)
  }
  if self.is_connect != Default::default() {
  json["isConnect"] = ToJson::to_json(self.is_connect)
  }
  Json::object(json)
}
pub impl @json.FromJson for VoiceCallRequest with fn from_json(json: Json, path: @json.JsonPath) -> VoiceCallRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for VoiceCallRequest"))
  }
  let message : VoiceCallRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("reqTimestamp", value) => message.req_timestamp = @json.from_json(value, path~)
      ("isConnect", value) => message.is_connect = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend VoiceCallRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend VoiceCallRequest with Eq::{not_equal}
pub extend VoiceCallRequest with Debug::{to_repr}
pub extend VoiceCallRequest with Default::{default}
pub extend VoiceCallRequest with @lib.Sized::{size_of}
pub extend VoiceCallRequest with @lib.Read::{read, read_with_limit}
pub extend VoiceCallRequest with @lib.Write::{write}
pub extend VoiceCallRequest with ToJson::{to_json}
pub extend VoiceCallRequest with @json.FromJson::{from_json}
pub(all) struct VoiceCallResponse {
  mut accepted : Bool
  mut req_timestamp : Int64
  mut ack_timestamp : Int64
} derive(Eq, Debug)
pub impl @lib.Sized for VoiceCallResponse with fn size_of(self) {
  let mut size = 0U
  if self.accepted != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.accepted))
  }
  if self.req_timestamp != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.req_timestamp))
  }
  if self.ack_timestamp != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.ack_timestamp))
  }
  size
}
pub impl Default for VoiceCallResponse with fn default() -> VoiceCallResponse {
  VoiceCallResponse::{
    accepted : Default::default(),
    req_timestamp : Default::default(),
    ack_timestamp : Default::default(),
  }
}
#alias(new, deprecated)
pub fn VoiceCallResponse::VoiceCallResponse(accepted : Bool, req_timestamp : Int64, ack_timestamp : Int64) -> VoiceCallResponse {
  VoiceCallResponse::{
    accepted,
    req_timestamp,
    ack_timestamp,
  }
}
pub impl @lib.Read for VoiceCallResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> VoiceCallResponse raise {
  let msg : VoiceCallResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.accepted = reader |> @lib.read_bool()
      (2, _) => msg.req_timestamp = reader |> @lib.read_int64()
      (3, _) => msg.ack_timestamp = reader |> @lib.read_int64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for VoiceCallResponse with fn write(self: VoiceCallResponse, writer : &@lib.Writer) -> Unit raise {
  if self.accepted != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_bool(self.accepted)
  }
  if self.req_timestamp != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int64(self.req_timestamp)
  }
  if self.ack_timestamp != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int64(self.ack_timestamp)
  }
}
pub impl ToJson for VoiceCallResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.accepted != Default::default() {
  json["accepted"] = ToJson::to_json(self.accepted)
  }
  if self.req_timestamp != Default::default() {
  json["reqTimestamp"] = ToJson::to_json(self.req_timestamp)
  }
  if self.ack_timestamp != Default::default() {
  json["ackTimestamp"] = ToJson::to_json(self.ack_timestamp)
  }
  Json::object(json)
}
pub impl @json.FromJson for VoiceCallResponse with fn from_json(json: Json, path: @json.JsonPath) -> VoiceCallResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for VoiceCallResponse"))
  }
  let message : VoiceCallResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("accepted", value) => message.accepted = @json.from_json(value, path~)
      ("reqTimestamp", value) => message.req_timestamp = @json.from_json(value, path~)
      ("ackTimestamp", value) => message.ack_timestamp = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend VoiceCallResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend VoiceCallResponse with Eq::{not_equal}
pub extend VoiceCallResponse with Debug::{to_repr}
pub extend VoiceCallResponse with Default::{default}
pub extend VoiceCallResponse with @lib.Sized::{size_of}
pub extend VoiceCallResponse with @lib.Read::{read, read_with_limit}
pub extend VoiceCallResponse with @lib.Write::{write}
pub extend VoiceCallResponse with ToJson::{to_json}
pub extend VoiceCallResponse with @json.FromJson::{from_json}
pub(all) struct ScreenshotRequest {
  mut display : Int
  mut sid : String
} derive(Eq, Debug)
pub impl @lib.Sized for ScreenshotRequest with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.display))
  }
  if self.sid != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.sid))
  }
  size
}
pub impl Default for ScreenshotRequest with fn default() -> ScreenshotRequest {
  ScreenshotRequest::{
    display : Default::default(),
    sid : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ScreenshotRequest::ScreenshotRequest(display : Int, sid : String) -> ScreenshotRequest {
  ScreenshotRequest::{
    display,
    sid,
  }
}
pub impl @lib.Read for ScreenshotRequest with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ScreenshotRequest raise {
  let msg : ScreenshotRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, _) => msg.sid = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ScreenshotRequest with fn write(self: ScreenshotRequest, writer : &@lib.Writer) -> Unit raise {
  if self.display != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.display)
  }
  if self.sid != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.sid)
  }
}
pub impl ToJson for ScreenshotRequest with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.display != Default::default() {
  json["display"] = ToJson::to_json(self.display)
  }
  if self.sid != Default::default() {
  json["sid"] = ToJson::to_json(self.sid)
  }
  Json::object(json)
}
pub impl @json.FromJson for ScreenshotRequest with fn from_json(json: Json, path: @json.JsonPath) -> ScreenshotRequest raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ScreenshotRequest"))
  }
  let message : ScreenshotRequest = Default::default()
  for key, value in obj {
    match (key, value) {
      ("display", value) => message.display = @json.from_json(value, path~)
      ("sid", value) => message.sid = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ScreenshotRequest with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ScreenshotRequest with Eq::{not_equal}
pub extend ScreenshotRequest with Debug::{to_repr}
pub extend ScreenshotRequest with Default::{default}
pub extend ScreenshotRequest with @lib.Sized::{size_of}
pub extend ScreenshotRequest with @lib.Read::{read, read_with_limit}
pub extend ScreenshotRequest with @lib.Write::{write}
pub extend ScreenshotRequest with ToJson::{to_json}
pub extend ScreenshotRequest with @json.FromJson::{from_json}
pub(all) struct ScreenshotResponse {
  mut sid : String
  mut msg : String
  mut data : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for ScreenshotResponse with fn size_of(self) {
  let mut size = 0U
  if self.sid != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.sid))
  }
  if self.msg != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.msg))
  }
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.data))
  }
  size
}
pub impl Default for ScreenshotResponse with fn default() -> ScreenshotResponse {
  ScreenshotResponse::{
    sid : Default::default(),
    msg : Default::default(),
    data : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ScreenshotResponse::ScreenshotResponse(sid : String, msg : String, data : Bytes) -> ScreenshotResponse {
  ScreenshotResponse::{
    sid,
    msg,
    data,
  }
}
pub impl @lib.Read for ScreenshotResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ScreenshotResponse raise {
  let msg : ScreenshotResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.sid = reader |> @lib.read_string()
      (2, _) => msg.msg = reader |> @lib.read_string()
      (3, _) => msg.data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ScreenshotResponse with fn write(self: ScreenshotResponse, writer : &@lib.Writer) -> Unit raise {
  if self.sid != Default::default() {
  writer |> @lib.write_varint(10UL);
  writer |> @lib.write_string(self.sid)
  }
  if self.msg != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.msg)
  }
  if self.data != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_bytes(self.data)
  }
}
pub impl ToJson for ScreenshotResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.sid != Default::default() {
  json["sid"] = ToJson::to_json(self.sid)
  }
  if self.msg != Default::default() {
  json["msg"] = ToJson::to_json(self.msg)
  }
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  Json::object(json)
}
pub impl @json.FromJson for ScreenshotResponse with fn from_json(json: Json, path: @json.JsonPath) -> ScreenshotResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ScreenshotResponse"))
  }
  let message : ScreenshotResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("sid", value) => message.sid = @json.from_json(value, path~)
      ("msg", value) => message.msg = @json.from_json(value, path~)
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ScreenshotResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ScreenshotResponse with Eq::{not_equal}
pub extend ScreenshotResponse with Debug::{to_repr}
pub extend ScreenshotResponse with Default::{default}
pub extend ScreenshotResponse with @lib.Sized::{size_of}
pub extend ScreenshotResponse with @lib.Read::{read, read_with_limit}
pub extend ScreenshotResponse with @lib.Write::{write}
pub extend ScreenshotResponse with ToJson::{to_json}
pub extend ScreenshotResponse with @json.FromJson::{from_json}
pub(all) struct OpenTerminal {
  mut terminal_id : Int
  mut rows : UInt
  mut cols : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for OpenTerminal with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.rows != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.rows))
  }
  if self.cols != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.cols))
  }
  size
}
pub impl Default for OpenTerminal with fn default() -> OpenTerminal {
  OpenTerminal::{
    terminal_id : Default::default(),
    rows : Default::default(),
    cols : Default::default(),
  }
}
#alias(new, deprecated)
pub fn OpenTerminal::OpenTerminal(terminal_id : Int, rows : UInt, cols : UInt) -> OpenTerminal {
  OpenTerminal::{
    terminal_id,
    rows,
    cols,
  }
}
pub impl @lib.Read for OpenTerminal with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> OpenTerminal raise {
  let msg : OpenTerminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.rows = reader |> @lib.read_uint32()
      (3, _) => msg.cols = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for OpenTerminal with fn write(self: OpenTerminal, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.rows != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint32(self.rows)
  }
  if self.cols != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_uint32(self.cols)
  }
}
pub impl ToJson for OpenTerminal with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.rows != Default::default() {
  json["rows"] = ToJson::to_json(self.rows)
  }
  if self.cols != Default::default() {
  json["cols"] = ToJson::to_json(self.cols)
  }
  Json::object(json)
}
pub impl @json.FromJson for OpenTerminal with fn from_json(json: Json, path: @json.JsonPath) -> OpenTerminal raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for OpenTerminal"))
  }
  let message : OpenTerminal = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("rows", value) => message.rows = @json.from_json(value, path~)
      ("cols", value) => message.cols = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend OpenTerminal with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend OpenTerminal with Eq::{not_equal}
pub extend OpenTerminal with Debug::{to_repr}
pub extend OpenTerminal with Default::{default}
pub extend OpenTerminal with @lib.Sized::{size_of}
pub extend OpenTerminal with @lib.Read::{read, read_with_limit}
pub extend OpenTerminal with @lib.Write::{write}
pub extend OpenTerminal with ToJson::{to_json}
pub extend OpenTerminal with @json.FromJson::{from_json}
pub(all) struct ResizeTerminal {
  mut terminal_id : Int
  mut rows : UInt
  mut cols : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for ResizeTerminal with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.rows != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.rows))
  }
  if self.cols != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.cols))
  }
  size
}
pub impl Default for ResizeTerminal with fn default() -> ResizeTerminal {
  ResizeTerminal::{
    terminal_id : Default::default(),
    rows : Default::default(),
    cols : Default::default(),
  }
}
#alias(new, deprecated)
pub fn ResizeTerminal::ResizeTerminal(terminal_id : Int, rows : UInt, cols : UInt) -> ResizeTerminal {
  ResizeTerminal::{
    terminal_id,
    rows,
    cols,
  }
}
pub impl @lib.Read for ResizeTerminal with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> ResizeTerminal raise {
  let msg : ResizeTerminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.rows = reader |> @lib.read_uint32()
      (3, _) => msg.cols = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for ResizeTerminal with fn write(self: ResizeTerminal, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.rows != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint32(self.rows)
  }
  if self.cols != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_uint32(self.cols)
  }
}
pub impl ToJson for ResizeTerminal with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.rows != Default::default() {
  json["rows"] = ToJson::to_json(self.rows)
  }
  if self.cols != Default::default() {
  json["cols"] = ToJson::to_json(self.cols)
  }
  Json::object(json)
}
pub impl @json.FromJson for ResizeTerminal with fn from_json(json: Json, path: @json.JsonPath) -> ResizeTerminal raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for ResizeTerminal"))
  }
  let message : ResizeTerminal = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("rows", value) => message.rows = @json.from_json(value, path~)
      ("cols", value) => message.cols = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend ResizeTerminal with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend ResizeTerminal with Eq::{not_equal}
pub extend ResizeTerminal with Debug::{to_repr}
pub extend ResizeTerminal with Default::{default}
pub extend ResizeTerminal with @lib.Sized::{size_of}
pub extend ResizeTerminal with @lib.Read::{read, read_with_limit}
pub extend ResizeTerminal with @lib.Write::{write}
pub extend ResizeTerminal with ToJson::{to_json}
pub extend ResizeTerminal with @json.FromJson::{from_json}
pub(all) struct TerminalData {
  mut terminal_id : Int
  mut data : Bytes
  mut compressed : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for TerminalData with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.data))
  }
  if self.compressed != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.compressed))
  }
  size
}
pub impl Default for TerminalData with fn default() -> TerminalData {
  TerminalData::{
    terminal_id : Default::default(),
    data : Default::default(),
    compressed : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TerminalData::TerminalData(terminal_id : Int, data : Bytes, compressed : Bool) -> TerminalData {
  TerminalData::{
    terminal_id,
    data,
    compressed,
  }
}
pub impl @lib.Read for TerminalData with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalData raise {
  let msg : TerminalData = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.data = reader |> @lib.read_bytes()
      (3, _) => msg.compressed = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalData with fn write(self: TerminalData, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.data != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.data)
  }
  if self.compressed != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_bool(self.compressed)
  }
}
pub impl ToJson for TerminalData with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  if self.compressed != Default::default() {
  json["compressed"] = ToJson::to_json(self.compressed)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalData with fn from_json(json: Json, path: @json.JsonPath) -> TerminalData raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalData"))
  }
  let message : TerminalData = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      ("compressed", value) => message.compressed = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalData with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalData with Eq::{not_equal}
pub extend TerminalData with Debug::{to_repr}
pub extend TerminalData with Default::{default}
pub extend TerminalData with @lib.Sized::{size_of}
pub extend TerminalData with @lib.Read::{read, read_with_limit}
pub extend TerminalData with @lib.Write::{write}
pub extend TerminalData with ToJson::{to_json}
pub extend TerminalData with @json.FromJson::{from_json}
pub(all) struct CloseTerminal {
  mut terminal_id : Int
} derive(Eq, Debug)
pub impl @lib.Sized for CloseTerminal with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  size
}
pub impl Default for CloseTerminal with fn default() -> CloseTerminal {
  CloseTerminal::{
    terminal_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn CloseTerminal::CloseTerminal(terminal_id : Int) -> CloseTerminal {
  CloseTerminal::{
    terminal_id,
  }
}
pub impl @lib.Read for CloseTerminal with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> CloseTerminal raise {
  let msg : CloseTerminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for CloseTerminal with fn write(self: CloseTerminal, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
}
pub impl ToJson for CloseTerminal with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for CloseTerminal with fn from_json(json: Json, path: @json.JsonPath) -> CloseTerminal raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for CloseTerminal"))
  }
  let message : CloseTerminal = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend CloseTerminal with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend CloseTerminal with Eq::{not_equal}
pub extend CloseTerminal with Debug::{to_repr}
pub extend CloseTerminal with Default::{default}
pub extend CloseTerminal with @lib.Sized::{size_of}
pub extend CloseTerminal with @lib.Read::{read, read_with_limit}
pub extend CloseTerminal with @lib.Write::{write}
pub extend CloseTerminal with ToJson::{to_json}
pub extend CloseTerminal with @json.FromJson::{from_json}
pub(all) struct TerminalAction {
  mut union : TerminalAction_Union
} derive(Eq, Debug)
pub(all) enum TerminalAction_Union {
  Open(OpenTerminal)
  Data(TerminalData)
  Resize(ResizeTerminal)
  Close(CloseTerminal)
  NotSet
} derive(Eq, Debug)
pub impl Default for TerminalAction_Union with fn default() -> TerminalAction_Union {
  NotSet
}
pub impl @json.FromJson for TerminalAction_Union with fn from_json(json: Json, path: @json.JsonPath) -> TerminalAction_Union raise {
  try { TerminalAction_Union::Open(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalAction_Union::Data(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalAction_Union::Resize(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalAction_Union::Close(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
TerminalAction_Union::NotSet
}
pub impl ToJson for TerminalAction_Union with fn to_json(self : TerminalAction_Union) -> Json {
  match self {
    TerminalAction_Union::Open(v) => ToJson::to_json(v)
    TerminalAction_Union::Data(v) => ToJson::to_json(v)
    TerminalAction_Union::Resize(v) => ToJson::to_json(v)
    TerminalAction_Union::Close(v) => ToJson::to_json(v)
    TerminalAction_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend TerminalAction_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalAction_Union with Eq::{not_equal}
pub extend TerminalAction_Union with Debug::{to_repr}
pub extend TerminalAction_Union with Default::{default}
pub extend TerminalAction_Union with ToJson::{to_json}
pub extend TerminalAction_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for TerminalAction with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Open(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    Data(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    Resize(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    Close(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for TerminalAction with fn default() -> TerminalAction {
  TerminalAction::{
    union : TerminalAction_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn TerminalAction::TerminalAction(union?: TerminalAction_Union = TerminalAction_Union::NotSet) -> TerminalAction {
  TerminalAction::{
    union,
  }
}
pub impl @lib.Read for TerminalAction with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalAction raise {
  let msg : TerminalAction = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : OpenTerminal) |> TerminalAction_Union::Open
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalData) |> TerminalAction_Union::Data
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ResizeTerminal) |> TerminalAction_Union::Resize
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CloseTerminal) |> TerminalAction_Union::Close
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalAction with fn write(self: TerminalAction, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    TerminalAction_Union::Open(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    TerminalAction_Union::Data(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    TerminalAction_Union::Resize(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    TerminalAction_Union::Close(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    TerminalAction_Union::NotSet => ()
  }
}
pub impl ToJson for TerminalAction with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Open(v) => json["open"] = ToJson::to_json(v)
    Data(v) => json["data"] = ToJson::to_json(v)
    Resize(v) => json["resize"] = ToJson::to_json(v)
    Close(v) => json["close"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalAction with fn from_json(json: Json, path: @json.JsonPath) -> TerminalAction raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalAction"))
  }
  let message : TerminalAction = Default::default()
  for key, value in obj {
    match (key, value) {
      ("open", value) => message.union = @json.from_json(value, path~)
      ("data", value) => message.union = @json.from_json(value, path~)
      ("resize", value) => message.union = @json.from_json(value, path~)
      ("close", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalAction with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalAction with Eq::{not_equal}
pub extend TerminalAction with Debug::{to_repr}
pub extend TerminalAction with Default::{default}
pub extend TerminalAction with @lib.Sized::{size_of}
pub extend TerminalAction with @lib.Read::{read, read_with_limit}
pub extend TerminalAction with @lib.Write::{write}
pub extend TerminalAction with ToJson::{to_json}
pub extend TerminalAction with @json.FromJson::{from_json}
pub(all) struct TerminalOpened {
  mut terminal_id : Int
  mut success : Bool
  mut message : String
  mut pid : UInt
  mut service_id : String
  mut persistent_sessions : Array[Int]
  mut replay_terminal_output : Bool
} derive(Eq, Debug)
pub impl @lib.Sized for TerminalOpened with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.success != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.success))
  }
  if self.message != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.message))
  }
  if self.pid != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.pid))
  }
  if self.service_id != Default::default() {
    size += @lib.size_of_length_delimited_field(5U, @lib.size_of(self.service_id))
  }
  if !self.persistent_sessions.is_empty() {
    size += @lib.size_of_length_delimited_field(6U, self.persistent_sessions.iter().map(@lib.size_of).fold(init=0U, UInt::add))
  }
  if self.replay_terminal_output != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.replay_terminal_output))
  }
  size
}
pub impl Default for TerminalOpened with fn default() -> TerminalOpened {
  TerminalOpened::{
    terminal_id : Default::default(),
    success : Default::default(),
    message : Default::default(),
    pid : Default::default(),
    service_id : Default::default(),
    persistent_sessions : [],
    replay_terminal_output : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TerminalOpened::TerminalOpened(terminal_id : Int, success : Bool, message : String, pid : UInt, service_id : String, persistent_sessions : Array[Int], replay_terminal_output : Bool) -> TerminalOpened {
  TerminalOpened::{
    terminal_id,
    success,
    message,
    pid,
    service_id,
    persistent_sessions,
    replay_terminal_output,
  }
}
pub impl @lib.Read for TerminalOpened with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalOpened raise {
  let msg : TerminalOpened = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.success = reader |> @lib.read_bool()
      (3, _) => msg.message = reader |> @lib.read_string()
      (4, _) => msg.pid = reader |> @lib.read_uint32()
      (5, _) => msg.service_id = reader |> @lib.read_string()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => { msg.persistent_sessions.push_iter((reader |> @lib.read_packed(@lib.read_int32, None)).iter()) }
      (6, @lib.WIRE_TYPE_VARINT) => msg.persistent_sessions.push(reader |> @lib.read_int32())
      (7, _) => msg.replay_terminal_output = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalOpened with fn write(self: TerminalOpened, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.success != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.success)
  }
  if self.message != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.message)
  }
  if self.pid != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint32(self.pid)
  }
  if self.service_id != Default::default() {
  writer |> @lib.write_varint(42UL);
  writer |> @lib.write_string(self.service_id)
  }
  if !self.persistent_sessions.is_empty() {
    writer |> @lib.write_varint(50UL)
    let size = self.persistent_sessions.iter().map(@lib.size_of).fold(init=0U, UInt::add)
    writer |> @lib.write_uint32(size)
    for item in self.persistent_sessions {
        writer |> @lib.write_int32(item)
    }
  }
  if self.replay_terminal_output != Default::default() {
  writer |> @lib.write_varint(56UL);
  writer |> @lib.write_bool(self.replay_terminal_output)
  }
}
pub impl ToJson for TerminalOpened with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.success != Default::default() {
  json["success"] = ToJson::to_json(self.success)
  }
  if self.message != Default::default() {
  json["message"] = ToJson::to_json(self.message)
  }
  if self.pid != Default::default() {
  json["pid"] = ToJson::to_json(self.pid)
  }
  if self.service_id != Default::default() {
  json["serviceId"] = ToJson::to_json(self.service_id)
  }
  if self.persistent_sessions != Default::default() {
  json["persistentSessions"] = ToJson::to_json(self.persistent_sessions)
  }
  if self.replay_terminal_output != Default::default() {
  json["replayTerminalOutput"] = ToJson::to_json(self.replay_terminal_output)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalOpened with fn from_json(json: Json, path: @json.JsonPath) -> TerminalOpened raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalOpened"))
  }
  let message : TerminalOpened = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("success", value) => message.success = @json.from_json(value, path~)
      ("message", value) => message.message = @json.from_json(value, path~)
      ("pid", value) => message.pid = @json.from_json(value, path~)
      ("serviceId", value) => message.service_id = @json.from_json(value, path~)
      ("persistentSessions", Array(value)) => message.persistent_sessions = value.map(v => 
@json.from_json(v, path~))
      ("replayTerminalOutput", value) => message.replay_terminal_output = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalOpened with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalOpened with Eq::{not_equal}
pub extend TerminalOpened with Debug::{to_repr}
pub extend TerminalOpened with Default::{default}
pub extend TerminalOpened with @lib.Sized::{size_of}
pub extend TerminalOpened with @lib.Read::{read, read_with_limit}
pub extend TerminalOpened with @lib.Write::{write}
pub extend TerminalOpened with ToJson::{to_json}
pub extend TerminalOpened with @json.FromJson::{from_json}
pub(all) struct TerminalClosed {
  mut terminal_id : Int
  mut exit_code : Int
} derive(Eq, Debug)
pub impl @lib.Sized for TerminalClosed with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.exit_code != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.exit_code))
  }
  size
}
pub impl Default for TerminalClosed with fn default() -> TerminalClosed {
  TerminalClosed::{
    terminal_id : Default::default(),
    exit_code : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TerminalClosed::TerminalClosed(terminal_id : Int, exit_code : Int) -> TerminalClosed {
  TerminalClosed::{
    terminal_id,
    exit_code,
  }
}
pub impl @lib.Read for TerminalClosed with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalClosed raise {
  let msg : TerminalClosed = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.exit_code = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalClosed with fn write(self: TerminalClosed, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.exit_code != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_int32(self.exit_code)
  }
}
pub impl ToJson for TerminalClosed with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.exit_code != Default::default() {
  json["exitCode"] = ToJson::to_json(self.exit_code)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalClosed with fn from_json(json: Json, path: @json.JsonPath) -> TerminalClosed raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalClosed"))
  }
  let message : TerminalClosed = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("exitCode", value) => message.exit_code = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalClosed with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalClosed with Eq::{not_equal}
pub extend TerminalClosed with Debug::{to_repr}
pub extend TerminalClosed with Default::{default}
pub extend TerminalClosed with @lib.Sized::{size_of}
pub extend TerminalClosed with @lib.Read::{read, read_with_limit}
pub extend TerminalClosed with @lib.Write::{write}
pub extend TerminalClosed with ToJson::{to_json}
pub extend TerminalClosed with @json.FromJson::{from_json}
pub(all) struct TerminalError {
  mut terminal_id : Int
  mut message : String
} derive(Eq, Debug)
pub impl @lib.Sized for TerminalError with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  if self.message != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.message))
  }
  size
}
pub impl Default for TerminalError with fn default() -> TerminalError {
  TerminalError::{
    terminal_id : Default::default(),
    message : Default::default(),
  }
}
#alias(new, deprecated)
pub fn TerminalError::TerminalError(terminal_id : Int, message : String) -> TerminalError {
  TerminalError::{
    terminal_id,
    message,
  }
}
pub impl @lib.Read for TerminalError with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalError raise {
  let msg : TerminalError = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.message = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalError with fn write(self: TerminalError, writer : &@lib.Writer) -> Unit raise {
  if self.terminal_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.terminal_id)
  }
  if self.message != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.message)
  }
}
pub impl ToJson for TerminalError with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.terminal_id != Default::default() {
  json["terminalId"] = ToJson::to_json(self.terminal_id)
  }
  if self.message != Default::default() {
  json["message"] = ToJson::to_json(self.message)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalError with fn from_json(json: Json, path: @json.JsonPath) -> TerminalError raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalError"))
  }
  let message : TerminalError = Default::default()
  for key, value in obj {
    match (key, value) {
      ("terminalId", value) => message.terminal_id = @json.from_json(value, path~)
      ("message", value) => message.message = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalError with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalError with Eq::{not_equal}
pub extend TerminalError with Debug::{to_repr}
pub extend TerminalError with Default::{default}
pub extend TerminalError with @lib.Sized::{size_of}
pub extend TerminalError with @lib.Read::{read, read_with_limit}
pub extend TerminalError with @lib.Write::{write}
pub extend TerminalError with ToJson::{to_json}
pub extend TerminalError with @json.FromJson::{from_json}
pub(all) struct TerminalResponse {
  mut union : TerminalResponse_Union
} derive(Eq, Debug)
pub(all) enum TerminalResponse_Union {
  Opened(TerminalOpened)
  Data(TerminalData)
  Closed(TerminalClosed)
  Error(TerminalError)
  NotSet
} derive(Eq, Debug)
pub impl Default for TerminalResponse_Union with fn default() -> TerminalResponse_Union {
  NotSet
}
pub impl @json.FromJson for TerminalResponse_Union with fn from_json(json: Json, path: @json.JsonPath) -> TerminalResponse_Union raise {
  try { TerminalResponse_Union::Opened(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalResponse_Union::Data(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalResponse_Union::Closed(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { TerminalResponse_Union::Error(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
TerminalResponse_Union::NotSet
}
pub impl ToJson for TerminalResponse_Union with fn to_json(self : TerminalResponse_Union) -> Json {
  match self {
    TerminalResponse_Union::Opened(v) => ToJson::to_json(v)
    TerminalResponse_Union::Data(v) => ToJson::to_json(v)
    TerminalResponse_Union::Closed(v) => ToJson::to_json(v)
    TerminalResponse_Union::Error(v) => ToJson::to_json(v)
    TerminalResponse_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend TerminalResponse_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalResponse_Union with Eq::{not_equal}
pub extend TerminalResponse_Union with Debug::{to_repr}
pub extend TerminalResponse_Union with Default::{default}
pub extend TerminalResponse_Union with ToJson::{to_json}
pub extend TerminalResponse_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for TerminalResponse with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Opened(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    Data(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    Closed(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    Error(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for TerminalResponse with fn default() -> TerminalResponse {
  TerminalResponse::{
    union : TerminalResponse_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn TerminalResponse::TerminalResponse(union?: TerminalResponse_Union = TerminalResponse_Union::NotSet) -> TerminalResponse {
  TerminalResponse::{
    union,
  }
}
pub impl @lib.Read for TerminalResponse with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> TerminalResponse raise {
  let msg : TerminalResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalOpened) |> TerminalResponse_Union::Opened
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalData) |> TerminalResponse_Union::Data
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalClosed) |> TerminalResponse_Union::Closed
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalError) |> TerminalResponse_Union::Error
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for TerminalResponse with fn write(self: TerminalResponse, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    TerminalResponse_Union::Opened(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    TerminalResponse_Union::Data(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    TerminalResponse_Union::Closed(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    TerminalResponse_Union::Error(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    TerminalResponse_Union::NotSet => ()
  }
}
pub impl ToJson for TerminalResponse with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Opened(v) => json["opened"] = ToJson::to_json(v)
    Data(v) => json["data"] = ToJson::to_json(v)
    Closed(v) => json["closed"] = ToJson::to_json(v)
    Error(v) => json["error"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for TerminalResponse with fn from_json(json: Json, path: @json.JsonPath) -> TerminalResponse raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for TerminalResponse"))
  }
  let message : TerminalResponse = Default::default()
  for key, value in obj {
    match (key, value) {
      ("opened", value) => message.union = @json.from_json(value, path~)
      ("data", value) => message.union = @json.from_json(value, path~)
      ("closed", value) => message.union = @json.from_json(value, path~)
      ("error", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend TerminalResponse with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend TerminalResponse with Eq::{not_equal}
pub extend TerminalResponse with Debug::{to_repr}
pub extend TerminalResponse with Default::{default}
pub extend TerminalResponse with @lib.Sized::{size_of}
pub extend TerminalResponse with @lib.Read::{read, read_with_limit}
pub extend TerminalResponse with @lib.Write::{write}
pub extend TerminalResponse with ToJson::{to_json}
pub extend TerminalResponse with @json.FromJson::{from_json}
pub(all) struct PortForwardOpen {
  mut channel_id : Int
  mut host : String
  mut port : Int
  mut window : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for PortForwardOpen with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  if self.host != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.host))
  }
  if self.port != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.port))
  }
  if self.window != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.window))
  }
  size
}
pub impl Default for PortForwardOpen with fn default() -> PortForwardOpen {
  PortForwardOpen::{
    channel_id : Default::default(),
    host : Default::default(),
    port : Default::default(),
    window : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForwardOpen::PortForwardOpen(channel_id : Int, host : String, port : Int, window : UInt) -> PortForwardOpen {
  PortForwardOpen::{
    channel_id,
    host,
    port,
    window,
  }
}
pub impl @lib.Read for PortForwardOpen with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardOpen raise {
  let msg : PortForwardOpen = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      (2, _) => msg.host = reader |> @lib.read_string()
      (3, _) => msg.port = reader |> @lib.read_int32()
      (4, _) => msg.window = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardOpen with fn write(self: PortForwardOpen, writer : &@lib.Writer) -> Unit raise {
  if self.channel_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.channel_id)
  }
  if self.host != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_string(self.host)
  }
  if self.port != Default::default() {
  writer |> @lib.write_varint(24UL);
  writer |> @lib.write_int32(self.port)
  }
  if self.window != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint32(self.window)
  }
}
pub impl ToJson for PortForwardOpen with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.channel_id != Default::default() {
  json["channelId"] = ToJson::to_json(self.channel_id)
  }
  if self.host != Default::default() {
  json["host"] = ToJson::to_json(self.host)
  }
  if self.port != Default::default() {
  json["port"] = ToJson::to_json(self.port)
  }
  if self.window != Default::default() {
  json["window"] = ToJson::to_json(self.window)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardOpen with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardOpen raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardOpen"))
  }
  let message : PortForwardOpen = Default::default()
  for key, value in obj {
    match (key, value) {
      ("channelId", value) => message.channel_id = @json.from_json(value, path~)
      ("host", value) => message.host = @json.from_json(value, path~)
      ("port", value) => message.port = @json.from_json(value, path~)
      ("window", value) => message.window = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardOpen with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardOpen with Eq::{not_equal}
pub extend PortForwardOpen with Debug::{to_repr}
pub extend PortForwardOpen with Default::{default}
pub extend PortForwardOpen with @lib.Sized::{size_of}
pub extend PortForwardOpen with @lib.Read::{read, read_with_limit}
pub extend PortForwardOpen with @lib.Write::{write}
pub extend PortForwardOpen with ToJson::{to_json}
pub extend PortForwardOpen with @json.FromJson::{from_json}
pub(all) struct PortForwardOpened {
  mut channel_id : Int
  mut success : Bool
  mut message : String
  mut window : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for PortForwardOpened with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  if self.success != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.success))
  }
  if self.message != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.message))
  }
  if self.window != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.window))
  }
  size
}
pub impl Default for PortForwardOpened with fn default() -> PortForwardOpened {
  PortForwardOpened::{
    channel_id : Default::default(),
    success : Default::default(),
    message : Default::default(),
    window : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForwardOpened::PortForwardOpened(channel_id : Int, success : Bool, message : String, window : UInt) -> PortForwardOpened {
  PortForwardOpened::{
    channel_id,
    success,
    message,
    window,
  }
}
pub impl @lib.Read for PortForwardOpened with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardOpened raise {
  let msg : PortForwardOpened = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      (2, _) => msg.success = reader |> @lib.read_bool()
      (3, _) => msg.message = reader |> @lib.read_string()
      (4, _) => msg.window = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardOpened with fn write(self: PortForwardOpened, writer : &@lib.Writer) -> Unit raise {
  if self.channel_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.channel_id)
  }
  if self.success != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_bool(self.success)
  }
  if self.message != Default::default() {
  writer |> @lib.write_varint(26UL);
  writer |> @lib.write_string(self.message)
  }
  if self.window != Default::default() {
  writer |> @lib.write_varint(32UL);
  writer |> @lib.write_uint32(self.window)
  }
}
pub impl ToJson for PortForwardOpened with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.channel_id != Default::default() {
  json["channelId"] = ToJson::to_json(self.channel_id)
  }
  if self.success != Default::default() {
  json["success"] = ToJson::to_json(self.success)
  }
  if self.message != Default::default() {
  json["message"] = ToJson::to_json(self.message)
  }
  if self.window != Default::default() {
  json["window"] = ToJson::to_json(self.window)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardOpened with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardOpened raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardOpened"))
  }
  let message : PortForwardOpened = Default::default()
  for key, value in obj {
    match (key, value) {
      ("channelId", value) => message.channel_id = @json.from_json(value, path~)
      ("success", value) => message.success = @json.from_json(value, path~)
      ("message", value) => message.message = @json.from_json(value, path~)
      ("window", value) => message.window = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardOpened with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardOpened with Eq::{not_equal}
pub extend PortForwardOpened with Debug::{to_repr}
pub extend PortForwardOpened with Default::{default}
pub extend PortForwardOpened with @lib.Sized::{size_of}
pub extend PortForwardOpened with @lib.Read::{read, read_with_limit}
pub extend PortForwardOpened with @lib.Write::{write}
pub extend PortForwardOpened with ToJson::{to_json}
pub extend PortForwardOpened with @json.FromJson::{from_json}
pub(all) struct PortForwardData {
  mut channel_id : Int
  mut data : Bytes
} derive(Eq, Debug)
pub impl @lib.Sized for PortForwardData with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(self.data))
  }
  size
}
pub impl Default for PortForwardData with fn default() -> PortForwardData {
  PortForwardData::{
    channel_id : Default::default(),
    data : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForwardData::PortForwardData(channel_id : Int, data : Bytes) -> PortForwardData {
  PortForwardData::{
    channel_id,
    data,
  }
}
pub impl @lib.Read for PortForwardData with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardData raise {
  let msg : PortForwardData = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      (2, _) => msg.data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardData with fn write(self: PortForwardData, writer : &@lib.Writer) -> Unit raise {
  if self.channel_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.channel_id)
  }
  if self.data != Default::default() {
  writer |> @lib.write_varint(18UL);
  writer |> @lib.write_bytes(self.data)
  }
}
pub impl ToJson for PortForwardData with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.channel_id != Default::default() {
  json["channelId"] = ToJson::to_json(self.channel_id)
  }
  if self.data != Default::default() {
  json["data"] = Json(@lib.base64_encode(self.data))
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardData with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardData raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardData"))
  }
  let message : PortForwardData = Default::default()
  for key, value in obj {
    match (key, value) {
      ("channelId", value) => message.channel_id = @json.from_json(value, path~)
      ("data", String(value)) => message.data = try @lib.base64_decode(value) catch { _ => raise @json.JsonDecodeError((path, "Invalid base64 encoding")) }
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardData with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardData with Eq::{not_equal}
pub extend PortForwardData with Debug::{to_repr}
pub extend PortForwardData with Default::{default}
pub extend PortForwardData with @lib.Sized::{size_of}
pub extend PortForwardData with @lib.Read::{read, read_with_limit}
pub extend PortForwardData with @lib.Write::{write}
pub extend PortForwardData with ToJson::{to_json}
pub extend PortForwardData with @json.FromJson::{from_json}
pub(all) struct PortForwardClose {
  mut channel_id : Int
} derive(Eq, Debug)
pub impl @lib.Sized for PortForwardClose with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  size
}
pub impl Default for PortForwardClose with fn default() -> PortForwardClose {
  PortForwardClose::{
    channel_id : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForwardClose::PortForwardClose(channel_id : Int) -> PortForwardClose {
  PortForwardClose::{
    channel_id,
  }
}
pub impl @lib.Read for PortForwardClose with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardClose raise {
  let msg : PortForwardClose = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardClose with fn write(self: PortForwardClose, writer : &@lib.Writer) -> Unit raise {
  if self.channel_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.channel_id)
  }
}
pub impl ToJson for PortForwardClose with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.channel_id != Default::default() {
  json["channelId"] = ToJson::to_json(self.channel_id)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardClose with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardClose raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardClose"))
  }
  let message : PortForwardClose = Default::default()
  for key, value in obj {
    match (key, value) {
      ("channelId", value) => message.channel_id = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardClose with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardClose with Eq::{not_equal}
pub extend PortForwardClose with Debug::{to_repr}
pub extend PortForwardClose with Default::{default}
pub extend PortForwardClose with @lib.Sized::{size_of}
pub extend PortForwardClose with @lib.Read::{read, read_with_limit}
pub extend PortForwardClose with @lib.Write::{write}
pub extend PortForwardClose with ToJson::{to_json}
pub extend PortForwardClose with @json.FromJson::{from_json}
pub(all) struct PortForwardWindowUpdate {
  mut channel_id : Int
  mut add : UInt
} derive(Eq, Debug)
pub impl @lib.Sized for PortForwardWindowUpdate with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  if self.add != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.add))
  }
  size
}
pub impl Default for PortForwardWindowUpdate with fn default() -> PortForwardWindowUpdate {
  PortForwardWindowUpdate::{
    channel_id : Default::default(),
    add : Default::default(),
  }
}
#alias(new, deprecated)
pub fn PortForwardWindowUpdate::PortForwardWindowUpdate(channel_id : Int, add : UInt) -> PortForwardWindowUpdate {
  PortForwardWindowUpdate::{
    channel_id,
    add,
  }
}
pub impl @lib.Read for PortForwardWindowUpdate with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardWindowUpdate raise {
  let msg : PortForwardWindowUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      (2, _) => msg.add = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardWindowUpdate with fn write(self: PortForwardWindowUpdate, writer : &@lib.Writer) -> Unit raise {
  if self.channel_id != Default::default() {
  writer |> @lib.write_varint(8UL);
  writer |> @lib.write_int32(self.channel_id)
  }
  if self.add != Default::default() {
  writer |> @lib.write_varint(16UL);
  writer |> @lib.write_uint32(self.add)
  }
}
pub impl ToJson for PortForwardWindowUpdate with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  if self.channel_id != Default::default() {
  json["channelId"] = ToJson::to_json(self.channel_id)
  }
  if self.add != Default::default() {
  json["add"] = ToJson::to_json(self.add)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardWindowUpdate with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardWindowUpdate raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardWindowUpdate"))
  }
  let message : PortForwardWindowUpdate = Default::default()
  for key, value in obj {
    match (key, value) {
      ("channelId", value) => message.channel_id = @json.from_json(value, path~)
      ("add", value) => message.add = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardWindowUpdate with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardWindowUpdate with Eq::{not_equal}
pub extend PortForwardWindowUpdate with Debug::{to_repr}
pub extend PortForwardWindowUpdate with Default::{default}
pub extend PortForwardWindowUpdate with @lib.Sized::{size_of}
pub extend PortForwardWindowUpdate with @lib.Read::{read, read_with_limit}
pub extend PortForwardWindowUpdate with @lib.Write::{write}
pub extend PortForwardWindowUpdate with ToJson::{to_json}
pub extend PortForwardWindowUpdate with @json.FromJson::{from_json}
pub(all) struct PortForwardChannel {
  mut union : PortForwardChannel_Union
} derive(Eq, Debug)
pub(all) enum PortForwardChannel_Union {
  Open(PortForwardOpen)
  Opened(PortForwardOpened)
  Data(PortForwardData)
  Close(PortForwardClose)
  WindowUpdate(PortForwardWindowUpdate)
  NotSet
} derive(Eq, Debug)
pub impl Default for PortForwardChannel_Union with fn default() -> PortForwardChannel_Union {
  NotSet
}
pub impl @json.FromJson for PortForwardChannel_Union with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardChannel_Union raise {
  try { PortForwardChannel_Union::Open(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { PortForwardChannel_Union::Opened(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { PortForwardChannel_Union::Data(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { PortForwardChannel_Union::Close(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { PortForwardChannel_Union::WindowUpdate(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
PortForwardChannel_Union::NotSet
}
pub impl ToJson for PortForwardChannel_Union with fn to_json(self : PortForwardChannel_Union) -> Json {
  match self {
    PortForwardChannel_Union::Open(v) => ToJson::to_json(v)
    PortForwardChannel_Union::Opened(v) => ToJson::to_json(v)
    PortForwardChannel_Union::Data(v) => ToJson::to_json(v)
    PortForwardChannel_Union::Close(v) => ToJson::to_json(v)
    PortForwardChannel_Union::WindowUpdate(v) => ToJson::to_json(v)
    PortForwardChannel_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend PortForwardChannel_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardChannel_Union with Eq::{not_equal}
pub extend PortForwardChannel_Union with Debug::{to_repr}
pub extend PortForwardChannel_Union with Default::{default}
pub extend PortForwardChannel_Union with ToJson::{to_json}
pub extend PortForwardChannel_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for PortForwardChannel with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Open(v) => { size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v)) }
    Opened(v) => { size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v)) }
    Data(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    Close(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    WindowUpdate(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for PortForwardChannel with fn default() -> PortForwardChannel {
  PortForwardChannel::{
    union : PortForwardChannel_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn PortForwardChannel::PortForwardChannel(union?: PortForwardChannel_Union = PortForwardChannel_Union::NotSet) -> PortForwardChannel {
  PortForwardChannel::{
    union,
  }
}
pub impl @lib.Read for PortForwardChannel with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> PortForwardChannel raise {
  let msg : PortForwardChannel = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardOpen) |> PortForwardChannel_Union::Open
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardOpened) |> PortForwardChannel_Union::Opened
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardData) |> PortForwardChannel_Union::Data
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardClose) |> PortForwardChannel_Union::Close
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardWindowUpdate) |> PortForwardChannel_Union::WindowUpdate
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for PortForwardChannel with fn write(self: PortForwardChannel, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    PortForwardChannel_Union::Open(v) => {
      writer |> @lib.write_varint(10UL)
      writer |> @lib.write_message(v)
     }
    PortForwardChannel_Union::Opened(v) => {
      writer |> @lib.write_varint(18UL)
      writer |> @lib.write_message(v)
     }
    PortForwardChannel_Union::Data(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    PortForwardChannel_Union::Close(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    PortForwardChannel_Union::WindowUpdate(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    PortForwardChannel_Union::NotSet => ()
  }
}
pub impl ToJson for PortForwardChannel with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    Open(v) => json["open"] = ToJson::to_json(v)
    Opened(v) => json["opened"] = ToJson::to_json(v)
    Data(v) => json["data"] = ToJson::to_json(v)
    Close(v) => json["close"] = ToJson::to_json(v)
    WindowUpdate(v) => json["windowUpdate"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for PortForwardChannel with fn from_json(json: Json, path: @json.JsonPath) -> PortForwardChannel raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for PortForwardChannel"))
  }
  let message : PortForwardChannel = Default::default()
  for key, value in obj {
    match (key, value) {
      ("open", value) => message.union = @json.from_json(value, path~)
      ("opened", value) => message.union = @json.from_json(value, path~)
      ("data", value) => message.union = @json.from_json(value, path~)
      ("close", value) => message.union = @json.from_json(value, path~)
      ("windowUpdate", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend PortForwardChannel with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend PortForwardChannel with Eq::{not_equal}
pub extend PortForwardChannel with Debug::{to_repr}
pub extend PortForwardChannel with Default::{default}
pub extend PortForwardChannel with @lib.Sized::{size_of}
pub extend PortForwardChannel with @lib.Read::{read, read_with_limit}
pub extend PortForwardChannel with @lib.Write::{write}
pub extend PortForwardChannel with ToJson::{to_json}
pub extend PortForwardChannel with @json.FromJson::{from_json}
pub(all) struct Message {
  mut union : Message_Union
} derive(Eq, Debug)
pub(all) enum Message_Union {
  SignedId(SignedId)
  PublicKey(PublicKey)
  TestDelay(TestDelay)
  VideoFrame(VideoFrame)
  LoginRequest(LoginRequest)
  LoginResponse(LoginResponse)
  Hash(Hash)
  MouseEvent(MouseEvent)
  AudioFrame(AudioFrame)
  CursorData(CursorData)
  CursorPosition(CursorPosition)
  CursorId(UInt64)
  KeyEvent(KeyEvent)
  Clipboard(Clipboard)
  FileAction(FileAction)
  FileResponse(FileResponse)
  Misc(Misc)
  Cliprdr(Cliprdr)
  MessageBox(MessageBox)
  SwitchSidesResponse(SwitchSidesResponse)
  VoiceCallRequest(VoiceCallRequest)
  VoiceCallResponse(VoiceCallResponse)
  PeerInfo(PeerInfo)
  PointerDeviceEvent(PointerDeviceEvent)
  Auth_2Fa(Auth2FA)
  MultiClipboards(MultiClipboards)
  ScreenshotRequest(ScreenshotRequest)
  ScreenshotResponse(ScreenshotResponse)
  TerminalAction(TerminalAction)
  TerminalResponse(TerminalResponse)
  PortForwardChannel(PortForwardChannel)
  OsLogin(OSLogin)
  NotSet
} derive(Eq, Debug)
pub impl Default for Message_Union with fn default() -> Message_Union {
  NotSet
}
pub impl @json.FromJson for Message_Union with fn from_json(json: Json, path: @json.JsonPath) -> Message_Union raise {
  try { Message_Union::SignedId(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::PublicKey(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::TestDelay(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::VideoFrame(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::LoginRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::LoginResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::Hash(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::MouseEvent(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::AudioFrame(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::CursorData(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::CursorPosition(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::CursorId(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::KeyEvent(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::Clipboard(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::FileAction(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::FileResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::Misc(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::Cliprdr(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::MessageBox(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::SwitchSidesResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::VoiceCallRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::VoiceCallResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::PeerInfo(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::PointerDeviceEvent(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::Auth_2Fa(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::MultiClipboards(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::ScreenshotRequest(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::ScreenshotResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::TerminalAction(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::TerminalResponse(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::PortForwardChannel(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
  try { Message_Union::OsLogin(json |> @json.from_json(path~)) } catch {
    _ => ()
  } noraise {
    v => return v
  }
Message_Union::NotSet
}
pub impl ToJson for Message_Union with fn to_json(self : Message_Union) -> Json {
  match self {
    Message_Union::SignedId(v) => ToJson::to_json(v)
    Message_Union::PublicKey(v) => ToJson::to_json(v)
    Message_Union::TestDelay(v) => ToJson::to_json(v)
    Message_Union::VideoFrame(v) => ToJson::to_json(v)
    Message_Union::LoginRequest(v) => ToJson::to_json(v)
    Message_Union::LoginResponse(v) => ToJson::to_json(v)
    Message_Union::Hash(v) => ToJson::to_json(v)
    Message_Union::MouseEvent(v) => ToJson::to_json(v)
    Message_Union::AudioFrame(v) => ToJson::to_json(v)
    Message_Union::CursorData(v) => ToJson::to_json(v)
    Message_Union::CursorPosition(v) => ToJson::to_json(v)
    Message_Union::CursorId(v) => ToJson::to_json(v)
    Message_Union::KeyEvent(v) => ToJson::to_json(v)
    Message_Union::Clipboard(v) => ToJson::to_json(v)
    Message_Union::FileAction(v) => ToJson::to_json(v)
    Message_Union::FileResponse(v) => ToJson::to_json(v)
    Message_Union::Misc(v) => ToJson::to_json(v)
    Message_Union::Cliprdr(v) => ToJson::to_json(v)
    Message_Union::MessageBox(v) => ToJson::to_json(v)
    Message_Union::SwitchSidesResponse(v) => ToJson::to_json(v)
    Message_Union::VoiceCallRequest(v) => ToJson::to_json(v)
    Message_Union::VoiceCallResponse(v) => ToJson::to_json(v)
    Message_Union::PeerInfo(v) => ToJson::to_json(v)
    Message_Union::PointerDeviceEvent(v) => ToJson::to_json(v)
    Message_Union::Auth_2Fa(v) => ToJson::to_json(v)
    Message_Union::MultiClipboards(v) => ToJson::to_json(v)
    Message_Union::ScreenshotRequest(v) => ToJson::to_json(v)
    Message_Union::ScreenshotResponse(v) => ToJson::to_json(v)
    Message_Union::TerminalAction(v) => ToJson::to_json(v)
    Message_Union::TerminalResponse(v) => ToJson::to_json(v)
    Message_Union::PortForwardChannel(v) => ToJson::to_json(v)
    Message_Union::OsLogin(v) => ToJson::to_json(v)
    Message_Union::NotSet => Json::null()
  }
}
#deprecated("Use `==` instead")
pub extend Message_Union with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Message_Union with Eq::{not_equal}
pub extend Message_Union with Debug::{to_repr}
pub extend Message_Union with Default::{default}
pub extend Message_Union with ToJson::{to_json}
pub extend Message_Union with @json.FromJson::{from_json}
pub impl @lib.Sized for Message with fn size_of(self) {
  let mut size = 0U
  match self.union {
    SignedId(v) => { size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v)) }
    PublicKey(v) => { size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v)) }
    TestDelay(v) => { size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v)) }
    VideoFrame(v) => { size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v)) }
    LoginRequest(v) => { size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v)) }
    LoginResponse(v) => { size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v)) }
    Hash(v) => { size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v)) }
    MouseEvent(v) => { size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v)) }
    AudioFrame(v) => { size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v)) }
    CursorData(v) => { size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v)) }
    CursorPosition(v) => { size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v)) }
    CursorId(v) => { size += @lib.size_of_field(14U, @lib.size_of(v)) }
    KeyEvent(v) => { size += @lib.size_of_length_delimited_field(15U, @lib.size_of(v)) }
    Clipboard(v) => { size += @lib.size_of_length_delimited_field(16U, @lib.size_of(v)) }
    FileAction(v) => { size += @lib.size_of_length_delimited_field(17U, @lib.size_of(v)) }
    FileResponse(v) => { size += @lib.size_of_length_delimited_field(18U, @lib.size_of(v)) }
    Misc(v) => { size += @lib.size_of_length_delimited_field(19U, @lib.size_of(v)) }
    Cliprdr(v) => { size += @lib.size_of_length_delimited_field(20U, @lib.size_of(v)) }
    MessageBox(v) => { size += @lib.size_of_length_delimited_field(21U, @lib.size_of(v)) }
    SwitchSidesResponse(v) => { size += @lib.size_of_length_delimited_field(22U, @lib.size_of(v)) }
    VoiceCallRequest(v) => { size += @lib.size_of_length_delimited_field(23U, @lib.size_of(v)) }
    VoiceCallResponse(v) => { size += @lib.size_of_length_delimited_field(24U, @lib.size_of(v)) }
    PeerInfo(v) => { size += @lib.size_of_length_delimited_field(25U, @lib.size_of(v)) }
    PointerDeviceEvent(v) => { size += @lib.size_of_length_delimited_field(26U, @lib.size_of(v)) }
    Auth_2Fa(v) => { size += @lib.size_of_length_delimited_field(27U, @lib.size_of(v)) }
    MultiClipboards(v) => { size += @lib.size_of_length_delimited_field(28U, @lib.size_of(v)) }
    ScreenshotRequest(v) => { size += @lib.size_of_length_delimited_field(29U, @lib.size_of(v)) }
    ScreenshotResponse(v) => { size += @lib.size_of_length_delimited_field(30U, @lib.size_of(v)) }
    TerminalAction(v) => { size += @lib.size_of_length_delimited_field(31U, @lib.size_of(v)) }
    TerminalResponse(v) => { size += @lib.size_of_length_delimited_field(32U, @lib.size_of(v)) }
    PortForwardChannel(v) => { size += @lib.size_of_length_delimited_field(33U, @lib.size_of(v)) }
    OsLogin(v) => { size += @lib.size_of_length_delimited_field(34U, @lib.size_of(v)) }
    NotSet => ()
  }
  size
}
pub impl Default for Message with fn default() -> Message {
  Message::{
    union : Message_Union::NotSet,
  }
}
#alias(new, deprecated)
pub fn Message::Message(union?: Message_Union = Message_Union::NotSet) -> Message {
  Message::{
    union,
  }
}
pub impl @lib.Read for Message with fn read_with_limit(reader : @lib.LimitedReader[&@lib.Reader]) -> Message raise {
  let msg : Message = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SignedId) |> Message_Union::SignedId
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PublicKey) |> Message_Union::PublicKey
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TestDelay) |> Message_Union::TestDelay
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : VideoFrame) |> Message_Union::VideoFrame
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : LoginRequest) |> Message_Union::LoginRequest
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : LoginResponse) |> Message_Union::LoginResponse
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Hash) |> Message_Union::Hash
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : MouseEvent) |> Message_Union::MouseEvent
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : AudioFrame) |> Message_Union::AudioFrame
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CursorData) |> Message_Union::CursorData
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : CursorPosition) |> Message_Union::CursorPosition
      (14, _) => msg.union = reader |> @lib.read_uint64() |> Message_Union::CursorId
      (15, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : KeyEvent) |> Message_Union::KeyEvent
      (16, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Clipboard) |> Message_Union::Clipboard
      (17, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileAction) |> Message_Union::FileAction
      (18, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : FileResponse) |> Message_Union::FileResponse
      (19, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Misc) |> Message_Union::Misc
      (20, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Cliprdr) |> Message_Union::Cliprdr
      (21, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : MessageBox) |> Message_Union::MessageBox
      (22, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : SwitchSidesResponse) |> Message_Union::SwitchSidesResponse
      (23, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : VoiceCallRequest) |> Message_Union::VoiceCallRequest
      (24, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : VoiceCallResponse) |> Message_Union::VoiceCallResponse
      (25, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PeerInfo) |> Message_Union::PeerInfo
      (26, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PointerDeviceEvent) |> Message_Union::PointerDeviceEvent
      (27, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : Auth2FA) |> Message_Union::Auth_2Fa
      (28, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : MultiClipboards) |> Message_Union::MultiClipboards
      (29, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ScreenshotRequest) |> Message_Union::ScreenshotRequest
      (30, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : ScreenshotResponse) |> Message_Union::ScreenshotResponse
      (31, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalAction) |> Message_Union::TerminalAction
      (32, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : TerminalResponse) |> Message_Union::TerminalResponse
      (33, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : PortForwardChannel) |> Message_Union::PortForwardChannel
      (34, @lib.WIRE_TYPE_LENGTH_DELIMITED) => msg.union = (reader |> @lib.read_message() : OSLogin) |> Message_Union::OsLogin
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}
pub impl @lib.Write for Message with fn write(self: Message, writer : &@lib.Writer) -> Unit raise {
  match self.union {
    Message_Union::SignedId(v) => {
      writer |> @lib.write_varint(26UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::PublicKey(v) => {
      writer |> @lib.write_varint(34UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::TestDelay(v) => {
      writer |> @lib.write_varint(42UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::VideoFrame(v) => {
      writer |> @lib.write_varint(50UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::LoginRequest(v) => {
      writer |> @lib.write_varint(58UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::LoginResponse(v) => {
      writer |> @lib.write_varint(66UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::Hash(v) => {
      writer |> @lib.write_varint(74UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::MouseEvent(v) => {
      writer |> @lib.write_varint(82UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::AudioFrame(v) => {
      writer |> @lib.write_varint(90UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::CursorData(v) => {
      writer |> @lib.write_varint(98UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::CursorPosition(v) => {
      writer |> @lib.write_varint(106UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::CursorId(v) => {
      writer |> @lib.write_varint(112UL)
      writer |> @lib.write_uint64(v)
     }
    Message_Union::KeyEvent(v) => {
      writer |> @lib.write_varint(122UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::Clipboard(v) => {
      writer |> @lib.write_varint(130UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::FileAction(v) => {
      writer |> @lib.write_varint(138UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::FileResponse(v) => {
      writer |> @lib.write_varint(146UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::Misc(v) => {
      writer |> @lib.write_varint(154UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::Cliprdr(v) => {
      writer |> @lib.write_varint(162UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::MessageBox(v) => {
      writer |> @lib.write_varint(170UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::SwitchSidesResponse(v) => {
      writer |> @lib.write_varint(178UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::VoiceCallRequest(v) => {
      writer |> @lib.write_varint(186UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::VoiceCallResponse(v) => {
      writer |> @lib.write_varint(194UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::PeerInfo(v) => {
      writer |> @lib.write_varint(202UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::PointerDeviceEvent(v) => {
      writer |> @lib.write_varint(210UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::Auth_2Fa(v) => {
      writer |> @lib.write_varint(218UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::MultiClipboards(v) => {
      writer |> @lib.write_varint(226UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::ScreenshotRequest(v) => {
      writer |> @lib.write_varint(234UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::ScreenshotResponse(v) => {
      writer |> @lib.write_varint(242UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::TerminalAction(v) => {
      writer |> @lib.write_varint(250UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::TerminalResponse(v) => {
      writer |> @lib.write_varint(258UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::PortForwardChannel(v) => {
      writer |> @lib.write_varint(266UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::OsLogin(v) => {
      writer |> @lib.write_varint(274UL)
      writer |> @lib.write_message(v)
     }
    Message_Union::NotSet => ()
  }
}
pub impl ToJson for Message with fn to_json(self) {
  let json: Map[String, Json] = Map([])
  match self.union {
    NotSet => ()
    SignedId(v) => json["signedId"] = ToJson::to_json(v)
    PublicKey(v) => json["publicKey"] = ToJson::to_json(v)
    TestDelay(v) => json["testDelay"] = ToJson::to_json(v)
    VideoFrame(v) => json["videoFrame"] = ToJson::to_json(v)
    LoginRequest(v) => json["loginRequest"] = ToJson::to_json(v)
    LoginResponse(v) => json["loginResponse"] = ToJson::to_json(v)
    Hash(v) => json["hash"] = ToJson::to_json(v)
    MouseEvent(v) => json["mouseEvent"] = ToJson::to_json(v)
    AudioFrame(v) => json["audioFrame"] = ToJson::to_json(v)
    CursorData(v) => json["cursorData"] = ToJson::to_json(v)
    CursorPosition(v) => json["cursorPosition"] = ToJson::to_json(v)
    CursorId(v) => json["cursorId"] = ToJson::to_json(v)
    KeyEvent(v) => json["keyEvent"] = ToJson::to_json(v)
    Clipboard(v) => json["clipboard"] = ToJson::to_json(v)
    FileAction(v) => json["fileAction"] = ToJson::to_json(v)
    FileResponse(v) => json["fileResponse"] = ToJson::to_json(v)
    Misc(v) => json["misc"] = ToJson::to_json(v)
    Cliprdr(v) => json["cliprdr"] = ToJson::to_json(v)
    MessageBox(v) => json["messageBox"] = ToJson::to_json(v)
    SwitchSidesResponse(v) => json["switchSidesResponse"] = ToJson::to_json(v)
    VoiceCallRequest(v) => json["voiceCallRequest"] = ToJson::to_json(v)
    VoiceCallResponse(v) => json["voiceCallResponse"] = ToJson::to_json(v)
    PeerInfo(v) => json["peerInfo"] = ToJson::to_json(v)
    PointerDeviceEvent(v) => json["pointerDeviceEvent"] = ToJson::to_json(v)
    Auth_2Fa(v) => json["auth2fa"] = ToJson::to_json(v)
    MultiClipboards(v) => json["multiClipboards"] = ToJson::to_json(v)
    ScreenshotRequest(v) => json["screenshotRequest"] = ToJson::to_json(v)
    ScreenshotResponse(v) => json["screenshotResponse"] = ToJson::to_json(v)
    TerminalAction(v) => json["terminalAction"] = ToJson::to_json(v)
    TerminalResponse(v) => json["terminalResponse"] = ToJson::to_json(v)
    PortForwardChannel(v) => json["portForwardChannel"] = ToJson::to_json(v)
    OsLogin(v) => json["osLogin"] = ToJson::to_json(v)
  }
  Json::object(json)
}
pub impl @json.FromJson for Message with fn from_json(json: Json, path: @json.JsonPath) -> Message raise {
  guard json is Object(obj) else {
    raise @json.JsonDecodeError((path, "Expected an object for Message"))
  }
  let message : Message = Default::default()
  for key, value in obj {
    match (key, value) {
      ("signedId", value) => message.union = @json.from_json(value, path~)
      ("publicKey", value) => message.union = @json.from_json(value, path~)
      ("testDelay", value) => message.union = @json.from_json(value, path~)
      ("videoFrame", value) => message.union = @json.from_json(value, path~)
      ("loginRequest", value) => message.union = @json.from_json(value, path~)
      ("loginResponse", value) => message.union = @json.from_json(value, path~)
      ("hash", value) => message.union = @json.from_json(value, path~)
      ("mouseEvent", value) => message.union = @json.from_json(value, path~)
      ("audioFrame", value) => message.union = @json.from_json(value, path~)
      ("cursorData", value) => message.union = @json.from_json(value, path~)
      ("cursorPosition", value) => message.union = @json.from_json(value, path~)
      ("cursorId", value) => message.union = @json.from_json(value, path~)
      ("keyEvent", value) => message.union = @json.from_json(value, path~)
      ("clipboard", value) => message.union = @json.from_json(value, path~)
      ("fileAction", value) => message.union = @json.from_json(value, path~)
      ("fileResponse", value) => message.union = @json.from_json(value, path~)
      ("misc", value) => message.union = @json.from_json(value, path~)
      ("cliprdr", value) => message.union = @json.from_json(value, path~)
      ("messageBox", value) => message.union = @json.from_json(value, path~)
      ("switchSidesResponse", value) => message.union = @json.from_json(value, path~)
      ("voiceCallRequest", value) => message.union = @json.from_json(value, path~)
      ("voiceCallResponse", value) => message.union = @json.from_json(value, path~)
      ("peerInfo", value) => message.union = @json.from_json(value, path~)
      ("pointerDeviceEvent", value) => message.union = @json.from_json(value, path~)
      ("auth2fa", value) => message.union = @json.from_json(value, path~)
      ("multiClipboards", value) => message.union = @json.from_json(value, path~)
      ("screenshotRequest", value) => message.union = @json.from_json(value, path~)
      ("screenshotResponse", value) => message.union = @json.from_json(value, path~)
      ("terminalAction", value) => message.union = @json.from_json(value, path~)
      ("terminalResponse", value) => message.union = @json.from_json(value, path~)
      ("portForwardChannel", value) => message.union = @json.from_json(value, path~)
      ("osLogin", value) => message.union = @json.from_json(value, path~)
      (key, _) => raise @json.JsonDecodeError((path, "Unknown field \{key}"))
    }
  }
  message
}
#deprecated("Use `==` instead")
pub extend Message with Eq::{equal}
#deprecated("Use `!=` instead")
pub extend Message with Eq::{not_equal}
pub extend Message with Debug::{to_repr}
pub extend Message with Default::{default}
pub extend Message with @lib.Sized::{size_of}
pub extend Message with @lib.Read::{read, read_with_limit}
pub extend Message with @lib.Write::{write}
pub extend Message with ToJson::{to_json}
pub extend Message with @json.FromJson::{from_json}
