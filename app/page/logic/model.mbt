///|
/// What the page shows. Video, input and cursors are not in here: they go on
/// beside it, so that a frame or a mouse move never redraws the page.
///
/// Passwords and codes are not in here either. They go from the field to the
/// native side when submitted. Only the one-time password of this Mac is, since
/// it is there to be shown.
#derive(Eq, Debug)
pub(all) struct Model {
  /// Whether the native side is there.
  linked : Bool
  status : @link.Status
  /// The last `Watching` while the connection is lost, to keep the toolbar.
  watched : @link.Status?
  server : String
  key : String
  peer_id : String
  address : String
  /// Whether to connect by address, or by ID through a server.
  direct : Bool
  nearby : Nearby
  /// The field to correct in the form, and why.
  mistake : (String, String)?
  notices : Array[Notice]
  can_control : Bool
  view_only : Bool
  /// Whether the user wants the machine's sound.
  sound : Bool
  /// Whether the machine shares it.
  can_hear : Bool
  /// Whether the machine lets us share the clipboard, and whether the user wants
  /// to.
  may_share_clipboard : Bool
  share_clipboard : Bool
  quality : String
  /// Round trip in milliseconds.
  delay : Int32?
  /// Kilobits per second.
  bitrate : Int32
  full_screen : Bool
  files : Files
  /// Sharing this Mac, which goes on beside everything else.
  share : Share
}

///|
#derive(Eq, Debug)
pub(all) struct Notice {
  title : String
  text : String
}

///|
pub fn Model::Model() -> Model {
  {
    linked: false,
    status: Idle(error=""),
    watched: None,
    server: "",
    key: "",
    peer_id: "",
    address: "",
    direct: false,
    nearby: Nearby(),
    mistake: None,
    notices: [],
    can_control: true,
    view_only: false,
    sound: true,
    can_hear: true,
    may_share_clipboard: false,
    share_clipboard: true,
    quality: "balanced",
    delay: None,
    bitrate: 0,
    full_screen: false,
    files: Files(),
    share: Share(),
  }
}

///|
/// Not printable, because some hold secrets.
pub(all) enum Msg {
  Linked(decoders~ : Array[String], full_colour~ : Bool)
  Unlinked
  Received(@link.ToPage)
  ServerTyped(String)
  KeyTyped(String)
  PeerTyped(String)
  AddressTyped(String)
  /// By address, or else by ID.
  WayPicked(direct~ : Bool)
  /// To look for machines in the network.
  LookPressed
  NearbyPicked(@link.Nearby)
  /// Submitted forms bring the secret along, straight from the field.
  ConnectPressed(password~ : String)
  LoginPressed(password~ : String)
  AskPressed
  CodePressed(code~ : String)
  LeavePressed
  /// Not to wait for the next attempt.
  TryNowPressed
  DisplayPicked(Int32)
  QualityPicked(String)
  ViewOnlyPressed
  SoundPressed
  ShareClipboardPressed
  CtrlAltDelPressed
  LockPressed
  NoticeDismissed(Int32)
  FullScreenPressed
  Files(FilesMsg)
  Share(ShareMsg)
}

///|
/// What to do outside the model, in order.
#derive(Eq, Debug)
pub(all) enum Action {
  Send(@link.FromPage)
  /// Focus this field and empty it.
  AskAgain(String)
  Focus(String)
  /// Focus this until `Resume`, which gives the focus back. So nothing typed for
  /// something else presses a button that just appeared.
  Interrupt(String)
  Resume
  /// Say `Seen` about this viewer when its question could be read.
  CountDown(Int32)
  /// Show the picture and decode video for this display only.
  Watch(display~ : Int32)
  StopWatching
  /// Keep the last picture, dimmed, and be silent until `Watch`.
  Pause
  /// Whether mouse and keyboard go to the machine.
  Control(Bool)
  /// Whether to play the machine's sound.
  Hear(Bool)
  Cursor(@link.ToPage)
  /// Scroll a list of files until this row is in sight.
  Reveal(@link.Side, Int32)
}

///|
/// Most notices shown at once; a machine could send any number.
const MAX_NOTICES : Int32 = 3

///|
pub fn Model::update(self : Model, msg : Msg) -> (Model, Array[Action]) {
  match msg {
    Linked(decoders~, full_colour~) =>
      ({ ..self, linked: true, }, [Send(Ready(decoders~, full_colour~))])
    // A session may go on without us; its status comes when we are back.
    Unlinked =>
      (
        {
          ..self,
          linked: false,
          full_screen: false,
          // Nobody tells us the end.
          nearby: { ..self.nearby, looking: false, },
        },
        [Control(false)],
      )
    Received(message) => self.receive(message)
    ServerTyped(server) => ({ ..self, server, mistake: None, }, [])
    KeyTyped(key) => ({ ..self, key, mistake: None, }, [])
    PeerTyped(peer_id) => ({ ..self, peer_id, mistake: None, }, [])
    AddressTyped(address) => ({ ..self, address, mistake: None, }, [])
    WayPicked(direct~) if direct != self.direct => {
      // An old error is about the other way.
      let model = {
        ..self,
        direct,
        mistake: None,
        status: if self.status is Idle(_) {
          Idle(error="")
        } else {
          self.status
        },
      }
      (model, [Focus(model.first_field())])
    }
    WayPicked(_) => (self, [])
    LookPressed if self.nearby.looking => (self, [])
    LookPressed =>
      (
        { ..self, nearby: { looked: true, looking: true, machines: [], }, },
        [Send(FindNearby)],
      )
    NearbyPicked(machine) => (self.pick(machine), [Focus("password")])
    ConnectPressed(password~) => self.connect(password)
    LoginPressed(password="") => (self, [Focus("login-password")])
    LoginPressed(password~) =>
      (
        { ..self, status: LoggingIn, },
        [Send(Login(password~)), Focus("progress")],
      )
    AskPressed =>
      (
        { ..self, status: WaitingForApproval, },
        [Send(Login(password="")), Focus("progress")],
      )
    CodePressed(code~) => {
      let code = without_spaces(code)
      if code == "" {
        (self, [Focus("code")])
      } else {
        ({ ..self, status: LoggingIn, }, [Send(Code(code~)), Focus("progress")])
      }
    }
    LeavePressed => (self, [Send(Leave)])
    // The button goes away now, and with it the focus.
    TryNowPressed => (self, [Send(Reconnect), Focus("away")])
    DisplayPicked(index) =>
      match self.status {
        Watching(current~, ..) if current != index =>
          (
            self,
            [Watch(display=index), Send(ShowDisplay(index)), Focus("picture")],
          )
        _ => (self, [])
      }
    QualityPicked(quality) =>
      ({ ..self, quality, }, [Send(Quality(quality)), Focus("picture")])
    ViewOnlyPressed => {
      let model = { ..self, view_only: !self.view_only, }
      // Keys must be lifted while the machine still listens.
      let actions = if model.view_only {
        [Control(false), Send(ViewOnly(true))]
      } else {
        [Send(ViewOnly(false)), Control(model.controls()), Focus("picture")]
      }
      (model, actions)
    }
    SoundPressed => {
      let model = { ..self, sound: !self.sound, }
      (model, [Send(Sound(model.sound)), Hear(model.hears()), Focus("picture")])
    }
    ShareClipboardPressed => {
      let share_clipboard = !self.share_clipboard
      (
        { ..self, share_clipboard, },
        [Send(ShareClipboard(share_clipboard)), Focus("picture")],
      )
    }
    CtrlAltDelPressed => (self, [Send(CtrlAltDel), Focus("picture")])
    LockPressed => (self, [Send(LockScreen), Focus("picture")])
    NoticeDismissed(index) =>
      (
        {
          ..self,
          notices: [
            for i, notice in self.notices if i != index => notice
          ],
        },
        if self.is_watching() {
          [Focus("picture")]
        } else {
          []
        },
      )
    FullScreenPressed =>
      (self, [Send(FullScreen(!self.full_screen)), Focus("picture")])
    // The toolbar is still there while the connection is lost.
    Files(_) if self.status is Reconnecting(_) => (self, [])
    Files(msg) => self.with_files(self.files.update(msg))
    Share(Opened) if !(self.status is Idle(_)) => (self, [])
    Share(msg) => {
      let (share, actions) = self.share.update(
        msg,
        server=self.server,
        key=self.key,
      )
      let model = { ..self, share, }
      if msg is BackPressed {
        actions.push(Focus(model.first_field()))
      }
      (model, actions)
    }
  }
}

///|
fn Model::with_files(
  self : Model,
  next : (Files, Array[Action]),
) -> (Model, Array[Action]) {
  ({ ..self, files: next.0, }, next.1)
}

///|
pub fn Model::is_watching(self : Model) -> Bool {
  self.status is Watching(_)
}

///|
/// Whether there is a picture, if only an old one.
pub fn Model::has_picture(self : Model) -> Bool {
  self.status is (Watching(_) | Reconnecting(_))
}

///|
/// Whether mouse and keyboard may go to the machine.
pub fn Model::controls(self : Model) -> Bool {
  self.linked && self.is_watching() && self.can_control && !self.view_only
}

///|
/// Whether to play the machine's sound.
pub fn Model::hears(self : Model) -> Bool {
  self.sound && self.can_hear
}

///|
/// Starts or stops playing if `next` changes that.
fn Model::follow_sound(self : Model, next : Model) -> (Model, Array[Action]) {
  if next.hears() == self.hears() {
    (next, [])
  } else {
    (next, [Hear(next.hears())])
  }
}

///|
fn Model::connect(self : Model, password : String) -> (Model, Array[Action]) {
  let server = self.server.trim().to_owned()
  let key = self.key.trim().to_owned()
  let peer_id = without_spaces(self.peer_id)
  let address = self.address.trim().to_owned()
  let missing = if self.direct {
    if address == "" {
      Some(("address", "Enter the address of the machine to connect to."))
    } else {
      None
    }
  } else if server == "" {
    Some(("server", "Enter the address of your RustDesk server."))
  } else if key == "" {
    Some(("key", "Enter the server's public key."))
  } else if peer_id == "" {
    Some(("peer-id", "Enter the ID of the machine to connect to."))
  } else {
    None
  }
  if missing is Some((field, mistake)) {
    return ({ ..self, mistake: Some((field, mistake)), }, [Focus(field)])
  }
  (
    {
      ..self,
      server,
      key,
      peer_id,
      address,
      mistake: None,
      notices: [],
      status: Connecting,
      // The native side does the same.
      view_only: false,
      share_clipboard: true,
      quality: "balanced",
    },
    [
      Send(
        if self.direct {
          ConnectDirect(address~, password~)
        } else {
          Connect(server~, key~, peer_id~, password~)
        },
      ),
      Focus("progress"),
    ],
  )
}

///|
/// Where typing most likely goes on in the form.
fn Model::first_field(self : Model) -> String {
  if self.direct {
    "address"
  } else if self.server == "" {
    "server"
  } else if self.key == "" {
    "key"
  } else {
    "peer-id"
  }
}

///|
/// People write IDs and codes in groups: "123 456 789".
fn without_spaces(text : String) -> String {
  String::from_iter(text.iter().filter(c => !c.is_whitespace()))
}

///|
fn Model::receive(
  self : Model,
  message : @link.ToPage,
) -> (Model, Array[Action]) {
  match message {
    Saved(server~, key~, peer_id~, address~, direct~) => {
      let untouched = self.server == "" &&
        self.key == "" &&
        self.peer_id == "" &&
        self.address == ""
      // It comes again after a lost connection; what was typed since stays.
      let keep = (typed : String, saved) => {
        if typed == "" {
          saved
        } else {
          typed
        }
      }
      let model = {
        ..self,
        server: keep(self.server, server),
        key: keep(self.key, key),
        peer_id: keep(self.peer_id, peer_id),
        address: keep(self.address, address),
        direct: if untouched {
          direct
        } else {
          self.direct
        },
      }
      let actions = if model.status is Idle(_) && !model.share.shown {
        [Focus(model.first_field())]
      } else {
        []
      }
      (model, actions)
    }
    Watch(quality~, view_only~) => {
      let model = { ..self, quality, view_only, }
      let actions = if view_only != self.view_only && self.is_watching() {
        [Control(model.controls())]
      } else {
        []
      }
      (model, actions)
    }
    Status(status) => self.change_status(status)
    Nearby(machines~, looking~) =>
      ({ ..self, nearby: { looked: true, looking, machines, }, }, [])
    Notice(title~, text~) => {
      let notices = self.notices.filter(notice => {
        notice.title != title || notice.text != text
      })
      notices.push({ title, text, })
      let extra = notices.length() - MAX_NOTICES
      let notices = if extra > 0 { notices[extra:].to_owned() } else { notices }
      ({ ..self, notices, }, [])
    }
    FullScreen(full_screen) => ({ ..self, full_screen, }, [])
    CanControl(can_control) => {
      let model = { ..self, can_control, }
      (model, [Control(model.controls())])
    }
    Network(delay~, bitrate~) => ({ ..self, delay: Some(delay), bitrate, }, [])
    Sound(sound) => self.follow_sound({ ..self, sound, })
    Allowed(sound=can_hear, clipboard=may_share_clipboard, files=allowed) => {
      let files = { ..self.files, allowed, }
      self.follow_sound({ ..self, can_hear, may_share_clipboard, files, })
    }
    ShareClipboard(share_clipboard) => ({ ..self, share_clipboard, }, [])
    Files(message) => self.with_files(self.files.receive(message))
    Share(now) => {
      let (share, actions) = self.share.receive(now)
      ({ ..self, share, }, actions)
    }
    CursorShape(_) | CursorSelected(_) => (self, [Cursor(message)])
    // Only for showing where someone else points.
    CursorPosition(_) => (self, [])
  }
}

///|
fn Model::change_status(
  self : Model,
  status : @link.Status,
) -> (Model, Array[Action]) {
  let was_watching = self.is_watching()
  match status {
    Watching(current~, ..) if was_watching =>
      (
        { ..self, status, },
        [Watch(display=current), Control({ ..self, status, }.controls())],
      )
    Watching(current~, ..) => {
      // The native side tells what is left of earlier transfers.
      let model = {
        ..self,
        status,
        watched: None,
        delay: None,
        bitrate: 0,
        files: Files(),
      }
      (
        model,
        [Watch(display=current), Control(model.controls()), Focus("picture")],
      )
    }
    Reconnecting(_) if self.status is Reconnecting(_) =>
      ({ ..self, status, }, [])
    Reconnecting(_) => {
      let watched = if was_watching { Some(self.status) } else { self.watched }
      (
        // The files' connection is gone, too.
        { ..self, status, watched, delay: None, bitrate: 0, files: Files(), },
        [Control(false), Pause, Focus("away")],
      )
    }
    _ => {
      let actions = []
      if self.has_picture() {
        actions.push(Control(false))
        actions.push(StopWatching)
        // Only the toolbar has the button to leave it.
        if self.full_screen {
          actions.push(Send(FullScreen(false)))
        }
      }
      match status {
        NeedPassword(_) => actions.push(AskAgain("login-password"))
        NeedCode(_) => actions.push(AskAgain("code"))
        Idle(_) if !(self.status is Idle(_)) =>
          actions.push(Focus(self.first_field()))
        Connecting | LoggingIn | WaitingForApproval if self.status != status =>
          actions.push(Focus("progress"))
        _ => ()
      }
      let model = match status {
        // The next machine may be another one.
        Idle(_) => { ..self, status, watched: None, can_control: true, }
        _ => { ..self, status, }
      }
      (model, actions)
    }
  }
}
