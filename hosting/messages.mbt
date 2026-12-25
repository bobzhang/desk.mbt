///|
/// More modifiers than there are keys for them.
const MAX_MODIFIERS : Int32 = 16

///|
/// More formats than any clipboard has.
const MAX_FORMATS : Int32 = 32

///|
/// Wheels and relative movements beyond this are cut, as RustDesk does.
const MAX_STEP : Int32 = 10_000

///|
fn Host::on_session_message(
  self : Host,
  message : @proto.Message_Union,
  now : Int64,
) -> Array[Event] {
  if self.files is Some(_) {
    // Nothing else belongs to such a session. RustDesk's viewers may send it all
    // the same.
    if message is (FileAction(_) | FileResponse(_)) {
      self.active_at = now
      self.file_messages.push(@proto.Message(union=message))
    }
    return []
  }
  match message {
    MouseEvent(event) if self.allows_input() && check_mouse(event) => {
      if (event.mask & 7) <= 2 {
        let (x, y) = self.from_pixels(event.x, event.y)
        event.x = x
        event.y = y
      }
      self.on_input(Mouse(event), now)
    }
    PointerDeviceEvent(event) if self.allows_input() && is_pointer(event) =>
      self.on_input(Pointer(event), now)
    KeyEvent(event) if self.allows_input() && is_key(event) =>
      self.on_input(Key(event), now)
    Clipboard(clipboard) => self.on_clipboard([clipboard])
    MultiClipboards(all) => self.on_clipboard(all.clipboards)
    Cliprdr(clip) if self.permissions.file &&
      self.file_clipboard &&
      self.allows_clipboard() => [FileClipboard(clip)]
    Misc(misc) => self.on_misc(misc.union, now)
    VoiceCallRequest({ is_connect: true, req_timestamp, }) => {
      let answer = @proto.VoiceCallResponse::VoiceCallResponse(
        false, req_timestamp, now,
      )
      self.queue(VoiceCallResponse(answer))
      []
    }
    ScreenshotRequest(request) => {
      let answer = @proto.ScreenshotResponse::ScreenshotResponse(
        request.sid,
        "Not supported",
        b"",
      )
      self.queue(ScreenshotResponse(answer))
      []
    }
    _ => []
  }
}

///|
fn Host::on_input(self : Host, event : Event, now : Int64) -> Array[Event] {
  self.touched = true
  self.active_at = now
  [event]
}

///|
/// Cuts what is too far and refuses what makes no sense.
fn check_mouse(event : @proto.MouseEvent) -> Bool {
  guard event.mask >= 0 && event.modifiers.length() <= MAX_MODIFIERS else {
    return false
  }
  match event.mask & 7 {
    // Moved, pressed and released.
    0 | 1 | 2 => is_position(event.x) && is_position(event.y)
    // Wheel, trackpad and moved from where it was.
    3 | 4 | 5 => {
      event.x = event.x.max(-MAX_STEP).min(MAX_STEP)
      event.y = event.y.max(-MAX_STEP).min(MAX_STEP)
      true
    }
    _ => false
  }
}

///|
/// The display the viewer shows, if it counts several pixels for a point. Only
/// for a Mac: viewers divide by the scale of a Linux machine themselves.
fn Host::dense_display(self : Host) -> Display? {
  guard self.machine.platform == "Mac OS" &&
    self.displays.get(self.current) is Some(display) &&
    display.scale > 1 else {
    return None
  }
  Some(display)
}

///|
/// A Mac places its displays and its pointer in points, but viewers count the
/// pixels of the display they show, from its origin.
fn Host::from_pixels(self : Host, x : Int32, y : Int32) -> (Int32, Int32) {
  guard self.dense_display()
    is Some({ x: left, y: top, width, height, scale, .. }) &&
    is_within(x, left, width.to_double()) &&
    is_within(y, top, height.to_double()) else {
    return (x, y)
  }
  (
    left + ((x - left).to_double() / scale).to_int(),
    top + ((y - top).to_double() / scale).to_int(),
  )
}

///|
/// The other way, for the position of the cursor.
fn Host::to_pixels(self : Host, x : Int32, y : Int32) -> (Int32, Int32) {
  guard self.dense_display()
    is Some({ x: left, y: top, width, height, scale, .. }) &&
    is_within(x, left, width.to_double() / scale) &&
    is_within(y, top, height.to_double() / scale) else {
    return (x, y)
  }
  (
    left + ((x - left).to_double() * scale).to_int(),
    top + ((y - top).to_double() * scale).to_int(),
  )
}

///|
fn is_within(at : Int32, from : Int32, size : Double) -> Bool {
  at >= from && at.to_double() - from.to_double() < size
}

///|
fn is_pointer(event : @proto.PointerDeviceEvent) -> Bool {
  guard event.modifiers.length() <= MAX_MODIFIERS else { return false }
  match event.union {
    TouchEvent({ union: ScaleUpdate(_), }) => true
    TouchEvent({ union: PanStart(at), }) =>
      is_position(at.x) && is_position(at.y)
    TouchEvent({ union: PanUpdate(by), }) =>
      is_position(by.x) && is_position(by.y)
    TouchEvent({ union: PanEnd(at), }) => is_position(at.x) && is_position(at.y)
    _ => false
  }
}

///|
fn is_key(event : @proto.KeyEvent) -> Bool {
  guard event.modifiers.length() <= MAX_MODIFIERS else { return false }
  match event.union {
    NotSet | ControlKey(Unknown | Unknown1(_)) | Seq("") => false
    Unicode(code) => code <= 0x10FFFF && !(code >= 0xD800 && code <= 0xDFFF)
    _ => true
  }
}

///|
fn Host::on_clipboard(
  self : Host,
  entries : Array[@proto.Clipboard],
) -> Array[Event] {
  guard self.allows_clipboard() && entries.length() <= MAX_FORMATS else {
    return []
  }
  let good = entries.filter(is_clipboard)
  if good.is_empty() {
    []
  } else {
    [Clipboard(good)]
  }
}

///|
fn is_clipboard(entry : @proto.Clipboard) -> Bool {
  match entry.format {
    Unknown(_) => false
    ImageRgba =>
      is_side(entry.width) &&
      is_side(entry.height) &&
      (
        entry.compress ||
        entry.content.length().to_int64() ==
        entry.width.to_int64() * entry.height.to_int64() * 4
      )
    Special => entry.special_name != ""
    _ => true
  }
}

///|
fn Host::on_misc(
  self : Host,
  misc : @proto.Misc_Union,
  now : Int64,
) -> Array[Event] {
  let events : Array[Event] = []
  match misc {
    Option(option) => {
      self.on_option(option, events)
      self.update_streams(events)
    }
    SwitchDisplay(to) => self.on_switch(to, events)
    CaptureDisplays(request) => self.on_capture(request, events)
    RefreshVideo(true) => {
      self.active_at = now
      if !self.capturing.is_empty() {
        events.push(KeyFrameNeeded(self.capturing.copy()))
      }
    }
    RefreshVideoDisplay(index) => {
      self.active_at = now
      if self.capturing.contains(index) {
        events.push(KeyFrameNeeded([index]))
      }
    }
    VideoReceived(_) => self.unacknowledged = None
    ChatMessage(chat) => {
      self.active_at = now
      events.push(Chat(chat.text))
    }
    RestartRemoteDevice(true) if self.permissions.restart =>
      events.push(Restart)
    ChangeResolution(size) =>
      self.on_resolution(self.current, size.width, size.height, events)
    ChangeDisplayResolution({ display, resolution: Some(size), }) =>
      self.on_resolution(display, size.width, size.height, events)
    AutoAdjustFps(fps) if fps <= 120 =>
      self.quality.set_auto_fps(self.id, fps.reinterpret_as_int())
    ClientRecordStatus(on) => events.push(Recording(on))
    MessageQuery(query) =>
      if self.has_display(query.switch_display) {
        self.queue_display(query.switch_display)
      }
    RequestCursorData(id) if self.streams.cursor => {
      self.cursors.remove(id)
      events.push(CursorWanted(id))
    }
    TogglePrivacyMode(toggle) =>
      if toggle.on {
        self.deny_privacy(toggle.impl_key)
      } else {
        self.queue_notice(
          PrivacyModeState(PrvOffFailed),
          "Not supported",
          impl_key=toggle.impl_key,
        )
      }
    _ => ()
  }
  events
}

///|
fn Host::deny_privacy(self : Host, impl_key : String) -> Unit {
  self.queue_notice(PrivacyModeState(PrvOnFailedDenied), "", impl_key~)
}

///|
fn Host::on_option(
  self : Host,
  option : @proto.OptionMessage,
  events : Array[Event],
) -> Unit {
  match option.image_quality {
    NotSet =>
      if option.custom_image_quality > 0 {
        self.quality.set_quality(self.id, option.custom_image_quality)
      }
    Low => self.quality.set_quality(self.id, 2)
    Balanced => self.quality.set_quality(self.id, 3)
    Best => self.quality.set_quality(self.id, 4)
    Unknown(_) => ()
  }
  self.quality.set_fps(self.id, option.custom_fps)
  if option.supported_decoding is Some(decoding) {
    let decoding = Decoding::of_message(decoding)
    if decoding != self.decoding {
      self.decoding = decoding
      events.push(DecodingChanged)
    }
  }
  self.lock_at_end = chosen(option.lock_after_session_end, self.lock_at_end)
  self.show_cursor = chosen(option.show_remote_cursor, self.show_cursor)
  self.follow_cursor = chosen(option.follow_remote_cursor, self.follow_cursor)
  self.follow_window = chosen(option.follow_remote_window, self.follow_window)
  self.no_audio = chosen(option.disable_audio, self.no_audio)
  self.no_clipboard = chosen(option.disable_clipboard, self.no_clipboard)
  self.file_clipboard = chosen(option.enable_file_transfer, self.file_clipboard)
  self.view_only = chosen(option.disable_keyboard, self.view_only)
  if self.view_only {
    self.stop_input(events)
  }
  match option.block_input {
    Yes | No as wanted => {
      let on = wanted is Yes
      if !(self.allows_input() && self.permissions.block_input) {
        self.block_input_failed(on, "No permission")
      } else if on != self.blocking {
        self.blocking = on
        events.push(BlockInput(on))
      }
    }
    _ => ()
  }
  // How viewers before 1.2.4 ask for it.
  if option.privacy_mode is Yes {
    self.deny_privacy("")
  }
}

///|
fn chosen(option : @proto.OptionMessage_BoolOption, old : Bool) -> Bool {
  match option {
    Yes => true
    No => false
    NotSet | Unknown(_) => old
  }
}

///|
/// The first version that names all displays it wants. Before, a switch also
/// ends the display shown so far.
const MANY_DISPLAYS : Int64 = 1002040

///|
fn Host::on_switch(
  self : Host,
  to : @proto.SwitchDisplay,
  events : Array[Event],
) -> Unit {
  let index = to.display
  guard self.has_display(index) && index != self.current else { return }
  let old = self.current
  self.current = index
  self.followed = None
  let many = self.caller is Some(caller) &&
    @session.version_number(caller.version) >= MANY_DISPLAYS
  let wanted = self.capturing.filter(i => many || i != old)
  if !wanted.contains(index) {
    wanted.push(index)
  }
  self.capture(wanted, events)
  if to.width != 0 && to.height != 0 {
    self.on_resolution(index, to.width, to.height, events)
  }
  self.queue_display(index)
}

///|
/// Only one of the three lists counts, in this order. If all it names are gone,
/// nothing changes.
fn Host::on_capture(
  self : Host,
  request : @proto.CaptureDisplays,
  events : Array[Event],
) -> Unit {
  let named = if !request.add.is_empty() {
    request.add
  } else if !request.sub.is_empty() {
    request.sub
  } else {
    request.set
  }
  let known : Array[Int32] = []
  for index in named {
    if self.has_display(index) && !known.contains(index) {
      known.push(index)
    }
  }
  if known.is_empty() && !named.is_empty() {
    return
  }
  let wanted = if !request.add.is_empty() {
    let all = self.capturing.copy()
    for index in known {
      if !all.contains(index) {
        all.push(index)
      }
    }
    all
  } else if !request.sub.is_empty() {
    self.capturing.filter(index => !known.contains(index))
  } else {
    known
  }
  self.capture(wanted, events)
}

///|
fn Host::capture(
  self : Host,
  wanted : Array[Int32],
  events : Array[Event],
) -> Unit {
  let old = self.capturing
  let added = wanted.filter(index => !old.contains(index))
  if added.is_empty() && wanted.length() == old.length() {
    return
  }
  self.capturing = wanted
  events.push(Capture(wanted.copy()))
  if !added.is_empty() {
    events.push(KeyFrameNeeded(added))
  }
  self.update_streams(events)
}

///|
fn Host::on_resolution(
  self : Host,
  display : Int32,
  width : Int32,
  height : Int32,
  events : Array[Event],
) -> Unit {
  if self.allows_input() &&
    self.has_display(display) &&
    is_side(width) &&
    is_side(height) {
    events.push(ResolutionWanted(display~, width~, height~))
  }
}

///|
fn Host::has_display(self : Host, index : Int32) -> Bool {
  index >= 0 && index < self.displays.length()
}

///|
/// How a display is now. Viewers take it as the start of new video.
fn Host::queue_display(self : Host, index : Int32) -> Unit {
  let display = self.displays[index]
  let message : @proto.SwitchDisplay = Default::default()
  message.display = index
  message.x = display.x
  message.y = display.y
  message.width = display.width
  message.height = display.height
  message.cursor_embedded = display.cursor_embedded
  message.resolutions = Some(display.supported())
  message.original_resolution = display.original.map(resolution)
  self.queue_misc(SwitchDisplay(message))
}

///|
fn Host::queue_notice(
  self : Host,
  union : @proto.BackNotification_Union,
  details : String,
  impl_key~ : String = "",
) -> Unit {
  self.queue_misc(
    BackNotification(@proto.BackNotification(details, impl_key, union~)),
  )
}
