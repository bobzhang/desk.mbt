///|
#derive(Debug, Eq)
pub(all) suberror SessionError {
  /// The message does not parse.
  Malformed
  /// A login that was accepted before we asked for it.
  Unexpected
  /// This needs a login first.
  NotLoggedIn
  /// The host has not asked for a 2FA code, or the login is already done.
  NotWanted
  NoSuchDisplay(Int32)
  /// The host is too old for this.
  Unsupported
  BadOption(String)
  /// The session has ended.
  Closed
}

///|
/// A display of the host. A size the host cannot mean is given as 0 by 0.
#derive(Debug, Eq)
pub(all) struct Display {
  /// Position in the host's desktop.
  x : Int32
  y : Int32
  width : Int32
  height : Int32
  name : String
  online : Bool
  /// The cursor is part of the picture, so do not draw another.
  cursor_embedded : Bool
  scale : Double
}

///|
#derive(Debug)
pub(all) struct Peer {
  username : String
  hostname : String
  platform : String
  version : String
  displays : Array[Display]
  /// Index into `displays`, or 0 when there are none.
  current_display : Int32
  /// Windows sessions to choose from with `Viewer::select_windows_session`. The
  /// host sends no video until one is chosen. Usually empty.
  windows_sessions : Array[@proto.WindowsSession]
  current_windows_session : UInt32
}

///|
/// One message of video.
#derive(Debug)
pub(all) struct Video {
  display : Int32
  codec : Codec
  /// Still encoded, in order. `pts` is in milliseconds.
  frames : Array[@proto.EncodedVideoFrame]
}

///|
/// A cursor picture, checked except for its compressed bytes.
#derive(Debug)
pub(all) struct Cursor {
  id : UInt64
  hot_x : Int32
  hot_y : Int32
  width : Int32
  height : Int32
  /// Zstandard. Must unpack to exactly `width * height * 4` bytes of RGBA, which
  /// is at most 1 MiB: give the decoder that limit.
  compressed_rgba : Bytes
}

///|
#derive(Debug)
pub(all) enum Event {
  /// Ask for the password and call `Viewer::login`. Meanwhile someone at the
  /// host may accept the connection.
  PasswordNeeded(wrong~ : Bool)
  /// Ask for the code and call `Viewer::submit_2fa`.
  TwoFactorNeeded(wrong~ : Bool)
  /// The host takes no password: someone there has to accept.
  WaitingForApproval
  /// The host's own words. Unless `closed`, it may still accept later.
  LoginFailed(String, closed~ : Bool)
  LoggedIn(Peer)
  Video(Video)
  /// The host sent video in a format we never offered. Reported once.
  UnsupportedVideo(String)
  /// Displays came or went. Indexes used so far may mean other ones now.
  DisplaysChanged(Array[Display])
  /// A display changed, or video of it starts anew: reset its decoder. If no key
  /// frame follows, ask for one with `Viewer::refresh_video`.
  DisplayChanged(Int32, Display)
  /// Show this display, because the host's cursor or window went there.
  FollowDisplay(Int32)
  /// Show this cursor and keep it, since `CursorSelected` may name it again.
  CursorShape(Cursor)
  /// Show the cursor received under this ID. One that is not known failed our
  /// checks: show the normal arrow.
  CursorSelected(UInt64)
  /// In the host's desktop, not in a display.
  CursorPosition(Int32, Int32)
  /// The host allows or denies something. Everything starts out allowed.
  PermissionChanged(@proto.PermissionInfo_Permission, Bool)
  /// Titles and texts are the host's own.
  MessageBox(kind~ : String, title~ : String, text~ : String)
  Chat(String)
  /// One entry per format. `content` is Zstandard when `compress` is set.
  Clipboard(Array[@proto.Clipboard])
  AudioFormat(sample_rate~ : UInt32, channels~ : UInt32)
  /// One Opus packet.
  Audio(Bytes)
  /// For `@transfer.Viewer`, in a session for files only.
  File(@proto.Message)
  /// The host waits for its user at a Windows security prompt, which we cannot see.
  SecurityPrompt(Bool)
  /// The window in front has more rights than the host, so it ignores our input.
  ElevatedWindow(Bool)
  /// Round trip in milliseconds and the bitrate the host aims for, in kbit/s.
  Network(delay~ : UInt32, target_bitrate~ : UInt32)
  /// The host ended the session. RustDesk does not reconnect after most reasons.
  Closed(String)
}

///|
/// How far a coordinate may be from the origin, and the largest side of a
/// display. Keeps sums and products of them within 32 bits where it matters.
const MAX_POSITION : Int32 = 1_000_000

///|
const MAX_SIDE : Int32 = 32_768

///|
const MAX_DISPLAYS : Int32 = 64

///|
fn display_of(info : @proto.DisplayInfo) -> Display {
  let sane = is_side(info.width) &&
    is_side(info.height) &&
    is_position(info.x) &&
    is_position(info.y)
  {
    x: if sane {
      info.x
    } else {
      0
    },
    y: if sane {
      info.y
    } else {
      0
    },
    width: if sane {
      info.width
    } else {
      0
    },
    height: if sane {
      info.height
    } else {
      0
    },
    name: info.name,
    online: info.online,
    cursor_embedded: info.cursor_embedded,
    // Old hosts and those without scaling send 0.
    scale: if info.scale >= 0.1 && info.scale <= 100 {
      info.scale
    } else {
      1
    },
  }
}

///|
fn displays_of(infos : Array[@proto.DisplayInfo]) -> Array[Display] {
  infos[:infos.length().min(MAX_DISPLAYS)].map(display_of)
}

///|
fn is_side(n : Int32) -> Bool {
  n >= 1 && n <= MAX_SIDE
}

///|
fn is_position(n : Int32) -> Bool {
  n >= -MAX_POSITION && n <= MAX_POSITION
}

///|
/// RustDesk's limits, or `None` for a cursor it would not show either.
fn cursor_of(data : @proto.CursorData) -> Cursor? {
  guard data.width >= 1 &&
    data.width <= 512 &&
    data.height >= 1 &&
    data.height <= 512 &&
    data.hotx >= 0 &&
    data.hotx < data.width &&
    data.hoty >= 0 &&
    data.hoty < data.height else {
    return None
  }
  let size = data.width * data.height * 4
  // The most Zstandard needs for this many bytes.
  let limit = size + size / 256 + (0x20000 - size).max(0) / 2048
  guard data.colors.length() <= limit else { return None }
  Some({
    id: data.id,
    hot_x: data.hotx,
    hot_y: data.hoty,
    width: data.width,
    height: data.height,
    compressed_rgba: data.colors,
  })
}
