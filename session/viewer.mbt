///|
priv enum State {
  /// The host opens with the salt and challenge for the password.
  WaitingForHash
  LoggingIn
  /// The password was right and the host wants a code.
  NeedsCode
  LoggedIn
  Closed
}

///|
/// The viewer's side of a session, from the first message after the handshake.
///
/// Give it each decrypted message with `receive`. After that, and after any
/// action, send what `take_outgoing` returns, in order. It does no I/O and keeps
/// no time.
struct Viewer {
  config : Config
  mut state : State
  mut hash : @proto.Hash
  /// SHA-256 of password and salt, or empty.
  mut salted : Bytes
  /// A password given before the host sent its salt.
  mut password : String
  /// What got us in, or may do so.
  mut credential : Credential?
  mut quality : Quality
  mut fps : Int32?
  mut decoders : Array[Codec]
  toggles : Array[Toggle]
  mut displays : Array[Display]
  mut peer_version : Int64
  denied : Array[@proto.PermissionInfo_Permission]
  mut reported_format : Bool
  pacing : Pacing
  mut outgoing : Array[Bytes]
}

///|
pub fn Viewer::Viewer(config : Config) -> Viewer raise SessionError {
  check_quality(config.quality)
  if config.fps is Some(fps) {
    check_fps(fps)
  }
  {
    // The password stays only until it is hashed.
    config: { ..config, password: "", credential: None, },
    state: WaitingForHash,
    hash: Default::default(),
    salted: b"",
    password: config.password,
    credential: config.credential,
    quality: config.quality,
    fps: config.fps,
    decoders: config.decoders.copy(),
    toggles: config.toggles.copy(),
    displays: [],
    peer_version: 0,
    denied: [],
    reported_format: false,
    pacing: Pacing(),
    outgoing: [],
  }
}

///|
/// Takes one decrypted message. What we do not know or handle is ignored.
pub fn Viewer::receive(
  self : Viewer,
  message : BytesView,
) -> Array[Event] raise SessionError {
  if self.state is Closed {
    return []
  }
  let message : @proto.Message = @proto.decode(message) catch {
    _ => raise Malformed
  }
  match message.union {
    TestDelay(probe) => return self.on_probe(probe)
    Hash(hash) => return self.on_hash(hash)
    LoginResponse(response) => return self.on_login_response(response)
    MessageBox(box) =>
      // Its link is left out: RustDesk opens only two known ones, to its manual.
      return [MessageBox(kind=box.msgtype, title=box.title, text=box.text)]
    Misc({ union: CloseReason(reason), }) => {
      self.state = Closed
      return [Closed(reason)]
    }
    // Hosts say what they deny as soon as we connect. It is news after the login.
    Misc({ union: PermissionInfo(info), }) => {
      let events = self.on_permission(info)
      return if self.state is LoggedIn { events } else { [] }
    }
    _ => ()
  }
  guard self.state is LoggedIn else { return [] }
  if self.config.purpose is Files(_) {
    return if message.union is (FileResponse(_) | FileAction(_)) {
      [File(message)]
    } else {
      []
    }
  }
  match message.union {
    VideoFrame(frame) => self.on_video(frame)
    CursorData(data) =>
      match cursor_of(data) {
        Some(cursor) => [CursorShape(cursor)]
        None => [CursorSelected(data.id)]
      }
    CursorId(id) => [CursorSelected(id)]
    CursorPosition(position) => [CursorPosition(position.x, position.y)]
    PeerInfo(peer) => {
      self.displays = displays_of(peer.displays)
      [DisplaysChanged(self.displays.copy())]
    }
    Clipboard(clipboard) if self.wants_clipboard() => [Clipboard([clipboard])]
    MultiClipboards(all) if self.wants_clipboard() =>
      [Clipboard(all.clipboards)]
    AudioFrame(frame) if !self.is_on(DisableAudio) => [Audio(frame.data)]
    Misc(misc) => self.on_misc(misc.union)
    _ => []
  }
}

///|
/// The messages to send since the last call, encoded but not encrypted.
pub fn Viewer::take_outgoing(self : Viewer) -> Array[Bytes] {
  let outgoing = self.outgoing
  self.outgoing = []
  outgoing
}

///|
pub fn Viewer::is_logged_in(self : Viewer) -> Bool {
  self.state is LoggedIn
}

///|
pub fn Viewer::is_closed(self : Viewer) -> Bool {
  self.state is Closed
}

///|
pub fn Viewer::displays(self : Viewer) -> Array[Display] {
  self.displays.copy()
}

///|
/// Whether the host allows this, such as `Keyboard`, which includes the mouse.
pub fn Viewer::allows(
  self : Viewer,
  permission : @proto.PermissionInfo_Permission,
) -> Bool {
  !self.denied.contains(permission)
}

///|
fn Viewer::on_probe(self : Viewer, probe : @proto.TestDelay) -> Array[Event] {
  // One from us would come back marked; we send none.
  if probe.from_client {
    return []
  }
  self.queue(TestDelay(probe))
  [Network(delay=probe.last_delay, target_bitrate=probe.target_bitrate)]
}

///|
/// Answers with the password if we have it. Without one it still asks to log in,
/// so that someone at the host can accept.
fn Viewer::on_hash(self : Viewer, hash : @proto.Hash) -> Array[Event] {
  // A host sends this once. Answering again would hand out more hashes to guess
  // the password from.
  guard self.state is WaitingForHash else { return [] }
  self.hash = hash
  self.state = LoggingIn
  if self.password != "" {
    self.salted = salt(self.password, hash)
    self.password = ""
  } else if self.credential is Some({ salt, salted, }) && salt == hash.salt {
    self.salted = salted
  }
  self.queue_login()
  if self.salted.length() == 0 {
    [PasswordNeeded(wrong=false)]
  } else {
    []
  }
}

///|
fn Viewer::on_login_response(
  self : Viewer,
  response : @proto.LoginResponse,
) -> Array[Event] raise SessionError {
  match response.union {
    Error(_) if self.state is LoggedIn => []
    Error("Empty Password") => self.ask_password(false)
    Error("Wrong Password") => self.ask_password(true)
    Error("2FA Required") => self.ask_code(false)
    Error("Wrong 2FA Code") => self.ask_code(true)
    Error("No Password Access") => [WaitingForApproval]
    Error("Wayland login screen is not supported" as reason) =>
      [LoginFailed(reason, closed=false)]
    // Such as a blocked address or too many attempts. It can come first.
    Error(reason) => {
      self.state = Closed
      self.credential = None
      [LoginFailed(reason, closed=true)]
    }
    PeerInfo(info) =>
      match self.state {
        LoggingIn | NeedsCode => {
          let peer = self.log_in(info)
          [
            LoggedIn(peer),
            ..self.denied.map(permission => PermissionChanged(permission, false)),
          ]
        }
        LoggedIn => []
        _ => raise Unexpected
      }
    NotSet => []
  }
}

///|
fn Viewer::on_permission(
  self : Viewer,
  info : @proto.PermissionInfo,
) -> Array[Event] {
  let { permission, enabled, } = info
  if permission is Unknown(_) {
    return []
  }
  self.denied.retain(denied => denied != permission)
  if !enabled {
    self.denied.push(permission)
  }
  [PermissionChanged(permission, enabled)]
}

///|
fn Viewer::ask_password(self : Viewer, wrong : Bool) -> Array[Event] {
  self.salted = b""
  self.credential = None
  [PasswordNeeded(wrong~)]
}

///|
fn Viewer::ask_code(self : Viewer, wrong : Bool) -> Array[Event] {
  self.state = NeedsCode
  [TwoFactorNeeded(wrong~)]
}

///|
fn Viewer::log_in(self : Viewer, info : @proto.PeerInfo) -> Peer {
  self.state = LoggedIn
  self.credential = if self.salted.length() == 0 {
    None
  } else {
    Some({ salt: self.hash.salt, salted: self.salted, })
  }
  self.peer_version = version_number(info.version)
  self.displays = displays_of(info.displays)
  let (windows_sessions, current_windows_session) = match
    info.windows_sessions {
    Some(all) => (all.sessions, all.current_sid)
    None => ([], 0U)
  }
  {
    username: info.username,
    hostname: info.hostname,
    platform: info.platform,
    version: info.version,
    displays: self.displays.copy(),
    current_display: if self.has_display(info.current_display) {
      info.current_display
    } else {
      0
    },
    windows_sessions,
    current_windows_session,
  }
}

///|
fn Viewer::on_video(self : Viewer, frame : @proto.VideoFrame) -> Array[Event] {
  let (codec, frames) = match frame.union {
    Vp8S(frames) => (VP8, frames.frames)
    Vp9S(frames) => (VP9, frames.frames)
    Av1S(frames) => (AV1, frames.frames)
    H264S(_) => return self.unsupported("H.264")
    H265S(_) => return self.unsupported("H.265")
    Rgb(_) | Yuv(_) => return self.unsupported("uncompressed")
    NotSet => return []
  }
  guard self.has_display(frame.display) && frames.length() > 0 else {
    return []
  }
  self.pacing.count_frame(frame.display)
  [Video({ display: frame.display, codec, frames, })]
}

///|
fn Viewer::unsupported(self : Viewer, format : String) -> Array[Event] {
  if self.reported_format {
    return []
  }
  self.reported_format = true
  [UnsupportedVideo(format)]
}

///|
fn Viewer::on_misc(self : Viewer, misc : @proto.Misc_Union) -> Array[Event] {
  match misc {
    SwitchDisplay(change) if self.has_display(change.display) => {
      let old = self.displays[change.display]
      let display = if is_side(change.width) &&
        is_side(change.height) &&
        is_position(change.x) &&
        is_position(change.y) {
        {
          ..old,
          x: change.x,
          y: change.y,
          width: change.width,
          height: change.height,
          cursor_embedded: change.cursor_embedded,
        }
      } else {
        old
      }
      self.displays[change.display] = display
      [DisplayChanged(change.display, display)]
    }
    FollowCurrentDisplay(index) if self.has_display(index) =>
      [FollowDisplay(index)]
    ChatMessage(chat) => [Chat(chat.text)]
    AudioFormat(format) if !self.is_on(DisableAudio) =>
      [AudioFormat(sample_rate=format.sample_rate, channels=format.channels)]
    Uac(on) => [SecurityPrompt(on)]
    ForegroundWindowElevated(on) => [ElevatedWindow(on)]
    _ => []
  }
}

///|
fn Viewer::has_display(self : Viewer, index : Int32) -> Bool {
  index >= 0 && index < self.displays.length()
}

///|
fn Viewer::is_on(self : Viewer, toggle : Toggle) -> Bool {
  self.toggles.contains(toggle)
}

///|
fn Viewer::wants_clipboard(self : Viewer) -> Bool {
  !self.is_on(DisableClipboard) && !self.is_on(ViewOnly)
}

///|
fn Viewer::queue(self : Viewer, union : @proto.Message_Union) -> Unit {
  self.outgoing.push(encode(@proto.Message(union~)))
}

///|
fn Viewer::queue_misc(self : Viewer, union : @proto.Misc_Union) -> Unit {
  self.queue(Misc(@proto.Misc(union~)))
}

///|
fn Viewer::queue_login(self : Viewer) -> Unit {
  let config = self.config
  let request : @proto.LoginRequest = Default::default()
  request.username = config.peer_id
  request.password = if self.salted.length() == 0 {
    b""
  } else {
    let sha = @sha256.Sha256()
    sha.update(self.salted)
    sha.update(@utf8.encode(self.hash.challenge))
    sha.finish()
  }
  request.my_id = config.my_id
  request.my_name = config.my_name
  request.my_platform = config.platform
  request.version = config.version
  request.session_id = config.session_id
  request.video_ack_required = config.acknowledge_video
  match config.purpose {
    Desktop => request.option = Some(self.login_options())
    Files(folder~, hidden~) =>
      request.union = FileTransfer(@proto.FileTransfer(folder, hidden))
  }
  self.queue(LoginRequest(request))
}

///|
fn salt(password : String, hash : @proto.Hash) -> Bytes {
  @sha256.sum256(@utf8.encode(password + hash.salt))
}

///|
fn encode(message : @proto.Message) -> Bytes {
  @proto.encode(message) catch {
    // Writing to memory does not fail.
    _ => abort("unreachable")
  }
}
