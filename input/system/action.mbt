///|
/// One thing for the Mac to do. Positions are points on the desktop, which is
/// what macOS places its displays in.
///
/// `flags` are those of `CGEventFlags`. Every action says all of its own, so
/// neither the Mac's own keyboard nor another viewer changes what it means.
#derive(Eq, Debug)
pub(all) enum Action {
  /// A drag when `click` is set. `by` is only set for a relative movement:
  /// programs that capture the pointer read that and not the position.
  Move((Int32, Int32), by~ : (Int32, Int32)?, click~ : Click?, flags~ : UInt32)
  Button(Click, (Int32, Int32), down~ : Bool, flags~ : UInt32)
  /// Up and left are positive. Lines, or points when `exact`.
  Scroll(x~ : Int32, y~ : Int32, exact~ : Bool, flags~ : UInt32)
  Key(UInt32, down~ : Bool, repeat~ : Bool, flags~ : UInt32)
  /// What one key press types, whatever the keyboard layout.
  Text(String, flags~ : UInt32)
  Lock
}

///|
/// A button press. The drags and the release that follow repeat it, as they do
/// for a real mouse; some programs lose clicks or stop composing text otherwise.
#derive(Eq, Debug)
pub(all) struct Click {
  button : @input.Button
  /// 2 for a double click.
  count : Int32
  /// Tells one press from the next.
  number : Int32
}

///|
/// A display, in points.
#derive(Eq, Debug)
pub(all) struct Area {
  x : Int32
  y : Int32
  width : Int32
  height : Int32
}

///|
/// What a `Machine` needs from the system. Tests give their own.
pub(all) struct System {
  post : (Action) -> Unit
  displays : () -> Array[Area]
  pointer : () -> (Int32, Int32)
  /// The key that types a character without modifiers in the current layout.
  key_of : (Char) -> UInt32?
  /// Milliseconds, from any start.
  now : () -> Int64
  /// The longest time between the clicks of a double click, in milliseconds.
  double_click : () -> Int64
}

///|
const CAPS_LOCK : UInt32 = 0x1_0000

///|
const SHIFT : UInt32 = 0x2_0000

///|
const CONTROL : UInt32 = 0x4_0000

///|
const OPTION : UInt32 = 0x8_0000

///|
const COMMAND : UInt32 = 0x10_0000

///|
/// Control and Command, with the bits for both of their sides.
const SHORTCUT : UInt32 = 0x14_2019

///|
const FN : UInt32 = 0x80_0000

///|
/// The flags a key sets while it is down. The low bits, from `IOLLEvent.h`, tell
/// left from right.
fn modifier_flags(code : UInt32) -> UInt32 {
  match code {
    0x3B => CONTROL | 0x1
    0x38 => SHIFT | 0x2
    0x3C => SHIFT | 0x4
    0x37 => COMMAND | 0x8
    0x36 => COMMAND | 0x10
    0x3A => OPTION | 0x20
    0x3D => OPTION | 0x40
    0x3E => CONTROL | 0x2000
    0x39 => CAPS_LOCK
    0x3F => FN
    _ => 0
  }
}

///|
/// Adds the modifiers an event lists. One that is also held stays on its side.
fn with_listed(flags : UInt32, modifiers : Array[@proto.ControlKey]) -> UInt32 {
  let mut flags = flags
  for key in modifiers {
    guard key_name(key) is Some(name) && key_code(name) is Some(code) else {
      continue
    }
    let added = modifier_flags(code)
    if (flags & added & 0xFFFF_0000) == 0 {
      flags = flags | added
    }
  }
  flags
}
