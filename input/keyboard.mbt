///|
/// Modifier flags of a DOM event.
#derive(Eq, Debug)
pub(all) struct Modifiers {
  alt : Bool
  ctrl : Bool
  shift : Bool
  meta : Bool
}

///|
pub fn Modifiers::Modifiers(
  alt~ : Bool = false,
  ctrl~ : Bool = false,
  shift~ : Bool = false,
  meta~ : Bool = false,
) -> Modifiers {
  { alt, ctrl, shift, meta, }
}

///|
/// In the order RustDesk sends them.
fn Modifiers::keys(self : Modifiers) -> Array[@proto.ControlKey] {
  let keys = []
  if self.alt {
    keys.push(@proto.ControlKey::Alt)
  }
  if self.shift {
    keys.push(@proto.ControlKey::Shift)
  }
  if self.ctrl {
    keys.push(@proto.ControlKey::Control)
  }
  if self.meta {
    keys.push(@proto.ControlKey::Meta)
  }
  keys
}

///|
/// What a DOM `KeyboardEvent` says. The last three come from
/// `getModifierState` with "AltGraph", "CapsLock" and "NumLock".
#derive(Eq, Debug)
pub(all) struct KeyInput {
  code : String
  key : String
  down : Bool
  modifiers : Modifiers
  alt_graph : Bool
  caps_lock : Bool
  num_lock : Bool
}

///|
pub fn KeyInput::KeyInput(
  code : String,
  key : String,
  down~ : Bool,
  modifiers~ : Modifiers = Modifiers(),
  alt_graph~ : Bool = false,
  caps_lock~ : Bool = false,
  num_lock~ : Bool = false,
) -> KeyInput {
  { code, key, down, modifiers, alt_graph, caps_lock, num_lock, }
}

///|
/// Turns DOM key events into RustDesk's, and remembers which keys the peer
/// believes are down.
struct Keyboard {
  platform : Platform
  mut mode : Mode
  on_mac : Bool
  iso_mac : Bool
  /// DOM code to the event that pressed it, oldest first.
  held : Map[String, @proto.KeyEvent]
}

///|
/// `on_mac` says that this viewer runs on macOS, where Command hides key
/// releases, the numpad always types digits and Option composes characters.
/// `iso_mac` is for a Mac peer with an ISO keyboard.
pub fn Keyboard::Keyboard(
  platform~ : Platform,
  mode~ : Mode,
  on_mac~ : Bool = false,
  iso_mac~ : Bool = false,
) -> Keyboard {
  { platform, mode, on_mac, iso_mac, held: Map([]), }
}

///|
pub fn Keyboard::mode(self : Keyboard) -> Mode {
  self.mode
}

///|
/// Changes the mode after releasing what is held, because a key must be released
/// the way it was pressed.
pub fn Keyboard::set_mode(
  self : Keyboard,
  mode : Mode,
) -> Array[@proto.KeyEvent] {
  let events = self.release_all()
  self.mode = mode
  events
}

///|
/// The messages for one DOM event, in order. Auto-repeat is passed on.
pub fn Keyboard::event(
  self : Keyboard,
  input : KeyInput,
) -> Array[@proto.KeyEvent] {
  let out = []
  if input.down {
    self.release_missed(input, out)
    self.press(input, out)
  } else {
    self.lift(input.code, input, out)
    if self.on_mac && input.code is ("MetaLeft" | "MetaRight") {
      // Browsers on macOS never report releases that happen under Command.
      for code in self.held.keys().to_array() {
        if !is_modifier(code) {
          self.lift(code, input, out)
        }
      }
    }
    self.release_missed(input, out)
  }
  out
}

///|
/// Releases everything the peer holds. Call it when the view loses focus.
pub fn Keyboard::release_all(self : Keyboard) -> Array[@proto.KeyEvent] {
  let out = []
  let held = self.held.to_array().rev()
  self.held.clear()
  for modifiers in [false, true] {
    for entry in held {
      let (code, down) = entry
      if is_modifier(code) != modifiers {
        continue
      }
      let up = { ..down, down: false, modifiers: [], }
      out.push(up)
      if code is ("AltLeft" | "AltRight") {
        // As RustDesk does: a lone Alt opens the window menu on the peer, and a
        // second one closes it.
        out.push({ ..down, modifiers: [], })
        out.push(up)
      }
    }
  }
  out
}

///|
/// Text from an input method, a paste or an on-screen keyboard.
pub fn text_event(text : String) -> @proto.KeyEvent {
  KeyEvent(false, false, [], Legacy, union=Seq(text))
}

///|
pub fn lock_screen() -> @proto.KeyEvent {
  KeyEvent(true, false, [], Legacy, union=ControlKey(LockScreen))
}

///|
/// Only Windows has a command for this; others get the key combination.
pub fn ctrl_alt_del(platform : Platform) -> @proto.KeyEvent {
  if platform is Windows {
    KeyEvent(true, false, [], Legacy, union=ControlKey(CtrlAltDel))
  } else {
    KeyEvent(false, true, [Alt, Control], Legacy, union=ControlKey(Delete))
  }
}

///|
/// Whether Alt is composing a character rather than making a shortcut. On macOS
/// that is the right Option key alone, as in RustDesk.
fn Keyboard::is_composing(self : Keyboard, input : KeyInput) -> Bool {
  if self.on_mac {
    input.modifiers.alt &&
    !input.modifiers.ctrl &&
    !input.modifiers.meta &&
    !self.held.contains("AltLeft")
  } else {
    input.alt_graph
  }
}

///|
/// Releases modifiers the browser says are up, whose release went elsewhere, for
/// example to the system's window switcher.
fn Keyboard::release_missed(
  self : Keyboard,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> Unit {
  let m = input.modifiers
  for code in self.held.keys().to_array() {
    let down = match code {
      "ShiftLeft" | "ShiftRight" => m.shift
      "MetaLeft" | "MetaRight" => m.meta
      // Browsers hide the Ctrl and Alt that make up AltGr.
      "ControlLeft" | "ControlRight" => m.ctrl || input.alt_graph
      "AltLeft" | "AltRight" => m.alt || input.alt_graph
      _ => true
    }
    if !down && code != input.code {
      self.lift(code, input, out)
    }
  }
}

///|
/// Releases a key exactly as it was pressed. A key that was never pressed here,
/// or that was sent as text, needs nothing.
fn Keyboard::lift(
  self : Keyboard,
  code : String,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> Unit {
  guard self.held.get(code) is Some(down) else { return }
  self.held.remove(code)
  let modifiers = self.event_modifiers(code, input, down)
  out.push({ ..down, down: false, modifiers, })
}

///|
fn Keyboard::press(
  self : Keyboard,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> Unit {
  let code = input.code
  if code is ("CapsLock" | "NumLock") {
    return
  }
  let event = match self.mode {
    Map => self.physical(input)
    Translate => self.translated(input, out)
    Legacy => self.legacy(input, out)
  }
  guard event is Some(event) else { return }
  out.push(event)
  if event.union is (Seq(_) | ControlKey(CtrlAltDel | LockScreen)) {
    // These have no release.
    return
  }
  self.held[code] = event
  if self.on_mac && input.modifiers.meta && !is_modifier(code) {
    // The release will not be reported, so a Linux peer would repeat the key.
    self.lift(code, input, out)
  }
}

///|
fn Keyboard::key_event(
  self : Keyboard,
  input : KeyInput,
  mode : @proto.KeyboardMode,
  union : @proto.KeyEvent_Union,
) -> @proto.KeyEvent {
  let event : @proto.KeyEvent = KeyEvent(true, false, [], mode, union~)
  event.modifiers = self.event_modifiers(input.code, input, event)
  event
}

///|
/// The physical key, or the text of a key without a known position.
fn Keyboard::physical(self : Keyboard, input : KeyInput) -> @proto.KeyEvent? {
  let code = input.code
  if code == "Pause" && self.platform is Windows {
    return Some(self.key_event(input, Legacy, ControlKey(Pause)))
  }
  let code = match code {
    "Backquote" if self.iso_mac && self.platform is MacOS => "IntlBackslash"
    "IntlBackslash" if self.iso_mac && self.platform is MacOS => "Backquote"
    code => code
  }
  match key_code(code, self.platform) {
    Some(value) => {
      let mode : @proto.KeyboardMode = if self.mode is Translate {
        Translate
      } else {
        Map
      }
      Some(self.key_event(input, mode, Chr(value)))
    }
    None if key_index.contains(code) => None
    None => typed(input).map(text_event)
  }
}

///|
/// The text a key typed, if it typed any. Named keys are ASCII words.
fn typed(input : KeyInput) -> String? {
  match input.key {
    [_] => Some(input.key)
    [c, ..] if c > '\u{7F}' => Some(input.key)
    _ => None
  }
}

///|
/// Handles keys that only help to compose text: nothing goes to the peer until
/// the text is complete. Returns true if this was one.
fn Keyboard::composes(
  self : Keyboard,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> Bool {
  if input.key is ("Dead" | "Process") {
    return true
  }
  if input.key == "AltGraph" || (self.on_mac && input.code == "AltRight") {
    // Windows reports AltGr as Ctrl and then Alt; take back that Ctrl.
    self.lift("ControlLeft", input, out)
    return true
  }
  false
}

///|
fn Keyboard::is_shortcut(self : Keyboard, input : KeyInput) -> Bool {
  let m = input.modifiers
  (m.ctrl || m.alt || m.meta) && !self.is_composing(input)
}

///|
/// The letter of a shortcut, in the case Shift alone gives it.
fn shortcut_text(input : KeyInput) -> String? {
  typed(input).map(text => {
    if input.modifiers.shift {
      text
    } else {
      text.to_lower()
    }
  })
}

///|
fn Keyboard::translated(
  self : Keyboard,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> @proto.KeyEvent? {
  if self.composes(input, out) {
    return None
  }
  if is_numpad(input.code) {
    return self.physical(input)
  }
  let text = if !self.is_shortcut(input) {
    typed(input)
  } else if self.platform is MacOS || (self.on_mac && input.modifiers.alt) {
    // A Mac peer types text without its modifiers, and here Option has changed
    // the character, so both need the physical key.
    None
  } else {
    // The peer finds the key for this letter in its own layout.
    shortcut_text(input)
  }
  match text {
    Some(text) => Some(KeyEvent(true, false, [], Translate, union=Seq(text)))
    None => self.physical(input)
  }
}

///|
fn Keyboard::legacy(
  self : Keyboard,
  input : KeyInput,
  out : Array[@proto.KeyEvent],
) -> @proto.KeyEvent? {
  if self.composes(input, out) || input.code == "ScrollLock" {
    return None
  }
  let windows = self.platform is Windows
  let m = input.modifiers
  let shortcut = self.is_shortcut(input)
  if windows && shortcut {
    if input.code == "Delete" && m.ctrl && m.alt {
      return Some(ctrl_alt_del(self.platform))
    }
    if shortcut_text(input) == Some("l") && m.meta {
      return Some(lock_screen())
    }
  }
  let navigation = windows && !(input.num_lock || self.on_mac)
  if control_key(input.code, navigation~) is Some(key) {
    return Some(self.key_event(input, Legacy, ControlKey(key)))
  }
  let text = if !shortcut {
    typed(input)
  } else if self.on_mac && m.alt {
    None
  } else {
    shortcut_text(input)
  }
  let char = match text {
    // RustDesk's rule for Chinese layouts.
    Some("·") => Some('`')
    // Old peers take characters up to two UTF-8 bytes as keys.
    Some([c]) if c < '\u{800}' => Some(c)
    // RustDesk would send the US character here; the text itself is better.
    Some(text) if !shortcut => return Some(text_event(text))
    _ => us_char(input.code)
  }
  char.map(c => {
    self.key_event(input, Legacy, Chr(c.to_int().reinterpret_as_uint()))
  })
}

///|
/// The modifiers that go with an event. Legacy names every one held. All modes
/// carry the lock states, but only on keys the lock affects, except that a Mac
/// peer in Map mode wants CapsLock on every key: it turns CapsLock off when a key
/// comes without it.
fn Keyboard::event_modifiers(
  self : Keyboard,
  code : String,
  input : KeyInput,
  event : @proto.KeyEvent,
) -> Array[@proto.ControlKey] {
  let keys = if event.mode is Legacy {
    let held = (left, right) => {
      self.held.contains(left) || self.held.contains(right)
    }
    let composing = self.is_composing(input)
    let m = input.modifiers
    let own = event.union
    Modifiers(
      alt=!composing &&
        (m.alt || held("AltLeft", "AltRight")) &&
        !(own is ControlKey(Alt | RAlt)),
      ctrl=!composing &&
        (m.ctrl || held("ControlLeft", "ControlRight")) &&
        !(own is ControlKey(Control | RControl)),
      shift=(m.shift || held("ShiftLeft", "ShiftRight")) &&
        !(own is ControlKey(Shift | RShift)),
      meta=(m.meta || held("MetaLeft", "MetaRight")) &&
        !(own is ControlKey(Meta | RWin)),
    ).keys()
  } else {
    []
  }
  if event.mode is Translate && !is_numpad(code) {
    return keys
  }
  if input.caps_lock &&
    (is_letter(code) || (event.mode is Map && self.platform is MacOS)) {
    keys.push(CapsLock)
  }
  if is_numpad(code) && (input.num_lock || self.on_mac) {
    keys.push(NumLock)
  }
  keys
}
