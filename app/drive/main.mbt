///|
/// Drives the real window against the Rust test machine, with the browser's own
/// input events: `drive <app executable> <dist> <folder for pictures> [share]`,
/// from the repository root. With `share` it only tries sharing this Mac. See
/// app/README.md.

///|
priv struct Window {
  page : @page.Page
  /// For input events, which `Page` does not offer.
  client : @client.CdpClient
  pictures : String
}

///|
async fn Window::send(self : Window, name : String, params : Json) -> Unit {
  @client.cdp_response_result_json(self.client.send_command(name, params~))
  |> ignore
}

///|
async fn Window::wait(self : Window, what : String, predicate : String) -> Unit {
  @async.with_timeout(10_000, () => self.page.wait_until(predicate)) catch {
    error => {
      // The picture makes a covered window draw, so this comes first.
      println(
        "  the page is \{self.text("document.visibilityState")}, with the focus on \{self.text("document.activeElement?.id || 'nothing'")}",
      )
      self.picture("failed")
      println("  page says: \{self.text("document.body.innerText")}")
      fail("waited in vain for \{what}: \{error}")
    }
  }
}

///|
async fn Window::text(self : Window, expression : String) -> String {
  guard self.page.evaluate("String(\{expression})") is String(text) else {
    fail("no text from \{expression}")
  }
  text
}

///|
async fn Window::number(self : Window, expression : String) -> Double {
  @string.parse_double(self.text(expression))
}

///|
async fn Window::picture(self : Window, name : String) -> Unit {
  let png = @base64.decode(self.page.capture_png())
  @fs.write_binary("\{self.pictures}/\{name}.png", png)
}

///|
async fn Window::shows(self : Window, id : String) -> Unit {
  self.wait(
    "#\{id}",
    "(() => { const e = document.getElementById('\{id}'); return !!e && e.getClientRects().length > 0 && !e.disabled })()",
  )
}

///|
async fn Window::mouse(
  self : Window,
  kind : String,
  x : Double,
  y : Double,
  button~ : String = "none",
) -> Unit {
  self.send("Input.dispatchMouseEvent", {
    "type": kind,
    "x": x,
    "y": y,
    "button": button,
    "buttons": if button == "left" && kind != "mouseReleased" {
      1
    } else {
      0
    },
    "clickCount": if button == "none" {
      0
    } else {
      1
    },
  })
}

///|
/// Where a fraction of an element is in the window.
async fn Window::point(
  self : Window,
  id : String,
  fx : Double,
  fy : Double,
) -> (Double, Double) {
  let rect = "document.getElementById('\{id}').getBoundingClientRect()"
  (
    self.number("\{rect}.left + \{rect}.width * \{fx}"),
    self.number("\{rect}.top + \{rect}.height * \{fy}"),
  )
}

///|
async fn Window::click(self : Window, id : String) -> Unit {
  self.shows(id)
  let (x, y) = self.point(id, 0.5, 0.5)
  self.mouse("mouseMoved", x, y)
  self.mouse("mousePressed", x, y, button="left")
  self.mouse("mouseReleased", x, y, button="left")
}

///|
/// Replaces a field's text as a user would.
async fn Window::fill(self : Window, id : String, text : String) -> Unit {
  self.click(id)
  self.page.evaluate("document.getElementById('\{id}').select()") |> ignore
  self.send("Input.insertText", { "text": text })
}

///|
/// Presses a key down or lets it go.
async fn Window::press(
  self : Window,
  code : String,
  key : String,
  virtual_key : Int32,
  down~ : Bool,
) -> Unit {
  self.send("Input.dispatchKeyEvent", {
    "type": if down {
      "keyDown"
    } else {
      "keyUp"
    },
    "code": code,
    "key": key,
    "windowsVirtualKeyCode": virtual_key,
    "modifiers": 0,
  })
}

///|
async fn Window::key(
  self : Window,
  code : String,
  key : String,
  virtual_key : Int32,
  modifiers~ : Int32 = 0,
) -> Unit {
  for kind in ["keyDown", "keyUp"] {
    self.send("Input.dispatchKeyEvent", {
      "type": kind,
      "code": code,
      "key": key,
      "windowsVirtualKeyCode": virtual_key,
      "modifiers": modifiers,
    })
  }
}

///|
/// Red, green and blue at a fraction of the picture.
async fn Window::colour(
  self : Window,
  fx : Double,
  fy : Double,
) -> (Double, Double, Double) {
  let text = self.text(
    "(() => { const c = document.getElementById('picture'), t = document.createElement('canvas'); t.width = t.height = 1; const g = t.getContext('2d'); g.drawImage(c, c.width * \{fx}, c.height * \{fy}, 1, 1, 0, 0, 1, 1); return g.getImageData(0, 0, 1, 1).data.slice(0, 3).join(' ') })()",
  )
  guard text.split(" ").to_array() is [r, g, b] else {
    fail("no colour: \{text}")
  }
  (@string.parse_double(r), @string.parse_double(g), @string.parse_double(b))
}

///|
/// Waits until the picture's four quarters have these colours, each channel full,
/// absent or in between.
async fn Window::quarters(
  self : Window,
  name : String,
  expected : Array[String],
) -> Unit {
  let mut seen = []
  for _ in 0..<50 {
    seen = []
    // Low enough in each quarter, and right of the moving bar.
    for at in [(0.4, 0.2), (0.9, 0.2), (0.4, 0.8), (0.9, 0.8)] {
      let (r, g, b) = self.colour(at.0, at.1)
      let level = (v : Double) => {
        if v > 180 {
          "F"
        } else if v < 75 {
          "0"
        } else {
          "m"
        }
      }
      seen.push("\{level(r)}\{level(g)}\{level(b)}")
    }
    if seen == expected {
      return
    }
    @async.sleep(100)
  }
  self.picture("failed")
  fail("\{name}: expected \{expected.join(" ")}, saw \{seen.join(" ")}")
}

///|
/// What the test machine reports, one line each.
priv struct Machine {
  output : @process.ReadFromProcess
  /// For commands; see oracle/src/world.rs.
  input : @process.WriteToProcess
}

///|
async fn Machine::command(self : Machine, line : String) -> Unit {
  self.input.write(@utf8.encode("\{line}\n"))
}

///|
/// The next message the machine got that `pick` takes.
async fn[X] Machine::expect(
  self : Machine,
  what : String,
  pick : (@proto.Message_Union) -> X?,
) -> X {
  @async.with_timeout(10_000, () => {
    while self.output.text.read_line() is Some(line) {
      guard line.split(" ").to_array() is ["received", hex] else { continue }
      let message : @proto.Message = @proto.decode(@hex.decode(hex))
      if pick(message.union) is Some(picked) {
        return picked
      }
    }
    fail("the machine stopped")
  }) catch {
    error => fail("the machine never got \{what}: \{error}")
  }
}

///|
async fn sign_in(window : Window, server : String, password : String) -> Unit {
  window.shows("connect")
  window.fill("server", server)
  window.fill("key", SERVER_KEY)
  window.fill("peer-id", "123456789")
  window.fill("password", password)
  window.click("connect")
}

///|
/// The tone is there, in the sound on its way to the speakers.
const HEARING : String = "deskSound.level > 0.05"

///|
/// Whether a message turns the sound off or on.
fn heard(
  disabled : @proto.OptionMessage_BoolOption,
) -> (@proto.Message_Union) -> Unit? {
  union => {
    if union is Misc({ union: Option(option), }) &&
      option.disable_audio == disabled {
      Some(())
    } else {
      None
    }
  }
}

///|
/// The public half of the oracle's server key.
const SERVER_KEY : String = "iojj3XQJ8ZX9UtstPLpdcspnCb8dlBIb83SIAbQPb1w="

///|
async fn check(name : String, run : async () -> Unit) -> Unit {
  @async.with_timeout(60_000, run)
  println("ok: \{name}")
}

///|
async fn drive(
  window : Window,
  machine : Machine,
  clipboard : @clipboard.Clipboard,
  ports : Map[String, String],
  files : (String, String, String),
) -> Unit {
  let server = "127.0.0.1:\{ports["rendezvous"]}"
  let watching = "globalThis.deskStats && deskStats.drawn > 20"
  check("an unknown ID is explained", () => {
    window.shows("connect")
    window.picture("1-form")
    window.fill("server", server)
    window.fill("key", SERVER_KEY)
    window.fill("peer-id", "999999999")
    window.click("connect")
    window.wait(
      "an error", "(document.getElementById('error')?.textContent ?? '') !== ''",
    )
    println(
      "  \"\{window.text("document.getElementById('error').textContent")}\"",
    )
    window.picture("2-unknown-id")
  })
  check("a wrong password, then the right one", () => {
    sign_in(window, server, "not the password")
    window.shows("login-password")
    window.wait(
      "an empty, focused field", "document.activeElement?.id === 'login-password' && document.activeElement.value === ''",
    )
    window.picture("3-wrong-password")
    window.send("Input.insertText", { "text": "oracle-password" })
    window.click("login")
    window.shows("picture")
    window.wait("video", watching)
  })
  check("the first display has the right colours", () => {
    window.quarters("display 0", ["F00", "0F0", "00F", "FFF"])
    window.picture("4-watching")
  })
  check("the mouse lands where it points", () => {
    let (x, y) = window.point("picture", 0.75, 0.25)
    window.mouse("mouseMoved", x, y)
    window.mouse("mousePressed", x, y, button="left")
    window.mouse("mouseReleased", x, y, button="left")
    let down = machine.expect("a press", union => {
      if union is MouseEvent(event) && event.mask == 9 {
        Some(event)
      } else {
        None
      }
    })
    println("  pressed at \{down.x}, \{down.y}")
    assert_true((down.x - 1440).abs() <= 4 && (down.y - 270).abs() <= 4)
    machine.expect("a release", union => {
      if union is MouseEvent(event) && event.mask == 10 {
        Some(())
      } else {
        None
      }
    })
  })
  check("the wheel scrolls", () => {
    let (x, y) = window.point("picture", 0.5, 0.5)
    window.send("Input.dispatchMouseEvent", {
      "type": "mouseWheel",
      "x": x,
      "y": y,
      "deltaX": 0,
      "deltaY": 240,
    })
    let y = machine.expect("a scroll", union => {
      if union is MouseEvent(event) && event.mask is (3 | 4) {
        Some(event.y)
      } else {
        None
      }
    })
    assert_true(y < 0)
  })
  check("keys arrive with their physical codes", () => {
    let key : async (UInt32, Bool) -> Unit = (code, down) => {
      machine.expect("key \{code}", union => {
        if union is KeyEvent(event) &&
          event.union == Chr(code) &&
          event.down == down {
          Some(())
        } else {
          None
        }
      })
    }
    window.key("KeyA", "a", 65)
    // X11 codes: A is 38, Tab 23 and the up arrow 111.
    key(38, true)
    key(38, false)
    // A browser would move the focus.
    window.key("Tab", "Tab", 9)
    key(23, true)
    key(23, false)
    window.key("ArrowUp", "ArrowUp", 38)
    key(111, true)
    assert_eq(window.text("document.activeElement?.id"), "picture")
  })
  check("the clipboard goes both ways", () => {
    let copy = text => {
      (clipboard.put)([{ format: Text, data: @utf8.encode(text), }]) |> ignore
    }
    let arrives : async (String) -> Unit = text => {
      let got = machine.expect("a clipboard", union => {
        guard union is MultiClipboards({ clipboards, }) else { return None }
        Some(@clipboard.received(clipboards))
      })
      assert_true(got == [{ format: Text, data: @utf8.encode(text), }])
    }
    let pressed = "document.getElementById('share-clipboard').getAttribute('aria-pressed')"
    copy("copied here: 桌面")
    arrives("copied here: 桌面")
    // It answers with a copy of its own.
    @async.with_timeout(5_000, () => {
      while !((clipboard.get)(Text) is Some(data) &&
            @utf8.decode_lossy(data).has_prefix("Copied on the machine: 桌面")) {
        @async.sleep(20)
      }
    })
    assert_true((clipboard.get)(Html) is Some(_))
    window.click("share-clipboard")
    window.wait("not sharing", "\{pressed} === 'false'")
    copy("private")
    @async.sleep(1_000)
    window.key("KeyB", "b", 66)
    let kept = machine.expect("a key", union => {
      match union {
        KeyEvent({ union: Chr(56), down: true, .. }) => Some(true)
        Clipboard(_) | MultiClipboards(_) => Some(false)
        _ => None
      }
    })
    assert_true(kept)
    window.click("share-clipboard")
    window.wait("sharing", "\{pressed} === 'true'")
    arrives("private")
  })
  check("losing focus lifts a held key", () => {
    window.send("Input.dispatchKeyEvent", {
      "type": "keyDown",
      "code": "ShiftLeft",
      "key": "Shift",
      "windowsVirtualKeyCode": 16,
      "modifiers": 8,
    })
    window.page.evaluate("document.getElementById('picture').blur()") |> ignore
    machine.expect("shift released", union => {
      if union is KeyEvent(event) && event.union == Chr(50) && !event.down {
        Some(())
      } else {
        None
      }
    })
  })
  check("the cursor is unpacked and shown", () => {
    window.wait(
      "a cursor image", "getComputedStyle(document.getElementById('picture')).cursor.includes('url(')",
    )
  })
  check("the second display", () => {
    window.click("display-1")
    window.quarters("display 1", ["FF0", "0FF", "F0F", "mmm"])
    let (x, y) = window.point("picture", 0.5, 0.5)
    window.mouse("mouseMoved", x, y)
    let at = machine.expect("a move", union => {
      if union is MouseEvent(event) && event.mask == 0 && event.x > 1920 {
        Some((event.x, event.y))
      } else {
        None
      }
    })
    println("  moved to \{at.0}, \{at.1}")
    assert_true((at.0 - 2560).abs() <= 4 && (at.1 - 360).abs() <= 4)
    window.picture("5-second-display")
    window.click("display-0")
    window.quarters("display 0 again", ["F00", "0F0", "00F", "FFF"])
  })
  check("reloading the page keeps the session", () => {
    let navigation = window.page.reload()
    navigation.wait_for_context()
    window.shows("picture")
    window.wait("video", watching)
    window.quarters("display 0 after reload", ["F00", "0F0", "00F", "FFF"])
  })
  // macOS gives no window the whole screen then.
  let locked = is_locked()
  if locked {
    println(
      "SKIPPED: full screen and back, because this Mac's screen is locked",
    )
    // The sound below waits for a click.
    window.click("display-0")
  } else {
    check("full screen and back", () => {
      let height = window.number("innerHeight")
      window.click("full-screen")
      window.wait(
        "full screen",
        "innerHeight > \{height} && document.getElementById('full-screen').textContent === 'Leave full screen'",
      )
      println("  \{window.text("innerWidth + 'x' + innerHeight")}")
      window.click("full-screen")
      window.wait(
        "the window again",
        "innerHeight == \{height} && document.getElementById('full-screen').textContent === 'Full screen'",
      )
    })
  }
  check("video keeps up", () => {
    let before = window.number("deskStats.drawn")
    let dropped = window.number("deskStats.dropped")
    @async.sleep(5_000)
    let drawn = window.number("deskStats.drawn") - before
    println(
      "  \{drawn} frames drawn in 5 s; \{window.text("JSON.stringify(deskStats)")}",
    )
    // The machine sends one every 33 ms.
    assert_true(drawn >= 140)
    assert_eq(window.number("deskStats.dropped"), dropped)
  })
  check("sound plays, stops and comes back", () => {
    // Reloading the page left it waiting for a click, which came since.
    window.wait("sound", HEARING)
    let before = window.number("deskSound.played")
    let gaps = window.number("deskSound.gaps")
    @async.sleep(3_000)
    let played = window.number("deskSound.played") - before
    println(
      "  \{played} pieces of 10 ms in 3 s, \{window.number("deskSound.gaps") - gaps} gaps; \{window.text("JSON.stringify(deskSound)")}",
    )
    assert_true(played >= 280)
    assert_eq(window.number("deskSound.errors"), 0)
    // Time to decode and to render included.
    assert_true(window.number("deskSound.delay") < 200)
    window.click("sound")
    machine.expect("no more sound wanted", heard(Yes))
    window.wait("silence", "deskSound.level === 0")
    // What was on its way has come by now.
    @async.sleep(500)
    let received = window.number("deskSound.received")
    @async.sleep(500)
    assert_eq(window.number("deskSound.received"), received)
    window.click("sound")
    machine.expect("sound wanted", heard(No))
    window.wait("sound again", HEARING)
    // It goes on while only watching.
    window.click("view-only")
    @async.sleep(500)
    window.wait("sound while only watching", HEARING)
    window.click("view-only")
  })
  check("a lost connection comes back by itself", () => {
    let small = window.number("innerHeight")
    if !locked {
      window.click("full-screen")
      window.wait(
        "full screen", "document.getElementById('full-screen').textContent === 'Leave full screen'",
      )
    }
    window.click("display-1")
    window.quarters("display 1", ["FF0", "0FF", "F0F", "mmm"])
    window.click("picture")
    window.press("ShiftLeft", "Shift", 16, down=true)
    let shift = down => {
      (union : @proto.Message_Union) => {
        if union is KeyEvent(event) &&
          event.union == Chr(50) &&
          event.down == down {
          Some(())
        } else {
          None
        }
      }
    }
    machine.expect("shift", shift(true))
    let height = window.number("innerHeight")
    machine.command("offline")
    window.shows("away")
    window.wait(
      "the second attempt", "document.getElementById('next-try').textContent.startsWith('Attempt 2')",
    )
    window.wait("silence", "deskSound.level === 0")
    // The last picture is still there, and so is the toolbar.
    window.quarters("the old picture", ["FF0", "0FF", "F0F", "mmm"])
    window.shows("toolbar")
    window.picture("14-connection-lost")
    // Typed at a dead picture.
    window.key("KeyQ", "q", 81)
    let drawn = window.number("deskStats.drawn")
    machine.command("online")
    window.click("try-now")
    window.wait("video again", "deskStats.drawn > \{drawn} + 20")
    window.wait(
      "the message to go away", "!document.getElementById('away') && !document.getElementById('stage').classList.contains('away')",
    )
    window.quarters("display 1 again", ["FF0", "0FF", "F0F", "mmm"])
    window.wait("sound again", HEARING)
    assert_eq(window.text("document.activeElement?.id"), "picture")
    assert_eq(window.number("innerHeight"), height)
    window.press("ShiftLeft", "Shift", 16, down=false)
    window.key("KeyA", "a", 65)
    // Q is 24 and A 38.
    let codes = []
    while !codes.contains(38U) {
      codes.push(
        machine.expect("a key", union => {
          if union is KeyEvent({ union: Chr(code), .. }) {
            Some(code)
          } else {
            None
          }
        }),
      )
    }
    println(
      "  keys after coming back: \{codes.map(code => code.to_string()).join(" ")}",
    )
    assert_true(codes[0] == 50 && !codes.contains(24))
    // The files connect again, too.
    window.click("files-button")
    window.row("there", "Photos") |> ignore
    window.click("files-button")
    window.click("display-0")
    window.quarters("display 0", ["F00", "0F0", "00F", "FFF"])
    if !locked {
      window.click("full-screen")
      window.wait(
        "the window again",
        "innerHeight == \{small} && document.getElementById('full-screen').textContent === 'Full screen'",
      )
    }
  })
  drive_files(window, machine, files.0, files.1)
  drive_removing(window, files)
  check("disconnecting returns to the form", () => {
    window.click("disconnect")
    machine.expect("a goodbye", union => {
      if union is Misc({ union: CloseReason(_), }) {
        Some(())
      } else {
        None
      }
    })
    window.shows("connect")
    window.wait("silence", "deskSound.level === 0")
    assert_eq(
      window.text("document.getElementById('peer-id').value"),
      "123456789",
    )
    assert_eq(window.text("document.getElementById('password').value"), "")
  })
  check("a second factor", () => {
    sign_in(window, server, "oracle-password-2fa")
    window.shows("code")
    window.picture("6-second-factor")
    window.fill("code", "000000")
    window.click("submit-code")
    @async.sleep(300)
    window.shows("code")
    window.fill("code", "123456")
    window.click("submit-code")
    window.shows("picture")
    window.wait("video", watching)
    // The machine still knows us.
    let drawn = window.number("deskStats.drawn")
    machine.command("cut")
    window.wait("video without another code", "deskStats.drawn > \{drawn} + 40")
    machine.command("offline")
    window.click("stop")
    window.shows("connect")
    machine.command("online")
  })
  check("straight to a machine in the same network, encrypted", () => {
    sign_in(window, "127.0.0.1:\{ports["rendezvous_lan"]}", "oracle-password")
    window.shows("picture")
    window.wait("video", watching)
    window.says("route", "Direct")
    window.picture("6-same-network")
    window.click("disconnect")
    window.shows("connect")
    sign_in(window, server, "oracle-password")
    window.shows("picture")
    window.says("route", "Relayed")
    window.click("disconnect")
    window.shows("connect")
  })
  check("by address, unencrypted, and view only on this machine", () => {
    window.click("by-address")
    window.shows("unencrypted")
    window.wait("focus", "document.activeElement?.id === 'address'")
    window.click("find-nearby")
    window.says("nearby", "oracle")
    window.says("nearby", "tester, Linux, ID 123 456 789, 127.0.0.1")
    window.says("nearby-state", "what the machines say themselves")
    window.picture("7-nearby")
    window.click("nearby-0")
    window.wait("focus", "document.activeElement?.id === 'password'")
    assert_eq(
      window.text("document.getElementById('address').value"),
      "127.0.0.1",
    )
    window.fill("address", "127.0.0.1:\{ports["direct"]}")
    window.fill("password", "oracle-password")
    window.picture("7-by-address")
    window.click("connect")
    window.shows("picture")
    window.wait("video", watching)
    window.quarters("display 0", ["F00", "0F0", "00F", "FFF"])
    window.shows("not-encrypted")
    let pressed = "document.getElementById('view-only').getAttribute('aria-pressed')"
    assert_eq(window.text(pressed), "true")
    // It would hear itself.
    assert_eq(
      window.text(
        "document.getElementById('sound').getAttribute('aria-pressed')",
      ),
      "false",
    )
    window.picture("8-this-machine")
    // Nothing may come of this one.
    let (x, y) = window.point("picture", 0.25, 0.25)
    window.mouse("mousePressed", x, y, button="left")
    window.mouse("mouseReleased", x, y, button="left")
    window.click("view-only")
    window.wait("control", "\{pressed} === 'false'")
    let (x, y) = window.point("picture", 0.75, 0.25)
    window.mouse("mousePressed", x, y, button="left")
    window.mouse("mouseReleased", x, y, button="left")
    let x = machine.expect("a press", union => {
      if union is MouseEvent(event) && event.mask == 9 {
        Some(event.x)
      } else {
        None
      }
    })
    assert_true((x - 1440).abs() <= 4)
    // Whoever answers there now has to be trusted again.
    machine.command("cut")
    window.shows("login-password")
    window.fill("login-password", "oracle-password")
    let drawn = window.number("deskStats.drawn")
    window.click("login")
    window.wait("video again", "deskStats.drawn > \{drawn} + 20")
    // What was chosen here stays.
    assert_eq(window.text(pressed), "false")
    window.click("disconnect")
    window.shows("address")
    window.click("by-id")
    window.shows("server")
  })
}

///|
async fn main {
  guard @env.args() is [_, app, dist, pictures, .. rest] &&
    rest is ([] | ["share"]) else {
    println(
      "usage: drive <app executable> <dist> <folder for pictures> [share]",
    )
    @env.exit(2)
  }
  let folder = @fs.tmpdir(prefix="desk-window")
  defer @fs.remove(folder, recursive=true)
  // Never the user's own files.
  let (here, there) = ("\{folder}/here", "\{folder}/there")
  make_files(here, there)
  let trash = "\{folder}/trash"
  @fs.mkdir(trash)
  @async.with_task_group(group => {
    let (output, stdout) = @process.read_from_process()
    let (stdin, input) = @process.write_to_process()
    defer input.close()
    group.spawn_bg(no_wait=true, () => {
      @process.run(
        "oracle/target/debug/oracle",
        ["serve"],
        extra_env={ "ORACLE_FILES": there },
        stdin=Shared(stdin),
        stdout=Shared(stdout),
      )
      |> ignore
    })
    let ports : Map[String, String] = Map([])
    while output.text.read_line() is Some(line) && line != "ready" {
      guard line.split(" ").to_array() is [name, port] else {
        fail("unexpected line from the oracle: \{line}")
      }
      ports[name.to_owned()] = port.to_owned()
    }
    let (log, stderr) = @process.read_from_process()
    let settings = "\{pictures}/settings.json"
    for file in [settings, "\{pictures}/share.json"] {
      if @fs.exists(file) {
        @fs.remove(file)
      }
    }
    // Not the user's own clipboard, which is none of a test's business.
    let name = "dev.desk.window-test.\{@hex.encode(@env.rand(16).unwrap())}"
    guard @system.clipboard(name~, marked=false) is Some(clipboard) else {
      fail("no clipboard")
    }
    defer @system.remove_clipboard(name)
    let running = @process.spawn(
      group,
      app,
      [
        "--dist", dist, "--settings", settings, "--clipboard", name, "--files", here,
        "--trash", trash,
        // Never this Mac's own screen.
         "--pattern",
      ],
      extra_env={
        "DESK_DENY": "recording control",
        // RustDesk's own code answers there, and nothing goes out on the network.
        "DESK_NEARBY": "127.0.0.1:\{ports["nearby"]}",
        "DESK_DEBUG": "1",
        "DESK_MUTE": "1",
        "PROTON_REMOTE_DEBUGGING_PORT": "0",
      },
      stdout=Discard,
      stderr=Shared(stderr),
      no_wait=true,
    )
    let endpoint = @async.with_timeout(30_000, () => {
      while log.text.read_line() is Some(line) {
        if line.strip_prefix("DevTools listening on ") is Some(url) {
          return url.trim().to_owned()
        }
      }
      fail("the app stopped before its window opened")
    })
    group.spawn_bg(no_wait=true, () => {
      while log.text.read_line() is Some(line) {
        if line.contains("rror") {
          println("  app: \{line}")
        }
      }
    })
    let target = @client.parse_cdp_target(endpoint)
    @async.sleep(1_000)
    let window = {
      page: @page.Page::connect(group, target),
      client: @client.connect_cdp_page_target(group, target),
      pictures,
    }
    println(
      "the window has the keyboard: \{window.text("document.hasFocus()")}",
    )
    // The rest must not depend on what else happens on this computer.
    window.send("Emulation.setFocusEmulationEnabled", { "enabled": true })
    if rest.is_empty() {
      drive(window, { output, input, }, clipboard, ports, (here, there, trash))
    }
    let guest = drive_share(group, window, ports)
    check("closing the window ends the app and the sessions of others", () => {
      window.page.evaluate("setTimeout(() => window.close(), 0)") |> ignore
      guest.is_sent_away()
      println("  exit code \{running.wait()}")
    })
    group.return_immediately()
  })
  println("the window works")
}

///|
/// Whether someone has to log in at this Mac before it shows its windows.
async fn is_locked() -> Bool {
  let session = @process.run(
    "/usr/sbin/ioreg",
    ["-n", "Root", "-d1"],
    stdout=Collect,
  )
  session.stdout_text().contains("\"CGSSessionScreenIsLocked\"=Yes")
}
