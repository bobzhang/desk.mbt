///|
/// One of our viewers that visits the app, which shares a pattern. Without an
/// `id`, `server` is the app's own address.
priv struct Guest {
  remote : @viewer.Remote
  mut frames : Int32
  mut wrong_password : Bool
  /// Why it ended.
  mut closed : String?
}

///|
async fn visit(
  group : @async.TaskGroup,
  server : String,
  id : String,
  name~ : String,
  password~ : String = "",
) -> Guest {
  let config = @session.Config(
    peer_id=id,
    my_id="987654321",
    my_name=name,
    platform="Linux",
    session_id=@env.rand(8)
      .unwrap()
      .iter()
      .fold(init=0UL, (id, byte) => (id << 8) | byte.to_int().to_uint64()),
    password~,
    decoders=[VP9],
  )
  let remote = if id == "" {
    @viewer.Remote::connect_direct(server, config~, allow_unencrypted=true)
  } else {
    @viewer.Remote::connect(server~, server_key=SERVER_KEY, config~)
  }
  let guest = { remote, frames: 0, wrong_password: false, closed: None, }
  group.spawn_bg(no_wait=true, allow_failure=true, () => {
    defer remote.abort()
    while remote.next() is Some(events) {
      for event in events {
        match event {
          Video(video) => guest.frames += video.frames.length()
          PasswordNeeded(wrong~) => guest.wrong_password = wrong
          Closed(reason) => guest.closed = Some(reason)
          _ => ()
        }
      }
    }
    if guest.closed is None {
      guest.closed = Some("")
    }
  })
  guest
}

///|
async fn until(what : String, condition : () -> Bool) -> Unit {
  @async.with_timeout(10_000, () => {
    while !condition() {
      @async.sleep(20)
    }
  }) catch {
    error => fail("waited in vain for \{what}: \{error}")
  }
}

///|
async fn Guest::sees(self : Guest) -> Unit {
  let before = self.frames
  until("frames at the viewer", () => self.frames > before + 10)
}

///|
async fn Guest::is_sent_away(self : Guest) -> Unit {
  until("the viewer to be told", () => self.closed is Some(_))
  let reason = self.closed.unwrap()
  println("  the viewer was told \"\{reason}\"")
  assert_true(reason != "")
}

///|
async fn Window::content(self : Window, id : String) -> String {
  self.text("document.getElementById('\{id}')?.textContent ?? ''")
}

///|
async fn Window::is_gone(self : Window, id : String) -> Unit {
  self.wait("#\{id} to go away", "!document.getElementById('\{id}')")
}

///|
async fn Window::says(self : Window, id : String, text : String) -> Unit {
  self.wait(
    "#\{id} to say \{text}",
    "(document.getElementById('\{id}')?.textContent ?? '').includes('\{text}')",
  )
}

///|
async fn Window::focused(self : Window) -> String {
  self.text("document.activeElement?.id ?? ''")
}

///|
/// Enter or Space with what it types, which is what presses a button.
async fn Window::type_key(
  self : Window,
  code : String,
  text : String,
  virtual_key : Int32,
) -> Unit {
  let key = if text == "\r" { "Enter" } else { text }
  for kind in ["keyDown", "keyUp"] {
    let params : Map[String, Json] = {
      "type": kind,
      "code": code,
      "key": key,
      "windowsVirtualKeyCode": virtual_key,
    }
    if kind == "keyDown" {
      params["text"] = Json::string(text)
    }
    self.send("Input.dispatchKeyEvent", Json::object(params))
  }
}

///|
async fn Window::enter(self : Window) -> Unit {
  self.type_key("Enter", "\r", 13)
}

///|
/// Types what must not let anybody in: whoever sits here may be typing
/// something else.
async fn Window::type_blindly(self : Window) -> Unit {
  self.enter()
  self.type_key("Space", " ", 32)
  self.type_key("KeyY", "y", 89)
  self.enter()
}

///|
/// Turns on sharing with permissions that the app takes to be missing.
async fn turn_on(window : Window, server : String) -> String {
  window.click("share-open")
  window.wait("focus", "document.activeElement?.id === 'share'")
  window.says("share-status", "Off.")
  window.fill("share-server", server)
  window.fill("share-key", SERVER_KEY)
  window.click("share-switch")
  window.says("error", "nothing to share")
  window.picture("15-share-not-allowed")
  window.click("allow-recording")
  window.is_gone("allow-recording")
  window.shows("allow-control")
  window.click("share-switch")
  window.says("share-status", "Viewers can connect.")
  // Allowed only now, which needs a new start.
  window.click("allow-control")
  window.shows("share-restart")
  window.picture("16-share-only-watching")
  window.click("share-switch")
  window.says("share-status", "Off.")
  window.click("share-switch")
  window.says("share-status", "Viewers can connect.")
  window.content("share-id").replace_all(old=" ", new="")
}

///|
/// Shares the pattern through the oracle's server, and visits it.
async fn drive_share(
  group : @async.TaskGroup,
  window : Window,
  ports : Map[String, String],
) -> Guest {
  let server = "127.0.0.1:\{ports["registry"]}"
  let mut id = ""
  let fixed = "Window-test-1"
  check("sharing is off until turned on, and says what is missing", () => {
    id = turn_on(window, server)
    window.picture("17-sharing")
  })
  check("the one-time password lets one viewer in", () => {
    let password = window.content("share-password")
    let guest = visit(group, server, id, name="ann", password~)
    window.says("sign", "ann sees and controls this Mac")
    guest.sees()
    window.wait(
      "another password",
      "document.getElementById('share-password').textContent !== '\{password}'",
    )
    window.picture("18-connected")
    let late = visit(group, server, id, name="late", password~)
    until("a refusal", () => late.wrong_password)
    window.says("asking-wrong", "wrong password")
    window.click("refuse")
    late.is_sent_away()
    window.click(window.text("document.querySelector('#viewers button').id"))
    guest.is_sent_away()
    window.is_gone("sign")
  })
  check("a question cannot be accepted by accident", () => {
    window.click("share-back")
    window.shows("connect")
    window.fill("password", "half typed")
    let guest = visit(group, server, id, name="bob")
    window.wait(
      "focus on the question", "document.activeElement?.id === 'asking'",
    )
    assert_eq(window.text("document.getElementById('accept').disabled"), "true")
    window.type_blindly()
    window.shows("accept")
    window.type_blindly()
    // The first button after it.
    window.key("Tab", "Tab", 9)
    assert_eq(window.focused(), "refuse")
    window.picture("19-question")
    assert_true(guest.closed is None && guest.frames == 0)
    window.enter()
    guest.is_sent_away()
    window.is_gone("asking")
    // What was typed is still there.
    window.wait("focus", "document.activeElement?.id === 'password'")
    assert_eq(
      window.text("document.getElementById('password').value"),
      "half typed",
    )
    window.fill("password", "")
  })
  check("a fixed password, which must not be weak", () => {
    window.click("share-open")
    window.click("choose-password")
    window.fill("fixed-password", "password")
    window.fill("fixed-password-again", "password")
    window.click("save-password")
    window.says("fixed-error", "too weak")
    window.picture("20-weak-password")
    window.fill("fixed-password", fixed)
    window.fill("fixed-password-again", fixed)
    window.click("save-password")
    window.says("fixed-state", "Set.")
    let guest = visit(group, server, id, name="cyd", password=fixed)
    guest.sees()
    window.says("sign", "cyd")
    window.click("stop-sharing")
    guest.is_sent_away()
    window.says("share-status", "Off.")
    window.click("remove-password")
    window.says("fixed-state", "None.")
    // By address it takes no server.
    window.fill("share-server", "")
    window.fill("share-key", "")
    window.click("share-direct")
    window.picture("21-share-by-address")
    window.click("share-switch")
    window.says("share-address", "127.0.0.1:")
    window.is_gone("share-id")
    let guest = visit(
      group,
      window.content("share-address"),
      "",
      name="eve",
      password=window.content("share-password"),
    )
    guest.sees()
    window.says("sign", "eve")
    window.picture("22-shared-by-address")
    window.click("share-switch")
    guest.is_sent_away()
    window.click("share-direct")
    window.fill("share-server", server)
    window.fill("share-key", SERVER_KEY)
    window.click("share-switch")
    window.says("share-status", "Viewers can connect.")
    window.click("share-back")
  })
  let mut last : Guest? = None
  check("a question while watching another machine", () => {
    sign_in(window, "127.0.0.1:\{ports["rendezvous"]}", "oracle-password")
    window.shows("picture")
    window.wait("focus", "document.activeElement?.id === 'picture'")
    let guest = visit(group, server, id, name="dee")
    window.wait(
      "focus on the question", "document.activeElement?.id === 'asking'",
    )
    window.type_blindly()
    window.shows("accept")
    window.picture("23-question-while-watching")
    window.click("accept")
    window.says("sign", "dee")
    guest.sees()
    window.wait("focus", "document.activeElement?.id === 'picture'")
    window.picture("24-watched-while-watching")
    window.click("disconnect")
    window.shows("connect")
    window.shows("sign-show")
    // Our own session is another matter.
    guest.sees()
    last = Some(guest)
  })
  last.unwrap()
}
