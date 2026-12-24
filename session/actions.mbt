///|
/// Logs in with this password, or asks the host's user to accept if it is empty.
/// Before the host has sent its salt it is only kept until then.
pub fn Viewer::login(
  self : Viewer,
  password : String,
) -> Unit raise SessionError {
  match self.state {
    Closed => raise Closed
    LoggedIn => raise NotWanted
    WaitingForHash => self.password = password
    LoggingIn | NeedsCode => {
      self.state = LoggingIn
      self.salted = if password == "" { b"" } else { salt(password, self.hash) }
      self.queue_login()
    }
  }
}

///|
pub fn Viewer::submit_2fa(
  self : Viewer,
  code : String,
) -> Unit raise SessionError {
  match self.state {
    Closed => raise Closed
    NeedsCode => self.queue(Auth_2Fa(@proto.Auth2FA(code, b"", false)))
    _ => raise NotWanted
  }
}

///|
/// Sends any other message, such as input or a clipboard.
pub fn Viewer::send(
  self : Viewer,
  message : @proto.Message,
) -> Unit raise SessionError {
  self.check_logged_in()
  self.outgoing.push(encode(message))
}

///|
/// Shows only this display.
pub fn Viewer::switch_display(
  self : Viewer,
  index : Int32,
) -> Unit raise SessionError {
  self.check_logged_in()
  self.check_display(index)
  let switch : @proto.SwitchDisplay = Default::default()
  switch.display = index
  self.queue_misc(SwitchDisplay(switch))
  // From 1.2.4 the old display goes on until this names the ones to keep.
  if self.peer_version >= MANY_DISPLAYS {
    self.queue_misc(CaptureDisplays(@proto.CaptureDisplays([], [], [index])))
  }
}

///|
/// Shows exactly these displays at once. Needs a host from 1.2.4 on.
pub fn Viewer::capture_displays(
  self : Viewer,
  indexes : Array[Int32],
) -> Unit raise SessionError {
  self.check_logged_in()
  guard self.peer_version >= MANY_DISPLAYS else { raise Unsupported }
  guard indexes.length() > 0 else { raise BadOption("no displays") }
  for index in indexes {
    self.check_display(index)
  }
  self.queue_misc(CaptureDisplays(@proto.CaptureDisplays([], [], indexes)))
}

///|
/// Asks for a key frame, for example after a decoding error.
pub fn Viewer::refresh_video(
  self : Viewer,
  index : Int32,
) -> Unit raise SessionError {
  self.check_logged_in()
  self.check_display(index)
  self.queue_refresh(index)
}

///|
fn Viewer::queue_refresh(self : Viewer, index : Int32) -> Unit {
  if self.peer_version >= MANY_DISPLAYS {
    self.queue_misc(RefreshVideoDisplay(index))
  } else {
    self.queue_misc(RefreshVideo(true))
  }
}

///|
/// Tells the host that one `Event::Video` was handled. Does nothing unless
/// `Config::acknowledge_video` is set.
pub fn Viewer::video_received(self : Viewer) -> Unit {
  if self.config.acknowledge_video && self.state is LoggedIn {
    self.queue_misc(VideoReceived(true))
  }
}

///|
/// The setters work at any time. Before the login the host learns of the change
/// with the next login request.
pub fn Viewer::set_quality(
  self : Viewer,
  quality : Quality,
) -> Unit raise SessionError {
  check_quality(quality)
  self.quality = quality
  let option : @proto.OptionMessage = Default::default()
  put_quality(option, quality)
  self.queue_option(option)
}

///|
/// From 5 to 120. A slow decoder still lowers it: see `adjust_fps`.
pub fn Viewer::set_fps(self : Viewer, fps : Int32) -> Unit raise SessionError {
  check_fps(fps)
  self.fps = Some(fps)
  // The host now has this value, so the next automatic limit is news again.
  self.pacing.last = None
  self.queue_fps(fps)
}

///|
fn Viewer::queue_fps(self : Viewer, fps : Int32) -> Unit {
  let option : @proto.OptionMessage = Default::default()
  option.custom_fps = fps
  self.queue_option(option)
}

///|
/// Replaces the codecs on offer, for example when one turns out not to work.
pub fn Viewer::set_decoders(self : Viewer, decoders : Array[Codec]) -> Unit {
  self.decoders = decoders.copy()
  let option : @proto.OptionMessage = Default::default()
  option.supported_decoding = Some(self.decoding())
  self.queue_option(option)
}

///|
pub fn Viewer::set_toggle(self : Viewer, toggle : Toggle, on : Bool) -> Unit {
  self.toggles.retain(other => other != toggle)
  if on {
    self.toggles.push(toggle)
  }
  let option : @proto.OptionMessage = Default::default()
  let view_only = self.is_on(ViewOnly)
  match toggle {
    FollowRemoteCursor => option.follow_remote_cursor = yes_no(on)
    FollowRemoteWindow => option.follow_remote_window = yes_no(on)
    DisableAudio => option.disable_audio = yes_no(on)
    ViewOnly => {
      option.disable_keyboard = yes_no(on)
      option.disable_clipboard = yes_no(on || self.is_on(DisableClipboard))
      option.show_remote_cursor = yes_no(on || self.is_on(ShowRemoteCursor))
      option.lock_after_session_end = yes_no(
        !on && self.is_on(LockAfterSessionEnd),
      )
    }
    // Kept for when view-only ends.
    _ if view_only => return
    ShowRemoteCursor => option.show_remote_cursor = yes_no(on)
    DisableClipboard => option.disable_clipboard = yes_no(on)
    LockAfterSessionEnd => option.lock_after_session_end = yes_no(on)
  }
  self.queue_option(option)
}

///|
/// Picks one of `Peer::windows_sessions`. For another than the current one the
/// host drops the connection, and the caller connects again.
pub fn Viewer::select_windows_session(
  self : Viewer,
  id : UInt32,
) -> Unit raise SessionError {
  self.check_logged_in()
  self.queue_misc(SelectedSid(id))
}

///|
/// Ends the session. Send what is left, then close the connection.
pub fn Viewer::close(self : Viewer) -> Unit {
  if !(self.state is Closed) {
    self.queue_misc(CloseReason(""))
    self.state = Closed
  }
}

///|
/// The first version that sends several displays at once.
const MANY_DISPLAYS : Int64 = 1002040

///|
fn Viewer::check_logged_in(self : Viewer) -> Unit raise SessionError {
  match self.state {
    LoggedIn => ()
    Closed => raise Closed
    _ => raise NotLoggedIn
  }
}

///|
fn Viewer::check_display(
  self : Viewer,
  index : Int32,
) -> Unit raise SessionError {
  guard self.has_display(index) else { raise NoSuchDisplay(index) }
}

///|
fn check_quality(quality : Quality) -> Unit raise SessionError {
  if quality is Custom(percent) && (percent < 1 || percent > 0xFFF) {
    raise BadOption("quality \{percent}")
  }
}

///|
fn check_fps(fps : Int32) -> Unit raise SessionError {
  guard fps >= 5 && fps <= 120 else { raise BadOption("fps \{fps}") }
}

///|
fn Viewer::queue_option(self : Viewer, option : @proto.OptionMessage) -> Unit {
  if self.state is LoggedIn {
    self.queue_misc(Option(option))
  }
}

///|
/// What the host should know from the start. It starts out balanced and with
/// everything else off.
fn Viewer::login_options(self : Viewer) -> @proto.OptionMessage {
  let option : @proto.OptionMessage = Default::default()
  if self.quality != Balanced {
    put_quality(option, self.quality)
  }
  if self.fps is Some(fps) {
    option.custom_fps = fps
  }
  let view_only = self.is_on(ViewOnly)
  let yes : (Bool) -> @proto.OptionMessage_BoolOption = on => {
    if on {
      Yes
    } else {
      NotSet
    }
  }
  option.disable_keyboard = yes(view_only)
  option.show_remote_cursor = yes(view_only || self.is_on(ShowRemoteCursor))
  option.follow_remote_cursor = yes(self.is_on(FollowRemoteCursor))
  option.follow_remote_window = yes(self.is_on(FollowRemoteWindow))
  option.lock_after_session_end = yes(
    !view_only && self.is_on(LockAfterSessionEnd),
  )
  option.disable_audio = yes(self.is_on(DisableAudio))
  option.disable_clipboard = yes(view_only || self.is_on(DisableClipboard))
  option.supported_decoding = Some(self.decoding())
  option
}

///|
fn put_quality(option : @proto.OptionMessage, quality : Quality) -> Unit {
  match quality {
    Low => option.image_quality = Low
    Balanced => option.image_quality = Balanced
    Best => option.image_quality = Best
    Custom(percent) => option.custom_image_quality = percent << 8
  }
}

///|
fn Viewer::decoding(self : Viewer) -> @proto.SupportedDecoding {
  let has : (Codec) -> Bool = codec => self.decoders.contains(codec)
  let decoding : @proto.SupportedDecoding = Default::default()
  decoding.ability_vp8 = if has(VP8) { 1 } else { 0 }
  decoding.ability_vp9 = if has(VP9) { 1 } else { 0 }
  decoding.ability_av1 = if has(AV1) { 1 } else { 0 }
  let i444 : @proto.CodecAbility = Default::default()
  i444.vp9 = self.config.i444 && has(VP9)
  i444.av1 = self.config.i444 && has(AV1)
  decoding.i444 = Some(i444)
  decoding.prefer = match self.config.prefer {
    Some(codec) if has(codec) =>
      match codec {
        VP8 => VP8
        VP9 => VP9
        AV1 => AV1
      }
    _ => Auto
  }
  decoding
}

///|
fn yes_no(on : Bool) -> @proto.OptionMessage_BoolOption {
  if on {
    Yes
  } else {
    No
  }
}
