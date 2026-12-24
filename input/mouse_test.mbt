///|
/// Shown as RustDesk splits it: button bits, then the kind of event.
fn show_mouse(events : Array[@proto.MouseEvent]) -> String {
  events
  .map(e => {
    let modifiers = e.modifiers.map(m => " " + @debug.to_string(m)).join("")
    "\{e.mask >> 3}|\{e.mask & 7} (\{e.x}, \{e.y})\{modifiers}"
  })
  .join(", ")
}

///|
fn display(
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  scale~ : Double = 0,
) -> @session.Display {
  {
    x,
    y,
    width,
    height,
    name: "",
    online: true,
    cursor_embedded: false,
    scale,
  }
}

///|
test "buttons" {
  let mouse = @input.Mouse(platform=Windows)
  // DOM order is left, middle, right, back, forward; RustDesk's bits are left 1,
  // right 2, middle 4, back 8, forward 16.
  let masks = []
  for dom in 0..<6 {
    guard @input.Button::from_dom(dom) is Some(button) else { continue }
    masks.push(mouse.button(button, down=true)[0].mask)
    masks.push(mouse.button(button, down=false)[0].mask)
  }
  assert_eq(masks, [9, 10, 33, 34, 17, 18, 65, 66, 129, 130])
  // The pointer goes first, once.
  inspect(
    show_mouse(
      mouse.button(Left, down=true, position=(5, 6)) +
      mouse.button(Left, down=false, position=(5, 6)),
    ),
    content="0|0 (5, 6), 1|1 (5, 6), 1|2 (5, 6)",
  )
  inspect(
    show_mouse(
      mouse.move_to(
        (-3, 7),
        modifiers=@input.Modifiers(alt=true, ctrl=true, shift=true, meta=true),
      ),
    ),
    content="0|0 (-3, 7) Alt Shift Control Meta",
  )
  let swapped = @input.Mouse(platform=Windows, swap_buttons=true)
  assert_eq(swapped.button(Left, down=true)[0].mask, 17)
  assert_eq(swapped.button(Right, down=true)[0].mask, 9)
  assert_eq(swapped.button(Middle, down=true)[0].mask, 33)
}

///|
test "losing focus releases buttons" {
  let mouse = @input.Mouse(platform=Linux)
  mouse.button(Left, down=true, position=(1, 2)) |> ignore
  mouse.button(Right, down=true) |> ignore
  inspect(show_mouse(mouse.release_all()), content="1|2 (1, 2), 2|2 (1, 2)")
  assert_eq(mouse.release_all().length(), 0)
  // A release without its press, such as a drag that began elsewhere.
  assert_eq(mouse.button(Left, down=false).length(), 0)
}

///|
test "wheel" {
  let mouse = @input.Mouse(platform=Windows)
  inspect(show_mouse(mouse.wheel(0, 100)), content="0|3 (0, -1)")
  inspect(show_mouse(mouse.wheel(0, -300)), content="0|3 (0, 3)")
  inspect(show_mouse(mouse.wheel(100, 20)), content="0|3 (-1, 0)")
  inspect(show_mouse(mouse.wheel(0, 3, mode=Line)), content="0|3 (0, -1)")
  inspect(show_mouse(mouse.wheel(0, 1, mode=Page)), content="0|3 (0, -1)")
  inspect(show_mouse(mouse.wheel(0, 1.0e12)), content="0|3 (0, -10)")
  assert_eq(mouse.wheel(0, 0).length(), 0)
  assert_eq(mouse.wheel(0, @double.not_a_number).length(), 0)
  let reversed = @input.Mouse(platform=Windows, reverse_wheel=true)
  inspect(show_mouse(reversed.wheel(0, 100)), content="0|3 (0, 1)")
}

///|
test "parts of a wheel click add up" {
  // Eight events of 15/120 make one click, sent half way.
  let mouse = @input.Mouse(platform=Windows)
  let sent = []
  for i in 0..<16 {
    for event in mouse.wheel(0, 12.5) {
      sent.push((i, event.y))
    }
  }
  assert_eq(sent, [(3, -1), (11, -1)])
  // Turning back drops the half click that is pending.
  let mouse = @input.Mouse(platform=Windows)
  assert_eq(mouse.wheel(0, 40).length(), 0)
  assert_eq(mouse.wheel(0, -40).length(), 0)
  assert_eq(mouse.wheel(0, -20).length(), 1)
  // After a loss of focus nothing is pending.
  assert_eq(mouse.wheel(0, 40).length(), 0)
  mouse.release_all() |> ignore
  assert_eq(mouse.wheel(0, 40).length(), 0)
}

///|
test "Shift and wheel on a Mac peer" {
  let shift = @input.Modifiers(shift=true)
  let mac = @input.Mouse(platform=MacOS)
  inspect(
    show_mouse(mac.wheel(100, 0, modifiers=shift)),
    content="0|3 (0, -1) Shift",
  )
  let windows = @input.Mouse(platform=Windows)
  inspect(
    show_mouse(windows.wheel(100, 0, modifiers=shift)),
    content="0|3 (-1, 0) Shift",
  )
}

///|
test "trackpad" {
  let mouse = @input.Mouse(platform=MacOS)
  inspect(show_mouse(mouse.trackpad(0, 12)), content="0|4 (0, -12)")
  // Mostly vertical is vertical; a real diagonal stays.
  inspect(show_mouse(mouse.trackpad(5, 12)), content="0|4 (0, -12)")
  inspect(show_mouse(mouse.trackpad(-10, 12)), content="0|4 (10, -12)")
  // Slow movement is not lost.
  let mut total = 0
  for _ in 0..<10 {
    for event in mouse.trackpad(0, 0.3) {
      total += event.y
    }
  }
  assert_eq(total, -3)
  let linux = @input.Mouse(platform=Linux)
  inspect(show_mouse(linux.trackpad(0, 100)), content="0|4 (0, -6)")
  let windows = @input.Mouse(platform=Windows, on_mac=true, trackpad_speed=2)
  inspect(show_mouse(windows.trackpad(0, 10)), content="0|4 (0, -50)")
}

///|
test "relative movement" {
  let mouse = @input.Mouse(platform=Windows)
  mouse.move_to((1, 1)) |> ignore
  inspect(show_mouse(mouse.move_by(3, -4.5)), content="0|5 (3, -4)")
  inspect(show_mouse(mouse.move_by(0, -0.5)), content="0|5 (0, -1)")
  inspect(show_mouse(mouse.move_by(1.0e9, 0)), content="0|5 (10000, 0)")
  // The pointer has left (1, 1), so going back there is news.
  assert_eq(mouse.move_to((1, 1)).length(), 1)
  assert_true(@input.supports_relative_mouse("1.4.5"))
  assert_true(!@input.supports_relative_mouse("1.4.4"))
}

///|
test "canvas to remote position" {
  // A second display left of the main one, shown at half size, centred.
  let view = @input.View::fit(
    display(-1920, 100, 1920, 1080),
    platform=MacOS,
    canvas_width=1000,
    canvas_height=540,
  )
  assert_eq(view.to_remote(20, 0), (-1920, 100))
  assert_eq(view.to_remote(500, 270), (-960, 640))
  // The last canvas pixel reaches the last remote one, and so does anything past.
  assert_eq(view.to_remote(979, 539), (-1, 1179))
  assert_eq(view.to_remote(5000, 5000), (-1, 1179))
  assert_eq(view.to_remote(-5000, -5000), (-1920, 100))
  assert_true(view.contains(20, 0))
  assert_true(!view.contains(19, 0))
  assert_true(!view.contains(980, 0))
}

///|
test "canvas edges and scales" {
  let at = (platform, info, x, y) => {
    @input.View::fit(info, platform~, canvas_width=800, canvas_height=600).to_remote(
      x, y,
    )
  }
  // Windows may go one past the edge, which it needs to snap windows.
  assert_eq(at(Windows, display(0, 0, 800, 600), 900, 900), (800, 600))
  assert_eq(at(Linux, display(0, 0, 800, 600), 900, 900), (799, 599))
  // Every position maps to itself at full size.
  for x in 0..<800 {
    assert_eq(at(Linux, display(0, 0, 800, 600), x.to_double(), 0), (x, 0))
  }
  // Enlarged: several canvas pixels share a remote one.
  assert_eq(at(Linux, display(0, 0, 400, 300), 799, 599), (399, 299))
  assert_eq(at(Linux, display(0, 0, 400, 300), 1.9, 1.9), (0, 0))
  // A Linux peer at 200% takes positions in its scaled units.
  assert_eq(
    at(Linux, display(10, 0, 1600, 1200, scale=2), 400, 300),
    (410, 300),
  )
  assert_eq(
    at(Linux, display(10, 0, 1600, 1200, scale=2), 799, 599),
    (809, 599),
  )
  assert_eq(
    at(MacOS, display(10, 0, 1600, 1200, scale=2), 400, 300),
    (810, 600),
  )
  // Nonsense stays inside.
  assert_eq(at(Linux, display(7, 8, 0, 0), 5, 5), (7, 8))
  assert_eq(
    at(Linux, display(7, 8, 800, 600), @double.not_a_number, 5),
    (7, 13),
  )
}
