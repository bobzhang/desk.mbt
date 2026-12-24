///|
/// Holds back mouse moves, since a mouse can report a thousand a second.
struct Moves {
  mut latest : (@link.Place, @link.Held)?
  mut sent : (@link.Place, @link.Held)?
}

///|
pub fn Moves::Moves() -> Moves {
  { latest: None, sent: None, }
}

///|
/// Keeps a move. Returns whether to schedule a `flush` for the next frame; if
/// not, one is already on its way.
pub fn Moves::hold(
  self : Moves,
  place : @link.Place,
  held : @link.Held,
) -> Bool {
  // A click comes with moves to where the pointer is already.
  if self.latest is None && self.sent == Some((place, held)) {
    return false
  }
  let schedule = self.latest is None
  self.latest = Some((place, held))
  schedule
}

///|
/// The move to send now, if any. Also call this before sending a button or the
/// wheel, which must happen where the pointer is.
pub fn Moves::flush(self : Moves) -> @link.FromPage? {
  let latest = self.latest
  self.latest = None
  if latest is Some(_) {
    self.sent = latest
  }
  latest.map(last => Move(last.0, held=last.1))
}

///|
/// Tells a trackpad from a wheel. Browsers do not say which it was.
struct WheelGuess {
  mut trackpad_until : Double
}

///|
pub fn WheelGuess::WheelGuess() -> WheelGuess {
  { trackpad_until: 0, }
}

///|
/// `steps_x` and `steps_y` are the event's old `wheelDeltaX` and `wheelDeltaY`,
/// which are whole multiples of 120 for the clicks of a wheel.
pub fn WheelGuess::is_trackpad(
  self : WheelGuess,
  mode~ : Int32,
  steps_x~ : Double,
  steps_y~ : Double,
  now~ : Double,
) -> Bool {
  // Only wheels scroll by lines or pages.
  if mode != 0 {
    return false
  }
  let clicks = (steps : Double) => steps % 120 == 0
  let trackpad = (steps_x != 0 && steps_y != 0) ||
    !clicks(steps_x) ||
    !clicks(steps_y) ||
    // A fast swipe can hit a multiple by chance.
    now < self.trackpad_until
  if trackpad {
    self.trackpad_until = now + 300
  }
  trackpad
}

///|
/// Ctrl+Alt+Shift+Escape gives the keyboard back to the page, since every other
/// key goes to the machine.
pub fn is_release(code : String, held : @link.Held) -> Bool {
  code == "Escape" && held.ctrl && held.alt && held.shift && !held.meta
}

///|
/// Which keys the machine believes are down, to make up for what the browser
/// does not say.
struct Keys {
  down : Map[String, String]
  mac : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct Stroke {
  code : String
  key : String
  down : Bool
}

///|
/// `mac` is whether the page itself runs on a Mac.
pub fn Keys::Keys(mac~ : Bool) -> Keys {
  { down: Map([]), mac, }
}

///|
pub fn Keys::press(
  self : Keys,
  code~ : String,
  key~ : String,
  repeat~ : Bool,
) -> Array[Stroke] {
  if self.mac && code == "CapsLock" {
    return tap(code, key)
  }
  let strokes = []
  // Its release was lost.
  if !repeat && self.down.get(code) is Some(key) {
    strokes.push({ code, key, down: false, })
  }
  self.down[code] = key
  strokes.push({ code, key, down: true, })
  strokes
}

///|
pub fn Keys::release(
  self : Keys,
  code~ : String,
  key~ : String,
) -> Array[Stroke] {
  if self.mac && code == "CapsLock" {
    return tap(code, key)
  }
  // The key that submitted the password comes up when we already watch.
  guard self.down.contains(code) else { return [] }
  self.down.remove(code)
  let strokes = [{ code, key, down: false, }]
  // While Command is down, macOS does not tell when other keys come up.
  if self.mac && key == "Meta" {
    for code, key in self.down {
      if key is ("Shift" | "Control" | "Alt" | "Meta") {
        continue
      }
      strokes.push({ code, key, down: false, })
    }
    for stroke in strokes {
      self.down.remove(stroke.code)
    }
  }
  strokes
}

///|
pub fn Keys::any(self : Keys) -> Bool {
  self.down.length() > 0
}

///|
/// The machine was told to lift everything.
pub fn Keys::clear(self : Keys) -> Unit {
  self.down.clear()
}

///|
/// On a Mac, Caps Lock comes down when it goes on, and up when it goes off.
fn tap(code : String, key : String) -> Array[Stroke] {
  [{ code, key, down: true, }, { code, key, down: false, }]
}

///|
/// The buttons that changed, as the DOM's numbers, given its `buttons` masks.
/// Pointer events say only when the first button goes down and the last comes
/// up.
pub fn button_changes(before : Int32, now : Int32) -> Array[(Int32, Bool)] {
  let changes = []
  for bit, button in ([0, 2, 1, 3, 4] : Array[Int32]) {
    let down = ((now >> bit) & 1) == 1
    if down != (((before >> bit) & 1) == 1) {
      changes.push((button, down))
    }
  }
  changes
}
