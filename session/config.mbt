///|
/// The version hosts are told we are. They pick features by it: 1.2.0 brings an
/// answer when a login waits for approval, 1.2.4 several displays at once and
/// the choice of Windows sessions, 1.3.0 clipboards in several formats, and
/// 1.3.8 file clipboards, which stay off because we never ask for them. From
/// 1.3.9 a Windows host may send print jobs, which we do not handle.
pub const REPORTED_VERSION : String = "1.3.8"

///|
/// The codecs we may offer. H.264 and H.265 are missing on purpose: the viewer's
/// page cannot decode them.
#derive(Debug, Eq)
pub(all) enum Codec {
  VP8
  VP9
  AV1
}

///|
#derive(Debug, Eq)
pub(all) enum Quality {
  Low
  Balanced
  Best
  /// A percentage from 1 to 4095; RustDesk's own slider starts at 10 and its
  /// default is 50. The host limits the bitrate it leads to.
  Custom(Int32)
}

///|
#derive(Debug, Eq)
pub(all) enum Toggle {
  ShowRemoteCursor
  /// The host moves us to the display its cursor is on: see `Event::FollowDisplay`.
  FollowRemoteCursor
  /// The same for the focused window.
  FollowRemoteWindow
  DisableAudio
  DisableClipboard
  LockAfterSessionEnd
  /// Watch without control. Overrides the clipboard, cursor and lock settings
  /// while it is on.
  ViewOnly
}

///|
/// What a session is for. A host allows one thing for each connection.
#derive(Eq, Debug)
pub(all) enum Purpose {
  /// To watch and control.
  Desktop
  /// To transfer files, starting with a listing of this folder, or of the
  /// user's home folder if it is empty.
  Files(folder~ : String, hidden~ : Bool)
}

///|
pub(all) struct Config {
  purpose : Purpose
  /// The host's ID. It refuses a login meant for another one.
  peer_id : String
  my_id : String
  my_name : String
  /// Such as "Mac OS". Hosts leave out clipboard formats when it is empty.
  platform : String
  version : String
  /// Random, and kept when reconnecting: with the password it lets a host skip
  /// the second factor for a session that just dropped.
  session_id : UInt64
  /// Empty to ask for it.
  password : String
  /// From an earlier session, to log in without asking. A password counts more.
  credential : Credential?
  /// What the page can decode, each at most once.
  decoders : Array[Codec]
  /// Whether it decodes VP9 and AV1 with full colour (4:4:4).
  i444 : Bool
  prefer : Codec?
  quality : Quality
  /// The host's limit is 30 when this is not set.
  fps : Int32?
  toggles : Array[Toggle]
  /// Makes the host wait for `Viewer::video_received` before it sends the next
  /// frame. RustDesk's desktop viewer leaves it off, its web viewer needs it.
  acknowledge_video : Bool
}

///|
pub fn Config::Config(
  purpose~ : Purpose = Desktop,
  peer_id~ : String,
  my_id~ : String,
  my_name~ : String,
  platform~ : String,
  session_id~ : UInt64,
  version~ : String = REPORTED_VERSION,
  password~ : String = "",
  credential? : Credential,
  decoders~ : Array[Codec] = [VP9],
  i444~ : Bool = false,
  prefer? : Codec,
  quality~ : Quality = Balanced,
  fps? : Int32,
  toggles~ : Array[Toggle] = [],
  acknowledge_video~ : Bool = false,
) -> Config {
  {
    purpose,
    peer_id,
    my_id,
    my_name,
    platform,
    version,
    session_id,
    password,
    credential,
    decoders,
    i444,
    prefer,
    quality,
    fps,
    toggles,
    acknowledge_video,
  }
}

///|
/// RustDesk's number for a version, for comparing: 1.2.3 is 1002030 and 1.2.3-4
/// is 1002034. Parts that are not numbers count as 0.
pub fn version_number(version : String) -> Int64 {
  let parts = version.split("-").to_array()
  let mut n = 0L
  let mut last = 0L
  for part in parts[0].split(".") {
    last = number(part)
    n = n * 1000 + last
  }
  n = n - last + last * 10
  if parts.length() > 1 {
    n += number(parts[1])
  }
  n
}

///|
fn number(text : StringView) -> Int64 {
  let mut n = 0L
  for c in text {
    guard c is ('0'..<='9') && n < 1_000_000 else { return 0 }
    n = n * 10 + (c.to_int() - '0').to_int64()
  }
  n
}
