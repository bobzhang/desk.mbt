///|
const HOST_APP : String = "host/dist/Desk Host.app"

///|
/// Our viewer, which keeps reading while the test does other things.
priv struct Watcher {
  remote : @viewer.Remote
  decoder : @oracle.Decoder
  mut peer : @session.Peer?
  mut frames : Int32
  mut bytes : Int32
  mut may_control : Bool
  mut cursors : Int32
  mut closed : String?
  changed : @async.Cond
}

///|
async fn Watcher::run(self : Watcher) -> Unit {
  while self.remote.next() is Some(events) {
    for event in events {
      match event {
        LoggedIn(peer) => self.peer = Some(peer)
        Video({ frames, .. }) =>
          for frame in frames {
            assert_true(self.decoder.decode(frame.data))
            self.frames += 1
            self.bytes += frame.data.length()
          }
        PermissionChanged(Keyboard, on) => self.may_control = on
        CursorShape(_) | CursorSelected(_) => self.cursors += 1
        Closed(reason) => self.closed = Some(reason)
        _ => ()
      }
    }
    self.changed.broadcast()
  }
}

///|
async fn Watcher::until(
  self : Watcher,
  what : String,
  ready : () -> Bool,
) -> Unit {
  let done = @async.with_timeout_opt(3000, () => {
    while !ready() {
      self.changed.wait()
    }
  })
  guard done is Some(_) else { fail("no \{what} within 3 seconds") }
}

///|
/// What the window in `window.m` says, line by line.
async fn Terminal::told(self : Terminal, line : String) -> Unit {
  @async.with_timeout(3000, () => {
    self.find(line, other => if other == line { Some(()) } else { None })
  }) catch {
    error if @async.is_being_cancelled() => raise error
    _ => fail("the window did not say \"\{line}\": \{self.seen.join(" | ")}")
  }
}

///|
/// The colours of the window's squares, in the BT.601 that viewers expect.
let squares : ReadOnlyArray[(String, (Double, Double, Double))] = [
  ("red", (0.8, 0.1, 0.1)),
  ("green", (0.1, 0.7, 0.1)),
  ("blue", (0.1, 0.1, 0.8)),
  ("grey", (0.5, 0.5, 0.5)),
]

///|
fn yuv(colour : (Double, Double, Double)) -> (Double, Double, Double) {
  let (r, g, b) = colour
  (
    16.0 + 65.481 * r + 128.553 * g + 24.966 * b,
    128.0 - 37.797 * r - 74.203 * g + 112.0 * b,
    128.0 + 112.0 * r - 93.786 * g - 18.214 * b,
  )
}

///|
fn round(value : Double) -> Int32 {
  value.round().to_int()
}

///|
/// This Mac's real screen, mouse and keyboard, through the packed host and a
/// server on this Mac. It runs only when named, since it needs macOS's
/// permissions. It clicks and types in a window of its own and looks at nothing
/// else on the screen. It can fail if someone uses the Mac meanwhile.
async fn real_mac(world : World) -> String {
  guard @fs.exists(HOST_APP) else { fail("run host/bundle.sh first") }
  let window = "\{world.here}/window"
  @process.run("/usr/bin/clang", [
    "-fobjc-arc", "-framework", "Cocoa", "interop/window.m", "-o", window,
  ])
  |> ignore
  let output = "\{world.here}/host.txt"
  let settings = "\{world.here}/real.json"
  let report = []
  @async.with_task_group(group => {
    let (screen, stdout) = @process.read_from_process()
    let (stdin, keyboard) = @process.write_to_process()
    defer keyboard.close()
    group.spawn_bg(no_wait=true, () => {
      @process.run(window, [], stdin=Shared(stdin), stdout=Shared(stdout))
      |> ignore
    })
    let window = { screen, keyboard, seen: [], }
    let (left, top) = window.find("its place", line => {
      guard line.split(" ").to_array() is ["window", x, y] else { return None }
      Some((@string.parse_int(x), @string.parse_int(y))) catch {
        _ => None
      }
    })
    @process.run("/usr/bin/open", [
      "-n",
      "--stdin",
      "/dev/null",
      "--stdout",
      output,
      HOST_APP,
      "--args",
      "--server",
      world.server("registry"),
      "--key",
      server_key(),
      "--settings",
      settings,
    ])
    |> ignore
    // By its settings file, which no other has.
    defer @async.protect_from_cancel(() => {
      @process.run("/usr/bin/pkill", ["-f", settings], accepted_exit_code=_ => {
        true
      })
      |> ignore
    })
    let said : async () -> String = () => {
      if @fs.exists(output) {
        @fs.read_text(output)
      } else {
        ""
      }
    }
    @async.with_timeout(5000, () => {
      while !said().contains("Viewers can connect.") {
        @async.sleep(50)
      }
    }) catch {
      error if @async.is_being_cancelled() => raise error
      _ => fail("the host only said: \{said()}")
    }
    let host = said()
    let can_control = !host.contains("mouse and keyboard")
    guard host.split("\n").find_first(line => line.has_prefix("ID "))
      is Some(line) &&
      line[3:].split(", one-time password ").to_array() is [id, password] else {
      fail("no password")
    }
    let begin = @async.now()
    let watcher = {
      remote: @viewer.Remote::connect(
        server=world.server("registry"),
        server_key=server_key(),
        config=viewer_config(
          peer_id=id.to_owned(),
          password=password.to_owned(),
        ),
      ),
      decoder: @oracle.Decoder(),
      peer: None,
      frames: 0,
      bytes: 0,
      may_control: true,
      cursors: 0,
      closed: None,
      changed: @async.Cond(),
    }
    defer watcher.remote.abort()
    group.spawn_bg(no_wait=true, () => watcher.run())
    watcher.until("picture", () => watcher.frames > 0)
    report.push("first picture after \{@async.now() - begin} ms")
    guard watcher.peer is Some({ displays: [.. displays], .. }) else {
      fail("no displays")
    }
    guard displays.search_by(display => {
        left >= display.x &&
        top >= display.y &&
        left < display.x + round(display.width.to_double() / display.scale) &&
        top < display.y + round(display.height.to_double() / display.scale)
      })
      is Some(shown) else {
      fail("the window is on no display")
    }
    let display = displays[shown]
    if shown != watcher.peer.unwrap().current_display {
      watcher.remote.act(session => session.switch_display(shown))
      let before = watcher.frames
      watcher.until("other display", () => watcher.frames > before)
    }
    assert_eq(
      (watcher.decoder.width(), watcher.decoder.height()),
      (display.width, display.height),
    )
    report.push("\{display.width} x \{display.height} at \{display.scale}")
    // A still picture gets sharper first.
    @async.sleep(1000)
    // Pixels from the display's corner, for a point in the window.
    let pixel = (from : Int32, origin : Int32) => {
      round((from - origin).to_double() * display.scale)
    }
    let mean = (square : Int32) => {
      watcher.decoder.mean(
        pixel(left + square * 160 + 20, display.x),
        pixel(top + 20, display.y),
        round(120.0 * display.scale),
        round(160.0 * display.scale),
      )
    }
    let mut worst = 0.0
    for i, square in squares {
      let (name, colour) = square
      let ((y, u, v), (seen_y, seen_u, seen_v)) = (yuv(colour), mean(i))
      let off = (y - seen_y)
        .abs()
        .max((u - seen_u).abs())
        .max((v - seen_v).abs())
      worst = worst.max(off)
      if off > 6 {
        fail(
          "\{name} is \{round(seen_y)} \{round(seen_u)} \{round(seen_v)}, not \{round(y)} \{round(u)} \{round(v)}",
        )
      }
    }
    report.push("colours within \{round(worst)} of 255")
    if !can_control {
      report.push("mouse and keyboard not tried: not allowed")
      watcher.remote.disconnect()
      return
    }
    control(watcher, window, display, (left, top), () => mean(3).0, report)
    watcher.remote.disconnect()
  })
  report.join(", ")
}

///|
/// Moves, clicks, scrolls and types in the window at `(left, top)`.
async fn control(
  watcher : Watcher,
  window : Terminal,
  display : @session.Display,
  corner : (Int32, Int32),
  grey : () -> Double,
  report : Array[String],
) -> Unit {
  // The window's lines, for when something does not arrive.
  errdefer {
    while @async.with_timeout_opt(200, () => window.screen.text.read_line())
          is Some(Some(line)) {
      window.seen.push(line)
    }
    println("the window said: \{window.seen.join(" | ")}")
    println("frames \{watcher.frames}, grey square \{round(grey())}")
  }
  let (left, top) = corner
  let mouse = @input.Mouse(platform=MacOS, on_mac=true)
  let act : async (Array[@proto.MouseEvent]) -> Unit = events => {
    watcher.remote.act(session => {
      for event in events {
        session.send(@proto.Message(union=MouseEvent(event)))
      }
    })
  }
  let press : async (Array[@proto.KeyEvent]) -> Unit = events => {
    watcher.remote.act(session => {
      for event in events {
        session.send(@proto.Message(union=KeyEvent(event)))
      }
    })
  }
  // As a viewer counts: pixels from the display's origin.
  let position = (x : Int32, y : Int32) => {
    (
      display.x + round((left + x - display.x).to_double() * display.scale),
      display.y + round((top + y - display.y).to_double() * display.scale),
    )
  }
  // A button acts where the pointer is. Moving it first, in the same breath, keeps
  // the click in the window even if someone moves the real mouse.
  let click : async (Int32, Int32) -> Unit = (x, y) => {
    let at = position(x, y)
    let events = mouse.move_to(at)
    events.append(mouse.button(Left, down=true, position=at))
    events.append(mouse.button(Left, down=false, position=at))
    act(events)
  }
  act(mouse.move_to(position(560, 100)))
  // Nothing is pressed unless the pointer is known to be inside.
  window.told("pointer \{left + 560} \{top + 100}")
  let times = []
  for i in 1..<=6 {
    let dark = i % 2 == 0
    let begin = @async.now()
    click(560, 100)
    watcher.until("click \{i} in the picture", () => {
      if dark {
        grey() < 60
      } else {
        grey() > 190
      }
    })
    times.push(@async.now() - begin)
    // Too far apart for a double click.
    @async.sleep(700)
  }
  times.sort()
  report.push("a click shows after \{times[0]} to \{times[5]} ms")
  for _ in 0..<2 {
    click(560, 100)
  }
  window.told("down 0 2 1")
  window.told("up 0")
  act(mouse.wheel(0, 100))
  window.find("a scroll", line => {
    if line.has_prefix("scroll ") {
      Some(())
    } else {
      None
    }
  })
  let before = watcher.cursors
  // The cursor for text.
  act(mouse.move_to(position(300, 300)))
  window.told("pointer \{left + 300} \{top + 300}")
  watcher.until("new cursor", () => watcher.cursors > before)
  click(300, 300)
  window.told("down 0 1 1")
  press([@input.text_event("héllo 桌面")])
  window.told("text héllo 桌面")
  let keyboard = @input.Keyboard(platform=MacOS, mode=Map, on_mac=true)
  // Selects everything, and then deletes it.
  let meta = @input.Modifiers(meta=true)
  for
    key in [
      @input.KeyInput("MetaLeft", "Meta", down=true, modifiers=meta),
      KeyInput("KeyA", "a", down=true, modifiers=meta),
      KeyInput("KeyA", "a", down=false, modifiers=meta),
      KeyInput("MetaLeft", "Meta", down=false),
    ] {
    press(keyboard.event(key))
  }
  window.told("key 0 100000")
  press(keyboard.event(KeyInput("Backspace", "Backspace", down=true)))
  press(keyboard.event(KeyInput("Backspace", "Backspace", down=false)))
  window.told("key 51 0")
  report.push(
    "moving, clicking twice, scrolling, the text cursor, typing and keys work",
  )
}
