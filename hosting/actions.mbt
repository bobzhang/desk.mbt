///|
/// Someone at the machine lets the viewer in. It needs no code then.
pub fn Host::accept(self : Host, now~ : Int64) -> Array[Event] raise HostError {
  guard self.state is (Waiting | NeedsCode) &&
    self.access.approval != Password &&
    self.announced &&
    self.caller is Some(caller) else {
    raise NotWanted
  }
  self.log_in(caller, now)
}

///|
/// Ends the session or turns the viewer away. RustDesk connects again by itself
/// unless the reason has a word like "manually", "failed" or "not allowed".
/// `lock` is whether to lock the screen if the viewer asked for that.
pub fn Host::close(
  self : Host,
  reason~ : String = "Closed manually by the peer",
  lock~ : Bool = true,
) -> Array[Event] {
  if self.state is Closed {
    return []
  }
  self.queue_misc(CloseReason(reason))
  self.forget_session()
  self.end(reason, lock~)
}

///|
/// The connection broke. The viewer may come back within 30 seconds without a
/// new code.
pub fn Host::lost(self : Host) -> Array[Event] {
  self.end("Connection lost")
}

///|
/// What a viewer may do that has not logged in counts from its login on.
/// `PrivacyMode` is always denied.
pub fn Host::set_permission(
  self : Host,
  permission : @proto.PermissionInfo_Permission,
  allowed : Bool,
) -> Array[Event] raise HostError {
  let old = self.permissions
  self.permissions = match permission {
    Keyboard => { ..old, keyboard: allowed, }
    Clipboard => { ..old, clipboard: allowed, }
    Audio => { ..old, audio: allowed, }
    File => { ..old, file: allowed, }
    Restart => { ..old, restart: allowed, }
    Recording => { ..old, recording: allowed, }
    BlockInput => { ..old, block_input: allowed, }
    PrivacyMode | Unknown(_) => raise BadOption("permission")
  }
  let events : Array[Event] = []
  guard self.state is LoggedIn && self.permissions != old else { return events }
  if self.files is Some(_) {
    if !self.permissions.file {
      // Nothing is left that it could do, and what is on its way must not go out.
      self.outgoing.clear()
      // With these words RustDesk's viewers do not come back by themselves.
      return self.close(reason="File transfer is not allowed any more")
    }
    self.queue_permission(permission, allowed)
    return events
  }
  self.queue_permission(permission, allowed)
  if !self.permissions.keyboard {
    self.stop_input(events)
  } else if !self.permissions.block_input && self.blocking {
    self.blocking = false
    events.push(BlockInput(false))
  }
  self.update_streams(events)
  events
}

///|
pub fn Host::permissions(self : Host) -> Permissions {
  self.permissions
}

///|
let all_permissions : Array[@proto.PermissionInfo_Permission] = [
  Keyboard,
  Clipboard,
  Audio,
  File,
  Restart,
  Recording,
  BlockInput,
]

///|
fn Host::permits(
  self : Host,
  permission : @proto.PermissionInfo_Permission,
) -> Bool {
  let permissions = self.permissions
  match permission {
    Keyboard => permissions.keyboard
    Clipboard => permissions.clipboard
    Audio => permissions.audio
    File => permissions.file
    Restart => permissions.restart
    Recording => permissions.recording
    BlockInput => permissions.block_input
    PrivacyMode | Unknown(_) => false
  }
}

///|
/// Displays came or went, or are known only now. The viewer goes on with those
/// of its displays that still have a number, or with the `primary`.
pub fn Host::set_displays(
  self : Host,
  displays : Array[Display],
  primary~ : Int32 = 0,
) -> Array[Event] {
  // Not for a viewer that chose to see none.
  let watching = !self.capturing.is_empty() || self.displays.is_empty()
  self.displays = displays.copy()
  let events : Array[Event] = []
  if !(self.state is LoggedIn) {
    self.current = in_range(primary, displays)
    return events
  }
  if self.files is Some(_) {
    return events
  }
  if !self.has_display(self.current) {
    self.current = in_range(primary, displays)
  }
  self.followed = None
  let info : @proto.PeerInfo = Default::default()
  info.displays = displays.map(display => display.message())
  self.queue(PeerInfo(info))
  let kept = self.capturing.filter(index => self.has_display(index))
  if kept.is_empty() && watching && !displays.is_empty() {
    kept.push(self.current)
  }
  if kept != self.capturing {
    self.capturing = kept
    events.push(Capture(kept.copy()))
    self.update_streams(events)
  }
  // The same number may be another display now.
  if !kept.is_empty() {
    events.push(KeyFrameNeeded(kept.copy()))
  }
  events
}

///|
/// A display moved or has another size.
pub fn Host::update_display(
  self : Host,
  index : Int32,
  display : Display,
) -> Array[Event] raise HostError {
  guard self.has_display(index) else { raise NoSuchDisplay(index) }
  self.displays[index] = display
  guard self.state is LoggedIn && self.files is None else { return [] }
  self.queue_display(index)
  if self.capturing.contains(index) {
    [KeyFrameNeeded([index])]
  } else {
    []
  }
}

///|
/// Video of one display. `pts` is in milliseconds. A display the viewer does not
/// want, perhaps no longer, is left out.
pub fn Host::send_video(
  self : Host,
  display : Int32,
  codec : Codec,
  frames : Array[@proto.EncodedVideoFrame],
  now~ : Int64,
) -> Unit {
  guard self.state is LoggedIn && self.capturing.contains(display) else {
    return
  }
  let frames = @proto.EncodedVideoFrames(frames)
  let union : @proto.VideoFrame_Union = match codec {
    VP8 => Vp8S(frames)
    VP9 => Vp9S(frames)
    AV1 => Av1S(frames)
    H264 => H264S(frames)
    H265 => H265S(frames)
  }
  self.queue(VideoFrame(@proto.VideoFrame(display, union~)))
  if self.acknowledges {
    self.unacknowledged = Some(now)
  }
}

///|
/// The cursor's shape. One the viewer has already goes out as its number only.
/// At most 512 by 512, which is what viewers take.
pub fn Host::send_cursor(
  self : Host,
  cursor : @session.Cursor,
) -> Unit raise HostError {
  guard cursor.width >= 1 &&
    cursor.width <= 512 &&
    cursor.height >= 1 &&
    cursor.height <= 512 &&
    cursor.hot_x >= 0 &&
    cursor.hot_x < cursor.width &&
    cursor.hot_y >= 0 &&
    cursor.hot_y < cursor.height else {
    raise BadOption("cursor")
  }
  guard self.wants(streams => streams.cursor) else { return }
  if self.cursors.contains(cursor.id) {
    self.queue(CursorId(cursor.id))
  } else {
    self.cursors[cursor.id] = ()
    self.queue(
      CursorData(
        @proto.CursorData(
          cursor.id,
          cursor.hot_x,
          cursor.hot_y,
          cursor.width,
          cursor.height,
          cursor.compressed_rgba,
        ),
      ),
    )
  }
}

///|
/// In the desktop, on a Mac in points. A viewer that follows the cursor is told when it reaches
/// another display.
pub fn Host::send_cursor_position(self : Host, x : Int32, y : Int32) -> Unit {
  guard self.wants(streams => streams.cursor_position) else { return }
  if self.follow_cursor {
    let at = self.displays.search_by(display => {
      let scale = display.scale
      is_within(x, display.x, display.width.to_double() / scale) &&
      is_within(y, display.y, display.height.to_double() / scale)
    })
    if at is Some(index) {
      self.follow(index)
    }
  }
  if self.show_cursor {
    let (x, y) = self.to_pixels(x, y)
    self.queue(CursorPosition(@proto.CursorPosition(x, y)))
  }
}

///|
/// The window in front is on this display now.
pub fn Host::send_focus(self : Host, display : Int32) -> Unit {
  if self.wants(streams => streams.focus) && self.has_display(display) {
    self.follow(display)
  }
}

///|
/// Tells the viewer once; it then switches by itself. One that shows several
/// displays sees it anyway.
fn Host::follow(self : Host, display : Int32) -> Unit {
  guard self.capturing.length() == 1 else { return }
  if display == self.current {
    self.followed = None
  } else if self.followed != Some(display) {
    self.followed = Some(display)
    self.queue_misc(FollowCurrentDisplay(display))
  }
}

///|
/// The machine's clipboard. A viewer that does not know several formats gets the
/// text only.
pub fn Host::send_clipboard(
  self : Host,
  entries : Array[@proto.Clipboard],
) -> Unit {
  guard self.wants(streams => streams.clipboard) && self.caller is Some(caller) else {
    return
  }
  let version = @session.version_number(caller.version)
  let several = match caller.platform {
    "" | "iOS" => false
    "Android" => version >= 1003030
    _ => version >= 1003000
  }
  if several {
    if !entries.is_empty() {
      self.queue(MultiClipboards(@proto.MultiClipboards(entries)))
    }
  } else if entries.iter().find_first(entry => entry.format is Text)
    is Some(text) {
    self.queue(Clipboard(text))
  }
}

///|
/// The format of the audio from now on. It is kept for when the viewer wants
/// audio later.
pub fn Host::set_audio_format(
  self : Host,
  sample_rate~ : UInt32,
  channels~ : UInt32,
) -> Unit {
  self.audio_format = Some((sample_rate, channels))
  if self.wants(streams => streams.audio) {
    self.queue_audio_format((sample_rate, channels))
  }
}

///|
/// One Opus packet.
pub fn Host::send_audio(self : Host, packet : Bytes) -> Unit {
  if self.wants(streams => streams.audio) {
    self.queue(AudioFrame(@proto.AudioFrame(packet)))
  }
}

///|
fn Host::wants(self : Host, stream : (Streams) -> Bool) -> Bool {
  self.state is LoggedIn && stream(self.streams)
}

///|
pub fn Host::send_chat(self : Host, text : String) -> Unit {
  if self.state is LoggedIn {
    self.queue_misc(ChatMessage(@proto.ChatMessage(text)))
  }
}

///|
/// The viewer shows it in a window. RustDesk's kinds include "info", "warning"
/// and "error", and "custom-nocancel" for one with only an OK button.
pub fn Host::send_message_box(
  self : Host,
  kind~ : String,
  title~ : String,
  text~ : String,
) -> Unit {
  if self.state is LoggedIn {
    self.queue(MessageBox(@proto.MessageBox(kind, title, text, "")))
  }
}

///|
/// `Event::BlockInput(on)` could not be done.
pub fn Host::block_input_failed(
  self : Host,
  on : Bool,
  details : String,
) -> Unit {
  guard self.state is LoggedIn else { return }
  let state : @proto.BackNotification_BlockInputState = if on {
    BlkOnFailed
  } else {
    BlkOffFailed
  }
  self.queue_notice(BlockInputState(state), details)
}
