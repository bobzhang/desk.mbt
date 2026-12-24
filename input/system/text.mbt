///|
/// A character from a viewer in Legacy mode. With Control or Command it is a key
/// of a shortcut and otherwise it is text, which has no release.
fn Injector::character(
  self : Injector,
  code : UInt32,
  event : @proto.KeyEvent,
) -> Unit {
  guard code.reinterpret_as_int().to_char() is Some(char) else { return }
  if event.down || event.press {
    self.lift_unlisted(event.modifiers)
    let shortcut = (self.flags(event.modifiers) & SHORTCUT) != 0
    if shortcut && self.machine.shortcut_key(char) is Some(key) {
      self.chars[char] = key
      self.press(key, event.modifiers)
    } else {
      self.text(char.to_string(), event.modifiers)
    }
  }
  if (event.press || !event.down) && self.chars.get(char) is Some(key) {
    self.chars.remove(char)
    self.lift(key, event.modifiers)
  }
}

///|
/// More than anyone types at once, in UTF-16 units. Pastes go through the
/// clipboard.
const MAX_TEXT : Int32 = 10_000

///|
/// Types text, one event for each character a person would see.
fn Injector::text(
  self : Injector,
  text : String,
  modifiers : Array[@proto.ControlKey],
) -> Unit {
  // The text already has the case it should have.
  let flags = self.flags(modifiers) & CAPS_LOCK.lnot()
  let shortcut = (flags & SHORTCUT) != 0
  let parts = clusters(text)
  // Viewers other than Macs may send the letter of a shortcut as text.
  if shortcut && parts is [part] && shortcut_char(part, flags) is Some(char) {
    match self.machine.shortcut_key(char) {
      Some(key) => self.tap(key, flags)
      // A program may still know the shortcut by its character.
      None => self.machine.post(Text(part, flags~))
    }
    return
  }
  let flags = flags & SHORTCUT.lnot()
  for part in parts {
    match part {
      "\r\n" | "\n" | "\r" => self.tap(RETURN, flags)
      "\t" => self.tap(TAB, flags)
      "\b" | "\u{7F}" => self.tap(BACKSPACE, flags)
      [c, ..] if c < ' ' => ()
      _ => self.machine.post(Text(part, flags~))
    }
  }
}

///|
/// The character of a shortcut. Some systems turn Control and a letter into a
/// control character, but Tab, Return and Backspace are keys of their own.
fn shortcut_char(part : String, flags : UInt32) -> Char? {
  guard part is [c] else { return None }
  let code = c.to_int()
  if c >= ' ' && code != 0x7F {
    Some(c)
  } else if (flags & CONTROL) != 0 &&
    code is (1..<=26) &&
    !(c is ('\b' | '\t' | '\n' | '\r')) {
    Some((code + 0x60).unsafe_to_char())
  } else {
    None
  }
}

///|
/// Presses and releases a key without holding it. If someone holds it already it
/// only repeats.
fn Injector::tap(self : Injector, code : UInt32, flags : UInt32) -> Unit {
  let repeat = self.machine.keys.contains(code)
  self.machine.post(Key(code, down=true, repeat~, flags~))
  if !repeat {
    self.machine.post(Key(code, down=false, repeat=false, flags~))
  }
}

///|
/// The most UTF-16 units an event is sure to carry.
const MAX_CLUSTER : Int32 = 20

///|
/// Splits text into what a person sees as characters, well enough for accents and
/// emoji: a wrong split only means that the parts arrive one after the other.
/// Leaves out halves of surrogate pairs and all beyond `MAX_TEXT`.
fn clusters(text : String) -> Array[String] {
  let parts = []
  let part = StringBuilder()
  let mut size = 0
  let mut last = '\u{0}'
  let mut flags = 0
  let end = text.length().min(MAX_TEXT)
  let mut i = 0
  while i < end {
    let unit = text.code_unit_at(i).to_int()
    i += 1
    let char = if unit is (0xD800..<=0xDBFF) {
      guard i < end &&
        text.code_unit_at(i).to_int() is (0xDC00..<=0xDFFF as low) else {
        continue
      }
      i += 1
      (0x10000 + ((unit - 0xD800) << 10) + (low - 0xDC00)).unsafe_to_char()
    } else if unit is (0xDC00..<=0xDFFF) {
      continue
    } else {
      unit.unsafe_to_char()
    }
    let is_flag = char is ('\u{1F1E6}'..<='\u{1F1FF}')
    let joins = extends(char) ||
      last == '\u{200D}' ||
      (is_flag && flags % 2 == 1) ||
      (last == '\r' && char == '\n')
    let width = char.utf16_len()
    if size > 0 && (!joins || size + width > MAX_CLUSTER) {
      parts.push(part.to_string())
      part.reset()
      size = 0
    }
    part.write_char(char)
    size += width
    last = char
    flags = if is_flag { flags + 1 } else { 0 }
  }
  if size > 0 {
    parts.push(part.to_string())
  }
  parts
}

///|
/// Accents, variation selectors, joiners, skin tones and tags.
fn extends(char : Char) -> Bool {
  match char {
    '\u{0300}'..<='\u{036F}'
    | '\u{0591}'..<='\u{05BD}'
    | '\u{064B}'..<='\u{065F}'
    | '\u{1AB0}'..<='\u{1AFF}'
    | '\u{1DC0}'..<='\u{1DFF}'
    | '\u{200D}'
    | '\u{20D0}'..<='\u{20FF}'
    | '\u{3099}'
    | '\u{309A}'
    | '\u{FE00}'..<='\u{FE0F}'
    | '\u{FE20}'..<='\u{FE2F}'
    | '\u{1F3FB}'..<='\u{1F3FF}'
    | '\u{E0020}'..<='\u{E007F}'
    | '\u{E0100}'..<='\u{E01EF}' => true
    _ => false
  }
}
