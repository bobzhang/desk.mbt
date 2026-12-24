///|
const LEFT_DOWN : Int32 = 9

///|
const LEFT_UP : Int32 = 10

///|
test "moving stays on the displays" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let at = (x, y) => {
    viewer.mouse(mouse(0, x, y))
    desk.take()
  }
  inspect(at(10, 20), content="move 10,20")
  inspect(at(1920, 1080), content="move 1919,1079")
  inspect(at(-1280, 999), content="move -1280,999")
  // Above the lower display: its edge is closer than the other's.
  inspect(at(-600, 0), content="move -600,200")
  inspect(at(-100, 0), content="move 0,0")
  inspect(at(1_000_000, -1_000_000), content="move 1919,0")
  inspect(at(@int.MIN_VALUE, @int.MAX_VALUE), content="move -1280,999")
  inspect(at(@int.MAX_VALUE, @int.MIN_VALUE), content="move 1919,0")
}

///|
test "moving with a button held drags" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  for
    each in [
      (1, "left"),
      (2, "right"),
      (4, "middle"),
      (8, "back"),
      (16, "forward"),
    ] {
    let (bit, name) = each
    viewer.mouse(mouse(0, 5, 5))
    viewer.mouse(mouse((bit << 3) | 1, 0, 0))
    viewer.mouse(mouse(0, 6, 7))
    viewer.mouse(mouse((bit << 3) | 2, 0, 0))
    viewer.mouse(mouse(0, 8, 8))
    assert_eq(
      desk.take(),
      "move 5,5; \{name} down 5,5; drag \{name} 6,7; \{name} up 6,7; move 8,8",
    )
  }
  // The left button decides when there are two.
  viewer.mouse(mouse((2 << 3) | 1, 0, 0))
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  desk.take() |> ignore
  viewer.mouse(mouse(0, 1, 1))
  viewer.mouse(mouse(LEFT_UP, 0, 0))
  viewer.mouse(mouse(0, 2, 2))
  inspect(desk.take(), content="drag left 1,1; left up 1,1; drag right 2,2")
}

///|
test "a click goes where the pointer was sent, or else where it is" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.mouse(mouse(0, 300, 300))
  // The system has not caught up yet. The event's own position does not count.
  viewer.mouse(mouse(LEFT_DOWN, 7, 7))
  viewer.mouse(mouse(LEFT_UP, 7, 7))
  inspect(
    desk.take(),
    content="move 300,300; left down 300,300; left up 300,300",
  )
  // Someone at the Mac moved it since.
  desk.settle(5000)
  desk.at = (50, 60)
  viewer.mouse(mouse(LEFT_DOWN, 300, 300))
  viewer.mouse(mouse(LEFT_UP, 300, 300))
  inspect(desk.take(), content="left down 50,60; left up 50,60")
}

///|
test "double and triple clicks" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let click = bit => {
    viewer.mouse(mouse((bit << 3) | 1, 0, 0))
    viewer.mouse(mouse((bit << 3) | 2, 0, 0))
    desk.settle(200)
    desk.take()
  }
  inspect(click(1), content="left down 100,100; left up 100,100")
  inspect(click(1), content="left2 down 100,100; left2 up 100,100")
  viewer.mouse(mouse(0, 103, 96))
  desk.take() |> ignore
  inspect(click(1), content="left3 down 103,96; left3 up 103,96")
  // Too far, too late, another button.
  viewer.mouse(mouse(0, 109, 96))
  desk.take() |> ignore
  inspect(click(1), content="left down 109,96; left up 109,96")
  desk.settle(301)
  inspect(click(1), content="left down 109,96; left up 109,96")
  inspect(click(2), content="right down 109,96; right up 109,96")
  inspect(click(1), content="left down 109,96; left up 109,96")
  // The drag of a double click, which selects words, says so too.
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  viewer.mouse(mouse(0, 200, 96))
  inspect(desk.take(), content="left2 down 109,96; drag left2 200,96")
}

///|
test "each press has a number that its drag and release repeat" {
  let numbers = []
  let machine = @system.Machine(system={
    post: action => {
      match action {
        Button(click, _, ..) | Move(_, click=Some(click), ..) =>
          numbers.push(click.number)
        _ => ()
      }
    },
    displays: () => [],
    pointer: () => (0, 0),
    key_of: _ => None,
    now: () => 0,
    double_click: () => 500,
  })
  let viewer = @system.Injector(machine)
  for _ in 0..<2 {
    viewer.mouse(mouse(LEFT_DOWN, 0, 0))
    viewer.mouse(mouse(0, 1, 1))
    viewer.mouse(mouse(LEFT_UP, 0, 0))
  }
  assert_eq(numbers, [1, 1, 1, 2, 2, 2])
  for _ in 0..<40_000 {
    viewer.mouse(mouse(LEFT_DOWN, 0, 0))
    viewer.mouse(mouse(LEFT_UP, 0, 0))
  }
  assert_true(numbers.iter().all(n => n >= 1 && n <= 0x7FFF))
}

///|
test "wheel and trackpad" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let send = (kind, x, y, modifiers) => {
    viewer.mouse(mouse(kind, x, y, modifiers~))
    desk.take()
  }
  inspect(send(3, 0, 1, []), content="scroll 0,1 lines")
  inspect(send(3, 0, -3, []), content="scroll 0,-3 lines")
  inspect(send(3, 2, 0, []), content="scroll 2,0 lines")
  inspect(send(4, -7, 12, []), content="scroll -7,12 points")
  inspect(send(3, 0, 1, [Control]), content="scroll 0,1 lines ctrl")
  // Shift turns a wheel, but not a trackpad.
  inspect(send(3, 0, 2, [Shift]), content="scroll 2,0 lines shift")
  inspect(send(3, 4, 0, [Shift]), content="scroll 4,0 lines shift")
  inspect(send(4, 0, 2, [Shift]), content="scroll 0,2 points shift")
  inspect(
    send(3, @int.MIN_VALUE, @int.MAX_VALUE, []),
    content="scroll -10000,10000 lines",
  )
  inspect(send(3, 0, 0, []), content="")
}

///|
test "relative movement" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let send = (x, y) => {
    viewer.mouse(mouse(5, x, y))
    desk.take()
  }
  inspect(send(3, -4), content="move 103,96 by 3,-4")
  // Adds to what was sent, although the system is behind.
  inspect(send(3, -4), content="move 106,92 by 3,-4")
  // At an edge the pointer stays, and the distance still arrives.
  inspect(send(5000, 0), content="move 1919,92 by 5000,0")
  inspect(send(5000, 0), content="move 1919,92 by 5000,0")
  inspect(
    send(@int.MAX_VALUE, @int.MIN_VALUE),
    content="move 1919,0 by 10000,-10000",
  )
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  desk.take() |> ignore
  inspect(send(-1, 1), content="drag left 1918,1 by -1,1")
}

///|
test "clicks with modifiers" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.mouse(mouse(LEFT_DOWN, 0, 0, modifiers=[Meta, Shift]))
  viewer.mouse(mouse(LEFT_UP, 0, 0, modifiers=[Meta, Shift]))
  inspect(
    desk.take(),
    content="left down 100,100 cmd shift; left up 100,100 cmd shift",
  )
  // A held one counts even if it is not listed, except in a press, which lists
  // them all: this one's release got lost.
  viewer.key(key(Chr(0x36), down=true, mode=Map))
  viewer.mouse(mouse(0, 1, 1))
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  viewer.mouse(mouse(LEFT_UP, 0, 0))
  inspect(
    desk.take(),
    content="+36 rcmd; move 1,1 rcmd; -36; left down 1,1; left up 1,1",
  )
}

///|
test "nonsense from the mouse does nothing" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  for
    mask in [
      1,
      2,
      6,
      7,
      LEFT_UP,
      (3 << 3) | 1,
      (32 << 3) | 1,
      -1,
      -7,
      @int.MIN_VALUE | 1,
      @int.MAX_VALUE,
    ] {
    viewer.mouse(mouse(mask, 1, 1))
  }
  inspect(desk.take(), content="")
  viewer.pointer(Default::default())
  let pinch = @proto.TouchScaleUpdate::TouchScaleUpdate(5)
  let touch = @proto.TouchEvent::TouchEvent(union=ScaleUpdate(pinch))
  viewer.pointer(PointerDeviceEvent([], union=TouchEvent(touch)))
  inspect(desk.take(), content="")
}

///|
test "a second press of a held button is no other click" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  viewer.mouse(mouse(LEFT_DOWN, 0, 0))
  viewer.mouse(mouse(LEFT_UP, 0, 0))
  viewer.mouse(mouse(LEFT_UP, 0, 0))
  inspect(desk.take(), content="left down 100,100; left up 100,100")
}

///|
test "without displays positions are left alone" {
  let log = []
  let machine = @system.Machine(system={
    post: action => log.push(show(action)),
    displays: () => [{ x: 0, y: 0, width: 0, height: 0, }],
    pointer: () => (0, 0),
    key_of: _ => None,
    now: () => 0,
    double_click: () => 0,
  })
  @system.Injector(machine).mouse(mouse(0, 5, 6))
  assert_eq(log, ["move 5,6"])
}

///|
test "what our own mouse sends" {
  let desk = desk()
  let viewer = @system.Injector(desk.machine)
  let mouse = @input.Mouse(platform=MacOS)
  let send = (events : Array[@proto.MouseEvent]) => {
    for event in events {
      viewer.mouse(event)
    }
    desk.take()
  }
  let shift = @input.Modifiers(shift=true)
  inspect(send(mouse.move_to((40, 50))), content="move 40,50")
  inspect(
    send(mouse.button(Right, down=true, position=(41, 50))),
    content="move 41,50; right down 41,50",
  )
  inspect(send(mouse.move_to((60, 50))), content="drag right 60,50")
  inspect(send(mouse.release_all()), content="right up 60,50")
  inspect(
    send(mouse.button(Forward, down=true, modifiers=shift)),
    content="forward down 60,50 shift",
  )
  inspect(send(mouse.release_all()), content="forward up 60,50")
  // Down in the DOM is down here.
  inspect(send(mouse.wheel(0, 100)), content="scroll 0,-1 lines")
  inspect(send(mouse.wheel(100, 0)), content="scroll -1,0 lines")
  // Shift and a wheel, as a browser on Windows and one on a Mac report it.
  inspect(
    send(mouse.wheel(0, 100, modifiers=shift)),
    content="scroll -1,0 lines shift",
  )
  inspect(
    send(mouse.wheel(100, 0, modifiers=shift)),
    content="scroll -1,0 lines shift",
  )
  inspect(send(mouse.trackpad(3, 40)), content="scroll 0,-40 points")
  inspect(send(mouse.trackpad(-30, 25)), content="scroll 30,-25 points")
  inspect(send(mouse.move_by(5, -6)), content="move 65,44 by 5,-6")
}
