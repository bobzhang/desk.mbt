///|
/// A `CGEventRef`, or null where there are none.
#external
priv type Event

///|
extern "c" fn may_control_c() -> Bool = "desk_input_may_control"

///|
extern "c" fn ask_c() -> Bool = "desk_input_ask"

///|
extern "c" fn key_event(
  code : UInt32,
  down : Bool,
  repeat : Bool,
  flags : UInt32,
) -> Event = "desk_input_key"

///|
#borrow(text)
extern "c" fn text_event(text : Bytes, down : Bool, flags : UInt32) -> Event = "desk_input_text"

///|
extern "c" fn button_event(
  button : Int32,
  down : Bool,
  x : Int32,
  y : Int32,
  count : Int32,
  number : Int32,
  flags : UInt32,
) -> Event = "desk_input_button"

///|
extern "c" fn move_event(
  button : Int32,
  x : Int32,
  y : Int32,
  count : Int32,
  number : Int32,
  flags : UInt32,
) -> Event = "desk_input_move"

///|
extern "c" fn Event::move_by(self : Event, dx : Int32, dy : Int32) = "desk_input_move_by"

///|
extern "c" fn scroll_event(
  x : Int32,
  y : Int32,
  exact : Bool,
  flags : UInt32,
) -> Event = "desk_input_scroll"

///|
extern "c" fn Event::post(self : Event) = "desk_input_post"

///|
extern "c" fn lock_c() -> Bool = "desk_input_lock"

///|
extern "c" fn displays_c() -> FixedArray[Int32] = "desk_input_displays"

///|
extern "c" fn pointer_c() -> Int64 = "desk_input_pointer"

///|
extern "c" fn key_of_c(char : Int32) -> Int32 = "desk_input_key_of"

///|
extern "c" fn now_c() -> Int64 = "desk_input_now"

///|
extern "c" fn double_click_c() -> Double = "desk_cursor_double_click"

///|
/// Whether macOS lets this program move the mouse and type. Without that it
/// silently drops all events.
pub fn may_control() -> Bool {
  may_control_c()
}

///|
/// Shows the system's dialog that leads to the Accessibility settings, unless
/// this program is allowed already, which is what it returns. The user answers
/// later: ask `may_control` again.
pub fn ask_to_control() -> Bool {
  ask_c()
}

///|
/// Locks this Mac's screen.
pub fn lock_screen() -> Unit {
  if !lock_c() {
    // The shortcut. Only needed if a future macOS loses the function for it.
    let flags = CONTROL | COMMAND
    key_event(0x0C, true, false, flags).post()
    key_event(0x0C, false, false, flags).post()
  }
}

///|
/// Where the pointer is, in points.
pub fn cursor_position() -> (Int32, Int32) {
  let at = pointer_c()
  ((at >> 32).to_int(), at.to_int())
}

///|
/// This Mac.
pub fn System::mac() -> System {
  {
    post: action => {
      if action is Lock {
        lock_screen()
      }
      for event in action.events() {
        event.post()
      }
    },
    displays: () => {
      let all = displays_c()
      Array::makei(all.length() / 4, i => {
        x: all[i * 4],
        y: all[i * 4 + 1],
        width: all[i * 4 + 2],
        height: all[i * 4 + 3],
      })
    },
    pointer: cursor_position,
    key_of: char => {
      let code = key_of_c(char.to_int())
      if code >= 0 {
        Some(code.reinterpret_as_uint())
      } else {
        None
      }
    },
    now: now_c,
    double_click: () => {
      let seconds = double_click_c()
      if seconds > 0 {
        (seconds * 1000).to_int64()
      } else {
        500
      }
    },
  }
}

///|
/// The system's events for an action, not posted yet.
fn Action::events(self : Action) -> Array[Event] {
  match self {
    Move((x, y), by~, click~, flags~) => {
      let event = match click {
        Some({ button, count, number, }) =>
          move_event(button_number(button), x, y, count, number, flags)
        None => move_event(-1, x, y, 0, 0, flags)
      }
      if by is Some((dx, dy)) {
        event.move_by(dx, dy)
      }
      [event]
    }
    Button({ button, count, number, }, (x, y), down~, flags~) =>
      [button_event(button_number(button), down, x, y, count, number, flags)]
    Scroll(x~, y~, exact~, flags~) => [scroll_event(x, y, exact, flags)]
    Key(code, down~, repeat~, flags~) => [key_event(code, down, repeat, flags)]
    Text(text, flags~) => {
      let text = @utf16.encode(text, endianness=Little)
      [text_event(text, true, flags), text_event(text, false, flags)]
    }
    Lock => []
  }
}

///|
fn button_number(button : @input.Button) -> Int32 {
  match button {
    Left => 0
    Right => 1
    Middle => 2
    Back => 3
    Forward => 4
  }
}
