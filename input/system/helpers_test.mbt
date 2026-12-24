///|
/// A Mac that writes down what it is told to do.
priv struct Desk {
  machine : @system.Machine
  log : Array[String]
  mut now : Int64
  /// Where the pointer is. Moves arrive only when `settle` is called.
  mut at : (Int32, Int32)
  mut next : (Int32, Int32)
}

///|
/// Two displays: one of 1920 by 1080, and 1280 by 800 to its left, lower.
fn desk(layout~ : (Char) -> UInt32? = _ => None) -> Desk {
  let log = []
  let desk : Ref[Desk?] = Ref(None)
  let machine = @system.Machine(system={
    post: action => {
      log.push(show(action))
      if action is Move(at, ..) {
        desk.val.unwrap().next = at
      }
    },
    displays: () => {
      [
        { x: 0, y: 0, width: 1920, height: 1080, },
        { x: -1280, y: 200, width: 1280, height: 800, },
      ]
    },
    pointer: () => desk.val.unwrap().at,
    key_of: layout,
    now: () => desk.val.unwrap().now,
    double_click: () => 500,
  })
  let made = { machine, log, now: 1000, at: (100, 100), next: (100, 100), }
  desk.val = Some(made)
  made
}

///|
fn Desk::take(self : Desk) -> String {
  let all = self.log.join("; ")
  self.log.clear()
  all
}

///|
fn Desk::settle(self : Desk, ms : Int64) -> Unit {
  self.now += ms
  self.at = self.next
}

///|
fn show(action : @system.Action) -> String {
  let (text, flags) : (String, UInt32) = match action {
    Move((x, y), by~, click~, flags~) => {
      let by = if by is Some((dx, dy)) { " by \{dx},\{dy}" } else { "" }
      let what = if click is Some(click) {
        "drag \{show_click(click)}"
      } else {
        "move"
      }
      ("\{what} \{x},\{y}\{by}", flags)
    }
    Button(click, (x, y), down~, flags~) => {
      let what = if down { "down" } else { "up" }
      ("\{show_click(click)} \{what} \{x},\{y}", flags)
    }
    Scroll(x~, y~, exact~, flags~) => {
      let unit = if exact { "points" } else { "lines" }
      ("scroll \{x},\{y} \{unit}", flags)
    }
    Key(code, down~, repeat~, flags~) => {
      let sign = if repeat { "*" } else if down { "+" } else { "-" }
      ("\{sign}\{code.to_string(radix=16)}", flags)
    }
    Text(text, flags~) => ("'\{text}'", flags)
    Lock => ("lock", 0)
  }
  "\{text}\{show_flags(flags)}"
}

///|
fn show_click(click : @system.Click) -> String {
  let name = match click.button {
    Left => "left"
    Right => "right"
    Middle => "middle"
    Back => "back"
    Forward => "forward"
  }
  if click.count == 1 {
    name
  } else {
    "\{name}\{click.count}"
  }
}

///|
/// Names every bit, so that a stray one shows.
fn show_flags(flags : UInt32) -> String {
  let names : Array[(UInt32, String)] = [
    (0x10_0008, "cmd"),
    (0x10_0010, "rcmd"),
    (0x4_0001, "ctrl"),
    (0x4_2000, "rctrl"),
    (0x8_0020, "opt"),
    (0x8_0040, "ropt"),
    (0x2_0002, "shift"),
    (0x2_0004, "rshift"),
    (0x1_0000, "caps"),
    (0x80_0000, "fn"),
  ]
  let mut left = flags
  let mut out = ""
  for entry in names {
    let (bits, name) = entry
    if (flags & bits) == bits {
      left = left & bits.lnot()
      out += " \{name}"
    }
  }
  if left != 0 {
    out += " \{left.to_string(radix=16)}"
  }
  out
}

///|
fn key(
  union : @proto.KeyEvent_Union,
  down~ : Bool = false,
  press~ : Bool = false,
  modifiers~ : Array[@proto.ControlKey] = [],
  mode~ : @proto.KeyboardMode = Legacy,
) -> @proto.KeyEvent {
  KeyEvent(down, press, modifiers, mode, union~)
}

///|
fn mouse(
  mask : Int32,
  x : Int32,
  y : Int32,
  modifiers~ : Array[@proto.ControlKey] = [],
) -> @proto.MouseEvent {
  MouseEvent(mask, x, y, modifiers)
}
