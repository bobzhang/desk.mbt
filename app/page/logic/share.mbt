///|
/// What the page shows about sharing this Mac.
#derive(Eq, Debug)
pub(all) struct Share {
  /// In place of the form to connect.
  shown : Bool
  /// As the native side last told.
  now : @link.Sharing
  /// What is typed in the fields.
  server : String
  key : String
  /// Viewers may also connect by address. Never kept, because that is not
  /// encrypted.
  direct : Bool
  /// They were filled with the server of the form to connect.
  offered : Bool
  /// The field to correct, and why.
  mistake : (String, String)?
  /// Whether the fields for a fixed password are open.
  choosing : Bool
  /// Whether "Accept" works. It does not at first, because the question may
  /// appear just where someone is about to click.
  armed : Bool
}

///|
pub fn Share::Share() -> Share {
  {
    shown: false,
    now: @link.Sharing(),
    server: "",
    key: "",
    direct: false,
    offered: false,
    mistake: None,
    choosing: false,
    armed: false,
  }
}

///|
/// Not printable, because some hold passwords.
pub(all) enum ShareMsg {
  Opened
  BackPressed
  /// On or off.
  Switched
  ServerTyped(String)
  KeyTyped(String)
  /// Whether viewers may connect by address.
  DirectSwitched
  NewPasswordPressed
  /// Opens the fields for a fixed password, or closes them.
  ChoosePressed
  ChooseCancelled
  /// Straight from the fields.
  Chosen(password~ : String, again~ : String)
  RemovePressed
  AllowPressed(@link.Permission)
  AcceptPressed(Int32)
  RefusePressed(Int32)
  DisconnectPressed(Int32)
  StopPressed
  /// The question about this viewer has been there for a while.
  Seen(Int32)
}

///|
/// `server` and `key` are those of the form to connect.
fn Share::update(
  self : Share,
  msg : ShareMsg,
  server~ : String,
  key~ : String,
) -> (Share, Array[Action]) {
  let send = (message : @link.ShareFromPage) => [Action::Send(Share(message))]
  match msg {
    Opened => {
      let offered = self.server == "" && self.key == "" && server != ""
      let share = if offered { { ..self, server, key, } } else { self }
      (
        { ..share, shown: true, offered, mistake: None, choosing: false, },
        [Send(Share(Check)), Focus("share")],
      )
    }
    BackPressed =>
      ({ ..self, shown: false, mistake: None, choosing: false, }, [])
    Switched if self.is_on() => (self, send(Stop))
    Switched => self.start()
    ServerTyped(server) =>
      ({ ..self, server, offered: false, mistake: None, }, [])
    KeyTyped(key) => ({ ..self, key, offered: false, mistake: None, }, [])
    DirectSwitched => ({ ..self, direct: !self.direct, mistake: None, }, [])
    NewPasswordPressed => (self, send(NewPassword))
    ChoosePressed =>
      ({ ..self, choosing: true, mistake: None, }, [AskAgain("fixed-password")])
    ChooseCancelled =>
      ({ ..self, choosing: false, mistake: None, }, [Focus("choose-password")])
    Chosen(password~, again~) => self.choose(password, again)
    RemovePressed => (self, [..send(RemovePassword), Focus("choose-password")])
    AllowPressed(permission) => (self, send(AskSystem(permission)))
    // Only what is asked, and only once it could be read.
    AcceptPressed(viewer) if self.armed && self.question() == Some(viewer) =>
      (self, send(Accept(viewer~)))
    AcceptPressed(_) => (self, [])
    RefusePressed(viewer) | DisconnectPressed(viewer) =>
      (self, send(Disconnect(viewer~)))
    StopPressed => (self, send(Stop))
    Seen(viewer) if self.question() == Some(viewer) =>
      ({ ..self, armed: true, }, [])
    Seen(_) => (self, [])
  }
}

///|
fn Share::start(self : Share) -> (Share, Array[Action]) {
  let server = self.server.trim().to_owned()
  let key = self.key.trim().to_owned()
  let missing = if self.direct && server == "" && key == "" {
    None
  } else if server == "" {
    Some(("share-server", "Enter the address of your RustDesk server."))
  } else if key == "" {
    Some(("share-key", "Enter the server's public key."))
  } else {
    None
  }
  if missing is Some((field, _)) {
    return ({ ..self, mistake: missing, }, [Focus(field)])
  }
  (
    { ..self, server, key, offered: false, mistake: None, },
    [Send(Share(Start(server~, key~, direct=self.direct)))],
  )
}

///|
fn Share::choose(
  self : Share,
  password : String,
  again : String,
) -> (Share, Array[Action]) {
  // As in RustDesk, whose viewers do the same with what is typed there.
  let password = password.trim().to_owned()
  let lacks = password_lacks(password)
  if !lacks.is_empty() {
    let why = "This password is too weak. It needs \{list(lacks)}."
    return (
      { ..self, mistake: Some(("fixed-password", why)), },
      [Focus("fixed-password")],
    )
  }
  if again.trim() != password {
    return (
      {
        ..self,
        mistake: Some(("fixed-password-again", "The two are not the same.")),
      },
      [AskAgain("fixed-password-again")],
    )
  }
  (
    { ..self, choosing: false, mistake: None, },
    [Send(Share(SetPassword(password~))), Focus("choose-password")],
  )
}

///|
/// What a fixed password still needs, by RustDesk's rules. Only letters from A to
/// Z count as such here.
pub fn password_lacks(password : String) -> Array[String] {
  let has = (kind : (Char) -> Bool) => password.iter().any(kind)
  [
    (password.length() >= 8, "at least 8 characters"),
    (has(c => c.is_ascii_digit()), "a digit"),
    (has(c => c.is_ascii_uppercase()), "a capital letter"),
    (has(c => c.is_ascii_lowercase()), "a small letter"),
  ]
  .filter(rule => !rule.0)
  .map(rule => rule.1)
}

///|
/// "a, b and c"
fn list(words : Array[String]) -> String {
  match words {
    [] => ""
    [only] => only
    [.. first, last] => "\{first.to_owned().join(", ")} and \{last}"
  }
}

///|
fn Share::receive(self : Share, now : @link.Sharing) -> (Share, Array[Action]) {
  let next = { ..self, now, }
  // What was typed since stays.
  let next = if (self.server == "" && self.key == "") || self.offered {
    if now.server != "" {
      { ..next, server: now.server, key: now.key, offered: false, }
    } else {
      next
    }
  } else {
    next
  }
  match (self.question(), next.question()) {
    (before, Some(viewer)) if before != Some(viewer) =>
      ({ ..next, armed: false, }, [Interrupt("asking"), CountDown(viewer)])
    (Some(_), None) => ({ ..next, armed: false, }, [Resume])
    _ => (next, [])
  }
}

///|
/// The viewer that is asked about now. The others wait behind it, so that none
/// takes its place under the pointer.
fn Share::question(self : Share) -> Int32? {
  self.now.asking.get(0).map(viewer => viewer.number)
}

///|
pub fn Share::is_on(self : Share) -> Bool {
  !(self.now.state is Off(_))
}

///|
/// How things stand, in a sentence.
pub fn Share::status(self : Share) -> String {
  match self.now.state {
    Off(_) => "Off. Nobody can see or control this Mac."
    Starting => "Waiting for the server…"
    Online => "Viewers can connect."
    Offline => "The server does not answer. Trying again…"
    Refused(why~) => "The server refuses this Mac: \{why}. Trying again…"
  }
}

///|
/// Said wherever the user is while someone is connected.
pub fn Share::sign(self : Share) -> String? {
  let watching = self.now.connected.filter(viewer => !viewer.files)
  let copying = self.now.connected.filter(viewer => viewer.files)
  let parts = []
  if who(watching) is Some(names) {
    parts.push(
      match (self.now.control, watching.length()) {
        (true, 1) => "\{names} sees and controls this Mac"
        (true, _) => "\{names} see and control this Mac"
        (false, 1) => "\{names} sees this Mac's screen"
        (false, _) => "\{names} see this Mac's screen"
      },
    )
  }
  if who(copying) is Some(names) {
    parts.push(
      if copying.length() == 1 {
        "\{names} reads and changes files on this Mac"
      } else {
        "\{names} read and change files on this Mac"
      },
    )
  }
  if parts.is_empty() {
    None
  } else {
    Some(parts.join(". "))
  }
}

///|
fn who(viewers : Array[@link.Viewer]) -> String? {
  match viewers {
    [] => None
    [one] => Some(viewer_name(one))
    [one, two] => Some("\{viewer_name(one)} and \{viewer_name(two)}")
    _ => Some("\{viewers.length()} viewers")
  }
}

///|
/// What to ask about this viewer.
pub fn Share::asks(self : Share, viewer : @link.Viewer) -> String {
  let name = viewer_name(viewer)
  if viewer.files {
    "Let \{name} read and change files on this Mac?"
  } else if self.now.control {
    "Let \{name} see and control this Mac?"
  } else {
    "Let \{name} see this Mac's screen?"
  }
}

///|
pub fn viewer_name(viewer : @link.Viewer) -> String {
  if viewer.name != "" {
    viewer.name
  } else if viewer.id != "" {
    group_id(viewer.id)
  } else {
    "Someone"
  }
}

///|
pub fn permission_name(permission : @link.Permission) -> String {
  match permission {
    ScreenRecording => "Screen Recording"
    Accessibility => "Accessibility"
  }
}

///|
/// What does not work without it.
pub fn permission_use(permission : @link.Permission) -> String {
  match permission {
    ScreenRecording =>
      "Without it there is nothing to share, so sharing does not start."
    Accessibility =>
      "Without it viewers can only watch, not use the mouse and keyboard."
  }
}

///|
/// macOS allows control by now, but this began without.
pub fn Share::must_restart(self : Share) -> Bool {
  self.is_on() &&
  !(self.now.state is Starting) &&
  !self.now.control &&
  !self.now.missing.contains(Accessibility)
}
