///|
/// Carries out what one viewer does, and remembers what it holds down.
struct Injector {
  machine : Machine
  /// Key codes, oldest first.
  keys : Map[UInt32, Unit]
  /// The keys pressed for characters. The release must find the same one, even if
  /// the layout has changed or Command is already up.
  chars : Map[Char, UInt32]
  buttons : Array[@input.Button]
}

///|
pub fn Injector::Injector(machine : Machine) -> Injector {
  { machine, keys: Map([]), chars: Map([]), buttons: [], }
}

///|
/// The limit RustDesk has for one scroll or relative movement.
const MAX_STEP : Int32 = 10_000

///|
fn step(value : Int32) -> Int32 {
  value.max(-MAX_STEP).min(MAX_STEP)
}

///|
/// Positions are in points. A button acts where the pointer is, not at the
/// position in its event, which some viewers leave out.
pub fn Injector::mouse(self : Injector, event : @proto.MouseEvent) -> Unit {
  let { mask, x, y, modifiers, } = event
  let machine = self.machine
  match mask & 7 {
    0 => machine.move_to((x, y), flags=self.flags(modifiers))
    1 => {
      guard button(mask >> 3) is Some(button) else { return }
      self.lift_unlisted(modifiers)
      if !self.buttons.contains(button) {
        self.buttons.push(button)
        machine.press_button(button, self.flags(modifiers))
      }
    }
    2 => {
      guard button(mask >> 3) is Some(button) &&
        self.buttons.search(button) is Some(i) else {
        return
      }
      self.buttons.remove(i) |> ignore
      machine.release_button(button, self.flags(modifiers))
    }
    3 | 4 as kind => {
      let exact = kind == 4
      let (x, y) = (step(x), step(y))
      // A Mac's own mouse turns the wheel sideways when Shift is down.
      let (x, y) = if !exact && y != 0 && modifiers.contains(Shift) {
        (y, 0)
      } else {
        (x, y)
      }
      if x != 0 || y != 0 {
        machine.post(Scroll(x~, y~, exact~, flags=self.flags(modifiers)))
      }
    }
    5 => {
      let by = (step(x), step(y))
      let from = machine.pointer()
      machine.move_to(
        (from.0 + by.0, from.1 + by.1),
        by~,
        flags=self.flags(modifiers),
      )
    }
    _ => ()
  }
}

///|
fn button(bits : Int32) -> @input.Button? {
  match bits {
    1 => Some(Left)
    2 => Some(Right)
    4 => Some(Middle)
    8 => Some(Back)
    16 => Some(Forward)
    _ => None
  }
}

///|
/// Touches. Viewers send panning to Android hosts and pinching to Windows hosts
/// only; like RustDesk's Mac host, this does nothing with them.
pub fn Injector::pointer(
  self : Injector,
  event : @proto.PointerDeviceEvent,
) -> Unit {
  ignore((self, event))
}

///|
pub fn Injector::key(self : Injector, event : @proto.KeyEvent) -> Unit {
  let physical = event.mode is (Map | Translate)
  match event.union {
    Chr(code) if physical => self.stroke(code, event)
    Chr(code) => self.character(code, event)
    Unicode(code) =>
      if code.reinterpret_as_int().to_char() is Some(char) {
        self.text(char.to_string(), event.modifiers)
      }
    Seq(text) => self.text(text, event.modifiers)
    ControlKey(LockScreen) =>
      if event.down || event.press {
        self.machine.post(Lock)
      }
    // Means nothing on a Mac, and `CtrlAltDel` has no name below.
    ControlKey(key) =>
      if key_name(key) is Some(name) && key_code(name) is Some(code) {
        if (event.down || event.press) && !physical {
          self.lift_unlisted(event.modifiers, except=modifier_flags(code))
        }
        self.stroke(code, event)
      }
    Win2WinHotkey(_) | NotSet => ()
  }
}

///|
/// Releases everything this viewer holds. Keys go first, so that none is left to
/// act without its modifiers.
pub fn Injector::release_all(self : Injector) -> Unit {
  let keys = self.keys.keys().to_array().rev()
  for code in keys {
    if modifier_flags(code) == 0 {
      self.lift(code, [])
    }
  }
  while self.buttons.pop() is Some(button) {
    self.machine.release_button(button, self.flags([]))
  }
  for code in keys {
    self.lift(code, [])
  }
  self.chars.clear()
}

///|
/// The flags for an event that lists these modifiers.
fn Injector::flags(
  self : Injector,
  modifiers : Array[@proto.ControlKey],
) -> UInt32 {
  let mut held : UInt32 = 0
  for code, _ in self.keys {
    held = held | modifier_flags(code)
  }
  with_listed(held, modifiers)
}

///|
/// Releases modifiers that the viewer no longer has down, whose release got lost.
/// Only for events that list every modifier.
fn Injector::lift_unlisted(
  self : Injector,
  modifiers : Array[@proto.ControlKey],
  except~ : UInt32 = 0,
) -> Unit {
  let listed = with_listed(except, modifiers)
  for code in self.keys.keys().to_array() {
    let own = modifier_flags(code) & (SHIFT | CONTROL | OPTION | COMMAND)
    if own != 0 && (own & listed) == 0 {
      self.lift(code, modifiers)
    }
  }
}

///|
fn Injector::stroke(
  self : Injector,
  code : UInt32,
  event : @proto.KeyEvent,
) -> Unit {
  if event.down || event.press {
    self.press(code, event.modifiers)
  }
  if event.press || !event.down {
    self.lift(code, event.modifiers)
  }
}

///|
fn Injector::press(
  self : Injector,
  code : UInt32,
  modifiers : Array[@proto.ControlKey],
) -> Unit {
  guard code <= MAX_CODE else { return }
  let holders = self.machine.keys
  // Also when another viewer holds it: this one still wants to type.
  let repeat = holders.contains(code)
  if !self.keys.contains(code) {
    self.keys[code] = ()
    holders[code] = holders.get(code).unwrap_or(0) + 1
  }
  if repeat && modifier_flags(code) != 0 {
    return
  }
  self.machine.post(Key(code, down=true, repeat~, flags=self.flags(modifiers)))
}

///|
fn Injector::lift(
  self : Injector,
  code : UInt32,
  modifiers : Array[@proto.ControlKey],
) -> Unit {
  guard self.keys.contains(code) else { return }
  self.keys.remove(code)
  let holders = self.machine.keys
  let left = holders.get(code).unwrap_or(1) - 1
  if left > 0 {
    holders[code] = left
  } else {
    holders.remove(code)
    self.machine.post(
      Key(code, down=false, repeat=false, flags=self.flags(modifiers)),
    )
  }
}
