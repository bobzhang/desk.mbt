///|
/// Whether to print every mouse event as it goes out.
let tracing : Ref[Bool] = { val: false, }

///|
/// Prints the mouse events that go to the other machine and its version, to find
/// out where a click gets lost. Never what is typed.
pub fn trace_mouse() -> Unit {
  tracing.val = true
}

///|
fn trace(line : () -> String) -> Unit {
  if tracing.val {
    println("trace \{@async.now() % 1_000_000} \{line()}")
  }
}

///|
/// The event as the other machine reads it: the low bits say what happened, the
/// others with which button.
fn describe_mouse(event : @proto.MouseEvent) -> String {
  let kind = match event.mask & 7 {
    0 => "move"
    1 => "down"
    2 => "up"
    3 => "wheel"
    4 => "trackpad"
    5 => "move by"
    other => "kind \{other}"
  }
  let button = match event.mask >> 3 {
    0 => ""
    1 => " left"
    2 => " right"
    4 => " middle"
    other => " button \{other}"
  }
  let held = if event.modifiers.is_empty() {
    ""
  } else {
    " with keys \{event.modifiers.map(key => @debug.to_string(key)).join(", ")}"
  }
  "\{kind}\{button} \{event.x},\{event.y}\{held}"
}
