///|
const MOVE : Int32 = 0

///|
const DOWN : Int32 = 1

///|
const UP : Int32 = 2

///|
const WHEEL : Int32 = 3

///|
const TRACKPAD : Int32 = 4

///|
const MOVE_RELATIVE : Int32 = 5

///|
/// The peer clamps to the same value.
const MAX_RELATIVE : Double = 10_000

///|
/// Limits one event to a scroll that a peer still handles quickly.
const MAX_NOTCHES : Double = 10

///|
#derive(Eq, Debug)
pub(all) enum Button {
  Left
  Right
  Middle
  Back
  Forward
}

///|
/// Reads DOM `MouseEvent.button`.
pub fn Button::from_dom(button : Int32) -> Button? {
  match button {
    0 => Some(Left)
    1 => Some(Middle)
    2 => Some(Right)
    3 => Some(Back)
    4 => Some(Forward)
    _ => None
  }
}

///|
fn Button::mask(self : Button, kind : Int32) -> Int32 {
  let bit = match self {
    Left => 1
    Right => 2
    Middle => 4
    Back => 8
    Forward => 16
  }
  (bit << 3) | kind
}

///|
/// The unit of a DOM wheel delta, `WheelEvent.deltaMode`.
#derive(Eq, Debug)
pub(all) enum DeltaMode {
  Pixel
  Line
  Page
}

///|
/// Turns DOM mouse events into RustDesk's.
struct Mouse {
  platform : Platform
  on_mac : Bool
  reverse_wheel : Bool
  swap_buttons : Bool
  notch : Double
  speed : Double
  pressed : Array[Button]
  mut position : (Int32, Int32)?
  /// Scrolling and movement too small to send yet.
  wheel_x : Rest
  wheel_y : Rest
  track_x : Rest
  track_y : Rest
  move_x : Rest
  move_y : Rest
}

///|
/// `notch` is how many pixels the browser reports for one click of the wheel.
/// `trackpad_speed` multiplies trackpad scrolling.
pub fn Mouse::Mouse(
  platform~ : Platform,
  on_mac~ : Bool = false,
  reverse_wheel~ : Bool = false,
  swap_buttons~ : Bool = false,
  notch~ : Double = 100,
  trackpad_speed~ : Double = 1,
) -> Mouse {
  {
    platform,
    on_mac,
    reverse_wheel,
    swap_buttons,
    notch,
    speed: trackpad_speed,
    pressed: [],
    position: None,
    wheel_x: Rest(),
    wheel_y: Rest(),
    track_x: Rest(),
    track_y: Rest(),
    move_x: Rest(),
    move_y: Rest(),
  }
}

///|
/// Moves the pointer to a position on the peer's desktop, from
/// `View::to_remote`. Nothing is sent if it is already there.
pub fn Mouse::move_to(
  self : Mouse,
  position : (Int32, Int32),
  modifiers~ : Modifiers = Modifiers(),
) -> Array[@proto.MouseEvent] {
  if self.position == Some(position) {
    return []
  }
  self.position = Some(position)
  [MouseEvent(MOVE, position.0, position.1, modifiers.keys())]
}

///|
/// Presses or releases a button at a position. The peer ignores the position of
/// a button event, so the pointer is moved there first. In relative mode, pass no
/// position.
pub fn Mouse::button(
  self : Mouse,
  button : Button,
  down~ : Bool,
  position? : (Int32, Int32),
  modifiers~ : Modifiers = Modifiers(),
) -> Array[@proto.MouseEvent] {
  let button = match button {
    Left if self.swap_buttons => Button::Right
    Right if self.swap_buttons => Left
    button => button
  }
  let events = match position {
    Some(position) => self.move_to(position, modifiers~)
    None => []
  }
  if down {
    if !self.pressed.contains(button) {
      self.pressed.push(button)
    }
  } else {
    guard self.pressed.search(button) is Some(i) else { return events }
    self.pressed.remove(i) |> ignore
  }
  events.push(self.button_event(button, down, modifiers))
  events
}

///|
fn Mouse::button_event(
  self : Mouse,
  button : Button,
  down : Bool,
  modifiers : Modifiers,
) -> @proto.MouseEvent {
  let (x, y) = self.position.unwrap_or((0, 0))
  MouseEvent(button.mask(if down { DOWN } else { UP }), x, y, modifiers.keys())
}

///|
/// Releases every button. Call it when the view loses focus.
pub fn Mouse::release_all(self : Mouse) -> Array[@proto.MouseEvent] {
  let events = self.pressed.map(button => {
    self.button_event(button, false, Modifiers())
  })
  self.pressed.clear()
  for
    rest in [
      self.wheel_x,
      self.wheel_y,
      self.track_x,
      self.track_y,
      self.move_x,
      self.move_y,
    ] {
    rest.value = 0
    rest.last = 0
  }
  events
}

///|
/// Scrolls with a mouse wheel. Deltas are the DOM's, where down and right are
/// positive. The peer takes whole clicks, so parts of one add up here.
pub fn Mouse::wheel(
  self : Mouse,
  dx : Double,
  dy : Double,
  mode~ : DeltaMode = Pixel,
  modifiers~ : Modifiers = Modifiers(),
) -> Array[@proto.MouseEvent] {
  let unit = match mode {
    Pixel => self.notch
    Line => 3
    Page => 1
  }
  // Like RustDesk, scroll only along the stronger axis.
  let (dx, dy) = if dx.abs() > dy.abs() { (dx, 0.0) } else { (0.0, dy) }
  let x = self.wheel_x.notches(dx / unit)
  let y = self.wheel_y.notches(dy / unit)
  // Browsers already turn Shift and a vertical wheel into horizontal scrolling. A
  // Mac peer does it again and would lose a horizontal value.
  let (x, y) = if self.platform is MacOS && modifiers.shift && y == 0 {
    (0, x)
  } else {
    (x, y)
  }
  self.scroll(WHEEL, x, y, modifiers)
}

///|
/// Scrolls with a trackpad. Deltas are DOM pixels.
pub fn Mouse::trackpad(
  self : Mouse,
  dx : Double,
  dy : Double,
  modifiers~ : Modifiers = Modifiers(),
) -> Array[@proto.MouseEvent] {
  // RustDesk's factors: Linux scrolls in clicks, and Windows scrolls less than
  // macOS for the same distance.
  let factor = match self.platform {
    Linux => 0.06
    Windows if self.on_mac => 2.5
    _ => 1.0
  }
  let (dx, dy) = stronger_axis(dx * self.speed, dy * self.speed)
  let x = self.track_x.whole(dx * factor)
  let y = self.track_y.whole(dy * factor)
  self.scroll(TRACKPAD, x, y, modifiers)
}

///|
/// Drops the weaker axis when a trackpad gesture clearly follows the other one.
fn stronger_axis(dx : Double, dy : Double) -> (Double, Double) {
  let (ax, ay) = (dx.abs(), dy.abs())
  if ax < 0.2 && ay < 0.2 {
    (dx, dy)
  } else if ay >= ax * 1.6 {
    (0, dy)
  } else if ax >= ay * 1.6 {
    (dx, 0)
  } else {
    (dx, dy)
  }
}

///|
/// The protocol counts up and left as positive, the opposite of the DOM.
fn Mouse::scroll(
  self : Mouse,
  kind : Int32,
  x : Int32,
  y : Int32,
  modifiers : Modifiers,
) -> Array[@proto.MouseEvent] {
  if x == 0 && y == 0 {
    return []
  }
  let sign = if self.reverse_wheel { 1 } else { -1 }
  [MouseEvent(kind, sign * x, sign * y, modifiers.keys())]
}

///|
/// Moves the pointer by a distance, for games that capture it. Check
/// `supports_relative_mouse` first: older peers ignore this.
pub fn Mouse::move_by(
  self : Mouse,
  dx : Double,
  dy : Double,
  modifiers~ : Modifiers = Modifiers(),
) -> Array[@proto.MouseEvent] {
  let limit = v => clamp(v, -MAX_RELATIVE, MAX_RELATIVE)
  let x = self.move_x.whole(limit(dx))
  let y = self.move_y.whole(limit(dy))
  if x == 0 && y == 0 {
    return []
  }
  // The pointer is now somewhere we do not know.
  self.position = None
  [MouseEvent(MOVE_RELATIVE, x, y, modifiers.keys())]
}

///|
pub fn supports_relative_mouse(version : String) -> Bool {
  @session.version_number(version) >= @session.version_number("1.4.5")
}

///|
/// The fraction left over after sending whole steps.
priv struct Rest {
  mut value : Double
  mut last : Double
}

///|
fn Rest::Rest() -> Rest {
  { value: 0, last: 0, }
}

///|
/// Adds an amount and takes out the whole part. Turning back drops what is left.
fn Rest::add(self : Rest, amount : Double, whole : (Double) -> Double) -> Int32 {
  if amount.is_nan() || amount == 0 {
    return 0
  }
  if amount * self.last < 0 {
    self.value = 0
  }
  self.last = amount
  self.value += amount
  // Absorbs rounding errors, so that tenths of a step add up to one.
  let steps = whole(self.value + (if amount > 0 { 1.0e-6 } else { -1.0e-6 }))
  // Only the way the scroll goes; a half step sent early must not return.
  if steps * amount <= 0 {
    return 0
  }
  self.value -= steps
  steps.to_int()
}

///|
fn Rest::whole(self : Rest, amount : Double) -> Int32 {
  self.add(clamp(amount, -MAX_RELATIVE, MAX_RELATIVE), v => v.trunc())
}

///|
/// Sends a click of the wheel at its half way point, as RustDesk does, so that
/// one lost event does not cost a click.
fn Rest::notches(self : Rest, amount : Double) -> Int32 {
  self.add(clamp(amount, -MAX_NOTCHES, MAX_NOTCHES), v => {
    if v < 0 {
      -(-v).round()
    } else {
      v.round()
    }
  })
}

///|
fn clamp(value : Double, low : Double, high : Double) -> Double {
  if value < low {
    low
  } else if value > high {
    high
  } else {
    value
  }
}
