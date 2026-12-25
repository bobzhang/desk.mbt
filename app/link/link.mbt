///|
/// What the page and the native side say to each other over their WebSocket.
/// Everything is JSON text, except video and sound, which are binary: see
/// `VideoHead` and `SOUND`.
///
/// The page opens the socket at `/ws?<token>`, taking the token from its own
/// address, and sends `Ready` first. The native side answers with `Saved` and
/// with `Status` every time that changes.

///|
/// Modifier keys, as on a DOM event.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Held {
  alt : Bool
  ctrl : Bool
  shift : Bool
  meta : Bool
}

///|
/// A place on the picture, as a fraction from 0 to 1 of the shown display. A
/// drag may leave the picture, so it can be outside that range.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Place {
  x : Double
  y : Double
  /// The size the picture has on screen, in CSS pixels.
  width : Double
  height : Double
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FromPage {
  /// The codecs the page decodes, in order of preference: "VP8", "VP9", "AV1".
  Ready(decoders~ : Array[String], full_colour~ : Bool)
  Connect(
    server~ : String,
    key~ : String,
    peer_id~ : String,
    password~ : String,
  )
  /// Goes to the machine's own address, unencrypted. The page says so first.
  ConnectDirect(address~ : String, password~ : String)
  /// Asks everybody in the network for machines to connect to. Only when the
  /// user wants that: macOS may ask whether this app may do so.
  FindNearby
  /// An empty password asks the other side to accept.
  Login(password~ : String)
  Code(code~ : String)
  /// Leaves the session, or stops connecting.
  Leave
  ShowDisplay(Int32)
  /// "low", "balanced" or "best".
  Quality(String)
  ViewOnly(Bool)
  CtrlAltDel
  LockScreen
  /// The fields of a DOM `KeyboardEvent`; the last three are from
  /// `getModifierState`.
  Key(
    code~ : String,
    key~ : String,
    down~ : Bool,
    held~ : Held,
    alt_graph~ : Bool,
    caps_lock~ : Bool,
    num_lock~ : Bool,
  )
  Move(Place, held~ : Held)
  /// `button` is the DOM's number.
  Button(Place, button~ : Int32, down~ : Bool, held~ : Held)
  /// The DOM's deltas and `deltaMode`. `trackpad` is the page's guess.
  Wheel(
    dx~ : Double,
    dy~ : Double,
    mode~ : Int32,
    trackpad~ : Bool,
    held~ : Held,
  )
  /// Whether to play the machine's sound. A new connection starts with it on,
  /// unless it is to the machine this app runs on.
  Sound(Bool)
  /// Whether copying on one side makes it available on the other. A new
  /// connection starts with it on.
  ShareClipboard(Bool)
  /// The window of this app has the keyboard, and the picture in it.
  Focus
  /// About transferring files.
  Files(FilesFromPage)
  /// About sharing this Mac, which has nothing to do with the session.
  Share(ShareFromPage)
  /// Tries again at once instead of waiting; see `Reconnecting`.
  Reconnect
  /// Makes the window fill the screen, or stop doing so.
  FullScreen(Bool)
  /// The picture lost the keyboard: lift every key and button.
  Blur
  /// Once a second while video plays. `fps` is how many frames it could decode
  /// in a second, and `queued` how many wait.
  Decoding(display~ : Int32, fps~ : Int32?, queued~ : Int32)
  /// The decoder failed or lost track, and needs a key frame.
  NeedKeyFrame(display~ : Int32)
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Screen {
  name : String
  width : Int32
  height : Int32
}

///|
/// A machine found in the network. All but the address is what it says itself.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Nearby {
  /// An address for machines that have no ID.
  id : String
  /// These can be empty.
  hostname : String
  username : String
  platform : String
  address : String
  /// It takes connections by address. Without this it may or may not.
  is_direct : Bool
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum Status {
  /// `error` says why the last attempt or session ended, or is empty.
  Idle(error~ : String)
  Connecting
  /// Someone at the other machine can accept, too, while this shows.
  NeedPassword(wrong~ : Bool)
  NeedCode(wrong~ : Bool)
  WaitingForApproval
  /// Checking a password or a code.
  LoggingIn
  Watching(
    hostname~ : String,
    username~ : String,
    platform~ : String,
    screens~ : Array[Screen],
    current~ : Int32,
    encrypted~ : Bool,
    /// Whether it goes straight to the machine, or else through a relay.
    direct~ : Bool,
    /// Why it is not, for the user, or empty.
    detour~ : String,
  )
  /// The connection was lost and comes back by itself. `error` says why it was
  /// lost, `attempt` counts from 1, and `seconds` is the wait before it, or 0
  /// while it is under way.
  Reconnecting(error~ : String, attempt~ : Int32, seconds~ : Int32)
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum ToPage {
  /// What was typed last time, to fill the form. Never a password. `direct` is
  /// whether that was a connection by address.
  Saved(
    server~ : String,
    key~ : String,
    peer_id~ : String,
    address~ : String,
    direct~ : Bool,
  )
  /// How it is being watched, if the page did not choose that itself. The names
  /// are those of `FromPage`. A new connection starts balanced, with control.
  Watch(quality~ : String, view_only~ : Bool)
  Status(Status)
  /// What `FindNearby` found so far, and whether it goes on.
  Nearby(machines~ : Array[Nearby], looking~ : Bool)
  /// Something the other machine wants shown.
  Notice(title~ : String, text~ : String)
  /// Whether the window fills the screen. The system can change it, too.
  FullScreen(Bool)
  /// Whether the clipboard is shared, if the page did not choose that itself.
  ShareClipboard(Bool)
  /// Whether it accepts mouse and keyboard.
  CanControl(Bool)
  Network(delay~ : Int32, bitrate~ : Int32)
  /// Whether the machine's sound is on, after each login and for a page that
  /// loads again.
  Sound(Bool)
  /// Whether the machine shares its sound and its clipboard.
  Allowed(sound~ : Bool, clipboard~ : Bool, files~ : Bool)
  /// About transferring files.
  Files(FilesToPage)
  /// Sharing this Mac, as it stands.
  Share(Sharing)
  /// A new cursor. Its RGBA pixels are at `/cursor/<id>?<token>`.
  CursorShape(
    id~ : String,
    width~ : Int32,
    height~ : Int32,
    hot_x~ : Int32,
    hot_y~ : Int32,
  )
  /// Show the cursor sent earlier under this ID.
  CursorSelected(id~ : String)
  /// Where the other machine's own user moved it, in pixels of the display.
  CursorPosition(x~ : Int32, y~ : Int32)
}

///|
/// The first bytes of a video message; the encoded frame follows.
#derive(Eq, Debug)
pub(all) struct VideoHead {
  display : Int32
  /// 0 is VP8, 1 is VP9 and 2 is AV1.
  codec : Int32
  key : Bool
  /// Milliseconds.
  pts : Int64
}

///|
pub const VIDEO_HEAD_LENGTH : Int32 = 12

///|
/// The fourth byte of a binary message says what it is: 0 is a video frame,
/// with a `VideoHead`.
pub const KIND_AT : Int32 = 3

///|
/// This is one Opus packet, after a head of `SOUND_HEAD_LENGTH` bytes. A stereo
/// decoder at 48 kHz takes every packet, whatever rate and channels it was made
/// with, so the page need not know them.
pub const SOUND : Byte = b'\x01'

///|
pub const SOUND_HEAD_LENGTH : Int32 = 4

///|
pub fn VideoHead::write(self : VideoHead) -> Bytes {
  Bytes::makei(VIDEO_HEAD_LENGTH, i => {
    match i {
      0 => self.display.to_byte()
      1 => self.codec.to_byte()
      2 => if self.key { b'\x01' } else { b'\x00' }
      3 => b'\x00'
      _ => (self.pts >> (8 * (i - 4))).to_byte()
    }
  })
}

///|
pub fn VideoHead::read(bytes : BytesView) -> VideoHead? {
  guard bytes.length() >= VIDEO_HEAD_LENGTH else { return None }
  let mut pts = 0L
  for i in 0..<8 {
    pts = pts | (bytes[4 + i].to_int64() << (8 * i))
  }
  Some({
    display: bytes[0].to_int(),
    codec: bytes[1].to_int(),
    key: bytes[2] != b'\x00',
    pts,
  })
}

///|
pub fn FromPage::encode(self : FromPage) -> String {
  ToJson::to_json(self).stringify()
}

///|
pub fn FromPage::decode(text : String) -> FromPage raise {
  @json.from_json(@json.parse(text))
}

///|
pub fn ToPage::encode(self : ToPage) -> String {
  ToJson::to_json(self).stringify()
}

///|
pub fn ToPage::decode(text : String) -> ToPage raise {
  @json.from_json(@json.parse(text))
}
