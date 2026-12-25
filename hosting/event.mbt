///|
#derive(Debug, Eq)
pub(all) suberror HostError {
  /// No viewer waits for this, or only a password lets viewers in.
  NotWanted
  NoSuchDisplay(Int32)
  BadOption(String)
}

///|
/// The machine as viewers see it.
#derive(Debug)
pub(all) struct Machine {
  username : String
  hostname : String
  /// Such as "Mac OS", "Windows", "Linux" or "Android". Viewers send keys by it.
  platform : String
  version : String
  encoders : Array[Codec]
  /// Those that can encode full colour.
  full_colour : Array[Codec]
  /// JSON for viewers, such as `{"is_wayland":true}`, or empty.
  additions : String
}

///|
/// It says version 1.3.8 like our viewer: from 1.4.0 on viewers offer
/// screenshots and terminals, which we do not have.
pub fn Machine::Machine(
  username~ : String,
  hostname~ : String,
  platform~ : String,
  version~ : String = @session.REPORTED_VERSION,
  encoders~ : Array[Codec] = [VP9],
  full_colour~ : Array[Codec] = [],
  additions~ : String = "",
) -> Machine {
  { username, hostname, platform, version, encoders, full_colour, additions, }
}

///|
#derive(Debug, Eq)
pub(all) struct Display {
  /// Position in the desktop.
  x : Int32
  y : Int32
  width : Int32
  height : Int32
  name : String
  /// The cursor is part of the picture.
  cursor_embedded : Bool
  scale : Double
  /// Sizes it can be switched to.
  resolutions : Array[(Int32, Int32)]
  /// Its size before anyone changed it.
  original : (Int32, Int32)?
}

///|
pub fn Display::Display(
  x~ : Int32 = 0,
  y~ : Int32 = 0,
  width~ : Int32,
  height~ : Int32,
  name~ : String = "",
  cursor_embedded~ : Bool = false,
  scale~ : Double = 1,
  resolutions~ : Array[(Int32, Int32)] = [],
  original? : (Int32, Int32),
) -> Display {
  { x, y, width, height, name, cursor_embedded, scale, resolutions, original, }
}

///|
/// What this machine lets the viewer do.
#derive(Debug, Eq)
pub(all) struct Permissions {
  /// The mouse, too.
  keyboard : Bool
  clipboard : Bool
  audio : Bool
  file : Bool
  restart : Bool
  recording : Bool
  block_input : Bool
}

///|
pub fn Permissions::Permissions(
  keyboard~ : Bool = true,
  clipboard~ : Bool = true,
  audio~ : Bool = true,
  file~ : Bool = true,
  restart~ : Bool = true,
  recording~ : Bool = true,
  block_input~ : Bool = true,
) -> Permissions {
  { keyboard, clipboard, audio, file, restart, recording, block_input, }
}

///|
/// Who is calling, in the viewer's own words: nothing here is proven. Texts are
/// cut to a length one can show and have no control characters.
#derive(Debug, Eq)
pub(all) struct Caller {
  id : String
  name : String
  platform : String
  version : String
  /// Of the connection, as given to `Host`.
  address : String
  /// It wants to copy files, and not to watch.
  files : Bool
}

///|
/// What to send the viewer besides video. The rest is dropped if you send it.
#derive(Debug, Eq)
pub(all) struct Streams {
  cursor : Bool
  cursor_position : Bool
  /// Which display the window in front is on.
  focus : Bool
  clipboard : Bool
  audio : Bool
}

///|
#derive(Debug)
pub(all) enum Event {
  /// Ask at the machine whether to let this viewer in: `Host::accept` or
  /// `Host::close`. It may still log in with a password meanwhile.
  ApprovalNeeded(Caller)
  /// The viewer sent a wrong password or code, or was refused for too many.
  LoginRefused(String)
  /// Make a new temporary password. The old one let someone in or was guessed at
  /// too often, and does not work any more.
  TemporaryPasswordSpent
  /// `Capture` follows, and `Streams` unless the viewer wants none of them.
  LoggedIn(Caller)
  /// Send video of exactly these displays.
  Capture(Array[Int32])
  /// The next frame of these displays must be a key frame. Several of these may
  /// come in a row; one key frame answers all of them.
  KeyFrameNeeded(Array[Int32])
  /// When `cursor` or `cursor_position` turns on, send the current one.
  Streams(Streams)
  /// Ask `choose_codec` again, with the `Host::decoding` of every viewer.
  DecodingChanged
  /// A click or movement. Its kind is known and its numbers are within reach, but
  /// not within the displays.
  Mouse(@proto.MouseEvent)
  Pointer(@proto.PointerDeviceEvent)
  Key(@proto.KeyEvent)
  /// Release what this viewer holds down.
  ReleaseInput
  /// Stop or allow the machine's own mouse and keyboard. If that fails call
  /// `Host::block_input_failed`.
  BlockInput(Bool)
  /// At least one entry. `content` is Zstandard when `compress` is set: give the
  /// decoder a limit.
  Clipboard(Array[@proto.Clipboard])
  /// Part of copying files through the clipboard, unchecked.
  FileClipboard(@proto.Cliprdr)
  Chat(String)
  /// Restart the machine.
  Restart
  ResolutionWanted(display~ : Int32, width~ : Int32, height~ : Int32)
  /// The viewer needs this cursor again: call `Host::send_cursor`.
  CursorWanted(UInt64)
  /// The viewer started or stopped recording. RustDesk's viewers do not record
  /// without permission, but nothing can keep others from it.
  Recording(Bool)
  /// Lock the screen: the viewer asked for that when its session ends.
  LockScreen
  /// Send what is left and close the connection.
  Closed(String)
}

///|
/// How far coordinates may be from the origin.
const MAX_POSITION : Int32 = 1_000_000

///|
const MAX_SIDE : Int32 = 32_768

///|
fn is_side(n : Int32) -> Bool {
  n >= 1 && n <= MAX_SIDE
}

///|
fn is_position(n : Int32) -> Bool {
  n >= -MAX_POSITION && n <= MAX_POSITION
}

///|
/// Text of a stranger, for showing: without control characters and those that
/// turn the direction of what follows.
fn clean(text : String) -> String {
  let result = StringBuilder()
  let mut length = 0
  for c in text {
    let hidden = match c.to_int() {
      0x00..<=0x1F | 0x7F..<=0x9F => true
      0x200B..<=0x200F | 0x2028..<=0x202E | 0x2060..<=0x206F | 0xFEFF => true
      _ => false
    }
    if !hidden {
      if length >= 64 {
        break
      }
      result.write_char(c)
      length += 1
    }
  }
  result.to_string()
}

///|
fn Display::message(self : Display) -> @proto.DisplayInfo {
  let info : @proto.DisplayInfo = Default::default()
  info.x = self.x
  info.y = self.y
  info.width = self.width
  info.height = self.height
  info.name = self.name
  info.online = true
  info.cursor_embedded = self.cursor_embedded
  info.original_resolution = self.original.map(resolution)
  info.scale = self.scale
  info
}

///|
fn Display::supported(self : Display) -> @proto.SupportedResolutions {
  @proto.SupportedResolutions(self.resolutions.map(resolution))
}

///|
fn resolution(size : (Int32, Int32)) -> @proto.Resolution {
  @proto.Resolution(size.0, size.1)
}
