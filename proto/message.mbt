///|
#derive(Eq, Debug)
pub(all) enum Chroma {
  I420
  I444
  Unknown(@lib.Enum)
}

///|
pub fn Chroma::to_enum(self : Chroma) -> @lib.Enum {
  match self {
    Chroma::I420 => 0
    Chroma::I444 => 1
    Chroma::Unknown(value) => value
  }
}

///|
pub fn Chroma::from_enum(i : @lib.Enum) -> Chroma {
  match i.0 {
    0 => Chroma::I420
    1 => Chroma::I444
    _ => Chroma::Unknown(i)
  }
}

///|
pub impl Default for Chroma with fn default() -> Chroma {
  Chroma::I420
}

///|
pub impl @lib.Sized for Chroma with fn size_of(self : Chroma) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend Chroma with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Chroma with Eq::{not_equal}

///|
pub extend Chroma with Debug::{to_repr}

///|
pub extend Chroma with Default::{default}

///|
pub extend Chroma with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) enum KeyboardMode {
  Legacy
  Map
  Translate
  Auto
  Unknown(@lib.Enum)
}

///|
pub fn KeyboardMode::to_enum(self : KeyboardMode) -> @lib.Enum {
  match self {
    KeyboardMode::Legacy => 0
    KeyboardMode::Map => 1
    KeyboardMode::Translate => 2
    KeyboardMode::Auto => 3
    KeyboardMode::Unknown(value) => value
  }
}

///|
pub fn KeyboardMode::from_enum(i : @lib.Enum) -> KeyboardMode {
  match i.0 {
    0 => KeyboardMode::Legacy
    1 => KeyboardMode::Map
    2 => KeyboardMode::Translate
    3 => KeyboardMode::Auto
    _ => KeyboardMode::Unknown(i)
  }
}

///|
pub impl Default for KeyboardMode with fn default() -> KeyboardMode {
  KeyboardMode::Legacy
}

///|
pub impl @lib.Sized for KeyboardMode with fn size_of(self : KeyboardMode) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend KeyboardMode with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend KeyboardMode with Eq::{not_equal}

///|
pub extend KeyboardMode with Debug::{to_repr}

///|
pub extend KeyboardMode with Default::{default}

///|
pub extend KeyboardMode with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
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
}

///|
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

///|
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

///|
pub impl Default for ControlKey with fn default() -> ControlKey {
  ControlKey::Unknown
}

///|
pub impl @lib.Sized for ControlKey with fn size_of(self : ControlKey) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend ControlKey with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ControlKey with Eq::{not_equal}

///|
pub extend ControlKey with Debug::{to_repr}

///|
pub extend ControlKey with Default::{default}

///|
pub extend ControlKey with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) enum ClipboardFormat {
  Text
  Rtf
  Html
  ImageRgba
  ImagePng
  ImageSvg
  Special
  Unknown(@lib.Enum)
}

///|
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

///|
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

///|
pub impl Default for ClipboardFormat with fn default() -> ClipboardFormat {
  ClipboardFormat::Text
}

///|
pub impl @lib.Sized for ClipboardFormat with fn size_of(self : ClipboardFormat) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend ClipboardFormat with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ClipboardFormat with Eq::{not_equal}

///|
pub extend ClipboardFormat with Debug::{to_repr}

///|
pub extend ClipboardFormat with Default::{default}

///|
pub extend ClipboardFormat with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) enum FileType {
  Dir
  DirLink
  DirDrive
  File
  FileLink
  Unknown(@lib.Enum)
}

///|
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

///|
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

///|
pub impl Default for FileType with fn default() -> FileType {
  FileType::Dir
}

///|
pub impl @lib.Sized for FileType with fn size_of(self : FileType) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend FileType with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileType with Eq::{not_equal}

///|
pub extend FileType with Debug::{to_repr}

///|
pub extend FileType with Default::{default}

///|
pub extend FileType with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) enum ImageQuality {
  NotSet
  Low
  Balanced
  Best
  Unknown(@lib.Enum)
}

///|
pub fn ImageQuality::to_enum(self : ImageQuality) -> @lib.Enum {
  match self {
    ImageQuality::NotSet => 0
    ImageQuality::Low => 2
    ImageQuality::Balanced => 3
    ImageQuality::Best => 4
    ImageQuality::Unknown(value) => value
  }
}

///|
pub fn ImageQuality::from_enum(i : @lib.Enum) -> ImageQuality {
  match i.0 {
    0 => ImageQuality::NotSet
    2 => ImageQuality::Low
    3 => ImageQuality::Balanced
    4 => ImageQuality::Best
    _ => ImageQuality::Unknown(i)
  }
}

///|
pub impl Default for ImageQuality with fn default() -> ImageQuality {
  ImageQuality::NotSet
}

///|
pub impl @lib.Sized for ImageQuality with fn size_of(self : ImageQuality) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend ImageQuality with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ImageQuality with Eq::{not_equal}

///|
pub extend ImageQuality with Debug::{to_repr}

///|
pub extend ImageQuality with Default::{default}

///|
pub extend ImageQuality with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct EncodedVideoFrame {
  mut data : Bytes
  mut key : Bool
  mut pts : Int64
}

///|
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

///|
pub impl Default for EncodedVideoFrame with fn default() -> EncodedVideoFrame {
  EncodedVideoFrame::{
    data: Default::default(),
    key: Default::default(),
    pts: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn EncodedVideoFrame::EncodedVideoFrame(
  data : Bytes,
  key : Bool,
  pts : Int64,
) -> EncodedVideoFrame {
  EncodedVideoFrame::{ data, key, pts, }
}

///|
pub impl @lib.Read for EncodedVideoFrame with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> EncodedVideoFrame raise {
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

///|
pub impl @lib.Write for EncodedVideoFrame with fn write(
  self : EncodedVideoFrame,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.data != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.data)
  }
  if self.key != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.key)
  }
  if self.pts != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int64(self.pts)
  }
}

///|
#deprecated("Use `==` instead")
pub extend EncodedVideoFrame with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend EncodedVideoFrame with Eq::{not_equal}

///|
pub extend EncodedVideoFrame with Debug::{to_repr}

///|
pub extend EncodedVideoFrame with Default::{default}

///|
pub extend EncodedVideoFrame with @lib.Sized::{size_of}

///|
pub extend EncodedVideoFrame with @lib.Read::{read, read_with_limit}

///|
pub extend EncodedVideoFrame with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct EncodedVideoFrames {
  mut frames : Array[EncodedVideoFrame]
}

///|
pub impl @lib.Sized for EncodedVideoFrames with fn size_of(self) {
  let mut size = 0U
  for s in self.frames {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for EncodedVideoFrames with fn default() -> EncodedVideoFrames {
  EncodedVideoFrames::{ frames: [], }
}

///|
#alias(new, deprecated)
pub fn EncodedVideoFrames::EncodedVideoFrames(
  frames : Array[EncodedVideoFrame],
) -> EncodedVideoFrames {
  EncodedVideoFrames::{ frames, }
}

///|
pub impl @lib.Read for EncodedVideoFrames with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> EncodedVideoFrames raise {
  let msg : EncodedVideoFrames = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.frames.push((reader |> @lib.read_message() : EncodedVideoFrame))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for EncodedVideoFrames with fn write(
  self : EncodedVideoFrames,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.frames {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend EncodedVideoFrames with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend EncodedVideoFrames with Eq::{not_equal}

///|
pub extend EncodedVideoFrames with Debug::{to_repr}

///|
pub extend EncodedVideoFrames with Default::{default}

///|
pub extend EncodedVideoFrames with @lib.Sized::{size_of}

///|
pub extend EncodedVideoFrames with @lib.Read::{read, read_with_limit}

///|
pub extend EncodedVideoFrames with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct RGB {
  mut compress : Bool
}

///|
pub impl @lib.Sized for RGB with fn size_of(self) {
  let mut size = 0U
  if self.compress != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.compress))
  }
  size
}

///|
pub impl Default for RGB with fn default() -> RGB {
  RGB::{ compress: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn RGB::RGB(compress : Bool) -> RGB {
  RGB::{ compress, }
}

///|
pub impl @lib.Read for RGB with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> RGB raise {
  let msg : RGB = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.compress = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for RGB with fn write(self : RGB, writer : &@lib.Writer) -> Unit raise {
  if self.compress != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.compress)
  }
}

///|
#deprecated("Use `==` instead")
pub extend RGB with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend RGB with Eq::{not_equal}

///|
pub extend RGB with Debug::{to_repr}

///|
pub extend RGB with Default::{default}

///|
pub extend RGB with @lib.Sized::{size_of}

///|
pub extend RGB with @lib.Read::{read, read_with_limit}

///|
pub extend RGB with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct YUV {
  mut compress : Bool
  mut stride : Int32
}

///|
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

///|
pub impl Default for YUV with fn default() -> YUV {
  YUV::{ compress: Default::default(), stride: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn YUV::YUV(compress : Bool, stride : Int32) -> YUV {
  YUV::{ compress, stride, }
}

///|
pub impl @lib.Read for YUV with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> YUV raise {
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

///|
pub impl @lib.Write for YUV with fn write(self : YUV, writer : &@lib.Writer) -> Unit raise {
  if self.compress != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.compress)
  }
  if self.stride != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.stride)
  }
}

///|
#deprecated("Use `==` instead")
pub extend YUV with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend YUV with Eq::{not_equal}

///|
pub extend YUV with Debug::{to_repr}

///|
pub extend YUV with Default::{default}

///|
pub extend YUV with @lib.Sized::{size_of}

///|
pub extend YUV with @lib.Read::{read, read_with_limit}

///|
pub extend YUV with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct VideoFrame {
  mut display : Int32
  mut union : VideoFrame_Union
}

///|
#derive(Eq, Debug)
pub(all) enum VideoFrame_Union {
  Vp9S(EncodedVideoFrames)
  Rgb(RGB)
  Yuv(YUV)
  H264S(EncodedVideoFrames)
  H265S(EncodedVideoFrames)
  Vp8S(EncodedVideoFrames)
  Av1S(EncodedVideoFrames)
  NotSet
}

///|
pub impl Default for VideoFrame_Union with fn default() -> VideoFrame_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend VideoFrame_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend VideoFrame_Union with Eq::{not_equal}

///|
pub extend VideoFrame_Union with Debug::{to_repr}

///|
pub extend VideoFrame_Union with Default::{default}

///|
pub impl @lib.Sized for VideoFrame with fn size_of(self) {
  let mut size = 0U
  if self.display != Default::default() {
    size += @lib.size_of_field(14U, @lib.size_of(self.display))
  }
  match self.union {
    Vp9S(v) => size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    Rgb(v) => size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    Yuv(v) => size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    H264S(v) =>
      size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
    H265S(v) =>
      size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v))
    Vp8S(v) => size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v))
    Av1S(v) => size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for VideoFrame with fn default() -> VideoFrame {
  VideoFrame::{ display: Default::default(), union: VideoFrame_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn VideoFrame::VideoFrame(
  display : Int32,
  union~ : VideoFrame_Union = VideoFrame_Union::NotSet,
) -> VideoFrame {
  VideoFrame::{ display, union, }
}

///|
pub impl @lib.Read for VideoFrame with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> VideoFrame raise {
  let msg : VideoFrame = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (14, _) => msg.display = reader |> @lib.read_int32()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : EncodedVideoFrames)
          |> VideoFrame_Union::Vp9S
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : RGB)
          |> VideoFrame_Union::Rgb
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : YUV)
          |> VideoFrame_Union::Yuv
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : EncodedVideoFrames)
          |> VideoFrame_Union::H264S
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : EncodedVideoFrames)
          |> VideoFrame_Union::H265S
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : EncodedVideoFrames)
          |> VideoFrame_Union::Vp8S
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : EncodedVideoFrames)
          |> VideoFrame_Union::Av1S
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for VideoFrame with fn write(
  self : VideoFrame,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.display != Default::default() {
    writer |> @lib.write_varint(112UL)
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

///|
#deprecated("Use `==` instead")
pub extend VideoFrame with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend VideoFrame with Eq::{not_equal}

///|
pub extend VideoFrame with Debug::{to_repr}

///|
pub extend VideoFrame with Default::{default}

///|
pub extend VideoFrame with @lib.Sized::{size_of}

///|
pub extend VideoFrame with @lib.Read::{read, read_with_limit}

///|
pub extend VideoFrame with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct DisplayInfo {
  mut x : Int32
  mut y : Int32
  mut width : Int32
  mut height : Int32
  mut name : String
  mut online : Bool
  mut cursor_embedded : Bool
  mut original_resolution : Resolution?
  mut scale : Double
}

///|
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

///|
pub impl Default for DisplayInfo with fn default() -> DisplayInfo {
  DisplayInfo::{
    x: Default::default(),
    y: Default::default(),
    width: Default::default(),
    height: Default::default(),
    name: Default::default(),
    online: Default::default(),
    cursor_embedded: Default::default(),
    original_resolution: None,
    scale: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn DisplayInfo::DisplayInfo(
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  name : String,
  online : Bool,
  cursor_embedded : Bool,
  original_resolution? : Resolution,
  scale : Double,
) -> DisplayInfo {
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

///|
pub impl @lib.Read for DisplayInfo with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> DisplayInfo raise {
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
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.original_resolution = (reader |> @lib.read_message() : Resolution)
          |> Some
      (9, _) => msg.scale = reader |> @lib.read_double()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for DisplayInfo with fn write(
  self : DisplayInfo,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.x != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.y)
  }
  if self.width != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.height)
  }
  if self.name != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.name)
  }
  if self.online != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_bool(self.online)
  }
  if self.cursor_embedded != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_bool(self.cursor_embedded)
  }
  if self.original_resolution is Some(v) {
    writer |> @lib.write_varint(66UL)
    writer |> @lib.write_message(v)
  }
  if self.scale != Default::default() {
    writer |> @lib.write_varint(73UL)
    writer |> @lib.write_double(self.scale)
  }
}

///|
#deprecated("Use `==` instead")
pub extend DisplayInfo with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend DisplayInfo with Eq::{not_equal}

///|
pub extend DisplayInfo with Debug::{to_repr}

///|
pub extend DisplayInfo with Default::{default}

///|
pub extend DisplayInfo with @lib.Sized::{size_of}

///|
pub extend DisplayInfo with @lib.Read::{read, read_with_limit}

///|
pub extend DisplayInfo with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForward {
  mut host : String
  mut port : Int32
  mut multiplex : Bool
}

///|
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

///|
pub impl Default for PortForward with fn default() -> PortForward {
  PortForward::{
    host: Default::default(),
    port: Default::default(),
    multiplex: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PortForward::PortForward(
  host : String,
  port : Int32,
  multiplex : Bool,
) -> PortForward {
  PortForward::{ host, port, multiplex, }
}

///|
pub impl @lib.Read for PortForward with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForward raise {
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

///|
pub impl @lib.Write for PortForward with fn write(
  self : PortForward,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.host != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.host)
  }
  if self.port != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.port)
  }
  if self.multiplex != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.multiplex)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForward with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForward with Eq::{not_equal}

///|
pub extend PortForward with Debug::{to_repr}

///|
pub extend PortForward with Default::{default}

///|
pub extend PortForward with @lib.Sized::{size_of}

///|
pub extend PortForward with @lib.Read::{read, read_with_limit}

///|
pub extend PortForward with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransfer {
  mut dir : String
  mut show_hidden : Bool
}

///|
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

///|
pub impl Default for FileTransfer with fn default() -> FileTransfer {
  FileTransfer::{ dir: Default::default(), show_hidden: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn FileTransfer::FileTransfer(
  dir : String,
  show_hidden : Bool,
) -> FileTransfer {
  FileTransfer::{ dir, show_hidden, }
}

///|
pub impl @lib.Read for FileTransfer with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransfer raise {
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

///|
pub impl @lib.Write for FileTransfer with fn write(
  self : FileTransfer,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.dir != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.dir)
  }
  if self.show_hidden != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.show_hidden)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransfer with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransfer with Eq::{not_equal}

///|
pub extend FileTransfer with Debug::{to_repr}

///|
pub extend FileTransfer with Default::{default}

///|
pub extend FileTransfer with @lib.Sized::{size_of}

///|
pub extend FileTransfer with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransfer with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ViewCamera {}

///|
pub impl @lib.Sized for ViewCamera with fn size_of(_) {
  0
}

///|
pub impl Default for ViewCamera with fn default() -> ViewCamera {
  ViewCamera::{ }
}

///|
#alias(new, deprecated)
pub fn ViewCamera::ViewCamera() -> ViewCamera {
  ViewCamera::{ }
}

///|
pub impl @lib.Read for ViewCamera with fn read_with_limit(_) -> ViewCamera noraise {
  Default::default()
}

///|
pub impl @lib.Write for ViewCamera with fn write(_, _) -> Unit noraise {

}

///|
#deprecated("Use `==` instead")
pub extend ViewCamera with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ViewCamera with Eq::{not_equal}

///|
pub extend ViewCamera with Debug::{to_repr}

///|
pub extend ViewCamera with Default::{default}

///|
pub extend ViewCamera with @lib.Sized::{size_of}

///|
pub extend ViewCamera with @lib.Read::{read, read_with_limit}

///|
pub extend ViewCamera with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct OSLogin {
  mut username : String
  mut password : String
}

///|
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

///|
pub impl Default for OSLogin with fn default() -> OSLogin {
  OSLogin::{ username: Default::default(), password: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn OSLogin::OSLogin(username : String, password : String) -> OSLogin {
  OSLogin::{ username, password, }
}

///|
pub impl @lib.Read for OSLogin with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> OSLogin raise {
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

///|
pub impl @lib.Write for OSLogin with fn write(
  self : OSLogin,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.username != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.password)
  }
}

///|
#deprecated("Use `==` instead")
pub extend OSLogin with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OSLogin with Eq::{not_equal}

///|
pub extend OSLogin with Debug::{to_repr}

///|
pub extend OSLogin with Default::{default}

///|
pub extend OSLogin with @lib.Sized::{size_of}

///|
pub extend OSLogin with @lib.Read::{read, read_with_limit}

///|
pub extend OSLogin with @lib.Write::{write}

///|
#derive(Eq, Debug)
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
}

///|
#derive(Eq, Debug)
pub(all) enum LoginRequest_Union {
  FileTransfer(FileTransfer)
  PortForward(PortForward)
  ViewCamera(ViewCamera)
  Terminal(Terminal)
  NotSet
}

///|
pub impl Default for LoginRequest_Union with fn default() -> LoginRequest_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend LoginRequest_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend LoginRequest_Union with Eq::{not_equal}

///|
pub extend LoginRequest_Union with Debug::{to_repr}

///|
pub extend LoginRequest_Union with Default::{default}

///|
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
    size += @lib.size_of_length_delimited_field(
      13U,
      @lib.size_of(self.my_platform),
    )
  }
  if self.hwid != Default::default() {
    size += @lib.size_of_length_delimited_field(14U, @lib.size_of(self.hwid))
  }
  if self.avatar != Default::default() {
    size += @lib.size_of_length_delimited_field(17U, @lib.size_of(self.avatar))
  }
  if self.trusted_device_v2_token != Default::default() {
    size += @lib.size_of_length_delimited_field(
      18U,
      @lib.size_of(self.trusted_device_v2_token),
    )
  }
  if self.trusted_device_v2_supported != Default::default() {
    size += @lib.size_of_field(
      19U,
      @lib.size_of(self.trusted_device_v2_supported),
    )
  }
  match self.union {
    FileTransfer(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    PortForward(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    ViewCamera(v) =>
      size += @lib.size_of_length_delimited_field(15U, @lib.size_of(v))
    Terminal(v) =>
      size += @lib.size_of_length_delimited_field(16U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for LoginRequest with fn default() -> LoginRequest {
  LoginRequest::{
    username: Default::default(),
    password: Default::default(),
    my_id: Default::default(),
    my_name: Default::default(),
    option: None,
    video_ack_required: Default::default(),
    session_id: Default::default(),
    version: Default::default(),
    os_login: None,
    my_platform: Default::default(),
    hwid: Default::default(),
    avatar: Default::default(),
    trusted_device_v2_token: Default::default(),
    trusted_device_v2_supported: Default::default(),
    union: LoginRequest_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn LoginRequest::LoginRequest(
  username : String,
  password : Bytes,
  my_id : String,
  my_name : String,
  option? : OptionMessage,
  video_ack_required : Bool,
  session_id : UInt64,
  version : String,
  os_login? : OSLogin,
  my_platform : String,
  hwid : Bytes,
  avatar : String,
  trusted_device_v2_token : Bytes,
  trusted_device_v2_supported : Bool,
  union~ : LoginRequest_Union = LoginRequest_Union::NotSet,
) -> LoginRequest {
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

///|
pub impl @lib.Read for LoginRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> LoginRequest raise {
  let msg : LoginRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.password = reader |> @lib.read_bytes()
      (4, _) => msg.my_id = reader |> @lib.read_string()
      (5, _) => msg.my_name = reader |> @lib.read_string()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.option = (reader |> @lib.read_message() : OptionMessage) |> Some
      (9, _) => msg.video_ack_required = reader |> @lib.read_bool()
      (10, _) => msg.session_id = reader |> @lib.read_uint64()
      (11, _) => msg.version = reader |> @lib.read_string()
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.os_login = (reader |> @lib.read_message() : OSLogin) |> Some
      (13, _) => msg.my_platform = reader |> @lib.read_string()
      (14, _) => msg.hwid = reader |> @lib.read_bytes()
      (17, _) => msg.avatar = reader |> @lib.read_string()
      (18, _) => msg.trusted_device_v2_token = reader |> @lib.read_bytes()
      (19, _) => msg.trusted_device_v2_supported = reader |> @lib.read_bool()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransfer)
          |> LoginRequest_Union::FileTransfer
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForward)
          |> LoginRequest_Union::PortForward
      (15, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ViewCamera)
          |> LoginRequest_Union::ViewCamera
      (16, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Terminal)
          |> LoginRequest_Union::Terminal
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for LoginRequest with fn write(
  self : LoginRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.username != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.password)
  }
  if self.my_id != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.my_id)
  }
  if self.my_name != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.my_name)
  }
  if self.option is Some(v) {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_message(v)
  }
  if self.video_ack_required != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_bool(self.video_ack_required)
  }
  if self.session_id != Default::default() {
    writer |> @lib.write_varint(80UL)
    writer |> @lib.write_uint64(self.session_id)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(90UL)
    writer |> @lib.write_string(self.version)
  }
  if self.os_login is Some(v) {
    writer |> @lib.write_varint(98UL)
    writer |> @lib.write_message(v)
  }
  if self.my_platform != Default::default() {
    writer |> @lib.write_varint(106UL)
    writer |> @lib.write_string(self.my_platform)
  }
  if self.hwid != Default::default() {
    writer |> @lib.write_varint(114UL)
    writer |> @lib.write_bytes(self.hwid)
  }
  if self.avatar != Default::default() {
    writer |> @lib.write_varint(138UL)
    writer |> @lib.write_string(self.avatar)
  }
  if self.trusted_device_v2_token != Default::default() {
    writer |> @lib.write_varint(146UL)
    writer |> @lib.write_bytes(self.trusted_device_v2_token)
  }
  if self.trusted_device_v2_supported != Default::default() {
    writer |> @lib.write_varint(152UL)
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

///|
#deprecated("Use `==` instead")
pub extend LoginRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend LoginRequest with Eq::{not_equal}

///|
pub extend LoginRequest with Debug::{to_repr}

///|
pub extend LoginRequest with Default::{default}

///|
pub extend LoginRequest with @lib.Sized::{size_of}

///|
pub extend LoginRequest with @lib.Read::{read, read_with_limit}

///|
pub extend LoginRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Terminal {
  mut service_id : String
}

///|
pub impl @lib.Sized for Terminal with fn size_of(self) {
  let mut size = 0U
  if self.service_id != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.service_id),
    )
  }
  size
}

///|
pub impl Default for Terminal with fn default() -> Terminal {
  Terminal::{ service_id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn Terminal::Terminal(service_id : String) -> Terminal {
  Terminal::{ service_id, }
}

///|
pub impl @lib.Read for Terminal with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Terminal raise {
  let msg : Terminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.service_id = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for Terminal with fn write(
  self : Terminal,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.service_id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.service_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Terminal with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Terminal with Eq::{not_equal}

///|
pub extend Terminal with Debug::{to_repr}

///|
pub extend Terminal with Default::{default}

///|
pub extend Terminal with @lib.Sized::{size_of}

///|
pub extend Terminal with @lib.Read::{read, read_with_limit}

///|
pub extend Terminal with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Auth2FA {
  mut code : String
  mut hwid : Bytes
  mut trust_this_device : Bool
}

///|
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

///|
pub impl Default for Auth2FA with fn default() -> Auth2FA {
  Auth2FA::{
    code: Default::default(),
    hwid: Default::default(),
    trust_this_device: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn Auth2FA::Auth2FA(
  code : String,
  hwid : Bytes,
  trust_this_device : Bool,
) -> Auth2FA {
  Auth2FA::{ code, hwid, trust_this_device, }
}

///|
pub impl @lib.Read for Auth2FA with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Auth2FA raise {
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

///|
pub impl @lib.Write for Auth2FA with fn write(
  self : Auth2FA,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.code != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.code)
  }
  if self.hwid != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.hwid)
  }
  if self.trust_this_device != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.trust_this_device)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Auth2FA with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Auth2FA with Eq::{not_equal}

///|
pub extend Auth2FA with Debug::{to_repr}

///|
pub extend Auth2FA with Default::{default}

///|
pub extend Auth2FA with @lib.Sized::{size_of}

///|
pub extend Auth2FA with @lib.Read::{read, read_with_limit}

///|
pub extend Auth2FA with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ChatMessage {
  mut text : String
}

///|
pub impl @lib.Sized for ChatMessage with fn size_of(self) {
  let mut size = 0U
  if self.text != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.text))
  }
  size
}

///|
pub impl Default for ChatMessage with fn default() -> ChatMessage {
  ChatMessage::{ text: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ChatMessage::ChatMessage(text : String) -> ChatMessage {
  ChatMessage::{ text, }
}

///|
pub impl @lib.Read for ChatMessage with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ChatMessage raise {
  let msg : ChatMessage = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.text = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ChatMessage with fn write(
  self : ChatMessage,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.text != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.text)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ChatMessage with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ChatMessage with Eq::{not_equal}

///|
pub extend ChatMessage with Debug::{to_repr}

///|
pub extend ChatMessage with Default::{default}

///|
pub extend ChatMessage with @lib.Sized::{size_of}

///|
pub extend ChatMessage with @lib.Read::{read, read_with_limit}

///|
pub extend ChatMessage with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Features {
  mut privacy_mode : Bool
  mut terminal : Bool
  mut port_forward_mux : Bool
}

///|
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

///|
pub impl Default for Features with fn default() -> Features {
  Features::{
    privacy_mode: Default::default(),
    terminal: Default::default(),
    port_forward_mux: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn Features::Features(
  privacy_mode : Bool,
  terminal : Bool,
  port_forward_mux : Bool,
) -> Features {
  Features::{ privacy_mode, terminal, port_forward_mux, }
}

///|
pub impl @lib.Read for Features with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Features raise {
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

///|
pub impl @lib.Write for Features with fn write(
  self : Features,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.privacy_mode != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.privacy_mode)
  }
  if self.terminal != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.terminal)
  }
  if self.port_forward_mux != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.port_forward_mux)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Features with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Features with Eq::{not_equal}

///|
pub extend Features with Debug::{to_repr}

///|
pub extend Features with Default::{default}

///|
pub extend Features with @lib.Sized::{size_of}

///|
pub extend Features with @lib.Read::{read, read_with_limit}

///|
pub extend Features with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CodecAbility {
  mut vp8 : Bool
  mut vp9 : Bool
  mut av1 : Bool
  mut h264 : Bool
  mut h265 : Bool
}

///|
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

///|
pub impl Default for CodecAbility with fn default() -> CodecAbility {
  CodecAbility::{
    vp8: Default::default(),
    vp9: Default::default(),
    av1: Default::default(),
    h264: Default::default(),
    h265: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn CodecAbility::CodecAbility(
  vp8 : Bool,
  vp9 : Bool,
  av1 : Bool,
  h264 : Bool,
  h265 : Bool,
) -> CodecAbility {
  CodecAbility::{ vp8, vp9, av1, h264, h265, }
}

///|
pub impl @lib.Read for CodecAbility with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CodecAbility raise {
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

///|
pub impl @lib.Write for CodecAbility with fn write(
  self : CodecAbility,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.vp8 != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.vp8)
  }
  if self.vp9 != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.vp9)
  }
  if self.av1 != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.av1)
  }
  if self.h264 != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_bool(self.h264)
  }
  if self.h265 != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_bool(self.h265)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CodecAbility with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CodecAbility with Eq::{not_equal}

///|
pub extend CodecAbility with Debug::{to_repr}

///|
pub extend CodecAbility with Default::{default}

///|
pub extend CodecAbility with @lib.Sized::{size_of}

///|
pub extend CodecAbility with @lib.Read::{read, read_with_limit}

///|
pub extend CodecAbility with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SupportedEncoding {
  mut h264 : Bool
  mut h265 : Bool
  mut vp8 : Bool
  mut av1 : Bool
  mut i444 : CodecAbility?
}

///|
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

///|
pub impl Default for SupportedEncoding with fn default() -> SupportedEncoding {
  SupportedEncoding::{
    h264: Default::default(),
    h265: Default::default(),
    vp8: Default::default(),
    av1: Default::default(),
    i444: None,
  }
}

///|
#alias(new, deprecated)
pub fn SupportedEncoding::SupportedEncoding(
  h264 : Bool,
  h265 : Bool,
  vp8 : Bool,
  av1 : Bool,
  i444? : CodecAbility,
) -> SupportedEncoding {
  SupportedEncoding::{ h264, h265, vp8, av1, i444, }
}

///|
pub impl @lib.Read for SupportedEncoding with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SupportedEncoding raise {
  let msg : SupportedEncoding = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.h264 = reader |> @lib.read_bool()
      (2, _) => msg.h265 = reader |> @lib.read_bool()
      (3, _) => msg.vp8 = reader |> @lib.read_bool()
      (4, _) => msg.av1 = reader |> @lib.read_bool()
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.i444 = (reader |> @lib.read_message() : CodecAbility) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SupportedEncoding with fn write(
  self : SupportedEncoding,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.h264 != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.h264)
  }
  if self.h265 != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.h265)
  }
  if self.vp8 != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.vp8)
  }
  if self.av1 != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_bool(self.av1)
  }
  if self.i444 is Some(v) {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SupportedEncoding with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SupportedEncoding with Eq::{not_equal}

///|
pub extend SupportedEncoding with Debug::{to_repr}

///|
pub extend SupportedEncoding with Default::{default}

///|
pub extend SupportedEncoding with @lib.Sized::{size_of}

///|
pub extend SupportedEncoding with @lib.Read::{read, read_with_limit}

///|
pub extend SupportedEncoding with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PeerInfo {
  mut username : String
  mut hostname : String
  mut platform : String
  mut displays : Array[DisplayInfo]
  mut current_display : Int32
  mut sas_enabled : Bool
  mut version : String
  mut features : Features?
  mut encoding : SupportedEncoding?
  mut resolutions : SupportedResolutions?
  mut platform_additions : String
  mut windows_sessions : WindowsSessions?
}

///|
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
    size += @lib.size_of_length_delimited_field(
      12U,
      @lib.size_of(self.platform_additions),
    )
  }
  if self.windows_sessions is Some(v) {
    size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
  }
  size
}

///|
pub impl Default for PeerInfo with fn default() -> PeerInfo {
  PeerInfo::{
    username: Default::default(),
    hostname: Default::default(),
    platform: Default::default(),
    displays: [],
    current_display: Default::default(),
    sas_enabled: Default::default(),
    version: Default::default(),
    features: None,
    encoding: None,
    resolutions: None,
    platform_additions: Default::default(),
    windows_sessions: None,
  }
}

///|
#alias(new, deprecated)
pub fn PeerInfo::PeerInfo(
  username : String,
  hostname : String,
  platform : String,
  displays : Array[DisplayInfo],
  current_display : Int32,
  sas_enabled : Bool,
  version : String,
  features? : Features,
  encoding? : SupportedEncoding,
  resolutions? : SupportedResolutions,
  platform_additions : String,
  windows_sessions? : WindowsSessions,
) -> PeerInfo {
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

///|
pub impl @lib.Read for PeerInfo with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PeerInfo raise {
  let msg : PeerInfo = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.username = reader |> @lib.read_string()
      (2, _) => msg.hostname = reader |> @lib.read_string()
      (3, _) => msg.platform = reader |> @lib.read_string()
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.displays.push((reader |> @lib.read_message() : DisplayInfo))
      (5, _) => msg.current_display = reader |> @lib.read_int32()
      (6, _) => msg.sas_enabled = reader |> @lib.read_bool()
      (7, _) => msg.version = reader |> @lib.read_string()
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.features = (reader |> @lib.read_message() : Features) |> Some
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.encoding = (reader |> @lib.read_message() : SupportedEncoding)
          |> Some
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.resolutions = (reader |> @lib.read_message() : SupportedResolutions)
          |> Some
      (12, _) => msg.platform_additions = reader |> @lib.read_string()
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.windows_sessions = (reader |> @lib.read_message() : WindowsSessions)
          |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PeerInfo with fn write(
  self : PeerInfo,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.username != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.username)
  }
  if self.hostname != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.hostname)
  }
  if self.platform != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.platform)
  }
  for item in self.displays {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_message(item)
  }
  if self.current_display != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_int32(self.current_display)
  }
  if self.sas_enabled != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_bool(self.sas_enabled)
  }
  if self.version != Default::default() {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_string(self.version)
  }
  if self.features is Some(v) {
    writer |> @lib.write_varint(74UL)
    writer |> @lib.write_message(v)
  }
  if self.encoding is Some(v) {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_message(v)
  }
  if self.resolutions is Some(v) {
    writer |> @lib.write_varint(90UL)
    writer |> @lib.write_message(v)
  }
  if self.platform_additions != Default::default() {
    writer |> @lib.write_varint(98UL)
    writer |> @lib.write_string(self.platform_additions)
  }
  if self.windows_sessions is Some(v) {
    writer |> @lib.write_varint(106UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PeerInfo with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PeerInfo with Eq::{not_equal}

///|
pub extend PeerInfo with Debug::{to_repr}

///|
pub extend PeerInfo with Default::{default}

///|
pub extend PeerInfo with @lib.Sized::{size_of}

///|
pub extend PeerInfo with @lib.Read::{read, read_with_limit}

///|
pub extend PeerInfo with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct WindowsSession {
  mut sid : UInt32
  mut name : String
}

///|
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

///|
pub impl Default for WindowsSession with fn default() -> WindowsSession {
  WindowsSession::{ sid: Default::default(), name: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn WindowsSession::WindowsSession(
  sid : UInt32,
  name : String,
) -> WindowsSession {
  WindowsSession::{ sid, name, }
}

///|
pub impl @lib.Read for WindowsSession with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> WindowsSession raise {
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

///|
pub impl @lib.Write for WindowsSession with fn write(
  self : WindowsSession,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.sid != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_uint32(self.sid)
  }
  if self.name != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.name)
  }
}

///|
#deprecated("Use `==` instead")
pub extend WindowsSession with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend WindowsSession with Eq::{not_equal}

///|
pub extend WindowsSession with Debug::{to_repr}

///|
pub extend WindowsSession with Default::{default}

///|
pub extend WindowsSession with @lib.Sized::{size_of}

///|
pub extend WindowsSession with @lib.Read::{read, read_with_limit}

///|
pub extend WindowsSession with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct LoginResponse {
  mut enable_trusted_devices : Bool
  mut trusted_device_v2_supported : Bool
  mut trusted_device_v2_token : Bytes
  mut union : LoginResponse_Union
}

///|
#derive(Eq, Debug)
pub(all) enum LoginResponse_Union {
  Error(String)
  PeerInfo(PeerInfo)
  NotSet
}

///|
pub impl Default for LoginResponse_Union with fn default() -> LoginResponse_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend LoginResponse_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend LoginResponse_Union with Eq::{not_equal}

///|
pub extend LoginResponse_Union with Debug::{to_repr}

///|
pub extend LoginResponse_Union with Default::{default}

///|
pub impl @lib.Sized for LoginResponse with fn size_of(self) {
  let mut size = 0U
  if self.enable_trusted_devices != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.enable_trusted_devices))
  }
  if self.trusted_device_v2_supported != Default::default() {
    size += @lib.size_of_field(
      4U,
      @lib.size_of(self.trusted_device_v2_supported),
    )
  }
  if self.trusted_device_v2_token != Default::default() {
    size += @lib.size_of_length_delimited_field(
      5U,
      @lib.size_of(self.trusted_device_v2_token),
    )
  }
  match self.union {
    Error(v) => size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    PeerInfo(v) =>
      size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for LoginResponse with fn default() -> LoginResponse {
  LoginResponse::{
    enable_trusted_devices: Default::default(),
    trusted_device_v2_supported: Default::default(),
    trusted_device_v2_token: Default::default(),
    union: LoginResponse_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn LoginResponse::LoginResponse(
  enable_trusted_devices : Bool,
  trusted_device_v2_supported : Bool,
  trusted_device_v2_token : Bytes,
  union~ : LoginResponse_Union = LoginResponse_Union::NotSet,
) -> LoginResponse {
  LoginResponse::{
    enable_trusted_devices,
    trusted_device_v2_supported,
    trusted_device_v2_token,
    union,
  }
}

///|
pub impl @lib.Read for LoginResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> LoginResponse raise {
  let msg : LoginResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, _) => msg.enable_trusted_devices = reader |> @lib.read_bool()
      (4, _) => msg.trusted_device_v2_supported = reader |> @lib.read_bool()
      (5, _) => msg.trusted_device_v2_token = reader |> @lib.read_bytes()
      (1, _) =>
        msg.union = reader |> @lib.read_string() |> LoginResponse_Union::Error
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PeerInfo)
          |> LoginResponse_Union::PeerInfo
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for LoginResponse with fn write(
  self : LoginResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.enable_trusted_devices != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.enable_trusted_devices)
  }
  if self.trusted_device_v2_supported != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_bool(self.trusted_device_v2_supported)
  }
  if self.trusted_device_v2_token != Default::default() {
    writer |> @lib.write_varint(42UL)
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

///|
#deprecated("Use `==` instead")
pub extend LoginResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend LoginResponse with Eq::{not_equal}

///|
pub extend LoginResponse with Debug::{to_repr}

///|
pub extend LoginResponse with Default::{default}

///|
pub extend LoginResponse with @lib.Sized::{size_of}

///|
pub extend LoginResponse with @lib.Read::{read, read_with_limit}

///|
pub extend LoginResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TouchScaleUpdate {
  mut scale : Int32
}

///|
pub impl @lib.Sized for TouchScaleUpdate with fn size_of(self) {
  let mut size = 0U
  if self.scale != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.scale))
  }
  size
}

///|
pub impl Default for TouchScaleUpdate with fn default() -> TouchScaleUpdate {
  TouchScaleUpdate::{ scale: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TouchScaleUpdate::TouchScaleUpdate(scale : Int32) -> TouchScaleUpdate {
  TouchScaleUpdate::{ scale, }
}

///|
pub impl @lib.Read for TouchScaleUpdate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TouchScaleUpdate raise {
  let msg : TouchScaleUpdate = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.scale = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TouchScaleUpdate with fn write(
  self : TouchScaleUpdate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.scale != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.scale)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TouchScaleUpdate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchScaleUpdate with Eq::{not_equal}

///|
pub extend TouchScaleUpdate with Debug::{to_repr}

///|
pub extend TouchScaleUpdate with Default::{default}

///|
pub extend TouchScaleUpdate with @lib.Sized::{size_of}

///|
pub extend TouchScaleUpdate with @lib.Read::{read, read_with_limit}

///|
pub extend TouchScaleUpdate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TouchPanStart {
  mut x : Int32
  mut y : Int32
}

///|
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

///|
pub impl Default for TouchPanStart with fn default() -> TouchPanStart {
  TouchPanStart::{ x: Default::default(), y: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TouchPanStart::TouchPanStart(x : Int32, y : Int32) -> TouchPanStart {
  TouchPanStart::{ x, y, }
}

///|
pub impl @lib.Read for TouchPanStart with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TouchPanStart raise {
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

///|
pub impl @lib.Write for TouchPanStart with fn write(
  self : TouchPanStart,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.x != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.y)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TouchPanStart with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchPanStart with Eq::{not_equal}

///|
pub extend TouchPanStart with Debug::{to_repr}

///|
pub extend TouchPanStart with Default::{default}

///|
pub extend TouchPanStart with @lib.Sized::{size_of}

///|
pub extend TouchPanStart with @lib.Read::{read, read_with_limit}

///|
pub extend TouchPanStart with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TouchPanUpdate {
  mut x : Int32
  mut y : Int32
}

///|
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

///|
pub impl Default for TouchPanUpdate with fn default() -> TouchPanUpdate {
  TouchPanUpdate::{ x: Default::default(), y: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TouchPanUpdate::TouchPanUpdate(x : Int32, y : Int32) -> TouchPanUpdate {
  TouchPanUpdate::{ x, y, }
}

///|
pub impl @lib.Read for TouchPanUpdate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TouchPanUpdate raise {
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

///|
pub impl @lib.Write for TouchPanUpdate with fn write(
  self : TouchPanUpdate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.x != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.y)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TouchPanUpdate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchPanUpdate with Eq::{not_equal}

///|
pub extend TouchPanUpdate with Debug::{to_repr}

///|
pub extend TouchPanUpdate with Default::{default}

///|
pub extend TouchPanUpdate with @lib.Sized::{size_of}

///|
pub extend TouchPanUpdate with @lib.Read::{read, read_with_limit}

///|
pub extend TouchPanUpdate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TouchPanEnd {
  mut x : Int32
  mut y : Int32
}

///|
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

///|
pub impl Default for TouchPanEnd with fn default() -> TouchPanEnd {
  TouchPanEnd::{ x: Default::default(), y: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TouchPanEnd::TouchPanEnd(x : Int32, y : Int32) -> TouchPanEnd {
  TouchPanEnd::{ x, y, }
}

///|
pub impl @lib.Read for TouchPanEnd with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TouchPanEnd raise {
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

///|
pub impl @lib.Write for TouchPanEnd with fn write(
  self : TouchPanEnd,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.x != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.y)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TouchPanEnd with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchPanEnd with Eq::{not_equal}

///|
pub extend TouchPanEnd with Debug::{to_repr}

///|
pub extend TouchPanEnd with Default::{default}

///|
pub extend TouchPanEnd with @lib.Sized::{size_of}

///|
pub extend TouchPanEnd with @lib.Read::{read, read_with_limit}

///|
pub extend TouchPanEnd with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TouchEvent {
  mut union : TouchEvent_Union
}

///|
#derive(Eq, Debug)
pub(all) enum TouchEvent_Union {
  ScaleUpdate(TouchScaleUpdate)
  PanStart(TouchPanStart)
  PanUpdate(TouchPanUpdate)
  PanEnd(TouchPanEnd)
  NotSet
}

///|
pub impl Default for TouchEvent_Union with fn default() -> TouchEvent_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend TouchEvent_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchEvent_Union with Eq::{not_equal}

///|
pub extend TouchEvent_Union with Debug::{to_repr}

///|
pub extend TouchEvent_Union with Default::{default}

///|
pub impl @lib.Sized for TouchEvent with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ScaleUpdate(v) =>
      size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    PanStart(v) =>
      size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    PanUpdate(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    PanEnd(v) =>
      size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for TouchEvent with fn default() -> TouchEvent {
  TouchEvent::{ union: TouchEvent_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn TouchEvent::TouchEvent(
  union~ : TouchEvent_Union = TouchEvent_Union::NotSet,
) -> TouchEvent {
  TouchEvent::{ union, }
}

///|
pub impl @lib.Read for TouchEvent with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TouchEvent raise {
  let msg : TouchEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TouchScaleUpdate)
          |> TouchEvent_Union::ScaleUpdate
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TouchPanStart)
          |> TouchEvent_Union::PanStart
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TouchPanUpdate)
          |> TouchEvent_Union::PanUpdate
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TouchPanEnd)
          |> TouchEvent_Union::PanEnd
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TouchEvent with fn write(
  self : TouchEvent,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend TouchEvent with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TouchEvent with Eq::{not_equal}

///|
pub extend TouchEvent with Debug::{to_repr}

///|
pub extend TouchEvent with Default::{default}

///|
pub extend TouchEvent with @lib.Sized::{size_of}

///|
pub extend TouchEvent with @lib.Read::{read, read_with_limit}

///|
pub extend TouchEvent with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PointerDeviceEvent {
  mut modifiers : Array[ControlKey]
  mut union : PointerDeviceEvent_Union
}

///|
#derive(Eq, Debug)
pub(all) enum PointerDeviceEvent_Union {
  TouchEvent(TouchEvent)
  NotSet
}

///|
pub impl Default for PointerDeviceEvent_Union with fn default() -> PointerDeviceEvent_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend PointerDeviceEvent_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PointerDeviceEvent_Union with Eq::{not_equal}

///|
pub extend PointerDeviceEvent_Union with Debug::{to_repr}

///|
pub extend PointerDeviceEvent_Union with Default::{default}

///|
pub impl @lib.Sized for PointerDeviceEvent with fn size_of(self) {
  let mut size = 0U
  if !self.modifiers.is_empty() {
    size += @lib.size_of_length_delimited_field(
      2U,
      self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  match self.union {
    TouchEvent(v) =>
      size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for PointerDeviceEvent with fn default() -> PointerDeviceEvent {
  PointerDeviceEvent::{
    modifiers: [],
    union: PointerDeviceEvent_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn PointerDeviceEvent::PointerDeviceEvent(
  modifiers : Array[ControlKey],
  union~ : PointerDeviceEvent_Union = PointerDeviceEvent_Union::NotSet,
) -> PointerDeviceEvent {
  PointerDeviceEvent::{ modifiers, union, }
}

///|
pub impl @lib.Read for PointerDeviceEvent with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PointerDeviceEvent raise {
  let msg : PointerDeviceEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) => {
        let packed = reader |> @lib.read_packed(@lib.read_enum, None)
        for item in packed {
          msg.modifiers.push(ControlKey::from_enum(item))
        }
      }
      (2, @lib.WIRE_TYPE_VARINT) =>
        msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TouchEvent)
          |> PointerDeviceEvent_Union::TouchEvent
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PointerDeviceEvent with fn write(
  self : PointerDeviceEvent,
  writer : &@lib.Writer,
) -> Unit raise {
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(18UL)
    let size = self.modifiers
      .iter()
      .map(@lib.size_of)
      .fold(init=0U, UInt32::add)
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

///|
#deprecated("Use `==` instead")
pub extend PointerDeviceEvent with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PointerDeviceEvent with Eq::{not_equal}

///|
pub extend PointerDeviceEvent with Debug::{to_repr}

///|
pub extend PointerDeviceEvent with Default::{default}

///|
pub extend PointerDeviceEvent with @lib.Sized::{size_of}

///|
pub extend PointerDeviceEvent with @lib.Read::{read, read_with_limit}

///|
pub extend PointerDeviceEvent with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct MouseEvent {
  mut mask : Int32
  mut x : Int32
  mut y : Int32
  mut modifiers : Array[ControlKey]
}

///|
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
    size += @lib.size_of_length_delimited_field(
      4U,
      self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  size
}

///|
pub impl Default for MouseEvent with fn default() -> MouseEvent {
  MouseEvent::{
    mask: Default::default(),
    x: Default::default(),
    y: Default::default(),
    modifiers: [],
  }
}

///|
#alias(new, deprecated)
pub fn MouseEvent::MouseEvent(
  mask : Int32,
  x : Int32,
  y : Int32,
  modifiers : Array[ControlKey],
) -> MouseEvent {
  MouseEvent::{ mask, x, y, modifiers, }
}

///|
pub impl @lib.Read for MouseEvent with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> MouseEvent raise {
  let msg : MouseEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.mask = reader |> @lib.read_int32()
      (2, _) => msg.x = (reader |> @lib.read_sint32()).0
      (3, _) => msg.y = (reader |> @lib.read_sint32()).0
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) => {
        let packed = reader |> @lib.read_packed(@lib.read_enum, None)
        for item in packed {
          msg.modifiers.push(ControlKey::from_enum(item))
        }
      }
      (4, @lib.WIRE_TYPE_VARINT) =>
        msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for MouseEvent with fn write(
  self : MouseEvent,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.mask != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.mask)
  }
  if self.x != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_sint32(self.y)
  }
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(34UL)
    let size = self.modifiers
      .iter()
      .map(@lib.size_of)
      .fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.modifiers {
      writer |> @lib.write_enum(item.to_enum())
    }
  }
}

///|
#deprecated("Use `==` instead")
pub extend MouseEvent with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend MouseEvent with Eq::{not_equal}

///|
pub extend MouseEvent with Debug::{to_repr}

///|
pub extend MouseEvent with Default::{default}

///|
pub extend MouseEvent with @lib.Sized::{size_of}

///|
pub extend MouseEvent with @lib.Read::{read, read_with_limit}

///|
pub extend MouseEvent with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct KeyEvent {
  mut down : Bool
  mut press : Bool
  mut modifiers : Array[ControlKey]
  mut mode : KeyboardMode
  mut union : KeyEvent_Union
}

///|
#derive(Eq, Debug)
pub(all) enum KeyEvent_Union {
  ControlKey(ControlKey)
  Chr(UInt32)
  Unicode(UInt32)
  Seq(String)
  Win2WinHotkey(UInt32)
  NotSet
}

///|
pub impl Default for KeyEvent_Union with fn default() -> KeyEvent_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend KeyEvent_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend KeyEvent_Union with Eq::{not_equal}

///|
pub extend KeyEvent_Union with Debug::{to_repr}

///|
pub extend KeyEvent_Union with Default::{default}

///|
pub impl @lib.Sized for KeyEvent with fn size_of(self) {
  let mut size = 0U
  if self.down != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.down))
  }
  if self.press != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.press))
  }
  if !self.modifiers.is_empty() {
    size += @lib.size_of_length_delimited_field(
      8U,
      self.modifiers.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  if self.mode != Default::default() {
    size += @lib.size_of_field(9U, @lib.size_of(self.mode))
  }
  match self.union {
    ControlKey(v) => size += @lib.size_of_field(3U, @lib.size_of(v))
    Chr(v) => size += @lib.size_of_field(4U, @lib.size_of(v))
    Unicode(v) => size += @lib.size_of_field(5U, @lib.size_of(v))
    Seq(v) => size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    Win2WinHotkey(v) => size += @lib.size_of_field(7U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for KeyEvent with fn default() -> KeyEvent {
  KeyEvent::{
    down: Default::default(),
    press: Default::default(),
    modifiers: [],
    mode: Default::default(),
    union: KeyEvent_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn KeyEvent::KeyEvent(
  down : Bool,
  press : Bool,
  modifiers : Array[ControlKey],
  mode : KeyboardMode,
  union~ : KeyEvent_Union = KeyEvent_Union::NotSet,
) -> KeyEvent {
  KeyEvent::{ down, press, modifiers, mode, union, }
}

///|
pub impl @lib.Read for KeyEvent with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> KeyEvent raise {
  let msg : KeyEvent = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.down = reader |> @lib.read_bool()
      (2, _) => msg.press = reader |> @lib.read_bool()
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) => {
        let packed = reader |> @lib.read_packed(@lib.read_enum, None)
        for item in packed {
          msg.modifiers.push(ControlKey::from_enum(item))
        }
      }
      (8, @lib.WIRE_TYPE_VARINT) =>
        msg.modifiers.push(reader |> @lib.read_enum() |> ControlKey::from_enum)
      (9, _) => msg.mode = reader |> @lib.read_enum() |> KeyboardMode::from_enum
      (3, _) =>
        msg.union = reader
          |> @lib.read_enum()
          |> ControlKey::from_enum
          |> KeyEvent_Union::ControlKey
      (4, _) => msg.union = reader |> @lib.read_uint32() |> KeyEvent_Union::Chr
      (5, _) =>
        msg.union = reader |> @lib.read_uint32() |> KeyEvent_Union::Unicode
      (6, _) => msg.union = reader |> @lib.read_string() |> KeyEvent_Union::Seq
      (7, _) =>
        msg.union = reader
          |> @lib.read_uint32()
          |> KeyEvent_Union::Win2WinHotkey
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for KeyEvent with fn write(
  self : KeyEvent,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.down != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.down)
  }
  if self.press != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.press)
  }
  if !self.modifiers.is_empty() {
    writer |> @lib.write_varint(66UL)
    let size = self.modifiers
      .iter()
      .map(@lib.size_of)
      .fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.modifiers {
      writer |> @lib.write_enum(item.to_enum())
    }
  }
  if self.mode != Default::default() {
    writer |> @lib.write_varint(72UL)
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

///|
#deprecated("Use `==` instead")
pub extend KeyEvent with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend KeyEvent with Eq::{not_equal}

///|
pub extend KeyEvent with Debug::{to_repr}

///|
pub extend KeyEvent with Default::{default}

///|
pub extend KeyEvent with @lib.Sized::{size_of}

///|
pub extend KeyEvent with @lib.Read::{read, read_with_limit}

///|
pub extend KeyEvent with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CursorData {
  mut id : UInt64
  mut hotx : Int32
  mut hoty : Int32
  mut width : Int32
  mut height : Int32
  mut colors : Bytes
}

///|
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

///|
pub impl Default for CursorData with fn default() -> CursorData {
  CursorData::{
    id: Default::default(),
    hotx: Default::default(),
    hoty: Default::default(),
    width: Default::default(),
    height: Default::default(),
    colors: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn CursorData::CursorData(
  id : UInt64,
  hotx : Int32,
  hoty : Int32,
  width : Int32,
  height : Int32,
  colors : Bytes,
) -> CursorData {
  CursorData::{ id, hotx, hoty, width, height, colors, }
}

///|
pub impl @lib.Read for CursorData with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CursorData raise {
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

///|
pub impl @lib.Write for CursorData with fn write(
  self : CursorData,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_uint64(self.id)
  }
  if self.hotx != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.hotx)
  }
  if self.hoty != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_sint32(self.hoty)
  }
  if self.width != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_int32(self.height)
  }
  if self.colors != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_bytes(self.colors)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CursorData with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CursorData with Eq::{not_equal}

///|
pub extend CursorData with Debug::{to_repr}

///|
pub extend CursorData with Default::{default}

///|
pub extend CursorData with @lib.Sized::{size_of}

///|
pub extend CursorData with @lib.Read::{read, read_with_limit}

///|
pub extend CursorData with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CursorPosition {
  mut x : Int32
  mut y : Int32
}

///|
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

///|
pub impl Default for CursorPosition with fn default() -> CursorPosition {
  CursorPosition::{ x: Default::default(), y: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CursorPosition::CursorPosition(x : Int32, y : Int32) -> CursorPosition {
  CursorPosition::{ x, y, }
}

///|
pub impl @lib.Read for CursorPosition with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CursorPosition raise {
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

///|
pub impl @lib.Write for CursorPosition with fn write(
  self : CursorPosition,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.x != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.y)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CursorPosition with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CursorPosition with Eq::{not_equal}

///|
pub extend CursorPosition with Debug::{to_repr}

///|
pub extend CursorPosition with Default::{default}

///|
pub extend CursorPosition with @lib.Sized::{size_of}

///|
pub extend CursorPosition with @lib.Read::{read, read_with_limit}

///|
pub extend CursorPosition with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Hash {
  mut salt : String
  mut challenge : String
}

///|
pub impl @lib.Sized for Hash with fn size_of(self) {
  let mut size = 0U
  if self.salt != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.salt))
  }
  if self.challenge != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.challenge),
    )
  }
  size
}

///|
pub impl Default for Hash with fn default() -> Hash {
  Hash::{ salt: Default::default(), challenge: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn Hash::Hash(salt : String, challenge : String) -> Hash {
  Hash::{ salt, challenge, }
}

///|
pub impl @lib.Read for Hash with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Hash raise {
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

///|
pub impl @lib.Write for Hash with fn write(self : Hash, writer : &@lib.Writer) -> Unit raise {
  if self.salt != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.salt)
  }
  if self.challenge != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.challenge)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Hash with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Hash with Eq::{not_equal}

///|
pub extend Hash with Debug::{to_repr}

///|
pub extend Hash with Default::{default}

///|
pub extend Hash with @lib.Sized::{size_of}

///|
pub extend Hash with @lib.Read::{read, read_with_limit}

///|
pub extend Hash with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Clipboard {
  mut compress : Bool
  mut content : Bytes
  mut width : Int32
  mut height : Int32
  mut format : ClipboardFormat
  mut special_name : String
}

///|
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
    size += @lib.size_of_length_delimited_field(
      6U,
      @lib.size_of(self.special_name),
    )
  }
  size
}

///|
pub impl Default for Clipboard with fn default() -> Clipboard {
  Clipboard::{
    compress: Default::default(),
    content: Default::default(),
    width: Default::default(),
    height: Default::default(),
    format: Default::default(),
    special_name: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn Clipboard::Clipboard(
  compress : Bool,
  content : Bytes,
  width : Int32,
  height : Int32,
  format : ClipboardFormat,
  special_name : String,
) -> Clipboard {
  Clipboard::{ compress, content, width, height, format, special_name, }
}

///|
pub impl @lib.Read for Clipboard with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Clipboard raise {
  let msg : Clipboard = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.compress = reader |> @lib.read_bool()
      (2, _) => msg.content = reader |> @lib.read_bytes()
      (3, _) => msg.width = reader |> @lib.read_int32()
      (4, _) => msg.height = reader |> @lib.read_int32()
      (5, _) =>
        msg.format = reader |> @lib.read_enum() |> ClipboardFormat::from_enum
      (6, _) => msg.special_name = reader |> @lib.read_string()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for Clipboard with fn write(
  self : Clipboard,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.compress != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.compress)
  }
  if self.content != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.content)
  }
  if self.width != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.height)
  }
  if self.format != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_enum(self.format.to_enum())
  }
  if self.special_name != Default::default() {
    writer |> @lib.write_varint(50UL)
    writer |> @lib.write_string(self.special_name)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Clipboard with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Clipboard with Eq::{not_equal}

///|
pub extend Clipboard with Debug::{to_repr}

///|
pub extend Clipboard with Default::{default}

///|
pub extend Clipboard with @lib.Sized::{size_of}

///|
pub extend Clipboard with @lib.Read::{read, read_with_limit}

///|
pub extend Clipboard with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct MultiClipboards {
  mut clipboards : Array[Clipboard]
}

///|
pub impl @lib.Sized for MultiClipboards with fn size_of(self) {
  let mut size = 0U
  for s in self.clipboards {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for MultiClipboards with fn default() -> MultiClipboards {
  MultiClipboards::{ clipboards: [], }
}

///|
#alias(new, deprecated)
pub fn MultiClipboards::MultiClipboards(
  clipboards : Array[Clipboard],
) -> MultiClipboards {
  MultiClipboards::{ clipboards, }
}

///|
pub impl @lib.Read for MultiClipboards with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> MultiClipboards raise {
  let msg : MultiClipboards = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.clipboards.push((reader |> @lib.read_message() : Clipboard))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for MultiClipboards with fn write(
  self : MultiClipboards,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.clipboards {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend MultiClipboards with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend MultiClipboards with Eq::{not_equal}

///|
pub extend MultiClipboards with Debug::{to_repr}

///|
pub extend MultiClipboards with Default::{default}

///|
pub extend MultiClipboards with @lib.Sized::{size_of}

///|
pub extend MultiClipboards with @lib.Read::{read, read_with_limit}

///|
pub extend MultiClipboards with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileEntry {
  mut entry_type : FileType
  mut name : String
  mut is_hidden : Bool
  mut size : UInt64
  mut modified_time : UInt64
}

///|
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

///|
pub impl Default for FileEntry with fn default() -> FileEntry {
  FileEntry::{
    entry_type: Default::default(),
    name: Default::default(),
    is_hidden: Default::default(),
    size: Default::default(),
    modified_time: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileEntry::FileEntry(
  entry_type : FileType,
  name : String,
  is_hidden : Bool,
  size : UInt64,
  modified_time : UInt64,
) -> FileEntry {
  FileEntry::{ entry_type, name, is_hidden, size, modified_time, }
}

///|
pub impl @lib.Read for FileEntry with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileEntry raise {
  let msg : FileEntry = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) =>
        msg.entry_type = reader |> @lib.read_enum() |> FileType::from_enum
      (2, _) => msg.name = reader |> @lib.read_string()
      (3, _) => msg.is_hidden = reader |> @lib.read_bool()
      (4, _) => msg.size = reader |> @lib.read_uint64()
      (5, _) => msg.modified_time = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileEntry with fn write(
  self : FileEntry,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.entry_type != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_enum(self.entry_type.to_enum())
  }
  if self.name != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.name)
  }
  if self.is_hidden != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.is_hidden)
  }
  if self.size != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint64(self.size)
  }
  if self.modified_time != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_uint64(self.modified_time)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileEntry with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileEntry with Eq::{not_equal}

///|
pub extend FileEntry with Debug::{to_repr}

///|
pub extend FileEntry with Default::{default}

///|
pub extend FileEntry with @lib.Sized::{size_of}

///|
pub extend FileEntry with @lib.Read::{read, read_with_limit}

///|
pub extend FileEntry with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileDirectory {
  mut id : Int32
  mut path : String
  mut entries : Array[FileEntry]
}

///|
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

///|
pub impl Default for FileDirectory with fn default() -> FileDirectory {
  FileDirectory::{
    id: Default::default(),
    path: Default::default(),
    entries: [],
  }
}

///|
#alias(new, deprecated)
pub fn FileDirectory::FileDirectory(
  id : Int32,
  path : String,
  entries : Array[FileEntry],
) -> FileDirectory {
  FileDirectory::{ id, path, entries, }
}

///|
pub impl @lib.Read for FileDirectory with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileDirectory raise {
  let msg : FileDirectory = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.entries.push((reader |> @lib.read_message() : FileEntry))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileDirectory with fn write(
  self : FileDirectory,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  for item in self.entries {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileDirectory with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileDirectory with Eq::{not_equal}

///|
pub extend FileDirectory with Debug::{to_repr}

///|
pub extend FileDirectory with Default::{default}

///|
pub extend FileDirectory with @lib.Sized::{size_of}

///|
pub extend FileDirectory with @lib.Read::{read, read_with_limit}

///|
pub extend FileDirectory with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ReadDir {
  mut path : String
  mut include_hidden : Bool
}

///|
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

///|
pub impl Default for ReadDir with fn default() -> ReadDir {
  ReadDir::{ path: Default::default(), include_hidden: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ReadDir::ReadDir(path : String, include_hidden : Bool) -> ReadDir {
  ReadDir::{ path, include_hidden, }
}

///|
pub impl @lib.Read for ReadDir with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ReadDir raise {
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

///|
pub impl @lib.Write for ReadDir with fn write(
  self : ReadDir,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.path != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.include_hidden)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ReadDir with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ReadDir with Eq::{not_equal}

///|
pub extend ReadDir with Debug::{to_repr}

///|
pub extend ReadDir with Default::{default}

///|
pub extend ReadDir with @lib.Sized::{size_of}

///|
pub extend ReadDir with @lib.Read::{read, read_with_limit}

///|
pub extend ReadDir with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ReadEmptyDirs {
  mut path : String
  mut include_hidden : Bool
}

///|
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

///|
pub impl Default for ReadEmptyDirs with fn default() -> ReadEmptyDirs {
  ReadEmptyDirs::{
    path: Default::default(),
    include_hidden: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn ReadEmptyDirs::ReadEmptyDirs(
  path : String,
  include_hidden : Bool,
) -> ReadEmptyDirs {
  ReadEmptyDirs::{ path, include_hidden, }
}

///|
pub impl @lib.Read for ReadEmptyDirs with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ReadEmptyDirs raise {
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

///|
pub impl @lib.Write for ReadEmptyDirs with fn write(
  self : ReadEmptyDirs,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.path != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.include_hidden)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ReadEmptyDirs with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ReadEmptyDirs with Eq::{not_equal}

///|
pub extend ReadEmptyDirs with Debug::{to_repr}

///|
pub extend ReadEmptyDirs with Default::{default}

///|
pub extend ReadEmptyDirs with @lib.Sized::{size_of}

///|
pub extend ReadEmptyDirs with @lib.Read::{read, read_with_limit}

///|
pub extend ReadEmptyDirs with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ReadEmptyDirsResponse {
  mut path : String
  mut empty_dirs : Array[FileDirectory]
}

///|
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

///|
pub impl Default for ReadEmptyDirsResponse with fn default() -> ReadEmptyDirsResponse {
  ReadEmptyDirsResponse::{ path: Default::default(), empty_dirs: [], }
}

///|
#alias(new, deprecated)
pub fn ReadEmptyDirsResponse::ReadEmptyDirsResponse(
  path : String,
  empty_dirs : Array[FileDirectory],
) -> ReadEmptyDirsResponse {
  ReadEmptyDirsResponse::{ path, empty_dirs, }
}

///|
pub impl @lib.Read for ReadEmptyDirsResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ReadEmptyDirsResponse raise {
  let msg : ReadEmptyDirsResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.path = reader |> @lib.read_string()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.empty_dirs.push((reader |> @lib.read_message() : FileDirectory))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ReadEmptyDirsResponse with fn write(
  self : ReadEmptyDirsResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.path != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.path)
  }
  for item in self.empty_dirs {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ReadEmptyDirsResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ReadEmptyDirsResponse with Eq::{not_equal}

///|
pub extend ReadEmptyDirsResponse with Debug::{to_repr}

///|
pub extend ReadEmptyDirsResponse with Default::{default}

///|
pub extend ReadEmptyDirsResponse with @lib.Sized::{size_of}

///|
pub extend ReadEmptyDirsResponse with @lib.Read::{read, read_with_limit}

///|
pub extend ReadEmptyDirsResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ReadAllFiles {
  mut id : Int32
  mut path : String
  mut include_hidden : Bool
}

///|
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

///|
pub impl Default for ReadAllFiles with fn default() -> ReadAllFiles {
  ReadAllFiles::{
    id: Default::default(),
    path: Default::default(),
    include_hidden: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn ReadAllFiles::ReadAllFiles(
  id : Int32,
  path : String,
  include_hidden : Bool,
) -> ReadAllFiles {
  ReadAllFiles::{ id, path, include_hidden, }
}

///|
pub impl @lib.Read for ReadAllFiles with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ReadAllFiles raise {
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

///|
pub impl @lib.Write for ReadAllFiles with fn write(
  self : ReadAllFiles,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.include_hidden)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ReadAllFiles with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ReadAllFiles with Eq::{not_equal}

///|
pub extend ReadAllFiles with Debug::{to_repr}

///|
pub extend ReadAllFiles with Default::{default}

///|
pub extend ReadAllFiles with @lib.Sized::{size_of}

///|
pub extend ReadAllFiles with @lib.Read::{read, read_with_limit}

///|
pub extend ReadAllFiles with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileRename {
  mut id : Int32
  mut path : String
  mut new_name : String
}

///|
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

///|
pub impl Default for FileRename with fn default() -> FileRename {
  FileRename::{
    id: Default::default(),
    path: Default::default(),
    new_name: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileRename::FileRename(
  id : Int32,
  path : String,
  new_name : String,
) -> FileRename {
  FileRename::{ id, path, new_name, }
}

///|
pub impl @lib.Read for FileRename with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileRename raise {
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

///|
pub impl @lib.Write for FileRename with fn write(
  self : FileRename,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  if self.new_name != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.new_name)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileRename with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileRename with Eq::{not_equal}

///|
pub extend FileRename with Debug::{to_repr}

///|
pub extend FileRename with Default::{default}

///|
pub extend FileRename with @lib.Sized::{size_of}

///|
pub extend FileRename with @lib.Read::{read, read_with_limit}

///|
pub extend FileRename with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileAction {
  mut union : FileAction_Union
}

///|
#derive(Eq, Debug)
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
}

///|
pub impl Default for FileAction_Union with fn default() -> FileAction_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend FileAction_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileAction_Union with Eq::{not_equal}

///|
pub extend FileAction_Union with Debug::{to_repr}

///|
pub extend FileAction_Union with Default::{default}

///|
pub impl @lib.Sized for FileAction with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ReadDir(v) =>
      size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    Send(v) => size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    Receive(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    Create(v) =>
      size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    RemoveDir(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    RemoveFile(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    AllFiles(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    Cancel(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    SendConfirm(v) =>
      size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
    Rename(v) =>
      size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
    ReadEmptyDirs(v) =>
      size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for FileAction with fn default() -> FileAction {
  FileAction::{ union: FileAction_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn FileAction::FileAction(
  union~ : FileAction_Union = FileAction_Union::NotSet,
) -> FileAction {
  FileAction::{ union, }
}

///|
pub impl @lib.Read for FileAction with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileAction raise {
  let msg : FileAction = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ReadDir)
          |> FileAction_Union::ReadDir
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferSendRequest)
          |> FileAction_Union::Send
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferReceiveRequest)
          |> FileAction_Union::Receive
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileDirCreate)
          |> FileAction_Union::Create
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileRemoveDir)
          |> FileAction_Union::RemoveDir
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileRemoveFile)
          |> FileAction_Union::RemoveFile
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ReadAllFiles)
          |> FileAction_Union::AllFiles
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferCancel)
          |> FileAction_Union::Cancel
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (
            reader |> @lib.read_message() : FileTransferSendConfirmRequest)
          |> FileAction_Union::SendConfirm
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileRename)
          |> FileAction_Union::Rename
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ReadEmptyDirs)
          |> FileAction_Union::ReadEmptyDirs
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileAction with fn write(
  self : FileAction,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend FileAction with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileAction with Eq::{not_equal}

///|
pub extend FileAction with Debug::{to_repr}

///|
pub extend FileAction with Default::{default}

///|
pub extend FileAction with @lib.Sized::{size_of}

///|
pub extend FileAction with @lib.Read::{read, read_with_limit}

///|
pub extend FileAction with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferCancel {
  mut id : Int32
}

///|
pub impl @lib.Sized for FileTransferCancel with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  size
}

///|
pub impl Default for FileTransferCancel with fn default() -> FileTransferCancel {
  FileTransferCancel::{ id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn FileTransferCancel::FileTransferCancel(id : Int32) -> FileTransferCancel {
  FileTransferCancel::{ id, }
}

///|
pub impl @lib.Read for FileTransferCancel with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferCancel raise {
  let msg : FileTransferCancel = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileTransferCancel with fn write(
  self : FileTransferCancel,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferCancel with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferCancel with Eq::{not_equal}

///|
pub extend FileTransferCancel with Debug::{to_repr}

///|
pub extend FileTransferCancel with Default::{default}

///|
pub extend FileTransferCancel with @lib.Sized::{size_of}

///|
pub extend FileTransferCancel with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferCancel with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileResponse {
  mut union : FileResponse_Union
}

///|
#derive(Eq, Debug)
pub(all) enum FileResponse_Union {
  Dir(FileDirectory)
  Block(FileTransferBlock)
  Error(FileTransferError)
  Done(FileTransferDone)
  Digest(FileTransferDigest)
  EmptyDirs(ReadEmptyDirsResponse)
  NotSet
}

///|
pub impl Default for FileResponse_Union with fn default() -> FileResponse_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend FileResponse_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileResponse_Union with Eq::{not_equal}

///|
pub extend FileResponse_Union with Debug::{to_repr}

///|
pub extend FileResponse_Union with Default::{default}

///|
pub impl @lib.Sized for FileResponse with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Dir(v) => size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    Block(v) => size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    Error(v) => size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    Done(v) => size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    Digest(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    EmptyDirs(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for FileResponse with fn default() -> FileResponse {
  FileResponse::{ union: FileResponse_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn FileResponse::FileResponse(
  union~ : FileResponse_Union = FileResponse_Union::NotSet,
) -> FileResponse {
  FileResponse::{ union, }
}

///|
pub impl @lib.Read for FileResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileResponse raise {
  let msg : FileResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileDirectory)
          |> FileResponse_Union::Dir
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferBlock)
          |> FileResponse_Union::Block
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferError)
          |> FileResponse_Union::Error
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferDone)
          |> FileResponse_Union::Done
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileTransferDigest)
          |> FileResponse_Union::Digest
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ReadEmptyDirsResponse)
          |> FileResponse_Union::EmptyDirs
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileResponse with fn write(
  self : FileResponse,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend FileResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileResponse with Eq::{not_equal}

///|
pub extend FileResponse with Debug::{to_repr}

///|
pub extend FileResponse with Default::{default}

///|
pub extend FileResponse with @lib.Sized::{size_of}

///|
pub extend FileResponse with @lib.Read::{read, read_with_limit}

///|
pub extend FileResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferDigest {
  mut id : Int32
  mut file_num : Int32
  mut last_modified : UInt64
  mut file_size : UInt64
  mut is_upload : Bool
  mut is_identical : Bool
  mut transferred_size : UInt64
  mut is_resume : Bool
}

///|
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

///|
pub impl Default for FileTransferDigest with fn default() -> FileTransferDigest {
  FileTransferDigest::{
    id: Default::default(),
    file_num: Default::default(),
    last_modified: Default::default(),
    file_size: Default::default(),
    is_upload: Default::default(),
    is_identical: Default::default(),
    transferred_size: Default::default(),
    is_resume: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferDigest::FileTransferDigest(
  id : Int32,
  file_num : Int32,
  last_modified : UInt64,
  file_size : UInt64,
  is_upload : Bool,
  is_identical : Bool,
  transferred_size : UInt64,
  is_resume : Bool,
) -> FileTransferDigest {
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

///|
pub impl @lib.Read for FileTransferDigest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferDigest raise {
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

///|
pub impl @lib.Write for FileTransferDigest with fn write(
  self : FileTransferDigest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.file_num)
  }
  if self.last_modified != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_uint64(self.last_modified)
  }
  if self.file_size != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint64(self.file_size)
  }
  if self.is_upload != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_bool(self.is_upload)
  }
  if self.is_identical != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_bool(self.is_identical)
  }
  if self.transferred_size != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_uint64(self.transferred_size)
  }
  if self.is_resume != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_bool(self.is_resume)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferDigest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferDigest with Eq::{not_equal}

///|
pub extend FileTransferDigest with Debug::{to_repr}

///|
pub extend FileTransferDigest with Default::{default}

///|
pub extend FileTransferDigest with @lib.Sized::{size_of}

///|
pub extend FileTransferDigest with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferDigest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferBlock {
  mut id : Int32
  mut file_num : Int32
  mut data : Bytes
  mut compressed : Bool
  mut blk_id : UInt32
}

///|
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

///|
pub impl Default for FileTransferBlock with fn default() -> FileTransferBlock {
  FileTransferBlock::{
    id: Default::default(),
    file_num: Default::default(),
    data: Default::default(),
    compressed: Default::default(),
    blk_id: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferBlock::FileTransferBlock(
  id : Int32,
  file_num : Int32,
  data : Bytes,
  compressed : Bool,
  blk_id : UInt32,
) -> FileTransferBlock {
  FileTransferBlock::{ id, file_num, data, compressed, blk_id, }
}

///|
pub impl @lib.Read for FileTransferBlock with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferBlock raise {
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

///|
pub impl @lib.Write for FileTransferBlock with fn write(
  self : FileTransferBlock,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.file_num)
  }
  if self.data != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.data)
  }
  if self.compressed != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_bool(self.compressed)
  }
  if self.blk_id != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_uint32(self.blk_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferBlock with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferBlock with Eq::{not_equal}

///|
pub extend FileTransferBlock with Debug::{to_repr}

///|
pub extend FileTransferBlock with Default::{default}

///|
pub extend FileTransferBlock with @lib.Sized::{size_of}

///|
pub extend FileTransferBlock with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferBlock with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferError {
  mut id : Int32
  mut error : String
  mut file_num : Int32
  mut skipped : Bool
}

///|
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

///|
pub impl Default for FileTransferError with fn default() -> FileTransferError {
  FileTransferError::{
    id: Default::default(),
    error: Default::default(),
    file_num: Default::default(),
    skipped: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferError::FileTransferError(
  id : Int32,
  error : String,
  file_num : Int32,
  skipped : Bool,
) -> FileTransferError {
  FileTransferError::{ id, error, file_num, skipped, }
}

///|
pub impl @lib.Read for FileTransferError with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferError raise {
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

///|
pub impl @lib.Write for FileTransferError with fn write(
  self : FileTransferError,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.error != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.error)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_sint32(self.file_num)
  }
  if self.skipped != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_bool(self.skipped)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferError with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferError with Eq::{not_equal}

///|
pub extend FileTransferError with Debug::{to_repr}

///|
pub extend FileTransferError with Default::{default}

///|
pub extend FileTransferError with @lib.Sized::{size_of}

///|
pub extend FileTransferError with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferError with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum FileTransferSendRequest_FileType {
  Generic
  Printer
  Unknown(@lib.Enum)
}

///|
pub fn FileTransferSendRequest_FileType::to_enum(
  self : FileTransferSendRequest_FileType,
) -> @lib.Enum {
  match self {
    FileTransferSendRequest_FileType::Generic => 0
    FileTransferSendRequest_FileType::Printer => 1
    FileTransferSendRequest_FileType::Unknown(value) => value
  }
}

///|
pub fn FileTransferSendRequest_FileType::from_enum(
  i : @lib.Enum,
) -> FileTransferSendRequest_FileType {
  match i.0 {
    0 => FileTransferSendRequest_FileType::Generic
    1 => FileTransferSendRequest_FileType::Printer
    _ => FileTransferSendRequest_FileType::Unknown(i)
  }
}

///|
pub impl Default for FileTransferSendRequest_FileType with fn default() -> FileTransferSendRequest_FileType {
  FileTransferSendRequest_FileType::Generic
}

///|
pub impl @lib.Sized for FileTransferSendRequest_FileType with fn size_of(
  self : FileTransferSendRequest_FileType,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferSendRequest_FileType with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferSendRequest_FileType with Eq::{not_equal}

///|
pub extend FileTransferSendRequest_FileType with Debug::{to_repr}

///|
pub extend FileTransferSendRequest_FileType with Default::{default}

///|
pub extend FileTransferSendRequest_FileType with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferSendRequest {
  mut id : Int32
  mut path : String
  mut include_hidden : Bool
  mut file_num : Int32
  mut file_type : FileTransferSendRequest_FileType
  mut skip_unreadable : Bool
}

///|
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

///|
pub impl Default for FileTransferSendRequest with fn default() -> FileTransferSendRequest {
  FileTransferSendRequest::{
    id: Default::default(),
    path: Default::default(),
    include_hidden: Default::default(),
    file_num: Default::default(),
    file_type: Default::default(),
    skip_unreadable: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferSendRequest::FileTransferSendRequest(
  id : Int32,
  path : String,
  include_hidden : Bool,
  file_num : Int32,
  file_type : FileTransferSendRequest_FileType,
  skip_unreadable : Bool,
) -> FileTransferSendRequest {
  FileTransferSendRequest::{
    id,
    path,
    include_hidden,
    file_num,
    file_type,
    skip_unreadable,
  }
}

///|
pub impl @lib.Read for FileTransferSendRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferSendRequest raise {
  let msg : FileTransferSendRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, _) => msg.include_hidden = reader |> @lib.read_bool()
      (4, _) => msg.file_num = reader |> @lib.read_int32()
      (5, _) =>
        msg.file_type = reader
          |> @lib.read_enum()
          |> FileTransferSendRequest_FileType::from_enum
      (6, _) => msg.skip_unreadable = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileTransferSendRequest with fn write(
  self : FileTransferSendRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  if self.include_hidden != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.include_hidden)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.file_num)
  }
  if self.file_type != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_enum(self.file_type.to_enum())
  }
  if self.skip_unreadable != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_bool(self.skip_unreadable)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferSendRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferSendRequest with Eq::{not_equal}

///|
pub extend FileTransferSendRequest with Debug::{to_repr}

///|
pub extend FileTransferSendRequest with Default::{default}

///|
pub extend FileTransferSendRequest with @lib.Sized::{size_of}

///|
pub extend FileTransferSendRequest with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferSendRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferSendConfirmRequest {
  mut id : Int32
  mut file_num : Int32
  mut union : FileTransferSendConfirmRequest_Union
}

///|
#derive(Eq, Debug)
pub(all) enum FileTransferSendConfirmRequest_Union {
  Skip(Bool)
  OffsetBlk(UInt32)
  NotSet
}

///|
pub impl Default for FileTransferSendConfirmRequest_Union with fn default() -> FileTransferSendConfirmRequest_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferSendConfirmRequest_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferSendConfirmRequest_Union with Eq::{not_equal}

///|
pub extend FileTransferSendConfirmRequest_Union with Debug::{to_repr}

///|
pub extend FileTransferSendConfirmRequest_Union with Default::{default}

///|
pub impl @lib.Sized for FileTransferSendConfirmRequest with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.id))
  }
  if self.file_num != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(@lib.SInt(self.file_num)))
  }
  match self.union {
    Skip(v) => size += @lib.size_of_field(3U, @lib.size_of(v))
    OffsetBlk(v) => size += @lib.size_of_field(4U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for FileTransferSendConfirmRequest with fn default() -> FileTransferSendConfirmRequest {
  FileTransferSendConfirmRequest::{
    id: Default::default(),
    file_num: Default::default(),
    union: FileTransferSendConfirmRequest_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferSendConfirmRequest::FileTransferSendConfirmRequest(
  id : Int32,
  file_num : Int32,
  union~ : FileTransferSendConfirmRequest_Union = FileTransferSendConfirmRequest_Union::NotSet,
) -> FileTransferSendConfirmRequest {
  FileTransferSendConfirmRequest::{ id, file_num, union, }
}

///|
pub impl @lib.Read for FileTransferSendConfirmRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferSendConfirmRequest raise {
  let msg : FileTransferSendConfirmRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.file_num = (reader |> @lib.read_sint32()).0
      (3, _) =>
        msg.union = reader
          |> @lib.read_bool()
          |> FileTransferSendConfirmRequest_Union::Skip
      (4, _) =>
        msg.union = reader
          |> @lib.read_uint32()
          |> FileTransferSendConfirmRequest_Union::OffsetBlk
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileTransferSendConfirmRequest with fn write(
  self : FileTransferSendConfirmRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(16UL)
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

///|
#deprecated("Use `==` instead")
pub extend FileTransferSendConfirmRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferSendConfirmRequest with Eq::{not_equal}

///|
pub extend FileTransferSendConfirmRequest with Debug::{to_repr}

///|
pub extend FileTransferSendConfirmRequest with Default::{default}

///|
pub extend FileTransferSendConfirmRequest with @lib.Sized::{size_of}

///|
pub extend FileTransferSendConfirmRequest with @lib.Read::{
  read,
  read_with_limit,
}

///|
pub extend FileTransferSendConfirmRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferDone {
  mut id : Int32
  mut file_num : Int32
}

///|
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

///|
pub impl Default for FileTransferDone with fn default() -> FileTransferDone {
  FileTransferDone::{ id: Default::default(), file_num: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn FileTransferDone::FileTransferDone(
  id : Int32,
  file_num : Int32,
) -> FileTransferDone {
  FileTransferDone::{ id, file_num, }
}

///|
pub impl @lib.Read for FileTransferDone with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferDone raise {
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

///|
pub impl @lib.Write for FileTransferDone with fn write(
  self : FileTransferDone,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.file_num)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferDone with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferDone with Eq::{not_equal}

///|
pub extend FileTransferDone with Debug::{to_repr}

///|
pub extend FileTransferDone with Default::{default}

///|
pub extend FileTransferDone with @lib.Sized::{size_of}

///|
pub extend FileTransferDone with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferDone with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileTransferReceiveRequest {
  mut id : Int32
  mut path : String
  mut files : Array[FileEntry]
  mut file_num : Int32
  mut total_size : UInt64
}

///|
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

///|
pub impl Default for FileTransferReceiveRequest with fn default() -> FileTransferReceiveRequest {
  FileTransferReceiveRequest::{
    id: Default::default(),
    path: Default::default(),
    files: [],
    file_num: Default::default(),
    total_size: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileTransferReceiveRequest::FileTransferReceiveRequest(
  id : Int32,
  path : String,
  files : Array[FileEntry],
  file_num : Int32,
  total_size : UInt64,
) -> FileTransferReceiveRequest {
  FileTransferReceiveRequest::{ id, path, files, file_num, total_size, }
}

///|
pub impl @lib.Read for FileTransferReceiveRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileTransferReceiveRequest raise {
  let msg : FileTransferReceiveRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_int32()
      (2, _) => msg.path = reader |> @lib.read_string()
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.files.push((reader |> @lib.read_message() : FileEntry))
      (4, _) => msg.file_num = reader |> @lib.read_int32()
      (5, _) => msg.total_size = reader |> @lib.read_uint64()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for FileTransferReceiveRequest with fn write(
  self : FileTransferReceiveRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  for item in self.files {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_message(item)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.file_num)
  }
  if self.total_size != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_uint64(self.total_size)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileTransferReceiveRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileTransferReceiveRequest with Eq::{not_equal}

///|
pub extend FileTransferReceiveRequest with Debug::{to_repr}

///|
pub extend FileTransferReceiveRequest with Default::{default}

///|
pub extend FileTransferReceiveRequest with @lib.Sized::{size_of}

///|
pub extend FileTransferReceiveRequest with @lib.Read::{read, read_with_limit}

///|
pub extend FileTransferReceiveRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileRemoveDir {
  mut id : Int32
  mut path : String
  mut recursive : Bool
}

///|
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

///|
pub impl Default for FileRemoveDir with fn default() -> FileRemoveDir {
  FileRemoveDir::{
    id: Default::default(),
    path: Default::default(),
    recursive: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileRemoveDir::FileRemoveDir(
  id : Int32,
  path : String,
  recursive : Bool,
) -> FileRemoveDir {
  FileRemoveDir::{ id, path, recursive, }
}

///|
pub impl @lib.Read for FileRemoveDir with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileRemoveDir raise {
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

///|
pub impl @lib.Write for FileRemoveDir with fn write(
  self : FileRemoveDir,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  if self.recursive != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.recursive)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileRemoveDir with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileRemoveDir with Eq::{not_equal}

///|
pub extend FileRemoveDir with Debug::{to_repr}

///|
pub extend FileRemoveDir with Default::{default}

///|
pub extend FileRemoveDir with @lib.Sized::{size_of}

///|
pub extend FileRemoveDir with @lib.Read::{read, read_with_limit}

///|
pub extend FileRemoveDir with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileRemoveFile {
  mut id : Int32
  mut path : String
  mut file_num : Int32
}

///|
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

///|
pub impl Default for FileRemoveFile with fn default() -> FileRemoveFile {
  FileRemoveFile::{
    id: Default::default(),
    path: Default::default(),
    file_num: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn FileRemoveFile::FileRemoveFile(
  id : Int32,
  path : String,
  file_num : Int32,
) -> FileRemoveFile {
  FileRemoveFile::{ id, path, file_num, }
}

///|
pub impl @lib.Read for FileRemoveFile with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileRemoveFile raise {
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

///|
pub impl @lib.Write for FileRemoveFile with fn write(
  self : FileRemoveFile,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
  if self.file_num != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_sint32(self.file_num)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileRemoveFile with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileRemoveFile with Eq::{not_equal}

///|
pub extend FileRemoveFile with Debug::{to_repr}

///|
pub extend FileRemoveFile with Default::{default}

///|
pub extend FileRemoveFile with @lib.Sized::{size_of}

///|
pub extend FileRemoveFile with @lib.Read::{read, read_with_limit}

///|
pub extend FileRemoveFile with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct FileDirCreate {
  mut id : Int32
  mut path : String
}

///|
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

///|
pub impl Default for FileDirCreate with fn default() -> FileDirCreate {
  FileDirCreate::{ id: Default::default(), path: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn FileDirCreate::FileDirCreate(id : Int32, path : String) -> FileDirCreate {
  FileDirCreate::{ id, path, }
}

///|
pub impl @lib.Read for FileDirCreate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> FileDirCreate raise {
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

///|
pub impl @lib.Write for FileDirCreate with fn write(
  self : FileDirCreate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.path != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.path)
  }
}

///|
#deprecated("Use `==` instead")
pub extend FileDirCreate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend FileDirCreate with Eq::{not_equal}

///|
pub extend FileDirCreate with Debug::{to_repr}

///|
pub extend FileDirCreate with Default::{default}

///|
pub extend FileDirCreate with @lib.Sized::{size_of}

///|
pub extend FileDirCreate with @lib.Read::{read, read_with_limit}

///|
pub extend FileDirCreate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrMonitorReady {}

///|
pub impl @lib.Sized for CliprdrMonitorReady with fn size_of(_) {
  0
}

///|
pub impl Default for CliprdrMonitorReady with fn default() -> CliprdrMonitorReady {
  CliprdrMonitorReady::{ }
}

///|
#alias(new, deprecated)
pub fn CliprdrMonitorReady::CliprdrMonitorReady() -> CliprdrMonitorReady {
  CliprdrMonitorReady::{ }
}

///|
pub impl @lib.Read for CliprdrMonitorReady with fn read_with_limit(_) -> CliprdrMonitorReady noraise {
  Default::default()
}

///|
pub impl @lib.Write for CliprdrMonitorReady with fn write(_, _) -> Unit noraise {

}

///|
#deprecated("Use `==` instead")
pub extend CliprdrMonitorReady with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrMonitorReady with Eq::{not_equal}

///|
pub extend CliprdrMonitorReady with Debug::{to_repr}

///|
pub extend CliprdrMonitorReady with Default::{default}

///|
pub extend CliprdrMonitorReady with @lib.Sized::{size_of}

///|
pub extend CliprdrMonitorReady with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrMonitorReady with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrFormat {
  mut id : Int32
  mut format : String
}

///|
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

///|
pub impl Default for CliprdrFormat with fn default() -> CliprdrFormat {
  CliprdrFormat::{ id: Default::default(), format: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CliprdrFormat::CliprdrFormat(
  id : Int32,
  format : String,
) -> CliprdrFormat {
  CliprdrFormat::{ id, format, }
}

///|
pub impl @lib.Read for CliprdrFormat with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrFormat raise {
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

///|
pub impl @lib.Write for CliprdrFormat with fn write(
  self : CliprdrFormat,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.id)
  }
  if self.format != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.format)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrFormat with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrFormat with Eq::{not_equal}

///|
pub extend CliprdrFormat with Debug::{to_repr}

///|
pub extend CliprdrFormat with Default::{default}

///|
pub extend CliprdrFormat with @lib.Sized::{size_of}

///|
pub extend CliprdrFormat with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrFormat with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrServerFormatList {
  mut formats : Array[CliprdrFormat]
}

///|
pub impl @lib.Sized for CliprdrServerFormatList with fn size_of(self) {
  let mut size = 0U
  for s in self.formats {
    size += @lib.size_of_length_delimited_field(2U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for CliprdrServerFormatList with fn default() -> CliprdrServerFormatList {
  CliprdrServerFormatList::{ formats: [], }
}

///|
#alias(new, deprecated)
pub fn CliprdrServerFormatList::CliprdrServerFormatList(
  formats : Array[CliprdrFormat],
) -> CliprdrServerFormatList {
  CliprdrServerFormatList::{ formats, }
}

///|
pub impl @lib.Read for CliprdrServerFormatList with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrServerFormatList raise {
  let msg : CliprdrServerFormatList = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.formats.push((reader |> @lib.read_message() : CliprdrFormat))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CliprdrServerFormatList with fn write(
  self : CliprdrServerFormatList,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.formats {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatList with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatList with Eq::{not_equal}

///|
pub extend CliprdrServerFormatList with Debug::{to_repr}

///|
pub extend CliprdrServerFormatList with Default::{default}

///|
pub extend CliprdrServerFormatList with @lib.Sized::{size_of}

///|
pub extend CliprdrServerFormatList with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrServerFormatList with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrServerFormatListResponse {
  mut msg_flags : Int32
}

///|
pub impl @lib.Sized for CliprdrServerFormatListResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.msg_flags))
  }
  size
}

///|
pub impl Default for CliprdrServerFormatListResponse with fn default() -> CliprdrServerFormatListResponse {
  CliprdrServerFormatListResponse::{ msg_flags: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CliprdrServerFormatListResponse::CliprdrServerFormatListResponse(
  msg_flags : Int32,
) -> CliprdrServerFormatListResponse {
  CliprdrServerFormatListResponse::{ msg_flags, }
}

///|
pub impl @lib.Read for CliprdrServerFormatListResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrServerFormatListResponse raise {
  let msg : CliprdrServerFormatListResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.msg_flags = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CliprdrServerFormatListResponse with fn write(
  self : CliprdrServerFormatListResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.msg_flags != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.msg_flags)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatListResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatListResponse with Eq::{not_equal}

///|
pub extend CliprdrServerFormatListResponse with Debug::{to_repr}

///|
pub extend CliprdrServerFormatListResponse with Default::{default}

///|
pub extend CliprdrServerFormatListResponse with @lib.Sized::{size_of}

///|
pub extend CliprdrServerFormatListResponse with @lib.Read::{
  read,
  read_with_limit,
}

///|
pub extend CliprdrServerFormatListResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrServerFormatDataRequest {
  mut requested_format_id : Int32
}

///|
pub impl @lib.Sized for CliprdrServerFormatDataRequest with fn size_of(self) {
  let mut size = 0U
  if self.requested_format_id != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.requested_format_id))
  }
  size
}

///|
pub impl Default for CliprdrServerFormatDataRequest with fn default() -> CliprdrServerFormatDataRequest {
  CliprdrServerFormatDataRequest::{ requested_format_id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CliprdrServerFormatDataRequest::CliprdrServerFormatDataRequest(
  requested_format_id : Int32,
) -> CliprdrServerFormatDataRequest {
  CliprdrServerFormatDataRequest::{ requested_format_id, }
}

///|
pub impl @lib.Read for CliprdrServerFormatDataRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrServerFormatDataRequest raise {
  let msg : CliprdrServerFormatDataRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (2, _) => msg.requested_format_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CliprdrServerFormatDataRequest with fn write(
  self : CliprdrServerFormatDataRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.requested_format_id != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.requested_format_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatDataRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatDataRequest with Eq::{not_equal}

///|
pub extend CliprdrServerFormatDataRequest with Debug::{to_repr}

///|
pub extend CliprdrServerFormatDataRequest with Default::{default}

///|
pub extend CliprdrServerFormatDataRequest with @lib.Sized::{size_of}

///|
pub extend CliprdrServerFormatDataRequest with @lib.Read::{
  read,
  read_with_limit,
}

///|
pub extend CliprdrServerFormatDataRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrServerFormatDataResponse {
  mut msg_flags : Int32
  mut format_data : Bytes
}

///|
pub impl @lib.Sized for CliprdrServerFormatDataResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(2U, @lib.size_of(self.msg_flags))
  }
  if self.format_data != Default::default() {
    size += @lib.size_of_length_delimited_field(
      3U,
      @lib.size_of(self.format_data),
    )
  }
  size
}

///|
pub impl Default for CliprdrServerFormatDataResponse with fn default() -> CliprdrServerFormatDataResponse {
  CliprdrServerFormatDataResponse::{
    msg_flags: Default::default(),
    format_data: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn CliprdrServerFormatDataResponse::CliprdrServerFormatDataResponse(
  msg_flags : Int32,
  format_data : Bytes,
) -> CliprdrServerFormatDataResponse {
  CliprdrServerFormatDataResponse::{ msg_flags, format_data, }
}

///|
pub impl @lib.Read for CliprdrServerFormatDataResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrServerFormatDataResponse raise {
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

///|
pub impl @lib.Write for CliprdrServerFormatDataResponse with fn write(
  self : CliprdrServerFormatDataResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.msg_flags != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.msg_flags)
  }
  if self.format_data != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.format_data)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrServerFormatDataResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrServerFormatDataResponse with Eq::{not_equal}

///|
pub extend CliprdrServerFormatDataResponse with Debug::{to_repr}

///|
pub extend CliprdrServerFormatDataResponse with Default::{default}

///|
pub extend CliprdrServerFormatDataResponse with @lib.Sized::{size_of}

///|
pub extend CliprdrServerFormatDataResponse with @lib.Read::{
  read,
  read_with_limit,
}

///|
pub extend CliprdrServerFormatDataResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrFileContentsRequest {
  mut stream_id : Int32
  mut list_index : Int32
  mut dw_flags : Int32
  mut n_position_low : Int32
  mut n_position_high : Int32
  mut cb_requested : Int32
  mut have_clip_data_id : Bool
  mut clip_data_id : Int32
}

///|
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

///|
pub impl Default for CliprdrFileContentsRequest with fn default() -> CliprdrFileContentsRequest {
  CliprdrFileContentsRequest::{
    stream_id: Default::default(),
    list_index: Default::default(),
    dw_flags: Default::default(),
    n_position_low: Default::default(),
    n_position_high: Default::default(),
    cb_requested: Default::default(),
    have_clip_data_id: Default::default(),
    clip_data_id: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn CliprdrFileContentsRequest::CliprdrFileContentsRequest(
  stream_id : Int32,
  list_index : Int32,
  dw_flags : Int32,
  n_position_low : Int32,
  n_position_high : Int32,
  cb_requested : Int32,
  have_clip_data_id : Bool,
  clip_data_id : Int32,
) -> CliprdrFileContentsRequest {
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

///|
pub impl @lib.Read for CliprdrFileContentsRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrFileContentsRequest raise {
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

///|
pub impl @lib.Write for CliprdrFileContentsRequest with fn write(
  self : CliprdrFileContentsRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.stream_id != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.stream_id)
  }
  if self.list_index != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.list_index)
  }
  if self.dw_flags != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.dw_flags)
  }
  if self.n_position_low != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_int32(self.n_position_low)
  }
  if self.n_position_high != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_int32(self.n_position_high)
  }
  if self.cb_requested != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_int32(self.cb_requested)
  }
  if self.have_clip_data_id != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_bool(self.have_clip_data_id)
  }
  if self.clip_data_id != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_int32(self.clip_data_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrFileContentsRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrFileContentsRequest with Eq::{not_equal}

///|
pub extend CliprdrFileContentsRequest with Debug::{to_repr}

///|
pub extend CliprdrFileContentsRequest with Default::{default}

///|
pub extend CliprdrFileContentsRequest with @lib.Sized::{size_of}

///|
pub extend CliprdrFileContentsRequest with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrFileContentsRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrFileContentsResponse {
  mut msg_flags : Int32
  mut stream_id : Int32
  mut requested_data : Bytes
}

///|
pub impl @lib.Sized for CliprdrFileContentsResponse with fn size_of(self) {
  let mut size = 0U
  if self.msg_flags != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.msg_flags))
  }
  if self.stream_id != Default::default() {
    size += @lib.size_of_field(4U, @lib.size_of(self.stream_id))
  }
  if self.requested_data != Default::default() {
    size += @lib.size_of_length_delimited_field(
      5U,
      @lib.size_of(self.requested_data),
    )
  }
  size
}

///|
pub impl Default for CliprdrFileContentsResponse with fn default() -> CliprdrFileContentsResponse {
  CliprdrFileContentsResponse::{
    msg_flags: Default::default(),
    stream_id: Default::default(),
    requested_data: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn CliprdrFileContentsResponse::CliprdrFileContentsResponse(
  msg_flags : Int32,
  stream_id : Int32,
  requested_data : Bytes,
) -> CliprdrFileContentsResponse {
  CliprdrFileContentsResponse::{ msg_flags, stream_id, requested_data, }
}

///|
pub impl @lib.Read for CliprdrFileContentsResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrFileContentsResponse raise {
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

///|
pub impl @lib.Write for CliprdrFileContentsResponse with fn write(
  self : CliprdrFileContentsResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.msg_flags != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.msg_flags)
  }
  if self.stream_id != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.stream_id)
  }
  if self.requested_data != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_bytes(self.requested_data)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrFileContentsResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrFileContentsResponse with Eq::{not_equal}

///|
pub extend CliprdrFileContentsResponse with Debug::{to_repr}

///|
pub extend CliprdrFileContentsResponse with Default::{default}

///|
pub extend CliprdrFileContentsResponse with @lib.Sized::{size_of}

///|
pub extend CliprdrFileContentsResponse with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrFileContentsResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrTryEmpty {}

///|
pub impl @lib.Sized for CliprdrTryEmpty with fn size_of(_) {
  0
}

///|
pub impl Default for CliprdrTryEmpty with fn default() -> CliprdrTryEmpty {
  CliprdrTryEmpty::{ }
}

///|
#alias(new, deprecated)
pub fn CliprdrTryEmpty::CliprdrTryEmpty() -> CliprdrTryEmpty {
  CliprdrTryEmpty::{ }
}

///|
pub impl @lib.Read for CliprdrTryEmpty with fn read_with_limit(_) -> CliprdrTryEmpty noraise {
  Default::default()
}

///|
pub impl @lib.Write for CliprdrTryEmpty with fn write(_, _) -> Unit noraise {

}

///|
#deprecated("Use `==` instead")
pub extend CliprdrTryEmpty with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrTryEmpty with Eq::{not_equal}

///|
pub extend CliprdrTryEmpty with Debug::{to_repr}

///|
pub extend CliprdrTryEmpty with Default::{default}

///|
pub extend CliprdrTryEmpty with @lib.Sized::{size_of}

///|
pub extend CliprdrTryEmpty with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrTryEmpty with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrFile {
  mut name : String
  mut size : UInt64
}

///|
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

///|
pub impl Default for CliprdrFile with fn default() -> CliprdrFile {
  CliprdrFile::{ name: Default::default(), size: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CliprdrFile::CliprdrFile(name : String, size : UInt64) -> CliprdrFile {
  CliprdrFile::{ name, size, }
}

///|
pub impl @lib.Read for CliprdrFile with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrFile raise {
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

///|
pub impl @lib.Write for CliprdrFile with fn write(
  self : CliprdrFile,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.name != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.name)
  }
  if self.size != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint64(self.size)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrFile with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrFile with Eq::{not_equal}

///|
pub extend CliprdrFile with Debug::{to_repr}

///|
pub extend CliprdrFile with Default::{default}

///|
pub extend CliprdrFile with @lib.Sized::{size_of}

///|
pub extend CliprdrFile with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrFile with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CliprdrFiles {
  mut files : Array[CliprdrFile]
}

///|
pub impl @lib.Sized for CliprdrFiles with fn size_of(self) {
  let mut size = 0U
  for s in self.files {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for CliprdrFiles with fn default() -> CliprdrFiles {
  CliprdrFiles::{ files: [], }
}

///|
#alias(new, deprecated)
pub fn CliprdrFiles::CliprdrFiles(files : Array[CliprdrFile]) -> CliprdrFiles {
  CliprdrFiles::{ files, }
}

///|
pub impl @lib.Read for CliprdrFiles with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CliprdrFiles raise {
  let msg : CliprdrFiles = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.files.push((reader |> @lib.read_message() : CliprdrFile))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CliprdrFiles with fn write(
  self : CliprdrFiles,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.files {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CliprdrFiles with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CliprdrFiles with Eq::{not_equal}

///|
pub extend CliprdrFiles with Debug::{to_repr}

///|
pub extend CliprdrFiles with Default::{default}

///|
pub extend CliprdrFiles with @lib.Sized::{size_of}

///|
pub extend CliprdrFiles with @lib.Read::{read, read_with_limit}

///|
pub extend CliprdrFiles with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Cliprdr {
  mut union : Cliprdr_Union
}

///|
#derive(Eq, Debug)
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
}

///|
pub impl Default for Cliprdr_Union with fn default() -> Cliprdr_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend Cliprdr_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Cliprdr_Union with Eq::{not_equal}

///|
pub extend Cliprdr_Union with Debug::{to_repr}

///|
pub extend Cliprdr_Union with Default::{default}

///|
pub impl @lib.Sized for Cliprdr with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Ready(v) => size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    FormatList(v) =>
      size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    FormatListResponse(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    FormatDataRequest(v) =>
      size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    FormatDataResponse(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    FileContentsRequest(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    FileContentsResponse(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    TryEmpty(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    Files(v) => size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for Cliprdr with fn default() -> Cliprdr {
  Cliprdr::{ union: Cliprdr_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn Cliprdr::Cliprdr(
  union~ : Cliprdr_Union = Cliprdr_Union::NotSet,
) -> Cliprdr {
  Cliprdr::{ union, }
}

///|
pub impl @lib.Read for Cliprdr with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Cliprdr raise {
  let msg : Cliprdr = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrMonitorReady)
          |> Cliprdr_Union::Ready
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrServerFormatList)
          |> Cliprdr_Union::FormatList
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (
            reader |> @lib.read_message() : CliprdrServerFormatListResponse)
          |> Cliprdr_Union::FormatListResponse
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (
            reader |> @lib.read_message() : CliprdrServerFormatDataRequest)
          |> Cliprdr_Union::FormatDataRequest
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (
            reader |> @lib.read_message() : CliprdrServerFormatDataResponse)
          |> Cliprdr_Union::FormatDataResponse
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrFileContentsRequest)
          |> Cliprdr_Union::FileContentsRequest
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrFileContentsResponse)
          |> Cliprdr_Union::FileContentsResponse
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrTryEmpty)
          |> Cliprdr_Union::TryEmpty
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CliprdrFiles)
          |> Cliprdr_Union::Files
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for Cliprdr with fn write(
  self : Cliprdr,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend Cliprdr with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Cliprdr with Eq::{not_equal}

///|
pub extend Cliprdr with Debug::{to_repr}

///|
pub extend Cliprdr with Default::{default}

///|
pub extend Cliprdr with @lib.Sized::{size_of}

///|
pub extend Cliprdr with @lib.Read::{read, read_with_limit}

///|
pub extend Cliprdr with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Resolution {
  mut width : Int32
  mut height : Int32
}

///|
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

///|
pub impl Default for Resolution with fn default() -> Resolution {
  Resolution::{ width: Default::default(), height: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn Resolution::Resolution(width : Int32, height : Int32) -> Resolution {
  Resolution::{ width, height, }
}

///|
pub impl @lib.Read for Resolution with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Resolution raise {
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

///|
pub impl @lib.Write for Resolution with fn write(
  self : Resolution,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.width != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.height)
  }
}

///|
#deprecated("Use `==` instead")
pub extend Resolution with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Resolution with Eq::{not_equal}

///|
pub extend Resolution with Debug::{to_repr}

///|
pub extend Resolution with Default::{default}

///|
pub extend Resolution with @lib.Sized::{size_of}

///|
pub extend Resolution with @lib.Read::{read, read_with_limit}

///|
pub extend Resolution with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct DisplayResolution {
  mut display : Int32
  mut resolution : Resolution?
}

///|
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

///|
pub impl Default for DisplayResolution with fn default() -> DisplayResolution {
  DisplayResolution::{ display: Default::default(), resolution: None, }
}

///|
#alias(new, deprecated)
pub fn DisplayResolution::DisplayResolution(
  display : Int32,
  resolution? : Resolution,
) -> DisplayResolution {
  DisplayResolution::{ display, resolution, }
}

///|
pub impl @lib.Read for DisplayResolution with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> DisplayResolution raise {
  let msg : DisplayResolution = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.resolution = (reader |> @lib.read_message() : Resolution) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for DisplayResolution with fn write(
  self : DisplayResolution,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.display != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.display)
  }
  if self.resolution is Some(v) {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend DisplayResolution with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend DisplayResolution with Eq::{not_equal}

///|
pub extend DisplayResolution with Debug::{to_repr}

///|
pub extend DisplayResolution with Default::{default}

///|
pub extend DisplayResolution with @lib.Sized::{size_of}

///|
pub extend DisplayResolution with @lib.Read::{read, read_with_limit}

///|
pub extend DisplayResolution with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SupportedResolutions {
  mut resolutions : Array[Resolution]
}

///|
pub impl @lib.Sized for SupportedResolutions with fn size_of(self) {
  let mut size = 0U
  for s in self.resolutions {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(s))
  }
  size
}

///|
pub impl Default for SupportedResolutions with fn default() -> SupportedResolutions {
  SupportedResolutions::{ resolutions: [], }
}

///|
#alias(new, deprecated)
pub fn SupportedResolutions::SupportedResolutions(
  resolutions : Array[Resolution],
) -> SupportedResolutions {
  SupportedResolutions::{ resolutions, }
}

///|
pub impl @lib.Read for SupportedResolutions with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SupportedResolutions raise {
  let msg : SupportedResolutions = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.resolutions.push((reader |> @lib.read_message() : Resolution))
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SupportedResolutions with fn write(
  self : SupportedResolutions,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.resolutions {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SupportedResolutions with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SupportedResolutions with Eq::{not_equal}

///|
pub extend SupportedResolutions with Debug::{to_repr}

///|
pub extend SupportedResolutions with Default::{default}

///|
pub extend SupportedResolutions with @lib.Sized::{size_of}

///|
pub extend SupportedResolutions with @lib.Read::{read, read_with_limit}

///|
pub extend SupportedResolutions with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SwitchDisplay {
  mut display : Int32
  mut x : Int32
  mut y : Int32
  mut width : Int32
  mut height : Int32
  mut cursor_embedded : Bool
  mut resolutions : SupportedResolutions?
  mut original_resolution : Resolution?
}

///|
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

///|
pub impl Default for SwitchDisplay with fn default() -> SwitchDisplay {
  SwitchDisplay::{
    display: Default::default(),
    x: Default::default(),
    y: Default::default(),
    width: Default::default(),
    height: Default::default(),
    cursor_embedded: Default::default(),
    resolutions: None,
    original_resolution: None,
  }
}

///|
#alias(new, deprecated)
pub fn SwitchDisplay::SwitchDisplay(
  display : Int32,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  cursor_embedded : Bool,
  resolutions? : SupportedResolutions,
  original_resolution? : Resolution,
) -> SwitchDisplay {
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

///|
pub impl @lib.Read for SwitchDisplay with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SwitchDisplay raise {
  let msg : SwitchDisplay = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.display = reader |> @lib.read_int32()
      (2, _) => msg.x = (reader |> @lib.read_sint32()).0
      (3, _) => msg.y = (reader |> @lib.read_sint32()).0
      (4, _) => msg.width = reader |> @lib.read_int32()
      (5, _) => msg.height = reader |> @lib.read_int32()
      (6, _) => msg.cursor_embedded = reader |> @lib.read_bool()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.resolutions = (reader |> @lib.read_message() : SupportedResolutions)
          |> Some
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.original_resolution = (reader |> @lib.read_message() : Resolution)
          |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SwitchDisplay with fn write(
  self : SwitchDisplay,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.display != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.display)
  }
  if self.x != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_sint32(self.x)
  }
  if self.y != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_sint32(self.y)
  }
  if self.width != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_int32(self.width)
  }
  if self.height != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_int32(self.height)
  }
  if self.cursor_embedded != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_bool(self.cursor_embedded)
  }
  if self.resolutions is Some(v) {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_message(v)
  }
  if self.original_resolution is Some(v) {
    writer |> @lib.write_varint(66UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SwitchDisplay with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SwitchDisplay with Eq::{not_equal}

///|
pub extend SwitchDisplay with Debug::{to_repr}

///|
pub extend SwitchDisplay with Default::{default}

///|
pub extend SwitchDisplay with @lib.Sized::{size_of}

///|
pub extend SwitchDisplay with @lib.Read::{read, read_with_limit}

///|
pub extend SwitchDisplay with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CaptureDisplays {
  mut add : Array[Int32]
  mut sub : Array[Int32]
  mut set : Array[Int32]
}

///|
pub impl @lib.Sized for CaptureDisplays with fn size_of(self) {
  let mut size = 0U
  if !self.add.is_empty() {
    size += @lib.size_of_length_delimited_field(
      1U,
      self.add.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  if !self.sub.is_empty() {
    size += @lib.size_of_length_delimited_field(
      2U,
      self.sub.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  if !self.set.is_empty() {
    size += @lib.size_of_length_delimited_field(
      3U,
      self.set.iter().map(@lib.size_of).fold(init=0U, UInt32::add),
    )
  }
  size
}

///|
pub impl Default for CaptureDisplays with fn default() -> CaptureDisplays {
  CaptureDisplays::{ add: [], sub: [], set: [], }
}

///|
#alias(new, deprecated)
pub fn CaptureDisplays::CaptureDisplays(
  add : Array[Int32],
  sub : Array[Int32],
  set : Array[Int32],
) -> CaptureDisplays {
  CaptureDisplays::{ add, sub, set, }
}

///|
pub impl @lib.Read for CaptureDisplays with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CaptureDisplays raise {
  let msg : CaptureDisplays = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.add.push_iter(
          (reader |> @lib.read_packed(@lib.read_int32, None)).iter(),
        )
      (1, @lib.WIRE_TYPE_VARINT) => msg.add.push(reader |> @lib.read_int32())
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.sub.push_iter(
          (reader |> @lib.read_packed(@lib.read_int32, None)).iter(),
        )
      (2, @lib.WIRE_TYPE_VARINT) => msg.sub.push(reader |> @lib.read_int32())
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.set.push_iter(
          (reader |> @lib.read_packed(@lib.read_int32, None)).iter(),
        )
      (3, @lib.WIRE_TYPE_VARINT) => msg.set.push(reader |> @lib.read_int32())
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CaptureDisplays with fn write(
  self : CaptureDisplays,
  writer : &@lib.Writer,
) -> Unit raise {
  if !self.add.is_empty() {
    writer |> @lib.write_varint(10UL)
    let size = self.add.iter().map(@lib.size_of).fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.add {
      writer |> @lib.write_int32(item)
    }
  }
  if !self.sub.is_empty() {
    writer |> @lib.write_varint(18UL)
    let size = self.sub.iter().map(@lib.size_of).fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.sub {
      writer |> @lib.write_int32(item)
    }
  }
  if !self.set.is_empty() {
    writer |> @lib.write_varint(26UL)
    let size = self.set.iter().map(@lib.size_of).fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.set {
      writer |> @lib.write_int32(item)
    }
  }
}

///|
#deprecated("Use `==` instead")
pub extend CaptureDisplays with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CaptureDisplays with Eq::{not_equal}

///|
pub extend CaptureDisplays with Debug::{to_repr}

///|
pub extend CaptureDisplays with Default::{default}

///|
pub extend CaptureDisplays with @lib.Sized::{size_of}

///|
pub extend CaptureDisplays with @lib.Read::{read, read_with_limit}

///|
pub extend CaptureDisplays with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ToggleVirtualDisplay {
  mut display : Int32
  mut on : Bool
}

///|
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

///|
pub impl Default for ToggleVirtualDisplay with fn default() -> ToggleVirtualDisplay {
  ToggleVirtualDisplay::{ display: Default::default(), on: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ToggleVirtualDisplay::ToggleVirtualDisplay(
  display : Int32,
  on : Bool,
) -> ToggleVirtualDisplay {
  ToggleVirtualDisplay::{ display, on, }
}

///|
pub impl @lib.Read for ToggleVirtualDisplay with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ToggleVirtualDisplay raise {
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

///|
pub impl @lib.Write for ToggleVirtualDisplay with fn write(
  self : ToggleVirtualDisplay,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.display != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.display)
  }
  if self.on != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.on)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ToggleVirtualDisplay with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ToggleVirtualDisplay with Eq::{not_equal}

///|
pub extend ToggleVirtualDisplay with Debug::{to_repr}

///|
pub extend ToggleVirtualDisplay with Default::{default}

///|
pub extend ToggleVirtualDisplay with @lib.Sized::{size_of}

///|
pub extend ToggleVirtualDisplay with @lib.Read::{read, read_with_limit}

///|
pub extend ToggleVirtualDisplay with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TogglePrivacyMode {
  mut impl_key : String
  mut on : Bool
}

///|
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

///|
pub impl Default for TogglePrivacyMode with fn default() -> TogglePrivacyMode {
  TogglePrivacyMode::{ impl_key: Default::default(), on: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn TogglePrivacyMode::TogglePrivacyMode(
  impl_key : String,
  on : Bool,
) -> TogglePrivacyMode {
  TogglePrivacyMode::{ impl_key, on, }
}

///|
pub impl @lib.Read for TogglePrivacyMode with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TogglePrivacyMode raise {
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

///|
pub impl @lib.Write for TogglePrivacyMode with fn write(
  self : TogglePrivacyMode,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.impl_key != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.impl_key)
  }
  if self.on != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.on)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TogglePrivacyMode with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TogglePrivacyMode with Eq::{not_equal}

///|
pub extend TogglePrivacyMode with Debug::{to_repr}

///|
pub extend TogglePrivacyMode with Default::{default}

///|
pub extend TogglePrivacyMode with @lib.Sized::{size_of}

///|
pub extend TogglePrivacyMode with @lib.Read::{read, read_with_limit}

///|
pub extend TogglePrivacyMode with @lib.Write::{write}

///|
#derive(Eq, Debug)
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
}

///|
pub fn PermissionInfo_Permission::to_enum(
  self : PermissionInfo_Permission,
) -> @lib.Enum {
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

///|
pub fn PermissionInfo_Permission::from_enum(
  i : @lib.Enum,
) -> PermissionInfo_Permission {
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

///|
pub impl Default for PermissionInfo_Permission with fn default() -> PermissionInfo_Permission {
  PermissionInfo_Permission::Keyboard
}

///|
pub impl @lib.Sized for PermissionInfo_Permission with fn size_of(
  self : PermissionInfo_Permission,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend PermissionInfo_Permission with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PermissionInfo_Permission with Eq::{not_equal}

///|
pub extend PermissionInfo_Permission with Debug::{to_repr}

///|
pub extend PermissionInfo_Permission with Default::{default}

///|
pub extend PermissionInfo_Permission with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct PermissionInfo {
  mut permission : PermissionInfo_Permission
  mut enabled : Bool
}

///|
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

///|
pub impl Default for PermissionInfo with fn default() -> PermissionInfo {
  PermissionInfo::{
    permission: Default::default(),
    enabled: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PermissionInfo::PermissionInfo(
  permission : PermissionInfo_Permission,
  enabled : Bool,
) -> PermissionInfo {
  PermissionInfo::{ permission, enabled, }
}

///|
pub impl @lib.Read for PermissionInfo with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PermissionInfo raise {
  let msg : PermissionInfo = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) =>
        msg.permission = reader
          |> @lib.read_enum()
          |> PermissionInfo_Permission::from_enum
      (2, _) => msg.enabled = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PermissionInfo with fn write(
  self : PermissionInfo,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.permission != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_enum(self.permission.to_enum())
  }
  if self.enabled != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.enabled)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PermissionInfo with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PermissionInfo with Eq::{not_equal}

///|
pub extend PermissionInfo with Debug::{to_repr}

///|
pub extend PermissionInfo with Default::{default}

///|
pub extend PermissionInfo with @lib.Sized::{size_of}

///|
pub extend PermissionInfo with @lib.Read::{read, read_with_limit}

///|
pub extend PermissionInfo with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum SupportedDecoding_PreferCodec {
  Auto
  VP9
  H264
  H265
  VP8
  AV1
  Unknown(@lib.Enum)
}

///|
pub fn SupportedDecoding_PreferCodec::to_enum(
  self : SupportedDecoding_PreferCodec,
) -> @lib.Enum {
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

///|
pub fn SupportedDecoding_PreferCodec::from_enum(
  i : @lib.Enum,
) -> SupportedDecoding_PreferCodec {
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

///|
pub impl Default for SupportedDecoding_PreferCodec with fn default() -> SupportedDecoding_PreferCodec {
  SupportedDecoding_PreferCodec::Auto
}

///|
pub impl @lib.Sized for SupportedDecoding_PreferCodec with fn size_of(
  self : SupportedDecoding_PreferCodec,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend SupportedDecoding_PreferCodec with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SupportedDecoding_PreferCodec with Eq::{not_equal}

///|
pub extend SupportedDecoding_PreferCodec with Debug::{to_repr}

///|
pub extend SupportedDecoding_PreferCodec with Default::{default}

///|
pub extend SupportedDecoding_PreferCodec with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct SupportedDecoding {
  mut ability_vp9 : Int32
  mut ability_h264 : Int32
  mut ability_h265 : Int32
  mut prefer : SupportedDecoding_PreferCodec
  mut ability_vp8 : Int32
  mut ability_av1 : Int32
  mut i444 : CodecAbility?
  mut prefer_chroma : Chroma
}

///|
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

///|
pub impl Default for SupportedDecoding with fn default() -> SupportedDecoding {
  SupportedDecoding::{
    ability_vp9: Default::default(),
    ability_h264: Default::default(),
    ability_h265: Default::default(),
    prefer: Default::default(),
    ability_vp8: Default::default(),
    ability_av1: Default::default(),
    i444: None,
    prefer_chroma: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn SupportedDecoding::SupportedDecoding(
  ability_vp9 : Int32,
  ability_h264 : Int32,
  ability_h265 : Int32,
  prefer : SupportedDecoding_PreferCodec,
  ability_vp8 : Int32,
  ability_av1 : Int32,
  i444? : CodecAbility,
  prefer_chroma : Chroma,
) -> SupportedDecoding {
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

///|
pub impl @lib.Read for SupportedDecoding with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SupportedDecoding raise {
  let msg : SupportedDecoding = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.ability_vp9 = reader |> @lib.read_int32()
      (2, _) => msg.ability_h264 = reader |> @lib.read_int32()
      (3, _) => msg.ability_h265 = reader |> @lib.read_int32()
      (4, _) =>
        msg.prefer = reader
          |> @lib.read_enum()
          |> SupportedDecoding_PreferCodec::from_enum
      (5, _) => msg.ability_vp8 = reader |> @lib.read_int32()
      (6, _) => msg.ability_av1 = reader |> @lib.read_int32()
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.i444 = (reader |> @lib.read_message() : CodecAbility) |> Some
      (8, _) =>
        msg.prefer_chroma = reader |> @lib.read_enum() |> Chroma::from_enum
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SupportedDecoding with fn write(
  self : SupportedDecoding,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.ability_vp9 != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.ability_vp9)
  }
  if self.ability_h264 != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.ability_h264)
  }
  if self.ability_h265 != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.ability_h265)
  }
  if self.prefer != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_enum(self.prefer.to_enum())
  }
  if self.ability_vp8 != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_int32(self.ability_vp8)
  }
  if self.ability_av1 != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_int32(self.ability_av1)
  }
  if self.i444 is Some(v) {
    writer |> @lib.write_varint(58UL)
    writer |> @lib.write_message(v)
  }
  if self.prefer_chroma != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_enum(self.prefer_chroma.to_enum())
  }
}

///|
#deprecated("Use `==` instead")
pub extend SupportedDecoding with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SupportedDecoding with Eq::{not_equal}

///|
pub extend SupportedDecoding with Debug::{to_repr}

///|
pub extend SupportedDecoding with Default::{default}

///|
pub extend SupportedDecoding with @lib.Sized::{size_of}

///|
pub extend SupportedDecoding with @lib.Read::{read, read_with_limit}

///|
pub extend SupportedDecoding with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum OptionMessage_BoolOption {
  NotSet
  No
  Yes
  Unknown(@lib.Enum)
}

///|
pub fn OptionMessage_BoolOption::to_enum(
  self : OptionMessage_BoolOption,
) -> @lib.Enum {
  match self {
    OptionMessage_BoolOption::NotSet => 0
    OptionMessage_BoolOption::No => 1
    OptionMessage_BoolOption::Yes => 2
    OptionMessage_BoolOption::Unknown(value) => value
  }
}

///|
pub fn OptionMessage_BoolOption::from_enum(
  i : @lib.Enum,
) -> OptionMessage_BoolOption {
  match i.0 {
    0 => OptionMessage_BoolOption::NotSet
    1 => OptionMessage_BoolOption::No
    2 => OptionMessage_BoolOption::Yes
    _ => OptionMessage_BoolOption::Unknown(i)
  }
}

///|
pub impl Default for OptionMessage_BoolOption with fn default() -> OptionMessage_BoolOption {
  OptionMessage_BoolOption::NotSet
}

///|
pub impl @lib.Sized for OptionMessage_BoolOption with fn size_of(
  self : OptionMessage_BoolOption,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend OptionMessage_BoolOption with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OptionMessage_BoolOption with Eq::{not_equal}

///|
pub extend OptionMessage_BoolOption with Debug::{to_repr}

///|
pub extend OptionMessage_BoolOption with Default::{default}

///|
pub extend OptionMessage_BoolOption with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct OptionMessage {
  mut image_quality : ImageQuality
  mut lock_after_session_end : OptionMessage_BoolOption
  mut show_remote_cursor : OptionMessage_BoolOption
  mut privacy_mode : OptionMessage_BoolOption
  mut block_input : OptionMessage_BoolOption
  mut custom_image_quality : Int32
  mut disable_audio : OptionMessage_BoolOption
  mut disable_clipboard : OptionMessage_BoolOption
  mut enable_file_transfer : OptionMessage_BoolOption
  mut supported_decoding : SupportedDecoding?
  mut custom_fps : Int32
  mut disable_keyboard : OptionMessage_BoolOption
  mut follow_remote_cursor : OptionMessage_BoolOption
  mut follow_remote_window : OptionMessage_BoolOption
  mut disable_camera : OptionMessage_BoolOption
  mut terminal_persistent : OptionMessage_BoolOption
  mut show_my_cursor : OptionMessage_BoolOption
}

///|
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

///|
pub impl Default for OptionMessage with fn default() -> OptionMessage {
  OptionMessage::{
    image_quality: Default::default(),
    lock_after_session_end: Default::default(),
    show_remote_cursor: Default::default(),
    privacy_mode: Default::default(),
    block_input: Default::default(),
    custom_image_quality: Default::default(),
    disable_audio: Default::default(),
    disable_clipboard: Default::default(),
    enable_file_transfer: Default::default(),
    supported_decoding: None,
    custom_fps: Default::default(),
    disable_keyboard: Default::default(),
    follow_remote_cursor: Default::default(),
    follow_remote_window: Default::default(),
    disable_camera: Default::default(),
    terminal_persistent: Default::default(),
    show_my_cursor: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn OptionMessage::OptionMessage(
  image_quality : ImageQuality,
  lock_after_session_end : OptionMessage_BoolOption,
  show_remote_cursor : OptionMessage_BoolOption,
  privacy_mode : OptionMessage_BoolOption,
  block_input : OptionMessage_BoolOption,
  custom_image_quality : Int32,
  disable_audio : OptionMessage_BoolOption,
  disable_clipboard : OptionMessage_BoolOption,
  enable_file_transfer : OptionMessage_BoolOption,
  supported_decoding? : SupportedDecoding,
  custom_fps : Int32,
  disable_keyboard : OptionMessage_BoolOption,
  follow_remote_cursor : OptionMessage_BoolOption,
  follow_remote_window : OptionMessage_BoolOption,
  disable_camera : OptionMessage_BoolOption,
  terminal_persistent : OptionMessage_BoolOption,
  show_my_cursor : OptionMessage_BoolOption,
) -> OptionMessage {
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

///|
pub impl @lib.Read for OptionMessage with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> OptionMessage raise {
  let msg : OptionMessage = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) =>
        msg.image_quality = reader
          |> @lib.read_enum()
          |> ImageQuality::from_enum
      (2, _) =>
        msg.lock_after_session_end = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (3, _) =>
        msg.show_remote_cursor = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (4, _) =>
        msg.privacy_mode = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (5, _) =>
        msg.block_input = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (6, _) => msg.custom_image_quality = reader |> @lib.read_int32()
      (7, _) =>
        msg.disable_audio = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (8, _) =>
        msg.disable_clipboard = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (9, _) =>
        msg.enable_file_transfer = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.supported_decoding = (
            reader |> @lib.read_message() : SupportedDecoding)
          |> Some
      (11, _) => msg.custom_fps = reader |> @lib.read_int32()
      (12, _) =>
        msg.disable_keyboard = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (15, _) =>
        msg.follow_remote_cursor = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (16, _) =>
        msg.follow_remote_window = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (17, _) =>
        msg.disable_camera = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (18, _) =>
        msg.terminal_persistent = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      (19, _) =>
        msg.show_my_cursor = reader
          |> @lib.read_enum()
          |> OptionMessage_BoolOption::from_enum
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for OptionMessage with fn write(
  self : OptionMessage,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.image_quality != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_enum(self.image_quality.to_enum())
  }
  if self.lock_after_session_end != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_enum(self.lock_after_session_end.to_enum())
  }
  if self.show_remote_cursor != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_enum(self.show_remote_cursor.to_enum())
  }
  if self.privacy_mode != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_enum(self.privacy_mode.to_enum())
  }
  if self.block_input != Default::default() {
    writer |> @lib.write_varint(40UL)
    writer |> @lib.write_enum(self.block_input.to_enum())
  }
  if self.custom_image_quality != Default::default() {
    writer |> @lib.write_varint(48UL)
    writer |> @lib.write_int32(self.custom_image_quality)
  }
  if self.disable_audio != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_enum(self.disable_audio.to_enum())
  }
  if self.disable_clipboard != Default::default() {
    writer |> @lib.write_varint(64UL)
    writer |> @lib.write_enum(self.disable_clipboard.to_enum())
  }
  if self.enable_file_transfer != Default::default() {
    writer |> @lib.write_varint(72UL)
    writer |> @lib.write_enum(self.enable_file_transfer.to_enum())
  }
  if self.supported_decoding is Some(v) {
    writer |> @lib.write_varint(82UL)
    writer |> @lib.write_message(v)
  }
  if self.custom_fps != Default::default() {
    writer |> @lib.write_varint(88UL)
    writer |> @lib.write_int32(self.custom_fps)
  }
  if self.disable_keyboard != Default::default() {
    writer |> @lib.write_varint(96UL)
    writer |> @lib.write_enum(self.disable_keyboard.to_enum())
  }
  if self.follow_remote_cursor != Default::default() {
    writer |> @lib.write_varint(120UL)
    writer |> @lib.write_enum(self.follow_remote_cursor.to_enum())
  }
  if self.follow_remote_window != Default::default() {
    writer |> @lib.write_varint(128UL)
    writer |> @lib.write_enum(self.follow_remote_window.to_enum())
  }
  if self.disable_camera != Default::default() {
    writer |> @lib.write_varint(136UL)
    writer |> @lib.write_enum(self.disable_camera.to_enum())
  }
  if self.terminal_persistent != Default::default() {
    writer |> @lib.write_varint(144UL)
    writer |> @lib.write_enum(self.terminal_persistent.to_enum())
  }
  if self.show_my_cursor != Default::default() {
    writer |> @lib.write_varint(152UL)
    writer |> @lib.write_enum(self.show_my_cursor.to_enum())
  }
}

///|
#deprecated("Use `==` instead")
pub extend OptionMessage with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OptionMessage with Eq::{not_equal}

///|
pub extend OptionMessage with Debug::{to_repr}

///|
pub extend OptionMessage with Default::{default}

///|
pub extend OptionMessage with @lib.Sized::{size_of}

///|
pub extend OptionMessage with @lib.Read::{read, read_with_limit}

///|
pub extend OptionMessage with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TestDelay {
  mut time : Int64
  mut from_client : Bool
  mut last_delay : UInt32
  mut target_bitrate : UInt32
}

///|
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

///|
pub impl Default for TestDelay with fn default() -> TestDelay {
  TestDelay::{
    time: Default::default(),
    from_client: Default::default(),
    last_delay: Default::default(),
    target_bitrate: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn TestDelay::TestDelay(
  time : Int64,
  from_client : Bool,
  last_delay : UInt32,
  target_bitrate : UInt32,
) -> TestDelay {
  TestDelay::{ time, from_client, last_delay, target_bitrate, }
}

///|
pub impl @lib.Read for TestDelay with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TestDelay raise {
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

///|
pub impl @lib.Write for TestDelay with fn write(
  self : TestDelay,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.time != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int64(self.time)
  }
  if self.from_client != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.from_client)
  }
  if self.last_delay != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_uint32(self.last_delay)
  }
  if self.target_bitrate != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint32(self.target_bitrate)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TestDelay with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TestDelay with Eq::{not_equal}

///|
pub extend TestDelay with Debug::{to_repr}

///|
pub extend TestDelay with Default::{default}

///|
pub extend TestDelay with @lib.Sized::{size_of}

///|
pub extend TestDelay with @lib.Read::{read, read_with_limit}

///|
pub extend TestDelay with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PublicKey {
  mut asymmetric_value : Bytes
  mut symmetric_value : Bytes
  mut kx_version : UInt32
}

///|
pub impl @lib.Sized for PublicKey with fn size_of(self) {
  let mut size = 0U
  if self.asymmetric_value != Default::default() {
    size += @lib.size_of_length_delimited_field(
      1U,
      @lib.size_of(self.asymmetric_value),
    )
  }
  if self.symmetric_value != Default::default() {
    size += @lib.size_of_length_delimited_field(
      2U,
      @lib.size_of(self.symmetric_value),
    )
  }
  if self.kx_version != Default::default() {
    size += @lib.size_of_field(3U, @lib.size_of(self.kx_version))
  }
  size
}

///|
pub impl Default for PublicKey with fn default() -> PublicKey {
  PublicKey::{
    asymmetric_value: Default::default(),
    symmetric_value: Default::default(),
    kx_version: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PublicKey::PublicKey(
  asymmetric_value : Bytes,
  symmetric_value : Bytes,
  kx_version : UInt32,
) -> PublicKey {
  PublicKey::{ asymmetric_value, symmetric_value, kx_version, }
}

///|
pub impl @lib.Read for PublicKey with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PublicKey raise {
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

///|
pub impl @lib.Write for PublicKey with fn write(
  self : PublicKey,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.asymmetric_value != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.asymmetric_value)
  }
  if self.symmetric_value != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.symmetric_value)
  }
  if self.kx_version != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_uint32(self.kx_version)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PublicKey with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PublicKey with Eq::{not_equal}

///|
pub extend PublicKey with Debug::{to_repr}

///|
pub extend PublicKey with Default::{default}

///|
pub extend PublicKey with @lib.Sized::{size_of}

///|
pub extend PublicKey with @lib.Read::{read, read_with_limit}

///|
pub extend PublicKey with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SignedId {
  mut id : Bytes
}

///|
pub impl @lib.Sized for SignedId with fn size_of(self) {
  let mut size = 0U
  if self.id != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.id))
  }
  size
}

///|
pub impl Default for SignedId with fn default() -> SignedId {
  SignedId::{ id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn SignedId::SignedId(id : Bytes) -> SignedId {
  SignedId::{ id, }
}

///|
pub impl @lib.Read for SignedId with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SignedId raise {
  let msg : SignedId = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.id = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SignedId with fn write(
  self : SignedId,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SignedId with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SignedId with Eq::{not_equal}

///|
pub extend SignedId with Debug::{to_repr}

///|
pub extend SignedId with Default::{default}

///|
pub extend SignedId with @lib.Sized::{size_of}

///|
pub extend SignedId with @lib.Read::{read, read_with_limit}

///|
pub extend SignedId with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct AudioFormat {
  mut sample_rate : UInt32
  mut channels : UInt32
}

///|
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

///|
pub impl Default for AudioFormat with fn default() -> AudioFormat {
  AudioFormat::{
    sample_rate: Default::default(),
    channels: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn AudioFormat::AudioFormat(
  sample_rate : UInt32,
  channels : UInt32,
) -> AudioFormat {
  AudioFormat::{ sample_rate, channels, }
}

///|
pub impl @lib.Read for AudioFormat with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> AudioFormat raise {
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

///|
pub impl @lib.Write for AudioFormat with fn write(
  self : AudioFormat,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.sample_rate != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_uint32(self.sample_rate)
  }
  if self.channels != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.channels)
  }
}

///|
#deprecated("Use `==` instead")
pub extend AudioFormat with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend AudioFormat with Eq::{not_equal}

///|
pub extend AudioFormat with Debug::{to_repr}

///|
pub extend AudioFormat with Default::{default}

///|
pub extend AudioFormat with @lib.Sized::{size_of}

///|
pub extend AudioFormat with @lib.Read::{read, read_with_limit}

///|
pub extend AudioFormat with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct AudioFrame {
  mut data : Bytes
}

///|
pub impl @lib.Sized for AudioFrame with fn size_of(self) {
  let mut size = 0U
  if self.data != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.data))
  }
  size
}

///|
pub impl Default for AudioFrame with fn default() -> AudioFrame {
  AudioFrame::{ data: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn AudioFrame::AudioFrame(data : Bytes) -> AudioFrame {
  AudioFrame::{ data, }
}

///|
pub impl @lib.Read for AudioFrame with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> AudioFrame raise {
  let msg : AudioFrame = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.data = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for AudioFrame with fn write(
  self : AudioFrame,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.data != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.data)
  }
}

///|
#deprecated("Use `==` instead")
pub extend AudioFrame with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend AudioFrame with Eq::{not_equal}

///|
pub extend AudioFrame with Debug::{to_repr}

///|
pub extend AudioFrame with Default::{default}

///|
pub extend AudioFrame with @lib.Sized::{size_of}

///|
pub extend AudioFrame with @lib.Read::{read, read_with_limit}

///|
pub extend AudioFrame with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct MessageBox {
  mut msgtype : String
  mut title : String
  mut text : String
  mut link : String
}

///|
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

///|
pub impl Default for MessageBox with fn default() -> MessageBox {
  MessageBox::{
    msgtype: Default::default(),
    title: Default::default(),
    text: Default::default(),
    link: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn MessageBox::MessageBox(
  msgtype : String,
  title : String,
  text : String,
  link : String,
) -> MessageBox {
  MessageBox::{ msgtype, title, text, link, }
}

///|
pub impl @lib.Read for MessageBox with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> MessageBox raise {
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

///|
pub impl @lib.Write for MessageBox with fn write(
  self : MessageBox,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.msgtype != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.msgtype)
  }
  if self.title != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.title)
  }
  if self.text != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.text)
  }
  if self.link != Default::default() {
    writer |> @lib.write_varint(34UL)
    writer |> @lib.write_string(self.link)
  }
}

///|
#deprecated("Use `==` instead")
pub extend MessageBox with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend MessageBox with Eq::{not_equal}

///|
pub extend MessageBox with Debug::{to_repr}

///|
pub extend MessageBox with Default::{default}

///|
pub extend MessageBox with @lib.Sized::{size_of}

///|
pub extend MessageBox with @lib.Read::{read, read_with_limit}

///|
pub extend MessageBox with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) enum BackNotification_BlockInputState {
  BlkStateUnknown
  BlkOnSucceeded
  BlkOnFailed
  BlkOffSucceeded
  BlkOffFailed
  Unknown(@lib.Enum)
}

///|
pub fn BackNotification_BlockInputState::to_enum(
  self : BackNotification_BlockInputState,
) -> @lib.Enum {
  match self {
    BackNotification_BlockInputState::BlkStateUnknown => 0
    BackNotification_BlockInputState::BlkOnSucceeded => 2
    BackNotification_BlockInputState::BlkOnFailed => 3
    BackNotification_BlockInputState::BlkOffSucceeded => 4
    BackNotification_BlockInputState::BlkOffFailed => 5
    BackNotification_BlockInputState::Unknown(value) => value
  }
}

///|
pub fn BackNotification_BlockInputState::from_enum(
  i : @lib.Enum,
) -> BackNotification_BlockInputState {
  match i.0 {
    0 => BackNotification_BlockInputState::BlkStateUnknown
    2 => BackNotification_BlockInputState::BlkOnSucceeded
    3 => BackNotification_BlockInputState::BlkOnFailed
    4 => BackNotification_BlockInputState::BlkOffSucceeded
    5 => BackNotification_BlockInputState::BlkOffFailed
    _ => BackNotification_BlockInputState::Unknown(i)
  }
}

///|
pub impl Default for BackNotification_BlockInputState with fn default() -> BackNotification_BlockInputState {
  BackNotification_BlockInputState::BlkStateUnknown
}

///|
pub impl @lib.Sized for BackNotification_BlockInputState with fn size_of(
  self : BackNotification_BlockInputState,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend BackNotification_BlockInputState with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend BackNotification_BlockInputState with Eq::{not_equal}

///|
pub extend BackNotification_BlockInputState with Debug::{to_repr}

///|
pub extend BackNotification_BlockInputState with Default::{default}

///|
pub extend BackNotification_BlockInputState with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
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
}

///|
pub fn BackNotification_PrivacyModeState::to_enum(
  self : BackNotification_PrivacyModeState,
) -> @lib.Enum {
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

///|
pub fn BackNotification_PrivacyModeState::from_enum(
  i : @lib.Enum,
) -> BackNotification_PrivacyModeState {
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

///|
pub impl Default for BackNotification_PrivacyModeState with fn default() -> BackNotification_PrivacyModeState {
  BackNotification_PrivacyModeState::PrvStateUnknown
}

///|
pub impl @lib.Sized for BackNotification_PrivacyModeState with fn size_of(
  self : BackNotification_PrivacyModeState,
) {
  @lib.Sized::size_of(self.to_enum())
}

///|
#deprecated("Use `==` instead")
pub extend BackNotification_PrivacyModeState with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend BackNotification_PrivacyModeState with Eq::{not_equal}

///|
pub extend BackNotification_PrivacyModeState with Debug::{to_repr}

///|
pub extend BackNotification_PrivacyModeState with Default::{default}

///|
pub extend BackNotification_PrivacyModeState with @lib.Sized::{size_of}

///|
#derive(Eq, Debug)
pub(all) struct BackNotification {
  mut details : String
  mut impl_key : String
  mut union : BackNotification_Union
}

///|
#derive(Eq, Debug)
pub(all) enum BackNotification_Union {
  PrivacyModeState(BackNotification_PrivacyModeState)
  BlockInputState(BackNotification_BlockInputState)
  NotSet
}

///|
pub impl Default for BackNotification_Union with fn default() -> BackNotification_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend BackNotification_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend BackNotification_Union with Eq::{not_equal}

///|
pub extend BackNotification_Union with Debug::{to_repr}

///|
pub extend BackNotification_Union with Default::{default}

///|
pub impl @lib.Sized for BackNotification with fn size_of(self) {
  let mut size = 0U
  if self.details != Default::default() {
    size += @lib.size_of_length_delimited_field(3U, @lib.size_of(self.details))
  }
  if self.impl_key != Default::default() {
    size += @lib.size_of_length_delimited_field(4U, @lib.size_of(self.impl_key))
  }
  match self.union {
    PrivacyModeState(v) => size += @lib.size_of_field(1U, @lib.size_of(v))
    BlockInputState(v) => size += @lib.size_of_field(2U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for BackNotification with fn default() -> BackNotification {
  BackNotification::{
    details: Default::default(),
    impl_key: Default::default(),
    union: BackNotification_Union::NotSet,
  }
}

///|
#alias(new, deprecated)
pub fn BackNotification::BackNotification(
  details : String,
  impl_key : String,
  union~ : BackNotification_Union = BackNotification_Union::NotSet,
) -> BackNotification {
  BackNotification::{ details, impl_key, union, }
}

///|
pub impl @lib.Read for BackNotification with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> BackNotification raise {
  let msg : BackNotification = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, _) => msg.details = reader |> @lib.read_string()
      (4, _) => msg.impl_key = reader |> @lib.read_string()
      (1, _) =>
        msg.union = reader
          |> @lib.read_enum()
          |> BackNotification_PrivacyModeState::from_enum
          |> BackNotification_Union::PrivacyModeState
      (2, _) =>
        msg.union = reader
          |> @lib.read_enum()
          |> BackNotification_BlockInputState::from_enum
          |> BackNotification_Union::BlockInputState
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for BackNotification with fn write(
  self : BackNotification,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.details != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.details)
  }
  if self.impl_key != Default::default() {
    writer |> @lib.write_varint(34UL)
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

///|
#deprecated("Use `==` instead")
pub extend BackNotification with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend BackNotification with Eq::{not_equal}

///|
pub extend BackNotification with Debug::{to_repr}

///|
pub extend BackNotification with Default::{default}

///|
pub extend BackNotification with @lib.Sized::{size_of}

///|
pub extend BackNotification with @lib.Read::{read, read_with_limit}

///|
pub extend BackNotification with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ElevationRequestWithLogon {
  mut username : String
  mut password : String
}

///|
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

///|
pub impl Default for ElevationRequestWithLogon with fn default() -> ElevationRequestWithLogon {
  ElevationRequestWithLogon::{
    username: Default::default(),
    password: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn ElevationRequestWithLogon::ElevationRequestWithLogon(
  username : String,
  password : String,
) -> ElevationRequestWithLogon {
  ElevationRequestWithLogon::{ username, password, }
}

///|
pub impl @lib.Read for ElevationRequestWithLogon with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ElevationRequestWithLogon raise {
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

///|
pub impl @lib.Write for ElevationRequestWithLogon with fn write(
  self : ElevationRequestWithLogon,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.username != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.username)
  }
  if self.password != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.password)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ElevationRequestWithLogon with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ElevationRequestWithLogon with Eq::{not_equal}

///|
pub extend ElevationRequestWithLogon with Debug::{to_repr}

///|
pub extend ElevationRequestWithLogon with Default::{default}

///|
pub extend ElevationRequestWithLogon with @lib.Sized::{size_of}

///|
pub extend ElevationRequestWithLogon with @lib.Read::{read, read_with_limit}

///|
pub extend ElevationRequestWithLogon with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ElevationRequest {
  mut union : ElevationRequest_Union
}

///|
#derive(Eq, Debug)
pub(all) enum ElevationRequest_Union {
  Direct(Bool)
  Logon(ElevationRequestWithLogon)
  NotSet
}

///|
pub impl Default for ElevationRequest_Union with fn default() -> ElevationRequest_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend ElevationRequest_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ElevationRequest_Union with Eq::{not_equal}

///|
pub extend ElevationRequest_Union with Debug::{to_repr}

///|
pub extend ElevationRequest_Union with Default::{default}

///|
pub impl @lib.Sized for ElevationRequest with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Direct(v) => size += @lib.size_of_field(1U, @lib.size_of(v))
    Logon(v) => size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for ElevationRequest with fn default() -> ElevationRequest {
  ElevationRequest::{ union: ElevationRequest_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn ElevationRequest::ElevationRequest(
  union~ : ElevationRequest_Union = ElevationRequest_Union::NotSet,
) -> ElevationRequest {
  ElevationRequest::{ union, }
}

///|
pub impl @lib.Read for ElevationRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ElevationRequest raise {
  let msg : ElevationRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) =>
        msg.union = reader |> @lib.read_bool() |> ElevationRequest_Union::Direct
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ElevationRequestWithLogon)
          |> ElevationRequest_Union::Logon
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for ElevationRequest with fn write(
  self : ElevationRequest,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend ElevationRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ElevationRequest with Eq::{not_equal}

///|
pub extend ElevationRequest with Debug::{to_repr}

///|
pub extend ElevationRequest with Default::{default}

///|
pub extend ElevationRequest with @lib.Sized::{size_of}

///|
pub extend ElevationRequest with @lib.Read::{read, read_with_limit}

///|
pub extend ElevationRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SwitchSidesRequest {
  mut uuid : Bytes
}

///|
pub impl @lib.Sized for SwitchSidesRequest with fn size_of(self) {
  let mut size = 0U
  if self.uuid != Default::default() {
    size += @lib.size_of_length_delimited_field(1U, @lib.size_of(self.uuid))
  }
  size
}

///|
pub impl Default for SwitchSidesRequest with fn default() -> SwitchSidesRequest {
  SwitchSidesRequest::{ uuid: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn SwitchSidesRequest::SwitchSidesRequest(
  uuid : Bytes,
) -> SwitchSidesRequest {
  SwitchSidesRequest::{ uuid, }
}

///|
pub impl @lib.Read for SwitchSidesRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SwitchSidesRequest raise {
  let msg : SwitchSidesRequest = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.uuid = reader |> @lib.read_bytes()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SwitchSidesRequest with fn write(
  self : SwitchSidesRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.uuid != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.uuid)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SwitchSidesRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SwitchSidesRequest with Eq::{not_equal}

///|
pub extend SwitchSidesRequest with Debug::{to_repr}

///|
pub extend SwitchSidesRequest with Default::{default}

///|
pub extend SwitchSidesRequest with @lib.Sized::{size_of}

///|
pub extend SwitchSidesRequest with @lib.Read::{read, read_with_limit}

///|
pub extend SwitchSidesRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SwitchSidesResponse {
  mut uuid : Bytes
  mut lr : LoginRequest?
}

///|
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

///|
pub impl Default for SwitchSidesResponse with fn default() -> SwitchSidesResponse {
  SwitchSidesResponse::{ uuid: Default::default(), lr: None, }
}

///|
#alias(new, deprecated)
pub fn SwitchSidesResponse::SwitchSidesResponse(
  uuid : Bytes,
  lr? : LoginRequest,
) -> SwitchSidesResponse {
  SwitchSidesResponse::{ uuid, lr, }
}

///|
pub impl @lib.Read for SwitchSidesResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> SwitchSidesResponse raise {
  let msg : SwitchSidesResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.uuid = reader |> @lib.read_bytes()
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.lr = (reader |> @lib.read_message() : LoginRequest) |> Some
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for SwitchSidesResponse with fn write(
  self : SwitchSidesResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.uuid != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_bytes(self.uuid)
  }
  if self.lr is Some(v) {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_message(v)
  }
}

///|
#deprecated("Use `==` instead")
pub extend SwitchSidesResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SwitchSidesResponse with Eq::{not_equal}

///|
pub extend SwitchSidesResponse with Debug::{to_repr}

///|
pub extend SwitchSidesResponse with Default::{default}

///|
pub extend SwitchSidesResponse with @lib.Sized::{size_of}

///|
pub extend SwitchSidesResponse with @lib.Read::{read, read_with_limit}

///|
pub extend SwitchSidesResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct SwitchBack {}

///|
pub impl @lib.Sized for SwitchBack with fn size_of(_) {
  0
}

///|
pub impl Default for SwitchBack with fn default() -> SwitchBack {
  SwitchBack::{ }
}

///|
#alias(new, deprecated)
pub fn SwitchBack::SwitchBack() -> SwitchBack {
  SwitchBack::{ }
}

///|
pub impl @lib.Read for SwitchBack with fn read_with_limit(_) -> SwitchBack noraise {
  Default::default()
}

///|
pub impl @lib.Write for SwitchBack with fn write(_, _) -> Unit noraise {

}

///|
#deprecated("Use `==` instead")
pub extend SwitchBack with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend SwitchBack with Eq::{not_equal}

///|
pub extend SwitchBack with Debug::{to_repr}

///|
pub extend SwitchBack with Default::{default}

///|
pub extend SwitchBack with @lib.Sized::{size_of}

///|
pub extend SwitchBack with @lib.Read::{read, read_with_limit}

///|
pub extend SwitchBack with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PluginRequest {
  mut id : String
  mut content : Bytes
}

///|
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

///|
pub impl Default for PluginRequest with fn default() -> PluginRequest {
  PluginRequest::{ id: Default::default(), content: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn PluginRequest::PluginRequest(
  id : String,
  content : Bytes,
) -> PluginRequest {
  PluginRequest::{ id, content, }
}

///|
pub impl @lib.Read for PluginRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PluginRequest raise {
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

///|
pub impl @lib.Write for PluginRequest with fn write(
  self : PluginRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.content != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.content)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PluginRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PluginRequest with Eq::{not_equal}

///|
pub extend PluginRequest with Debug::{to_repr}

///|
pub extend PluginRequest with Default::{default}

///|
pub extend PluginRequest with @lib.Sized::{size_of}

///|
pub extend PluginRequest with @lib.Read::{read, read_with_limit}

///|
pub extend PluginRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PluginFailure {
  mut id : String
  mut name : String
  mut msg : String
}

///|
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

///|
pub impl Default for PluginFailure with fn default() -> PluginFailure {
  PluginFailure::{
    id: Default::default(),
    name: Default::default(),
    msg: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PluginFailure::PluginFailure(
  id : String,
  name : String,
  msg : String,
) -> PluginFailure {
  PluginFailure::{ id, name, msg, }
}

///|
pub impl @lib.Read for PluginFailure with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PluginFailure raise {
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

///|
pub impl @lib.Write for PluginFailure with fn write(
  self : PluginFailure,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.id != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.id)
  }
  if self.name != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.name)
  }
  if self.msg != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.msg)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PluginFailure with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PluginFailure with Eq::{not_equal}

///|
pub extend PluginFailure with Debug::{to_repr}

///|
pub extend PluginFailure with Default::{default}

///|
pub extend PluginFailure with @lib.Sized::{size_of}

///|
pub extend PluginFailure with @lib.Read::{read, read_with_limit}

///|
pub extend PluginFailure with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct WindowsSessions {
  mut sessions : Array[WindowsSession]
  mut current_sid : UInt32
}

///|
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

///|
pub impl Default for WindowsSessions with fn default() -> WindowsSessions {
  WindowsSessions::{ sessions: [], current_sid: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn WindowsSessions::WindowsSessions(
  sessions : Array[WindowsSession],
  current_sid : UInt32,
) -> WindowsSessions {
  WindowsSessions::{ sessions, current_sid, }
}

///|
pub impl @lib.Read for WindowsSessions with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> WindowsSessions raise {
  let msg : WindowsSessions = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.sessions.push((reader |> @lib.read_message() : WindowsSession))
      (2, _) => msg.current_sid = reader |> @lib.read_uint32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for WindowsSessions with fn write(
  self : WindowsSessions,
  writer : &@lib.Writer,
) -> Unit raise {
  for item in self.sessions {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_message(item)
  }
  if self.current_sid != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.current_sid)
  }
}

///|
#deprecated("Use `==` instead")
pub extend WindowsSessions with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend WindowsSessions with Eq::{not_equal}

///|
pub extend WindowsSessions with Debug::{to_repr}

///|
pub extend WindowsSessions with Default::{default}

///|
pub extend WindowsSessions with @lib.Sized::{size_of}

///|
pub extend WindowsSessions with @lib.Read::{read, read_with_limit}

///|
pub extend WindowsSessions with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct MessageQuery {
  mut switch_display : Int32
}

///|
pub impl @lib.Sized for MessageQuery with fn size_of(self) {
  let mut size = 0U
  if self.switch_display != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.switch_display))
  }
  size
}

///|
pub impl Default for MessageQuery with fn default() -> MessageQuery {
  MessageQuery::{ switch_display: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn MessageQuery::MessageQuery(switch_display : Int32) -> MessageQuery {
  MessageQuery::{ switch_display, }
}

///|
pub impl @lib.Read for MessageQuery with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> MessageQuery raise {
  let msg : MessageQuery = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.switch_display = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for MessageQuery with fn write(
  self : MessageQuery,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.switch_display != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.switch_display)
  }
}

///|
#deprecated("Use `==` instead")
pub extend MessageQuery with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend MessageQuery with Eq::{not_equal}

///|
pub extend MessageQuery with Debug::{to_repr}

///|
pub extend MessageQuery with Default::{default}

///|
pub extend MessageQuery with @lib.Sized::{size_of}

///|
pub extend MessageQuery with @lib.Read::{read, read_with_limit}

///|
pub extend MessageQuery with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Misc {
  mut union : Misc_Union
}

///|
#derive(Eq, Debug)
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
  FullSpeedFps(UInt32)
  AutoAdjustFps(UInt32)
  ClientRecordStatus(Bool)
  CaptureDisplays(CaptureDisplays)
  RefreshVideoDisplay(Int32)
  ToggleVirtualDisplay(ToggleVirtualDisplay)
  TogglePrivacyMode(TogglePrivacyMode)
  SupportedEncoding(SupportedEncoding)
  SelectedSid(UInt32)
  ChangeDisplayResolution(DisplayResolution)
  MessageQuery(MessageQuery)
  FollowCurrentDisplay(Int32)
  RequestCursorData(UInt64)
  NotSet
}

///|
pub impl Default for Misc_Union with fn default() -> Misc_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend Misc_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Misc_Union with Eq::{not_equal}

///|
pub extend Misc_Union with Debug::{to_repr}

///|
pub extend Misc_Union with Default::{default}

///|
pub impl @lib.Sized for Misc with fn size_of(self) {
  let mut size = 0U
  match self.union {
    ChatMessage(v) =>
      size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    SwitchDisplay(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    PermissionInfo(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    Option(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    AudioFormat(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    CloseReason(v) =>
      size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
    RefreshVideo(v) => size += @lib.size_of_field(10U, @lib.size_of(v))
    VideoReceived(v) => size += @lib.size_of_field(12U, @lib.size_of(v))
    BackNotification(v) =>
      size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
    RestartRemoteDevice(v) => size += @lib.size_of_field(14U, @lib.size_of(v))
    Uac(v) => size += @lib.size_of_field(15U, @lib.size_of(v))
    ForegroundWindowElevated(v) =>
      size += @lib.size_of_field(16U, @lib.size_of(v))
    StopService(v) => size += @lib.size_of_field(17U, @lib.size_of(v))
    ElevationRequest(v) =>
      size += @lib.size_of_length_delimited_field(18U, @lib.size_of(v))
    ElevationResponse(v) =>
      size += @lib.size_of_length_delimited_field(19U, @lib.size_of(v))
    PortableServiceRunning(v) =>
      size += @lib.size_of_field(20U, @lib.size_of(v))
    SwitchSidesRequest(v) =>
      size += @lib.size_of_length_delimited_field(21U, @lib.size_of(v))
    SwitchBack(v) =>
      size += @lib.size_of_length_delimited_field(22U, @lib.size_of(v))
    ChangeResolution(v) =>
      size += @lib.size_of_length_delimited_field(24U, @lib.size_of(v))
    PluginRequest(v) =>
      size += @lib.size_of_length_delimited_field(25U, @lib.size_of(v))
    PluginFailure(v) =>
      size += @lib.size_of_length_delimited_field(26U, @lib.size_of(v))
    FullSpeedFps(v) => size += @lib.size_of_field(27U, @lib.size_of(v))
    AutoAdjustFps(v) => size += @lib.size_of_field(28U, @lib.size_of(v))
    ClientRecordStatus(v) => size += @lib.size_of_field(29U, @lib.size_of(v))
    CaptureDisplays(v) =>
      size += @lib.size_of_length_delimited_field(30U, @lib.size_of(v))
    RefreshVideoDisplay(v) => size += @lib.size_of_field(31U, @lib.size_of(v))
    ToggleVirtualDisplay(v) =>
      size += @lib.size_of_length_delimited_field(32U, @lib.size_of(v))
    TogglePrivacyMode(v) =>
      size += @lib.size_of_length_delimited_field(33U, @lib.size_of(v))
    SupportedEncoding(v) =>
      size += @lib.size_of_length_delimited_field(34U, @lib.size_of(v))
    SelectedSid(v) => size += @lib.size_of_field(35U, @lib.size_of(v))
    ChangeDisplayResolution(v) =>
      size += @lib.size_of_length_delimited_field(36U, @lib.size_of(v))
    MessageQuery(v) =>
      size += @lib.size_of_length_delimited_field(37U, @lib.size_of(v))
    FollowCurrentDisplay(v) => size += @lib.size_of_field(38U, @lib.size_of(v))
    RequestCursorData(v) => size += @lib.size_of_field(39U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for Misc with fn default() -> Misc {
  Misc::{ union: Misc_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn Misc::Misc(union~ : Misc_Union = Misc_Union::NotSet) -> Misc {
  Misc::{ union, }
}

///|
pub impl @lib.Read for Misc with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Misc raise {
  let msg : Misc = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ChatMessage)
          |> Misc_Union::ChatMessage
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SwitchDisplay)
          |> Misc_Union::SwitchDisplay
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PermissionInfo)
          |> Misc_Union::PermissionInfo
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : OptionMessage)
          |> Misc_Union::Option
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : AudioFormat)
          |> Misc_Union::AudioFormat
      (9, _) =>
        msg.union = reader |> @lib.read_string() |> Misc_Union::CloseReason
      (10, _) =>
        msg.union = reader |> @lib.read_bool() |> Misc_Union::RefreshVideo
      (12, _) =>
        msg.union = reader |> @lib.read_bool() |> Misc_Union::VideoReceived
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : BackNotification)
          |> Misc_Union::BackNotification
      (14, _) =>
        msg.union = reader
          |> @lib.read_bool()
          |> Misc_Union::RestartRemoteDevice
      (15, _) => msg.union = reader |> @lib.read_bool() |> Misc_Union::Uac
      (16, _) =>
        msg.union = reader
          |> @lib.read_bool()
          |> Misc_Union::ForegroundWindowElevated
      (17, _) =>
        msg.union = reader |> @lib.read_bool() |> Misc_Union::StopService
      (18, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ElevationRequest)
          |> Misc_Union::ElevationRequest
      (19, _) =>
        msg.union = reader
          |> @lib.read_string()
          |> Misc_Union::ElevationResponse
      (20, _) =>
        msg.union = reader
          |> @lib.read_bool()
          |> Misc_Union::PortableServiceRunning
      (21, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SwitchSidesRequest)
          |> Misc_Union::SwitchSidesRequest
      (22, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SwitchBack)
          |> Misc_Union::SwitchBack
      (24, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Resolution)
          |> Misc_Union::ChangeResolution
      (25, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PluginRequest)
          |> Misc_Union::PluginRequest
      (26, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PluginFailure)
          |> Misc_Union::PluginFailure
      (27, _) =>
        msg.union = reader |> @lib.read_uint32() |> Misc_Union::FullSpeedFps
      (28, _) =>
        msg.union = reader |> @lib.read_uint32() |> Misc_Union::AutoAdjustFps
      (29, _) =>
        msg.union = reader |> @lib.read_bool() |> Misc_Union::ClientRecordStatus
      (30, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CaptureDisplays)
          |> Misc_Union::CaptureDisplays
      (31, _) =>
        msg.union = reader
          |> @lib.read_int32()
          |> Misc_Union::RefreshVideoDisplay
      (32, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ToggleVirtualDisplay)
          |> Misc_Union::ToggleVirtualDisplay
      (33, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TogglePrivacyMode)
          |> Misc_Union::TogglePrivacyMode
      (34, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SupportedEncoding)
          |> Misc_Union::SupportedEncoding
      (35, _) =>
        msg.union = reader |> @lib.read_uint32() |> Misc_Union::SelectedSid
      (36, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : DisplayResolution)
          |> Misc_Union::ChangeDisplayResolution
      (37, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : MessageQuery)
          |> Misc_Union::MessageQuery
      (38, _) =>
        msg.union = reader
          |> @lib.read_int32()
          |> Misc_Union::FollowCurrentDisplay
      (39, _) =>
        msg.union = reader
          |> @lib.read_uint64()
          |> Misc_Union::RequestCursorData
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for Misc with fn write(self : Misc, writer : &@lib.Writer) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend Misc with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Misc with Eq::{not_equal}

///|
pub extend Misc with Debug::{to_repr}

///|
pub extend Misc with Default::{default}

///|
pub extend Misc with @lib.Sized::{size_of}

///|
pub extend Misc with @lib.Read::{read, read_with_limit}

///|
pub extend Misc with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct VoiceCallRequest {
  mut req_timestamp : Int64
  mut is_connect : Bool
}

///|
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

///|
pub impl Default for VoiceCallRequest with fn default() -> VoiceCallRequest {
  VoiceCallRequest::{
    req_timestamp: Default::default(),
    is_connect: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn VoiceCallRequest::VoiceCallRequest(
  req_timestamp : Int64,
  is_connect : Bool,
) -> VoiceCallRequest {
  VoiceCallRequest::{ req_timestamp, is_connect, }
}

///|
pub impl @lib.Read for VoiceCallRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> VoiceCallRequest raise {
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

///|
pub impl @lib.Write for VoiceCallRequest with fn write(
  self : VoiceCallRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.req_timestamp != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int64(self.req_timestamp)
  }
  if self.is_connect != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.is_connect)
  }
}

///|
#deprecated("Use `==` instead")
pub extend VoiceCallRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend VoiceCallRequest with Eq::{not_equal}

///|
pub extend VoiceCallRequest with Debug::{to_repr}

///|
pub extend VoiceCallRequest with Default::{default}

///|
pub extend VoiceCallRequest with @lib.Sized::{size_of}

///|
pub extend VoiceCallRequest with @lib.Read::{read, read_with_limit}

///|
pub extend VoiceCallRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct VoiceCallResponse {
  mut accepted : Bool
  mut req_timestamp : Int64
  mut ack_timestamp : Int64
}

///|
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

///|
pub impl Default for VoiceCallResponse with fn default() -> VoiceCallResponse {
  VoiceCallResponse::{
    accepted: Default::default(),
    req_timestamp: Default::default(),
    ack_timestamp: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn VoiceCallResponse::VoiceCallResponse(
  accepted : Bool,
  req_timestamp : Int64,
  ack_timestamp : Int64,
) -> VoiceCallResponse {
  VoiceCallResponse::{ accepted, req_timestamp, ack_timestamp, }
}

///|
pub impl @lib.Read for VoiceCallResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> VoiceCallResponse raise {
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

///|
pub impl @lib.Write for VoiceCallResponse with fn write(
  self : VoiceCallResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.accepted != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_bool(self.accepted)
  }
  if self.req_timestamp != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int64(self.req_timestamp)
  }
  if self.ack_timestamp != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int64(self.ack_timestamp)
  }
}

///|
#deprecated("Use `==` instead")
pub extend VoiceCallResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend VoiceCallResponse with Eq::{not_equal}

///|
pub extend VoiceCallResponse with Debug::{to_repr}

///|
pub extend VoiceCallResponse with Default::{default}

///|
pub extend VoiceCallResponse with @lib.Sized::{size_of}

///|
pub extend VoiceCallResponse with @lib.Read::{read, read_with_limit}

///|
pub extend VoiceCallResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ScreenshotRequest {
  mut display : Int32
  mut sid : String
}

///|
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

///|
pub impl Default for ScreenshotRequest with fn default() -> ScreenshotRequest {
  ScreenshotRequest::{ display: Default::default(), sid: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn ScreenshotRequest::ScreenshotRequest(
  display : Int32,
  sid : String,
) -> ScreenshotRequest {
  ScreenshotRequest::{ display, sid, }
}

///|
pub impl @lib.Read for ScreenshotRequest with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ScreenshotRequest raise {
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

///|
pub impl @lib.Write for ScreenshotRequest with fn write(
  self : ScreenshotRequest,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.display != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.display)
  }
  if self.sid != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.sid)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ScreenshotRequest with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ScreenshotRequest with Eq::{not_equal}

///|
pub extend ScreenshotRequest with Debug::{to_repr}

///|
pub extend ScreenshotRequest with Default::{default}

///|
pub extend ScreenshotRequest with @lib.Sized::{size_of}

///|
pub extend ScreenshotRequest with @lib.Read::{read, read_with_limit}

///|
pub extend ScreenshotRequest with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ScreenshotResponse {
  mut sid : String
  mut msg : String
  mut data : Bytes
}

///|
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

///|
pub impl Default for ScreenshotResponse with fn default() -> ScreenshotResponse {
  ScreenshotResponse::{
    sid: Default::default(),
    msg: Default::default(),
    data: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn ScreenshotResponse::ScreenshotResponse(
  sid : String,
  msg : String,
  data : Bytes,
) -> ScreenshotResponse {
  ScreenshotResponse::{ sid, msg, data, }
}

///|
pub impl @lib.Read for ScreenshotResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ScreenshotResponse raise {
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

///|
pub impl @lib.Write for ScreenshotResponse with fn write(
  self : ScreenshotResponse,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.sid != Default::default() {
    writer |> @lib.write_varint(10UL)
    writer |> @lib.write_string(self.sid)
  }
  if self.msg != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.msg)
  }
  if self.data != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_bytes(self.data)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ScreenshotResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ScreenshotResponse with Eq::{not_equal}

///|
pub extend ScreenshotResponse with Debug::{to_repr}

///|
pub extend ScreenshotResponse with Default::{default}

///|
pub extend ScreenshotResponse with @lib.Sized::{size_of}

///|
pub extend ScreenshotResponse with @lib.Read::{read, read_with_limit}

///|
pub extend ScreenshotResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct OpenTerminal {
  mut terminal_id : Int32
  mut rows : UInt32
  mut cols : UInt32
}

///|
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

///|
pub impl Default for OpenTerminal with fn default() -> OpenTerminal {
  OpenTerminal::{
    terminal_id: Default::default(),
    rows: Default::default(),
    cols: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn OpenTerminal::OpenTerminal(
  terminal_id : Int32,
  rows : UInt32,
  cols : UInt32,
) -> OpenTerminal {
  OpenTerminal::{ terminal_id, rows, cols, }
}

///|
pub impl @lib.Read for OpenTerminal with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> OpenTerminal raise {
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

///|
pub impl @lib.Write for OpenTerminal with fn write(
  self : OpenTerminal,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.rows != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.rows)
  }
  if self.cols != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_uint32(self.cols)
  }
}

///|
#deprecated("Use `==` instead")
pub extend OpenTerminal with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend OpenTerminal with Eq::{not_equal}

///|
pub extend OpenTerminal with Debug::{to_repr}

///|
pub extend OpenTerminal with Default::{default}

///|
pub extend OpenTerminal with @lib.Sized::{size_of}

///|
pub extend OpenTerminal with @lib.Read::{read, read_with_limit}

///|
pub extend OpenTerminal with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct ResizeTerminal {
  mut terminal_id : Int32
  mut rows : UInt32
  mut cols : UInt32
}

///|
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

///|
pub impl Default for ResizeTerminal with fn default() -> ResizeTerminal {
  ResizeTerminal::{
    terminal_id: Default::default(),
    rows: Default::default(),
    cols: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn ResizeTerminal::ResizeTerminal(
  terminal_id : Int32,
  rows : UInt32,
  cols : UInt32,
) -> ResizeTerminal {
  ResizeTerminal::{ terminal_id, rows, cols, }
}

///|
pub impl @lib.Read for ResizeTerminal with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> ResizeTerminal raise {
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

///|
pub impl @lib.Write for ResizeTerminal with fn write(
  self : ResizeTerminal,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.rows != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.rows)
  }
  if self.cols != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_uint32(self.cols)
  }
}

///|
#deprecated("Use `==` instead")
pub extend ResizeTerminal with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend ResizeTerminal with Eq::{not_equal}

///|
pub extend ResizeTerminal with Debug::{to_repr}

///|
pub extend ResizeTerminal with Default::{default}

///|
pub extend ResizeTerminal with @lib.Sized::{size_of}

///|
pub extend ResizeTerminal with @lib.Read::{read, read_with_limit}

///|
pub extend ResizeTerminal with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalData {
  mut terminal_id : Int32
  mut data : Bytes
  mut compressed : Bool
}

///|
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

///|
pub impl Default for TerminalData with fn default() -> TerminalData {
  TerminalData::{
    terminal_id: Default::default(),
    data: Default::default(),
    compressed: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn TerminalData::TerminalData(
  terminal_id : Int32,
  data : Bytes,
  compressed : Bool,
) -> TerminalData {
  TerminalData::{ terminal_id, data, compressed, }
}

///|
pub impl @lib.Read for TerminalData with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalData raise {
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

///|
pub impl @lib.Write for TerminalData with fn write(
  self : TerminalData,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.data != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.data)
  }
  if self.compressed != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_bool(self.compressed)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TerminalData with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalData with Eq::{not_equal}

///|
pub extend TerminalData with Debug::{to_repr}

///|
pub extend TerminalData with Default::{default}

///|
pub extend TerminalData with @lib.Sized::{size_of}

///|
pub extend TerminalData with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalData with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct CloseTerminal {
  mut terminal_id : Int32
}

///|
pub impl @lib.Sized for CloseTerminal with fn size_of(self) {
  let mut size = 0U
  if self.terminal_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.terminal_id))
  }
  size
}

///|
pub impl Default for CloseTerminal with fn default() -> CloseTerminal {
  CloseTerminal::{ terminal_id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn CloseTerminal::CloseTerminal(terminal_id : Int32) -> CloseTerminal {
  CloseTerminal::{ terminal_id, }
}

///|
pub impl @lib.Read for CloseTerminal with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> CloseTerminal raise {
  let msg : CloseTerminal = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for CloseTerminal with fn write(
  self : CloseTerminal,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend CloseTerminal with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend CloseTerminal with Eq::{not_equal}

///|
pub extend CloseTerminal with Debug::{to_repr}

///|
pub extend CloseTerminal with Default::{default}

///|
pub extend CloseTerminal with @lib.Sized::{size_of}

///|
pub extend CloseTerminal with @lib.Read::{read, read_with_limit}

///|
pub extend CloseTerminal with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalAction {
  mut union : TerminalAction_Union
}

///|
#derive(Eq, Debug)
pub(all) enum TerminalAction_Union {
  Open(OpenTerminal)
  Data(TerminalData)
  Resize(ResizeTerminal)
  Close(CloseTerminal)
  NotSet
}

///|
pub impl Default for TerminalAction_Union with fn default() -> TerminalAction_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend TerminalAction_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalAction_Union with Eq::{not_equal}

///|
pub extend TerminalAction_Union with Debug::{to_repr}

///|
pub extend TerminalAction_Union with Default::{default}

///|
pub impl @lib.Sized for TerminalAction with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Open(v) => size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    Data(v) => size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    Resize(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    Close(v) => size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for TerminalAction with fn default() -> TerminalAction {
  TerminalAction::{ union: TerminalAction_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn TerminalAction::TerminalAction(
  union~ : TerminalAction_Union = TerminalAction_Union::NotSet,
) -> TerminalAction {
  TerminalAction::{ union, }
}

///|
pub impl @lib.Read for TerminalAction with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalAction raise {
  let msg : TerminalAction = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : OpenTerminal)
          |> TerminalAction_Union::Open
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalData)
          |> TerminalAction_Union::Data
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ResizeTerminal)
          |> TerminalAction_Union::Resize
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CloseTerminal)
          |> TerminalAction_Union::Close
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TerminalAction with fn write(
  self : TerminalAction,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend TerminalAction with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalAction with Eq::{not_equal}

///|
pub extend TerminalAction with Debug::{to_repr}

///|
pub extend TerminalAction with Default::{default}

///|
pub extend TerminalAction with @lib.Sized::{size_of}

///|
pub extend TerminalAction with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalAction with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalOpened {
  mut terminal_id : Int32
  mut success : Bool
  mut message : String
  mut pid : UInt32
  mut service_id : String
  mut persistent_sessions : Array[Int32]
  mut replay_terminal_output : Bool
}

///|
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
    size += @lib.size_of_length_delimited_field(
      5U,
      @lib.size_of(self.service_id),
    )
  }
  if !self.persistent_sessions.is_empty() {
    size += @lib.size_of_length_delimited_field(
      6U,
      self.persistent_sessions
      .iter()
      .map(@lib.size_of)
      .fold(init=0U, UInt32::add),
    )
  }
  if self.replay_terminal_output != Default::default() {
    size += @lib.size_of_field(7U, @lib.size_of(self.replay_terminal_output))
  }
  size
}

///|
pub impl Default for TerminalOpened with fn default() -> TerminalOpened {
  TerminalOpened::{
    terminal_id: Default::default(),
    success: Default::default(),
    message: Default::default(),
    pid: Default::default(),
    service_id: Default::default(),
    persistent_sessions: [],
    replay_terminal_output: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn TerminalOpened::TerminalOpened(
  terminal_id : Int32,
  success : Bool,
  message : String,
  pid : UInt32,
  service_id : String,
  persistent_sessions : Array[Int32],
  replay_terminal_output : Bool,
) -> TerminalOpened {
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

///|
pub impl @lib.Read for TerminalOpened with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalOpened raise {
  let msg : TerminalOpened = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.terminal_id = reader |> @lib.read_int32()
      (2, _) => msg.success = reader |> @lib.read_bool()
      (3, _) => msg.message = reader |> @lib.read_string()
      (4, _) => msg.pid = reader |> @lib.read_uint32()
      (5, _) => msg.service_id = reader |> @lib.read_string()
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.persistent_sessions.push_iter(
          (reader |> @lib.read_packed(@lib.read_int32, None)).iter(),
        )
      (6, @lib.WIRE_TYPE_VARINT) =>
        msg.persistent_sessions.push(reader |> @lib.read_int32())
      (7, _) => msg.replay_terminal_output = reader |> @lib.read_bool()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TerminalOpened with fn write(
  self : TerminalOpened,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.success != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.success)
  }
  if self.message != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.message)
  }
  if self.pid != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint32(self.pid)
  }
  if self.service_id != Default::default() {
    writer |> @lib.write_varint(42UL)
    writer |> @lib.write_string(self.service_id)
  }
  if !self.persistent_sessions.is_empty() {
    writer |> @lib.write_varint(50UL)
    let size = self.persistent_sessions
      .iter()
      .map(@lib.size_of)
      .fold(init=0U, UInt32::add)
    writer |> @lib.write_uint32(size)
    for item in self.persistent_sessions {
      writer |> @lib.write_int32(item)
    }
  }
  if self.replay_terminal_output != Default::default() {
    writer |> @lib.write_varint(56UL)
    writer |> @lib.write_bool(self.replay_terminal_output)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TerminalOpened with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalOpened with Eq::{not_equal}

///|
pub extend TerminalOpened with Debug::{to_repr}

///|
pub extend TerminalOpened with Default::{default}

///|
pub extend TerminalOpened with @lib.Sized::{size_of}

///|
pub extend TerminalOpened with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalOpened with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalClosed {
  mut terminal_id : Int32
  mut exit_code : Int32
}

///|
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

///|
pub impl Default for TerminalClosed with fn default() -> TerminalClosed {
  TerminalClosed::{
    terminal_id: Default::default(),
    exit_code: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn TerminalClosed::TerminalClosed(
  terminal_id : Int32,
  exit_code : Int32,
) -> TerminalClosed {
  TerminalClosed::{ terminal_id, exit_code, }
}

///|
pub impl @lib.Read for TerminalClosed with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalClosed raise {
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

///|
pub impl @lib.Write for TerminalClosed with fn write(
  self : TerminalClosed,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.exit_code != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_int32(self.exit_code)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TerminalClosed with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalClosed with Eq::{not_equal}

///|
pub extend TerminalClosed with Debug::{to_repr}

///|
pub extend TerminalClosed with Default::{default}

///|
pub extend TerminalClosed with @lib.Sized::{size_of}

///|
pub extend TerminalClosed with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalClosed with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalError {
  mut terminal_id : Int32
  mut message : String
}

///|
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

///|
pub impl Default for TerminalError with fn default() -> TerminalError {
  TerminalError::{
    terminal_id: Default::default(),
    message: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn TerminalError::TerminalError(
  terminal_id : Int32,
  message : String,
) -> TerminalError {
  TerminalError::{ terminal_id, message, }
}

///|
pub impl @lib.Read for TerminalError with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalError raise {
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

///|
pub impl @lib.Write for TerminalError with fn write(
  self : TerminalError,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.terminal_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.terminal_id)
  }
  if self.message != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.message)
  }
}

///|
#deprecated("Use `==` instead")
pub extend TerminalError with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalError with Eq::{not_equal}

///|
pub extend TerminalError with Debug::{to_repr}

///|
pub extend TerminalError with Default::{default}

///|
pub extend TerminalError with @lib.Sized::{size_of}

///|
pub extend TerminalError with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalError with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct TerminalResponse {
  mut union : TerminalResponse_Union
}

///|
#derive(Eq, Debug)
pub(all) enum TerminalResponse_Union {
  Opened(TerminalOpened)
  Data(TerminalData)
  Closed(TerminalClosed)
  Error(TerminalError)
  NotSet
}

///|
pub impl Default for TerminalResponse_Union with fn default() -> TerminalResponse_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend TerminalResponse_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalResponse_Union with Eq::{not_equal}

///|
pub extend TerminalResponse_Union with Debug::{to_repr}

///|
pub extend TerminalResponse_Union with Default::{default}

///|
pub impl @lib.Sized for TerminalResponse with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Opened(v) =>
      size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    Data(v) => size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    Closed(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    Error(v) => size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for TerminalResponse with fn default() -> TerminalResponse {
  TerminalResponse::{ union: TerminalResponse_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn TerminalResponse::TerminalResponse(
  union~ : TerminalResponse_Union = TerminalResponse_Union::NotSet,
) -> TerminalResponse {
  TerminalResponse::{ union, }
}

///|
pub impl @lib.Read for TerminalResponse with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> TerminalResponse raise {
  let msg : TerminalResponse = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalOpened)
          |> TerminalResponse_Union::Opened
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalData)
          |> TerminalResponse_Union::Data
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalClosed)
          |> TerminalResponse_Union::Closed
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalError)
          |> TerminalResponse_Union::Error
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for TerminalResponse with fn write(
  self : TerminalResponse,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend TerminalResponse with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend TerminalResponse with Eq::{not_equal}

///|
pub extend TerminalResponse with Debug::{to_repr}

///|
pub extend TerminalResponse with Default::{default}

///|
pub extend TerminalResponse with @lib.Sized::{size_of}

///|
pub extend TerminalResponse with @lib.Read::{read, read_with_limit}

///|
pub extend TerminalResponse with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardOpen {
  mut channel_id : Int32
  mut host : String
  mut port : Int32
  mut window : UInt32
}

///|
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

///|
pub impl Default for PortForwardOpen with fn default() -> PortForwardOpen {
  PortForwardOpen::{
    channel_id: Default::default(),
    host: Default::default(),
    port: Default::default(),
    window: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PortForwardOpen::PortForwardOpen(
  channel_id : Int32,
  host : String,
  port : Int32,
  window : UInt32,
) -> PortForwardOpen {
  PortForwardOpen::{ channel_id, host, port, window, }
}

///|
pub impl @lib.Read for PortForwardOpen with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardOpen raise {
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

///|
pub impl @lib.Write for PortForwardOpen with fn write(
  self : PortForwardOpen,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.channel_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.channel_id)
  }
  if self.host != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_string(self.host)
  }
  if self.port != Default::default() {
    writer |> @lib.write_varint(24UL)
    writer |> @lib.write_int32(self.port)
  }
  if self.window != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint32(self.window)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardOpen with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardOpen with Eq::{not_equal}

///|
pub extend PortForwardOpen with Debug::{to_repr}

///|
pub extend PortForwardOpen with Default::{default}

///|
pub extend PortForwardOpen with @lib.Sized::{size_of}

///|
pub extend PortForwardOpen with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardOpen with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardOpened {
  mut channel_id : Int32
  mut success : Bool
  mut message : String
  mut window : UInt32
}

///|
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

///|
pub impl Default for PortForwardOpened with fn default() -> PortForwardOpened {
  PortForwardOpened::{
    channel_id: Default::default(),
    success: Default::default(),
    message: Default::default(),
    window: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PortForwardOpened::PortForwardOpened(
  channel_id : Int32,
  success : Bool,
  message : String,
  window : UInt32,
) -> PortForwardOpened {
  PortForwardOpened::{ channel_id, success, message, window, }
}

///|
pub impl @lib.Read for PortForwardOpened with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardOpened raise {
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

///|
pub impl @lib.Write for PortForwardOpened with fn write(
  self : PortForwardOpened,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.channel_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.channel_id)
  }
  if self.success != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_bool(self.success)
  }
  if self.message != Default::default() {
    writer |> @lib.write_varint(26UL)
    writer |> @lib.write_string(self.message)
  }
  if self.window != Default::default() {
    writer |> @lib.write_varint(32UL)
    writer |> @lib.write_uint32(self.window)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardOpened with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardOpened with Eq::{not_equal}

///|
pub extend PortForwardOpened with Debug::{to_repr}

///|
pub extend PortForwardOpened with Default::{default}

///|
pub extend PortForwardOpened with @lib.Sized::{size_of}

///|
pub extend PortForwardOpened with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardOpened with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardData {
  mut channel_id : Int32
  mut data : Bytes
}

///|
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

///|
pub impl Default for PortForwardData with fn default() -> PortForwardData {
  PortForwardData::{ channel_id: Default::default(), data: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn PortForwardData::PortForwardData(
  channel_id : Int32,
  data : Bytes,
) -> PortForwardData {
  PortForwardData::{ channel_id, data, }
}

///|
pub impl @lib.Read for PortForwardData with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardData raise {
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

///|
pub impl @lib.Write for PortForwardData with fn write(
  self : PortForwardData,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.channel_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.channel_id)
  }
  if self.data != Default::default() {
    writer |> @lib.write_varint(18UL)
    writer |> @lib.write_bytes(self.data)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardData with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardData with Eq::{not_equal}

///|
pub extend PortForwardData with Debug::{to_repr}

///|
pub extend PortForwardData with Default::{default}

///|
pub extend PortForwardData with @lib.Sized::{size_of}

///|
pub extend PortForwardData with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardData with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardClose {
  mut channel_id : Int32
}

///|
pub impl @lib.Sized for PortForwardClose with fn size_of(self) {
  let mut size = 0U
  if self.channel_id != Default::default() {
    size += @lib.size_of_field(1U, @lib.size_of(self.channel_id))
  }
  size
}

///|
pub impl Default for PortForwardClose with fn default() -> PortForwardClose {
  PortForwardClose::{ channel_id: Default::default(), }
}

///|
#alias(new, deprecated)
pub fn PortForwardClose::PortForwardClose(
  channel_id : Int32,
) -> PortForwardClose {
  PortForwardClose::{ channel_id, }
}

///|
pub impl @lib.Read for PortForwardClose with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardClose raise {
  let msg : PortForwardClose = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, _) => msg.channel_id = reader |> @lib.read_int32()
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PortForwardClose with fn write(
  self : PortForwardClose,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.channel_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.channel_id)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardClose with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardClose with Eq::{not_equal}

///|
pub extend PortForwardClose with Debug::{to_repr}

///|
pub extend PortForwardClose with Default::{default}

///|
pub extend PortForwardClose with @lib.Sized::{size_of}

///|
pub extend PortForwardClose with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardClose with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardWindowUpdate {
  mut channel_id : Int32
  mut add : UInt32
}

///|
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

///|
pub impl Default for PortForwardWindowUpdate with fn default() -> PortForwardWindowUpdate {
  PortForwardWindowUpdate::{
    channel_id: Default::default(),
    add: Default::default(),
  }
}

///|
#alias(new, deprecated)
pub fn PortForwardWindowUpdate::PortForwardWindowUpdate(
  channel_id : Int32,
  add : UInt32,
) -> PortForwardWindowUpdate {
  PortForwardWindowUpdate::{ channel_id, add, }
}

///|
pub impl @lib.Read for PortForwardWindowUpdate with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardWindowUpdate raise {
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

///|
pub impl @lib.Write for PortForwardWindowUpdate with fn write(
  self : PortForwardWindowUpdate,
  writer : &@lib.Writer,
) -> Unit raise {
  if self.channel_id != Default::default() {
    writer |> @lib.write_varint(8UL)
    writer |> @lib.write_int32(self.channel_id)
  }
  if self.add != Default::default() {
    writer |> @lib.write_varint(16UL)
    writer |> @lib.write_uint32(self.add)
  }
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardWindowUpdate with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardWindowUpdate with Eq::{not_equal}

///|
pub extend PortForwardWindowUpdate with Debug::{to_repr}

///|
pub extend PortForwardWindowUpdate with Default::{default}

///|
pub extend PortForwardWindowUpdate with @lib.Sized::{size_of}

///|
pub extend PortForwardWindowUpdate with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardWindowUpdate with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct PortForwardChannel {
  mut union : PortForwardChannel_Union
}

///|
#derive(Eq, Debug)
pub(all) enum PortForwardChannel_Union {
  Open(PortForwardOpen)
  Opened(PortForwardOpened)
  Data(PortForwardData)
  Close(PortForwardClose)
  WindowUpdate(PortForwardWindowUpdate)
  NotSet
}

///|
pub impl Default for PortForwardChannel_Union with fn default() -> PortForwardChannel_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend PortForwardChannel_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardChannel_Union with Eq::{not_equal}

///|
pub extend PortForwardChannel_Union with Debug::{to_repr}

///|
pub extend PortForwardChannel_Union with Default::{default}

///|
pub impl @lib.Sized for PortForwardChannel with fn size_of(self) {
  let mut size = 0U
  match self.union {
    Open(v) => size += @lib.size_of_length_delimited_field(1U, @lib.size_of(v))
    Opened(v) =>
      size += @lib.size_of_length_delimited_field(2U, @lib.size_of(v))
    Data(v) => size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    Close(v) => size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    WindowUpdate(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for PortForwardChannel with fn default() -> PortForwardChannel {
  PortForwardChannel::{ union: PortForwardChannel_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn PortForwardChannel::PortForwardChannel(
  union~ : PortForwardChannel_Union = PortForwardChannel_Union::NotSet,
) -> PortForwardChannel {
  PortForwardChannel::{ union, }
}

///|
pub impl @lib.Read for PortForwardChannel with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> PortForwardChannel raise {
  let msg : PortForwardChannel = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (1, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardOpen)
          |> PortForwardChannel_Union::Open
      (2, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardOpened)
          |> PortForwardChannel_Union::Opened
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardData)
          |> PortForwardChannel_Union::Data
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardClose)
          |> PortForwardChannel_Union::Close
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardWindowUpdate)
          |> PortForwardChannel_Union::WindowUpdate
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for PortForwardChannel with fn write(
  self : PortForwardChannel,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend PortForwardChannel with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend PortForwardChannel with Eq::{not_equal}

///|
pub extend PortForwardChannel with Debug::{to_repr}

///|
pub extend PortForwardChannel with Default::{default}

///|
pub extend PortForwardChannel with @lib.Sized::{size_of}

///|
pub extend PortForwardChannel with @lib.Read::{read, read_with_limit}

///|
pub extend PortForwardChannel with @lib.Write::{write}

///|
#derive(Eq, Debug)
pub(all) struct Message {
  mut union : Message_Union
}

///|
#derive(Eq, Debug)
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
}

///|
pub impl Default for Message_Union with fn default() -> Message_Union {
  NotSet
}

///|
#deprecated("Use `==` instead")
pub extend Message_Union with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Message_Union with Eq::{not_equal}

///|
pub extend Message_Union with Debug::{to_repr}

///|
pub extend Message_Union with Default::{default}

///|
pub impl @lib.Sized for Message with fn size_of(self) {
  let mut size = 0U
  match self.union {
    SignedId(v) =>
      size += @lib.size_of_length_delimited_field(3U, @lib.size_of(v))
    PublicKey(v) =>
      size += @lib.size_of_length_delimited_field(4U, @lib.size_of(v))
    TestDelay(v) =>
      size += @lib.size_of_length_delimited_field(5U, @lib.size_of(v))
    VideoFrame(v) =>
      size += @lib.size_of_length_delimited_field(6U, @lib.size_of(v))
    LoginRequest(v) =>
      size += @lib.size_of_length_delimited_field(7U, @lib.size_of(v))
    LoginResponse(v) =>
      size += @lib.size_of_length_delimited_field(8U, @lib.size_of(v))
    Hash(v) => size += @lib.size_of_length_delimited_field(9U, @lib.size_of(v))
    MouseEvent(v) =>
      size += @lib.size_of_length_delimited_field(10U, @lib.size_of(v))
    AudioFrame(v) =>
      size += @lib.size_of_length_delimited_field(11U, @lib.size_of(v))
    CursorData(v) =>
      size += @lib.size_of_length_delimited_field(12U, @lib.size_of(v))
    CursorPosition(v) =>
      size += @lib.size_of_length_delimited_field(13U, @lib.size_of(v))
    CursorId(v) => size += @lib.size_of_field(14U, @lib.size_of(v))
    KeyEvent(v) =>
      size += @lib.size_of_length_delimited_field(15U, @lib.size_of(v))
    Clipboard(v) =>
      size += @lib.size_of_length_delimited_field(16U, @lib.size_of(v))
    FileAction(v) =>
      size += @lib.size_of_length_delimited_field(17U, @lib.size_of(v))
    FileResponse(v) =>
      size += @lib.size_of_length_delimited_field(18U, @lib.size_of(v))
    Misc(v) => size += @lib.size_of_length_delimited_field(19U, @lib.size_of(v))
    Cliprdr(v) =>
      size += @lib.size_of_length_delimited_field(20U, @lib.size_of(v))
    MessageBox(v) =>
      size += @lib.size_of_length_delimited_field(21U, @lib.size_of(v))
    SwitchSidesResponse(v) =>
      size += @lib.size_of_length_delimited_field(22U, @lib.size_of(v))
    VoiceCallRequest(v) =>
      size += @lib.size_of_length_delimited_field(23U, @lib.size_of(v))
    VoiceCallResponse(v) =>
      size += @lib.size_of_length_delimited_field(24U, @lib.size_of(v))
    PeerInfo(v) =>
      size += @lib.size_of_length_delimited_field(25U, @lib.size_of(v))
    PointerDeviceEvent(v) =>
      size += @lib.size_of_length_delimited_field(26U, @lib.size_of(v))
    Auth_2Fa(v) =>
      size += @lib.size_of_length_delimited_field(27U, @lib.size_of(v))
    MultiClipboards(v) =>
      size += @lib.size_of_length_delimited_field(28U, @lib.size_of(v))
    ScreenshotRequest(v) =>
      size += @lib.size_of_length_delimited_field(29U, @lib.size_of(v))
    ScreenshotResponse(v) =>
      size += @lib.size_of_length_delimited_field(30U, @lib.size_of(v))
    TerminalAction(v) =>
      size += @lib.size_of_length_delimited_field(31U, @lib.size_of(v))
    TerminalResponse(v) =>
      size += @lib.size_of_length_delimited_field(32U, @lib.size_of(v))
    PortForwardChannel(v) =>
      size += @lib.size_of_length_delimited_field(33U, @lib.size_of(v))
    OsLogin(v) =>
      size += @lib.size_of_length_delimited_field(34U, @lib.size_of(v))
    NotSet => ()
  }
  size
}

///|
pub impl Default for Message with fn default() -> Message {
  Message::{ union: Message_Union::NotSet, }
}

///|
#alias(new, deprecated)
pub fn Message::Message(
  union~ : Message_Union = Message_Union::NotSet,
) -> Message {
  Message::{ union, }
}

///|
pub impl @lib.Read for Message with fn read_with_limit(
  reader : @lib.LimitedReader[&@lib.Reader],
) -> Message raise {
  let msg : Message = Default::default()
  while (reader |> @lib.read_next_message_field()) is Some((field_number, wire)) {
    match (field_number, wire) {
      (3, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SignedId)
          |> Message_Union::SignedId
      (4, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PublicKey)
          |> Message_Union::PublicKey
      (5, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TestDelay)
          |> Message_Union::TestDelay
      (6, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : VideoFrame)
          |> Message_Union::VideoFrame
      (7, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : LoginRequest)
          |> Message_Union::LoginRequest
      (8, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : LoginResponse)
          |> Message_Union::LoginResponse
      (9, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Hash)
          |> Message_Union::Hash
      (10, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : MouseEvent)
          |> Message_Union::MouseEvent
      (11, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : AudioFrame)
          |> Message_Union::AudioFrame
      (12, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CursorData)
          |> Message_Union::CursorData
      (13, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : CursorPosition)
          |> Message_Union::CursorPosition
      (14, _) =>
        msg.union = reader |> @lib.read_uint64() |> Message_Union::CursorId
      (15, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : KeyEvent)
          |> Message_Union::KeyEvent
      (16, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Clipboard)
          |> Message_Union::Clipboard
      (17, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileAction)
          |> Message_Union::FileAction
      (18, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : FileResponse)
          |> Message_Union::FileResponse
      (19, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Misc)
          |> Message_Union::Misc
      (20, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Cliprdr)
          |> Message_Union::Cliprdr
      (21, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : MessageBox)
          |> Message_Union::MessageBox
      (22, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : SwitchSidesResponse)
          |> Message_Union::SwitchSidesResponse
      (23, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : VoiceCallRequest)
          |> Message_Union::VoiceCallRequest
      (24, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : VoiceCallResponse)
          |> Message_Union::VoiceCallResponse
      (25, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PeerInfo)
          |> Message_Union::PeerInfo
      (26, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PointerDeviceEvent)
          |> Message_Union::PointerDeviceEvent
      (27, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : Auth2FA)
          |> Message_Union::Auth_2Fa
      (28, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : MultiClipboards)
          |> Message_Union::MultiClipboards
      (29, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ScreenshotRequest)
          |> Message_Union::ScreenshotRequest
      (30, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : ScreenshotResponse)
          |> Message_Union::ScreenshotResponse
      (31, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalAction)
          |> Message_Union::TerminalAction
      (32, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : TerminalResponse)
          |> Message_Union::TerminalResponse
      (33, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : PortForwardChannel)
          |> Message_Union::PortForwardChannel
      (34, @lib.WIRE_TYPE_LENGTH_DELIMITED) =>
        msg.union = (reader |> @lib.read_message() : OSLogin)
          |> Message_Union::OsLogin
      _ => reader |> @lib.skip_message_field_by_number(field_number, wire)
    }
  }
  msg
}

///|
pub impl @lib.Write for Message with fn write(
  self : Message,
  writer : &@lib.Writer,
) -> Unit raise {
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

///|
#deprecated("Use `==` instead")
pub extend Message with Eq::{equal}

///|
#deprecated("Use `!=` instead")
pub extend Message with Eq::{not_equal}

///|
pub extend Message with Debug::{to_repr}

///|
pub extend Message with Default::{default}

///|
pub extend Message with @lib.Sized::{size_of}

///|
pub extend Message with @lib.Read::{read, read_with_limit}

///|
pub extend Message with @lib.Write::{write}
