///|
/// Sends mouse and keyboard to the machine, and shows its cursor.
struct Input {
  send : (FromPage) -> Unit
  canvas : Element
  moves : Moves
  wheel : WheelGuess
  keys : Keys
  cursors : Cursors
  mut enabled : Bool
  /// The native side knows that the picture has the keyboard.
  mut focused : Bool
  /// The DOM's mask of pressed buttons, as the machine knows it.
  mut buttons : Int32
  /// The size of the picture against the machine's screen.
  mut scale : Double
}

///|
fn Input::Input(send~ : (FromPage) -> Unit) -> Input {
  let canvas = element("picture")
  let input = {
    send,
    canvas,
    moves: Moves(),
    wheel: WheelGuess(),
    keys: Keys(mac=is_mac()),
    cursors: Cursors(),
    enabled: false,
    focused: false,
    buttons: 0,
    scale: 1,
  }
  canvas.listen("pointerdown", event => {
    // Or it would select text, or scroll on a middle click. This also stops it
    // from moving the focus.
    event.prevent()
    focus("picture")
    canvas.capture(event.number("pointerId"))
    input.point(event)
  })
  canvas.listen("pointermove", event => input.point(event))
  canvas.listen("pointerup", event => input.point(event))
  canvas.listen("pointercancel", event => input.point(event))
  // Side buttons would go back and forward in the history.
  for name in ["mousedown", "mouseup", "auxclick", "contextmenu", "dragstart"] {
    canvas.listen(name, event => event.prevent())
  }
  canvas.listen("wheel", event => input.scroll(event))
  canvas.listen("keydown", event => input.press(event))
  canvas.listen("keyup", event => input.release(event))
  canvas.listen("focus", _ => input.focus())
  canvas.listen("blur", _ => input.lift())
  document_target().listen("visibilitychange", _ => {
    if is_hidden() {
      input.lift()
    } else {
      input.focus()
    }
  })
  input
}

///|
fn Input::enable(self : Input, on : Bool) -> Unit {
  guard on != self.enabled else { return }
  if !on && (self.focused || self.buttons != 0 || self.keys.any()) {
    self.lift()
  }
  self.enabled = on
  self.moves.flush() |> ignore
  self.show_cursor()
  self.focus()
}

///|
/// Says that keys go to the machine now, if they do. Only then may what was
/// copied here go there.
fn Input::focus(self : Input) -> Unit {
  if self.enabled && !self.focused && has_keyboard("picture") {
    self.focused = true
    (self.send)(Focus)
  }
}

///|
/// Lifts every key and button.
fn Input::lift(self : Input) -> Unit {
  guard self.enabled else { return }
  self.flush()
  self.keys.clear()
  self.buttons = 0
  self.focused = false
  (self.send)(Blur)
}

///|
fn Input::flush(self : Input) -> Unit {
  if self.moves.flush() is Some(message) && self.enabled {
    (self.send)(message)
  }
}

///|
fn held(event : Event) -> @link.Held {
  {
    alt: event.flag("altKey"),
    ctrl: event.flag("ctrlKey"),
    shift: event.flag("shiftKey"),
    meta: event.flag("metaKey"),
  }
}

///|
fn Input::point(self : Input, event : Event) -> Unit {
  guard self.enabled else { return }
  let rect : Rect = {
    left: self.canvas.left(),
    top: self.canvas.top(),
    width: self.canvas.width(),
    height: self.canvas.height(),
  }
  let place = rect.place(event.number("clientX"), event.number("clientY"))
  let held = held(event)
  if self.moves.hold(place, held) {
    next_frame(() => self.flush())
  }
  let buttons = event.number("buttons").to_int()
  let changes = @logic.button_changes(self.buttons, buttons)
  self.buttons = buttons
  if changes.length() > 0 {
    self.flush()
  }
  for change in changes {
    let (button, down) = change
    (self.send)(Button(place, button~, down~, held~))
  }
}

///|
fn Input::scroll(self : Input, event : Event) -> Unit {
  event.prevent()
  guard self.enabled else { return }
  self.flush()
  let mode = event.number("deltaMode").to_int()
  (self.send)(
    Wheel(
      dx=event.number("deltaX"),
      dy=event.number("deltaY"),
      mode~,
      trackpad=self.wheel.is_trackpad(
        mode~,
        steps_x=event.number("wheelDeltaX"),
        steps_y=event.number("wheelDeltaY"),
        now=now(),
      ),
      held=held(event),
    ),
  )
}

///|
fn Input::press(self : Input, event : Event) -> Unit {
  let code = event.text("code")
  if @logic.is_release(code, held(event)) {
    event.prevent()
    focus("disconnect")
    return
  }
  // Without control the keyboard works the page as usual.
  guard self.enabled else { return }
  event.prevent()
  let strokes = self.keys.press(
    code~,
    key=event.text("key"),
    repeat=event.flag("repeat"),
  )
  self.strike(strokes, event)
}

///|
fn Input::release(self : Input, event : Event) -> Unit {
  guard self.enabled else { return }
  event.prevent()
  self.strike(
    self.keys.release(code=event.text("code"), key=event.text("key")),
    event,
  )
}

///|
fn Input::strike(
  self : Input,
  strokes : Array[@logic.Stroke],
  event : Event,
) -> Unit {
  for stroke in strokes {
    (self.send)(
      Key(
        code=stroke.code,
        key=stroke.key,
        down=stroke.down,
        held=held(event),
        alt_graph=event.modifier("AltGraph"),
        caps_lock=event.modifier("CapsLock"),
        num_lock=event.modifier("NumLock"),
      ),
    )
  }
}

///|
/// Takes the messages about cursors.
fn Input::change_cursor(self : Input, message : ToPage) -> Unit {
  match message {
    CursorShape(id~, width~, height~, hot_x~, hot_y~) =>
      if self.cursors.add(id~, width~, height~, hot_x~, hot_y~) {
        fetch_cursor(id, width, height, image => {
          self.cursors.fill(id, image)
          self.show_cursor()
        })
      }
    CursorSelected(id~) => {
      self.cursors.select(id)
      self.show_cursor()
    }
    _ => ()
  }
}

///|
fn Input::rescale(self : Input, scale : Double) -> Unit {
  self.scale = scale
  self.show_cursor()
}

///|
fn Input::show_cursor(self : Input) -> Unit {
  self.canvas.style(
    "cursor",
    if self.enabled {
      self.cursors.css(self.scale)
    } else {
      "default"
    },
  )
}
