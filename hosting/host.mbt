///|
/// What one connection needs to know from the start.
pub(all) struct Config {
  machine : Machine
  displays : Array[Display]
  /// Shown first.
  primary : Int32
  permissions : Permissions
  /// The viewer's IP address, without its port. Failed attempts count for it.
  address : String
  /// Minutes without input or chat until the session ends, if ever.
  idle_minutes : Int32?
}

///|
pub fn Config::Config(
  machine~ : Machine,
  displays~ : Array[Display],
  primary~ : Int32 = 0,
  permissions~ : Permissions = Permissions(),
  address~ : String,
  idle_minutes? : Int32,
) -> Config {
  { machine, displays, primary, permissions, address, idle_minutes, }
}

///|
priv enum State {
  /// For a login, a better password or someone at the machine.
  Waiting
  /// The password was right and the code is missing.
  NeedsCode
  LoggedIn
  Closed
}

///|
/// The controlled machine's side of a session, from the first message after the
/// handshake: the counterpart of `@session.Viewer`.
///
/// Give it each decrypted message with `receive` and call `tick` once a second.
/// After either, and after any action, do what the events say and send what
/// `take_outgoing` returns, in order. It does no I/O; `now` is the time, in
/// milliseconds since 1970.
struct Host {
  /// Of this connection, for `access` and `quality`.
  id : Int32
  access : Access
  quality : QualityControl
  machine : Machine
  address : String
  idle_limit : Int64?
  challenge : String
  started_at : Int64
  mut state : State
  mut outgoing : Array[Bytes]
  /// Of the last login request.
  mut caller : Caller?
  mut key : SessionKey
  mut session : Session?
  /// What a login for files asked for.
  mut files : FileLogin?
  mut file_messages : Array[@proto.Message]
  mut option : @proto.OptionMessage?
  mut announced : Bool
  mut received_at : Int64
  /// Input or chat.
  mut active_at : Int64
  /// When the probe on its way was sent.
  mut probe : Int64?
  mut delay : Int64
  mut displays : Array[Display]
  mut current : Int32
  mut capturing : Array[Int32]
  mut permissions : Permissions
  mut decoding : Decoding
  mut acknowledges : Bool
  /// When the frame was sent that the viewer has not acknowledged.
  mut unacknowledged : Int64?
  // Options of the viewer.
  mut view_only : Bool
  mut show_cursor : Bool
  mut follow_cursor : Bool
  mut follow_window : Bool
  mut no_audio : Bool
  mut no_clipboard : Bool
  mut file_clipboard : Bool
  mut lock_at_end : Bool
  /// What the last `Streams` said.
  mut streams : Streams
  mut blocking : Bool
  /// Input was passed on, so something may be held down.
  mut touched : Bool
  /// Cursors the viewer has.
  cursors : Map[UInt64, Unit]
  /// The display it was last told to follow to.
  mut followed : Int32?
  mut audio_format : (UInt32, UInt32)?
}

///|
/// A connection without a login is closed after this long, as in RustDesk.
const LOGIN_TIMEOUT : Int64 = 180_000

///|
/// So is one that says nothing for this long, for viewers answer probes.
const SILENCE_TIMEOUT : Int64 = 30_000

///|
/// RustDesk's limit for messages before the login.
const MAX_BEFORE_LOGIN : Int32 = 128 * 1024

///|
/// RustDesk sends on when a viewer does not acknowledge a frame for this long.
const ACKNOWLEDGE_TIMEOUT : Int64 = 3000

///|
/// Everyone who controls a machine at the same time shares `quality`, and all its
/// connections share `access`. Fails if there is no randomness.
pub fn Host::Host(
  config : Config,
  access~ : Access,
  quality~ : QualityControl,
  now~ : Int64,
) -> Host raise @handshake.HandshakeError {
  let challenge = access.challenge()
  let host = {
    id: access.connect(),
    access,
    quality,
    machine: config.machine,
    address: config.address,
    idle_limit: config.idle_minutes.map(n => n.max(1).to_int64() * 60_000),
    challenge,
    started_at: now,
    state: Waiting,
    outgoing: [],
    caller: None,
    key: { viewer: "", name: "", session_id: 0, },
    session: None,
    files: None,
    file_messages: [],
    option: None,
    announced: false,
    received_at: now,
    active_at: now,
    probe: None,
    delay: 0,
    displays: config.displays.copy(),
    current: in_range(config.primary, config.displays),
    capturing: [],
    permissions: config.permissions,
    decoding: Decoding::assumed(),
    acknowledges: false,
    unacknowledged: None,
    view_only: false,
    show_cursor: false,
    follow_cursor: false,
    follow_window: false,
    no_audio: false,
    no_clipboard: false,
    file_clipboard: false,
    lock_at_end: false,
    streams: {
      cursor: false,
      cursor_position: false,
      focus: false,
      clipboard: false,
      audio: false,
    },
    blocking: false,
    touched: false,
    cursors: Map([]),
    followed: None,
    audio_format: None,
  }
  host.queue(Hash(@proto.Hash(access.salt, challenge)))
  host
}

///|
fn in_range(index : Int32, displays : Array[Display]) -> Int32 {
  if index >= 0 && index < displays.length() {
    index
  } else {
    0
  }
}

///|
/// Takes one decrypted message. What we do not know or handle, and what the
/// viewer may not do, is ignored. Before the login only that and closing count.
pub fn Host::receive(
  self : Host,
  message : BytesView,
  now~ : Int64,
) -> Array[Event] {
  if self.state is Closed {
    return []
  }
  let logged_in = self.state is LoggedIn
  if !logged_in && message.length() > MAX_BEFORE_LOGIN {
    return self.end("Message too large")
  }
  let message : @proto.Message = @proto.decode(message) catch {
    _ => return self.end("Malformed message")
  }
  self.received_at = now
  if self.session is Some(session) &&
    (session.owner == self.id || self.files is Some(_)) {
    session.seen = now
  }
  match message.union {
    Misc({ union: CloseReason(_), }) => {
      self.forget_session()
      self.end("Peer close")
    }
    TestDelay(probe) => {
      self.on_probe(probe, now)
      []
    }
    LoginRequest(request) if !logged_in => self.on_login(request, now)
    Auth_2Fa(answer) if self.state is NeedsCode =>
      self.on_code(answer.code, now)
    union if logged_in => self.on_session_message(union, now)
    _ => []
  }
}

///|
/// Call this once a second. It sends the probes that measure the network and
/// keep the connection alive, and notices when the viewer is gone.
pub fn Host::tick(self : Host, now~ : Int64) -> Array[Event] {
  let logged_in = self.state is LoggedIn
  if self.state is Closed {
    return []
  }
  if now - self.received_at >= SILENCE_TIMEOUT ||
    (!logged_in && now - self.started_at >= LOGIN_TIMEOUT) {
    // Without a word to the viewer, which then connects again by itself.
    return self.end("Timeout")
  }
  if logged_in && self.idle_limit is Some(limit) && now - self.active_at > limit {
    return self.close(reason="Connection failed due to inactivity")
  }
  match self.probe {
    None => {
      self.probe = Some(now)
      let probe : @proto.TestDelay = Default::default()
      probe.last_delay = self.delay.to_uint()
      probe.target_bitrate = self.quality.bitrate().reinterpret_as_uint()
      self.queue(TestDelay(probe))
    }
    Some(sent) if logged_in =>
      self.quality.on_waiting(self.id, elapsed=now - sent, now~)
    Some(_) => ()
  }
  []
}

///|
/// The messages to send since the last call, encoded but not encrypted.
pub fn Host::take_outgoing(self : Host) -> Array[Bytes] {
  let outgoing = self.outgoing
  self.outgoing = []
  outgoing
}

///|
pub fn Host::is_logged_in(self : Host) -> Bool {
  self.state is LoggedIn
}

///|
pub fn Host::is_closed(self : Host) -> Bool {
  self.state is Closed
}

///|
/// This connection's number in the `QualityControl`.
pub fn Host::id(self : Host) -> Int32 {
  self.id
}

///|
/// Who asked last to log in.
pub fn Host::caller(self : Host) -> Caller? {
  self.caller
}

///|
/// Milliseconds the last probe took.
pub fn Host::delay(self : Host) -> Int64 {
  self.delay
}

///|
/// For `choose_codec`.
pub fn Host::decoding(self : Host) -> Decoding {
  self.decoding
}

///|
/// The displays to send video of.
pub fn Host::capturing(self : Host) -> Array[Int32] {
  self.capturing.copy()
}

///|
/// Whether to send a frame now. Viewers can ask to acknowledge each one.
pub fn Host::wants_video(self : Host, now~ : Int64) -> Bool {
  self.state is LoggedIn &&
  !self.capturing.is_empty() &&
  (match self.unacknowledged {
    Some(sent) => now - sent >= ACKNOWLEDGE_TIMEOUT
    None => true
  })
}

///|
fn Host::on_probe(self : Host, probe : @proto.TestDelay, now : Int64) -> Unit {
  if probe.from_client {
    if self.state is LoggedIn {
      self.queue(TestDelay(probe))
    }
  } else if self.probe is Some(sent) {
    self.probe = None
    self.delay = (now - sent).max(0).min(MAX_DELAY)
    self.quality.on_reply(self.id, delay=self.delay, now~)
  }
}

///|
fn Host::on_login(
  self : Host,
  request : @proto.LoginRequest,
  now : Int64,
) -> Array[Event] {
  let key = {
    viewer: request.my_id,
    name: request.my_name,
    session_id: request.session_id,
  }
  let files : FileLogin? = match request.union {
    FileTransfer(wanted) =>
      Some({ folder: wanted.dir, hidden: wanted.show_hidden, })
    _ => None
  }
  // Someone may be looking at the first one, about to accept it.
  if self.caller is Some(_) &&
    (
      key.viewer != self.key.viewer ||
      key.name != self.key.name ||
      files != self.files
    ) {
    return self.refuse("Connection not allowed")
  }
  let caller = {
    id: clean(request.my_id),
    name: clean(request.my_name),
    platform: clean(request.my_platform),
    version: clean(request.version),
    address: self.address,
    files: files is Some(_),
  }
  self.state = Waiting
  self.caller = Some(caller)
  self.key = key
  self.files = files
  self.acknowledges = request.video_ack_required
  if request.option is Some(option) {
    self.option = Some(option)
  }
  match request.union {
    NotSet => ()
    FileTransfer(_) =>
      if !self.permissions.file {
        return self.refuse(NO_FILES)
      }
    ViewCamera(_) => return self.refuse("No permission of viewing camera")
    Terminal(_) => return self.refuse("No permission of terminal")
    PortForward(_) => return self.refuse("No permission of IP tunneling")
  }
  if request.username != self.access.id && !is_direct_address(request.username) {
    return self.refuse("Offline")
  }
  if self.access.approval is Click ||
    (self.access.approval is Both && !self.access.has_password()) {
    if @session.version_number(request.version) >= ANSWERS_APPROVAL {
      self.queue_error("No Password Access")
    }
    return self.ask_approval([])
  }
  // Some viewers ask their user for the password only now.
  if request.password.length() == 0 {
    return self.ask_approval([])
  }
  if self.access.passwords.refusal(self.address, now) is Some(reason) {
    self.queue_error(reason)
    return [LoginRefused(reason)]
  }
  let session = self.access.session(key, now)
  let proof = self.access.check_password(
    request.password,
    self.challenge,
    session,
  )
  if proof is Wrong {
    self.access.passwords.failed(self.address, now)
    let events : Array[Event] = [LoginRefused("Wrong Password")]
    if self.access.wrong_password() {
      events.push(TemporaryPasswordSpent)
    }
    self.queue_error("Wrong Password")
    return self.ask_approval(events)
  }
  self.access.passwords.succeeded(self.address)
  let session = match proof {
    Temporary(hash) => {
      self.access.temporary_failures = 0
      let session = self.open_session(now)
      session.password = Some(hash)
      session.second_factor = false
      // Probes keep it alive while the viewer looks for its code.
      self.session = Some(session)
      Some(session)
    }
    _ => session
  }
  if self.access.second_factor is Some(_) &&
    !(session is Some({ second_factor: true, .. })) {
    self.state = NeedsCode
    self.queue_error("2FA Required")
    return []
  }
  self.log_in(caller, now)
}

///|
/// The first version that shows that it waits for approval.
const ANSWERS_APPROVAL : Int64 = 1002000

///|
fn Host::on_code(self : Host, code : String, now : Int64) -> Array[Event] {
  let access = self.access
  if access.codes.refusal(self.address, now) is Some(reason) {
    self.queue_error(reason)
    return [LoginRefused(reason)]
  }
  let accepted = match access.second_factor {
    Some(secret) => check_totp(secret, code, used=access.used_code, now~)
    // It was turned off meanwhile.
    None => Some(access.used_code)
  }
  guard accepted is Some(step) && self.caller is Some(caller) else {
    access.codes.failed(self.address, now)
    self.queue_error("Wrong 2FA Code")
    return [LoginRefused("Wrong 2FA Code")]
  }
  access.used_code = step
  access.codes.succeeded(self.address)
  let session = self.open_session(now)
  session.second_factor = true
  self.log_in(caller, now)
}

///|
fn Host::ask_approval(self : Host, events : Array[Event]) -> Array[Event] {
  if self.access.approval != Password &&
    !self.announced &&
    self.caller is Some(caller) {
    self.announced = true
    events.push(ApprovalNeeded(caller))
  }
  events
}

///|
/// Refuses and closes.
fn Host::refuse(self : Host, reason : String) -> Array[Event] {
  self.queue_error(reason)
  let events : Array[Event] = [LoginRefused(reason)]
  events.append(self.end(reason))
  events
}

///|
fn Host::log_in(self : Host, caller : Caller, now : Int64) -> Array[Event] {
  if self.files is Some(_) {
    // It may have been taken away while someone decided.
    if !self.permissions.file {
      return self.refuse(NO_FILES)
    }
  } else if self.displays.is_empty() {
    return self.refuse("No displays")
  }
  let events : Array[Event] = []
  // One-time means gone once somebody is in, whichever way that was.
  if self.access.spend_temporary() {
    events.push(TemporaryPasswordSpent)
  }
  self.access.passwords.prove(self.address)
  self.access.codes.prove(self.address)
  self.session = Some(self.open_session(now))
  self.state = LoggedIn
  self.active_at = now
  if self.files is None {
    self.quality.join(self.id, now~)
  }
  let response : @proto.LoginResponse = Default::default()
  response.union = PeerInfo(self.peer_info())
  self.queue(LoginResponse(response))
  // Viewers take everything as allowed. RustDesk sends these before the login,
  // when they are nobody's business.
  for permission in all_permissions {
    if !self.permits(permission) {
      self.queue_permission(permission, false)
    }
  }
  self.queue_permission(PrivacyMode, false)
  events.push(LoggedIn(caller))
  if self.files is Some(_) {
    self.option = None
    return events
  }
  self.capturing = [self.current]
  events.push(Capture(self.capturing.copy()))
  events.push(KeyFrameNeeded(self.capturing.copy()))
  if self.option is Some(option) {
    self.option = None
    if option.supported_decoding is Some(decoding) {
      self.decoding = Decoding::of_message(decoding)
      option.supported_decoding = None
    }
    self.on_option(option, events)
  }
  events.push(DecodingChanged)
  self.update_streams(events)
  events
}

///|
fn Host::peer_info(self : Host) -> @proto.PeerInfo {
  let machine = self.machine
  let info : @proto.PeerInfo = Default::default()
  info.username = machine.username
  info.hostname = machine.hostname
  info.platform = machine.platform
  info.version = machine.version
  if self.files is Some(_) {
    if @session.version_number(machine.version) <
      @session.version_number(RESUMES_FROM) {
      info.version = RESUMES_FROM
    }
    info.features = Some(Default::default())
    info.platform_additions = machine.additions
    return info
  }
  info.displays = self.displays.map(display => display.message())
  info.current_display = self.current
  info.features = Some(Default::default())
  info.platform_additions = machine.additions
  info.resolutions = Some(self.displays[self.current].supported())
  let encoding : @proto.SupportedEncoding = Default::default()
  encoding.vp8 = machine.encoders.contains(VP8)
  encoding.av1 = machine.encoders.contains(AV1)
  encoding.h264 = machine.encoders.contains(H264)
  encoding.h265 = machine.encoders.contains(H265)
  let i444 : @proto.CodecAbility = Default::default()
  i444.vp9 = machine.full_colour.contains(VP9)
  i444.av1 = machine.full_colour.contains(AV1)
  encoding.i444 = Some(i444)
  info.encoding = Some(encoding)
  info
}

///|
/// Ends the session without a word to the viewer.
fn Host::end(self : Host, reason : String, lock~ : Bool = true) -> Array[Event] {
  if self.state is Closed {
    return []
  }
  let events : Array[Event] = []
  let logged_in = self.state is LoggedIn
  self.state = Closed
  self.file_messages = []
  if logged_in {
    self.quality.leave(self.id, now=self.received_at)
    self.stop_input(events)
    // Not when the viewer is back on another connection already.
    if lock &&
      self.lock_at_end &&
      self.permissions.keyboard &&
      self.session is Some(session) &&
      session.owner == self.id {
      events.push(LockScreen)
    }
  }
  events.push(Closed(reason))
  events
}

///|
/// The session ended on purpose, so coming back takes a full login.
fn Host::forget_session(self : Host) -> Unit {
  if self.session is Some(session) && session.owner == self.id {
    self.access.sessions.remove(self.key)
  }
}

///|
fn Host::stop_input(self : Host, events : Array[Event]) -> Unit {
  if self.blocking {
    self.blocking = false
    events.push(BlockInput(false))
  }
  if self.touched {
    self.touched = false
    events.push(ReleaseInput)
  }
}

///|
fn Host::allows_input(self : Host) -> Bool {
  self.permissions.keyboard && !self.view_only
}

///|
/// In both directions only with input, as RustDesk has it for sending: whoever
/// may only watch should not reach the clipboard.
fn Host::allows_clipboard(self : Host) -> Bool {
  self.permissions.clipboard && !self.no_clipboard && self.allows_input()
}

///|
fn Host::update_streams(self : Host, events : Array[Event]) -> Unit {
  let audio = self.permissions.audio && !self.no_audio
  let streams = {
    cursor: self.allows_input() || self.show_cursor,
    cursor_position: self.show_cursor || self.follow_cursor,
    focus: self.follow_window && self.capturing.length() == 1,
    clipboard: self.allows_clipboard(),
    audio,
  }
  if streams != self.streams {
    if audio && !self.streams.audio && self.audio_format is Some(format) {
      self.queue_audio_format(format)
    }
    self.streams = streams
    events.push(Streams(streams))
  }
}

///|
fn Host::queue(self : Host, union : @proto.Message_Union) -> Unit {
  self.outgoing.push(
    @proto.encode(@proto.Message(union~)) catch {
      // Writing to memory does not fail.
      _ => abort("unreachable")
    },
  )
}

///|
fn Host::queue_misc(self : Host, union : @proto.Misc_Union) -> Unit {
  self.queue(Misc(@proto.Misc(union~)))
}

///|
fn Host::queue_error(self : Host, reason : String) -> Unit {
  let response : @proto.LoginResponse = Default::default()
  response.union = Error(reason)
  self.queue(LoginResponse(response))
}

///|
fn Host::queue_permission(
  self : Host,
  permission : @proto.PermissionInfo_Permission,
  enabled : Bool,
) -> Unit {
  self.queue_misc(PermissionInfo(@proto.PermissionInfo(permission, enabled)))
}

///|
fn Host::queue_audio_format(self : Host, format : (UInt32, UInt32)) -> Unit {
  self.queue_misc(AudioFormat(@proto.AudioFormat(format.0, format.1)))
}
