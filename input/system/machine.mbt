///|
/// The Mac, with what all its viewers together hold down: a key or button that
/// two of them hold goes up when the last lets go.
struct Machine {
  system : System
  /// Key code to the number of viewers holding it.
  keys : Map[UInt32, Int32]
  buttons : Array[HeldButton]
  mut last_press : Press?
  /// Where we sent the pointer, and when.
  mut sent_to : ((Int32, Int32), Int64)?
}

///|
priv struct HeldButton {
  click : Click
  mut holders : Int32
}

///|
priv struct Press {
  click : Click
  at : (Int32, Int32)
  time : Int64
}

///|
/// Make one, and an `Injector` on it for each viewer.
pub fn Machine::Machine(system~ : System = System::mac()) -> Machine {
  { system, keys: Map([]), buttons: [], last_press: None, sent_to: None, }
}

///|
fn Machine::post(self : Machine, action : Action) -> Unit {
  (self.system.post)(action)
}

///|
/// How far apart the clicks of a double click may be, in points. The system does
/// not tell its own limit: IOKit's `HIDClickSpace` is 0 on current versions.
const CLICK_DISTANCE : Int32 = 5

///|
/// Posted events take a moment to move the pointer. Until then the system still
/// reports the old position, where a click must not go.
const SETTLED_MS : Int64 = 100

///|
fn Machine::pointer(self : Machine) -> (Int32, Int32) {
  match self.sent_to {
    Some((at, time)) if (self.system.now)() - time < SETTLED_MS => at
    _ => (self.system.pointer)()
  }
}

///|
fn Machine::move_to(
  self : Machine,
  at : (Int32, Int32),
  by? : (Int32, Int32),
  flags~ : UInt32,
) -> Unit {
  let at = nearest(at, (self.system.displays)())
  self.sent_to = Some((at, (self.system.now)()))
  // A drag names one button; the left one matters most.
  let mut click : Click? = None
  for held in self.buttons {
    if click is None || held.click.button is Left {
      click = Some(held.click)
    }
  }
  self.post(Move(at, by~, click~, flags~))
}

///|
/// The closest position on any display.
fn nearest(at : (Int32, Int32), displays : Array[Area]) -> (Int32, Int32) {
  let mut best = at
  let mut distance = @double.infinity
  for area in displays {
    guard area.width > 0 && area.height > 0 else { continue }
    let x = at.0.max(area.x).min(area.x + (area.width - 1))
    let y = at.1.max(area.y).min(area.y + (area.height - 1))
    let dx = at.0.to_double() - x.to_double()
    let dy = at.1.to_double() - y.to_double()
    if dx * dx + dy * dy < distance {
      distance = dx * dx + dy * dy
      best = (x, y)
    }
  }
  best
}

///|
fn Machine::press_button(
  self : Machine,
  button : @input.Button,
  flags : UInt32,
) -> Unit {
  if self.buttons.search_by(held => held.click.button == button) is Some(i) {
    self.buttons[i].holders += 1
    return
  }
  let at = self.pointer()
  let time = (self.system.now)()
  let near = (a : Int32, b : Int32) => {
    (a.to_int64() - b.to_int64()).abs() <= CLICK_DISTANCE.to_int64()
  }
  let (count, number) = match self.last_press {
    Some(last) => {
      let again = last.click.button == button &&
        time - last.time <= (self.system.double_click)() &&
        near(at.0, last.at.0) &&
        near(at.1, last.at.1)
      // The system keeps both in 16 bits.
      (
        if again {
          last.click.count % 0x7FFF + 1
        } else {
          1
        },
        last.click.number % 0x7FFF + 1,
      )
    }
    None => (1, 1)
  }
  let click = { button, count, number, }
  self.last_press = Some({ click, at, time, })
  self.buttons.push({ click, holders: 1, })
  self.post(Button(click, at, down=true, flags~))
}

///|
fn Machine::release_button(
  self : Machine,
  button : @input.Button,
  flags : UInt32,
) -> Unit {
  guard self.buttons.search_by(held => held.click.button == button) is Some(i) else {
    return
  }
  let held = self.buttons[i]
  held.holders -= 1
  if held.holders <= 0 {
    self.buttons.remove(i) |> ignore
    self.post(Button(held.click, self.pointer(), down=false, flags~))
  }
}

///|
/// The key for a shortcut's letter. Shift is its own key there.
fn Machine::shortcut_key(self : Machine, char : Char) -> UInt32? {
  let char = char.to_ascii_lowercase()
  match (self.system.key_of)(char) {
    Some(code) if code <= MAX_CODE => Some(code)
    _ => us_key(char)
  }
}
