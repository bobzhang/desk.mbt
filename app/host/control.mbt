///|
/// What the page shows and decides, apart from any socket: the page can reload
/// and find everything as it was.
priv struct Control {
  settings_path : String
  mut settings : Settings
  saving : @async.Mutex
  group : @async.TaskGroup
  /// Asks the window to fill the screen or to stop.
  ask_full_screen : (Bool) -> Unit
  mut full_screen : Bool
  mut page : Page?
  mut decoders : Array[@session.Codec]
  mut full_colour : Bool
  mut quality : @session.Quality
  mut view_only : Bool
  mut sound : Bool
  mut share_clipboard : Bool
  shared : Shared
  mut status : @link.Status
  mut session : Session?
  mut files : Files
  /// The machine we last connected to and the session number we gave it. The
  /// same number lets it skip the second factor after a drop.
  mut last : (String, UInt64)?
  patience : Patience
  share : Share
  /// Whether a search for machines in the network goes on.
  mut looking : Bool
}

///|
/// Where to find the other machine.
priv enum Way {
  Server(address~ : String, key~ : String)
  /// At this address itself, unencrypted.
  Direct(String)
}

///|
/// Connects by this way. With `identity` it has to be the machine that had this
/// key; by address nobody can tell.
async fn Way::connect(
  self : Way,
  config : @session.Config,
  identity? : Bytes,
) -> @viewer.Remote {
  match self {
    Server(address=server, key=server_key) =>
      @viewer.Remote::connect(server~, server_key~, config~, identity?)
    Direct(address) =>
      @viewer.Remote::connect_direct(address, config~, allow_unencrypted=true)
  }
}

///|
async fn Control::Control(
  settings_path : String,
  group : @async.TaskGroup,
  ask_full_screen : (Bool) -> Unit,
  clipboard : @clipboard.Clipboard?,
  patience : Patience,
  files_start : String?,
  trash : @files.Trash?,
  share : Share,
) -> Control {
  {
    settings_path,
    settings: Settings::load(settings_path),
    saving: @async.Mutex(),
    group,
    ask_full_screen,
    full_screen: false,
    page: None,
    decoders: [VP9],
    full_colour: false,
    quality: Balanced,
    view_only: false,
    sound: true,
    share_clipboard: true,
    shared: { clipboard, received: None, },
    status: Idle(error=""),
    session: None,
    files: Files(files_start, trash),
    last: None,
    patience,
    share,
    looking: false,
  }
}

///|
/// Makes this the page. An earlier one is closed.
fn Control::attach(self : Control, page : Page) -> Unit {
  if self.page is Some(old) {
    old.close()
  }
  // It says so when its picture has the keyboard.
  if self.session is Some(session) {
    session.focused = false
  }
  self.page = Some(page)
}

///|
fn Control::detach(self : Control, page : Page) -> Unit {
  if self.page is Some(current) && physical_equal(current, page) {
    self.page = None
    if self.session is Some(session) {
      session.focused = false
    }
  }
  // Nobody is left to report a release.
  if self.session is Some(session) {
    session.lift()
  }
}

///|
async fn Control::tell(self : Control, message : @link.ToPage) -> Unit {
  if self.page is Some(page) {
    page.send(message)
  }
}

///|
async fn Control::set_status(self : Control, status : @link.Status) -> Unit {
  self.status = status
  self.tell(Status(status))
}

///|
/// Leaves the session if there is one, without waiting for it to end.
fn Control::leave(self : Control) -> Session? {
  guard self.session is Some(session) else { return None }
  self.close_files()
  self.session = None
  self.status = Idle(error="")
  session.leave(self.group)
  Some(session)
}

///|
/// Says goodbye, which takes at most about a second.
async fn Control::shut_down(self : Control) -> Unit {
  let line = self.files.line
  if self.leave() is Some(session) {
    // A task that never started does not finish either.
    @async.with_timeout_opt(GOODBYE + 500, () => {
      session.wait()
      if line is Some(line) {
        line.wait()
      }
    })
    |> ignore
  }
}

///|
/// The window began or stopped filling the screen, whoever wanted it.
async fn Control::full_screen_changed(self : Control, on : Bool) -> Unit {
  self.full_screen = on
  self.tell(FullScreen(on))
}

///|
/// Looks for machines in the network for a few seconds, and tells the page about
/// each at once.
async fn Control::find_nearby(self : Control) -> Unit {
  guard !self.looking else { return }
  self.looking = true
  let machines : Array[@link.Nearby] = []
  self.tell(Nearby(machines~, looking=true))
  self.group.spawn_bg(no_wait=true, allow_failure=true, () => {
    @net.find_nearby(at?=self.share.station.look_at, machine => {
      let { id, hostname, username, platform, address, is_direct, } = machine
      machines.push({ id, hostname, username, platform, address, is_direct, })
      let machines = machines.copy()
      self.group.spawn_bg(no_wait=true, allow_failure=true, () => {
        if self.looking {
          self.tell(Nearby(machines~, looking=true))
        }
      })
    }) catch {
      error if @async.is_being_cancelled() => raise error
      error =>
        self.tell(
          Notice(title="Cannot look for machines nearby", text="\{error}"),
        )
    }
    self.looking = false
    self.tell(Nearby(machines~, looking=false))
  })
}

///|
/// Handles one message from the page.
async fn Control::receive(
  self : Control,
  page : Page,
  message : @link.FromPage,
) -> Unit {
  guard self.page is Some(current) && physical_equal(current, page) else {
    return
  }
  match message {
    Ready(decoders~, full_colour~) =>
      return self.welcome(page, decoders, full_colour)
    Connect(server~, key~, peer_id~, password~) =>
      return self.connect_by_id(server, key, peer_id, password)
    ConnectDirect(address~, password~) =>
      return self.connect_by_address(address, password)
    FindNearby => return self.find_nearby()
    Quality(name) => {
      self.quality = match name {
        "low" => Low
        "balanced" => Balanced
        "best" => Best
        _ => return
      }
      if self.session is Some(session) {
        let quality = self.quality
        session.act(viewer => viewer.set_quality(quality))
      }
      return
    }
    ViewOnly(on) => return self.set_view_only(on)
    FullScreen(on) => {
      (self.ask_full_screen)(on)
      return
    }
    Sound(on) => {
      self.set_sound(on)
      return
    }
    ShareClipboard(on) => return self.set_share_clipboard(on)
    Files(message) => return self.on_files(message)
    Share(message) => return self.share.receive(message)
    Reconnect => return self.reconnect_now()
    _ => ()
  }
  guard self.session is Some(session) else { return }
  match message {
    Login(password~) => {
      guard self.status is (NeedPassword(_) | WaitingForApproval) else {
        return
      }
      session.with_password = password != ""
      session.asked_approval = password == ""
      session.act(viewer => viewer.login(password))
      self.set_status(
        if password == "" {
          WaitingForApproval
        } else {
          LoggingIn
        },
      )
    }
    Code(code~) => {
      guard self.status is NeedCode(_) else { return }
      session.act(viewer => viewer.submit_2fa(code.trim().to_owned()))
      self.set_status(LoggingIn)
    }
    Leave => {
      self.leave() |> ignore
      self.set_status(Idle(error=""))
    }
    _ =>
      if session.desktop is Some(desktop) {
        self.handle(session, desktop, message)
      }
  }
}

///|
/// Handles what only makes sense while watching.
async fn Control::handle(
  self : Control,
  session : Session,
  desktop : Desktop,
  message : @link.FromPage,
) -> Unit {
  let control = desktop.may_control && !self.view_only
  // It may be a paste, whatever key or menu that takes there.
  if message is (Key(down=true, ..) | Button(_, down=true, ..)) {
    self.offer_clipboard(session)
  }
  match message {
    ShowDisplay(index) =>
      if index != desktop.current && desktop.displays.get(index) is Some(_) {
        session.show(desktop, index)
        self.set_status(desktop.status())
      }
    NeedKeyFrame(display~) =>
      if display == desktop.current {
        session.ask_key(desktop)
      }
    Decoding(display~, fps~, queued~) =>
      if display == desktop.current {
        session.act(viewer => {
          viewer.adjust_fps([{ display, fps, queued, }], direct=false)
        })
      }
    Blur => {
      session.focused = false
      session.lift()
    }
    Focus => self.on_focus(session)
    CtrlAltDel if control =>
      session.keys([@input.ctrl_alt_del(desktop.platform)])
    LockScreen if control => session.keys([@input.lock_screen()])
    Key(code~, key~, down~, held~, alt_graph~, caps_lock~, num_lock~) if control =>
      session.keys(
        desktop.keyboard.event(
          @input.KeyInput(
            code,
            key,
            down~,
            modifiers=modifiers(held),
            alt_graph~,
            caps_lock~,
            num_lock~,
          ),
        ),
      )
    Move(place, held~) if control =>
      if desktop.position(place) is Some(position) {
        let events = desktop.mouse.move_to(position, modifiers=modifiers(held))
        if events.length() > 0 {
          session.add(Move(events))
        }
      }
    Button(place, button~, down~, held~) if control =>
      if @input.Button::from_dom(button) is Some(button) &&
        desktop.position(place) is Some(position) {
        session.clicks(
          desktop.mouse.button(
            button,
            down~,
            position~,
            modifiers=modifiers(held),
          ),
        )
      }
    Wheel(dx~, dy~, mode~, trackpad~, held~) if control => {
      let modifiers = modifiers(held)
      session.clicks(
        if trackpad {
          desktop.mouse.trackpad(dx, dy, modifiers~)
        } else {
          let mode : @input.DeltaMode = match mode {
            1 => Line
            2 => Page
            _ => Pixel
          }
          desktop.mouse.wheel(dx, dy, mode~, modifiers~)
        },
      )
    }
    _ => ()
  }
}

///|
fn modifiers(held : @link.Held) -> @input.Modifiers {
  { alt: held.alt, ctrl: held.ctrl, shift: held.shift, meta: held.meta, }
}

///|
/// Tells a page that just loaded where things stand.
async fn Control::welcome(
  self : Control,
  page : Page,
  decoders : Array[String],
  full_colour : Bool,
) -> Unit {
  if self.session is Some({ desktop: Some(desktop), .. }) {
    // It has not seen what the next frames build on.
    desktop.needs_key = true
  }
  page.ready = true
  self.decoders = decoders.filter_map(name => {
    match name {
      "VP8" => Some(@session.Codec::VP8)
      "VP9" => Some(VP9)
      "AV1" => Some(AV1)
      _ => None
    }
  })
  self.full_colour = full_colour
  let { server, key, peer_id, address, direct, .. } = self.settings
  page.send(Saved(server~, key~, peer_id~, address~, direct~))
  page.send(self.watch_state())
  page.send(Status(self.status))
  self.share.changed()
  // The page takes it for off until told.
  if self.full_screen {
    page.send(FullScreen(true))
  }
  if !self.share_clipboard {
    page.send(ShareClipboard(false))
  }
  guard self.session is Some(session) else { return }
  let decoders = self.decoders
  session.act(viewer => viewer.set_decoders(decoders))
  guard session.desktop is Some(desktop) else { return }
  desktop.asked_at = 0
  session.ask_key(desktop)
  page.send(CanControl(desktop.may_control))
  page.send(desktop.allowed())
  page.send(Sound(self.sound))
  if session.cursor is Some(id) {
    self.show_cursor(session, id)
  }
  self.show_files()
}

///|
fn Control::watch_state(self : Control) -> @link.ToPage {
  let quality = match self.quality {
    Low => "low"
    Best => "best"
    _ => "balanced"
  }
  Watch(quality~, view_only=self.view_only)
}

///|
fn Control::set_view_only(self : Control, on : Bool) -> Unit {
  self.view_only = on
  if self.session is Some(session) {
    session.lift()
    // Whoever only watches wants to see where the pointer is.
    session.act(viewer => {
      viewer.set_toggle(ViewOnly, on)
      viewer.set_toggle(ShowRemoteCursor, on)
    })
  }
}

///|
/// Leaves the session there may be, and says what is missing for a new one.
async fn Control::refuse(self : Control, why : String) -> Unit {
  self.leave() |> ignore
  self.set_status(Idle(error=why))
}

///|
async fn Control::connect_by_address(
  self : Control,
  address : String,
  password : String,
) -> Unit {
  let address = address.trim().to_owned()
  if address == "" {
    return self.refuse("Enter the address of the other machine.")
  }
  // The system would take a number for an IPv4 address, some stranger's.
  if address.iter().all(c => c is (' ' | '0'..<='9')) {
    return self.refuse(
      "“\{address}” is not an address. To use a machine's ID, choose “By ID”.",
    )
  }
  let settings = { ..self.settings, address, direct: true, }
  self.connect(Direct(address), "", password, settings)
}

///|
async fn Control::connect_by_id(
  self : Control,
  server : String,
  key : String,
  peer_id : String,
  password : String,
) -> Unit {
  let server = server.trim().to_owned()
  let key = key.trim().to_owned()
  // RustDesk shows IDs in groups of three.
  let peer_id = peer_id.replace_all(old=" ", new="")
  let missing = if peer_id == "" {
    "Enter the ID of the other machine."
  } else if server == "" {
    "Enter the address of the server."
  } else if key == "" {
    "Enter the key of the server."
  } else {
    ""
  }
  if missing != "" {
    return self.refuse(missing)
  }
  let settings = { ..self.settings, server, key, peer_id, direct: false, }
  self.connect(Server(address=server, key~), peer_id, password, settings)
}

///|
/// Starts a session and keeps `settings`, which led there.
async fn Control::connect(
  self : Control,
  way : Way,
  peer_id : String,
  password : String,
  settings : Settings,
) -> Unit {
  self.leave() |> ignore
  // The page does the same.
  self.quality = Balanced
  self.view_only = false
  self.sound = true
  self.share_clipboard = true
  if self.page is Some(page) {
    // Another machine may use the same IDs for other cursors.
    page.cursors.clear()
  }
  let target = match way {
    Server(address~, ..) => "\{address} \{peer_id}"
    Direct(address) => "direct \{address}"
  }
  let session_id = match self.last {
    Some((last, id)) if last == target => id
    _ => {
      // Unfinished files can only go on with the same machine.
      self.files = Files(self.files.start, self.files.trash)
      random_id()
    }
  }
  self.last = Some((target, session_id))
  let config = @session.Config(
    peer_id~,
    my_id=self.settings.my_id,
    my_name=my_name(),
    platform=match @async.platform {
      MacOS => "Mac OS"
      Windows => "Windows"
      _ => "Linux"
    },
    session_id~,
    password~,
    decoders=self.decoders,
    i444=self.full_colour,
    prefer?=self.decoders.get(0),
    quality=self.quality,
    toggles=self.toggles(),
  )
  self.status = Connecting
  self.start(Session(with_password=password != ""), way, config)
  self.tell(Status(Connecting))
  self.settings = settings
  self.save()
}

///|
/// What the user chose, for the login.
fn Control::toggles(self : Control) -> Array[@session.Toggle] {
  [
    ..if self.sound {
      []
    } else {
      [@session.Toggle::DisableAudio]
    },
    ..if self.view_only {
      [@session.Toggle::ViewOnly, ShowRemoteCursor]
    } else {
      []
    },
    ..self.clipboard_toggles(),
  ]
}

///|
/// Makes this the session the page sees.
fn Control::start(
  self : Control,
  session : Session,
  way : Way,
  config : @session.Config,
) -> Unit {
  // What logs in again is asked for when it is needed.
  session.route = Some((way, { ..config, password: "", credential: None, }))
  self.session = Some(session)
  session.task = Some(
    self.group.spawn(no_wait=true, allow_failure=true, () => {
      self.run(session, way, config)
    }),
  )
}

///|
/// A lost save only costs some typing next time.
async fn Control::save(self : Control) -> Unit {
  self.saving.acquire()
  defer self.saving.release()
  self.settings.save(self.settings_path) catch {
    error if @async.is_being_cancelled() => raise error
    _ => ()
  }
}

///|
/// Whether this is still the session the page sees.
fn Control::is_current(self : Control, session : Session) -> Bool {
  self.session is Some(current) && physical_equal(current, session)
}

///|
/// Runs a session from the first connection to its end.
async fn Control::run(
  self : Control,
  session : Session,
  way : Way,
  config : @session.Config,
) -> Unit {
  defer {
    session.done = true
    session.finished.broadcast()
  }
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => self.keep_vigil(session))
    self.wait_turn(session)
    self.watch(session, way, config)
  }) catch {
    error =>
      if @async.is_being_cancelled() {
        // Unless we gave up on it, somebody left, and the page knows.
        guard session.ended is Some(_) && self.is_current(session) else {
          raise error
        }
        self.finish(session, way, config)
        raise error
      } else {
        session.end_with(reason(error), lost=is_passing(error))
      }
  }
  if self.is_current(session) {
    self.finish(session, way, config)
  }
}

///|
async fn Control::watch(
  self : Control,
  session : Session,
  way : Way,
  config : @session.Config,
) -> Unit {
  let remote = way.connect(
    config,
    identity?=session.comeback.bind(comeback => comeback.identity),
  )
  defer remote.abort()
  session.remote = Some(remote)
  session.encrypted = remote.is_encrypted()
  session.direct = remote.is_direct()
  session.detour = remote.detour().map(why_relayed).unwrap_or("")
  trace(() => {
    "way \{if session.direct { "direct" } else { "relayed" }} \{session.detour}"
  })
  // A relay can be on this machine, too, which says nothing.
  session.to_self = remote.is_direct() && remote.is_local()
  session.connected = true
  if session.with_password && self.is_current(session) {
    self.set_status(LoggingIn)
  }
  @async.with_task_group(group => {
    // A write can still fail while this is being cancelled, which says nothing
    // new.
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      session.send_all(remote) catch {
        error if @async.is_being_cancelled() => raise error
        // The connection is closed now, so that `next` ends too. If the other
        // side said why first, that counts.
        error => {
          @async.sleep(0)
          session.end_with(reason(error), lost=is_passing(error))
        }
      }
    })
    // Asks again for a key frame that did not come: a still screen sends nothing
    // else that would remind us.
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        @async.sleep(KEY_FRAME_PAUSE)
        if self.is_current(session) &&
          self.page is Some({ ready: true, .. }) &&
          session.desktop is Some(desktop) &&
          desktop.needs_key {
          session.ask_key(desktop)
        }
      }
    })
    group.spawn_bg(no_wait=true, () => self.watch_clipboard(session))
    while remote.next() is Some(events) {
      for event in events {
        if self.is_current(session) {
          self.on_event(session, event)
        }
      }
    }
  })
}

///|
async fn Control::on_event(
  self : Control,
  session : Session,
  event : @session.Event,
) -> Unit {
  match event {
    PasswordNeeded(wrong~) =>
      // Hosts answer a login without a password too, which says nothing new
      // once a password is on its way or approval was asked for.
      if wrong || !(session.with_password || session.asked_approval) {
        self.set_status(NeedPassword(wrong~))
      }
    TwoFactorNeeded(wrong~) => self.set_status(NeedCode(wrong~))
    WaitingForApproval => self.set_status(WaitingForApproval)
    LoginFailed(text, closed=true) => session.end_with(login_reason(text))
    LoginFailed(text, closed=false) => {
      self.tell(Notice(title="Login", text=login_reason(text)))
      self.set_status(NeedPassword(wrong=false))
    }
    Closed(text) => session.end_with(close_reason(text))
    MessageBox(title~, text~, ..) => self.tell(Notice(title~, text~))
    Chat(text) => self.tell(Notice(title="Message", text~))
    UnsupportedVideo(format) =>
      self.tell(
        Notice(
          title="No picture",
          text="The other machine sends \{format} video, which this viewer cannot show.",
        ),
      )
    SecurityPrompt(true) =>
      self.tell(
        Notice(
          title="Security prompt",
          text="Someone has to answer a Windows security prompt at the other machine.",
        ),
      )
    ElevatedWindow(true) =>
      self.tell(
        Notice(
          title="Window with more rights",
          text="The window in front on the other machine ignores input from here.",
        ),
      )
    Network(delay~, target_bitrate~) =>
      self.tell(
        Network(
          delay=delay.reinterpret_as_int(),
          bitrate=target_bitrate.reinterpret_as_int(),
        ),
      )
    LoggedIn(peer) => {
      let platform = @input.Platform::parse(peer.platform)
      let on_mac = @async.platform is MacOS
      trace(() => "watching \{peer.platform}, RustDesk \{peer.version}")
      let desktop : Desktop = {
        peer,
        platform,
        encrypted: session.encrypted,
        direct: session.direct,
        detour: session.detour,
        keyboard: @input.Keyboard(
          platform~,
          mode=@input.Mode::for_peer(peer.version, platform),
          on_mac~,
        ),
        mouse: @input.Mouse(platform~, on_mac~),
        displays: peer.displays,
        current: peer.current_display,
        may_control: true,
        may_hear: true,
        may_share_clipboard: self.shared.clipboard is Some(_),
        may_transfer: true,
        plays: false,
        needs_key: true,
        // The first frame is a key frame without asking.
        asked_at: @async.now(),
      }
      session.desktop = Some(desktop)
      session.logged_in_at = @async.now()
      if session.comeback is Some(comeback) {
        self.take_up(session, desktop, comeback)
      } else if session.to_self {
        // Moving the pointer over its own picture moves it away again.
        self.set_view_only(true)
        // It would hear itself again and again.
        self.set_sound(false)
        self.tell(self.watch_state())
        self.tell(
          Notice(
            title="View only",
            text="This is the machine you are using. With control, the pointer would run away from you, and with sound it would echo.",
          ),
        )
      }
      self.set_status(desktop.status())
      self.tell(CanControl(true))
      self.tell(desktop.allowed())
      self.tell(Sound(self.sound))
      self.show_files()
    }
    _ =>
      if session.desktop is Some(desktop) {
        self.on_desktop(session, desktop, event)
      }
  }
}

///|
async fn Control::on_desktop(
  self : Control,
  session : Session,
  desktop : Desktop,
  event : @session.Event,
) -> Unit {
  match event {
    Video(video) if video.display == desktop.current =>
      for frame in video.frames {
        if desktop.needs_key {
          if !frame.key {
            session.ask_key(desktop)
            continue
          }
          // Only a page that can take it makes it count.
          guard self.page is Some(page) && page.ready else { continue }
          desktop.needs_key = false
        }
        if self.page is Some(page) {
          let codec = match video.codec {
            VP8 => 0
            VP9 => 1
            AV1 => 2
          }
          page.put(
            Video(
              { display: video.display, codec, key: frame.key, pts: frame.pts, },
              frame.data,
            ),
          )
        }
      }
    DisplaysChanged(displays) => {
      desktop.displays = displays
      if desktop.current >= displays.length() && displays.length() > 0 {
        session.show(desktop, 0)
      } else {
        // The same number may mean another display now.
        session.ask_key(desktop)
      }
      self.set_status(desktop.status())
    }
    DisplayChanged(index, display) => {
      guard index < desktop.displays.length() else { return }
      desktop.displays[index] = display
      if index == desktop.current {
        desktop.needs_key = true
      }
      self.set_status(desktop.status())
    }
    FollowDisplay(index) =>
      if index != desktop.current {
        session.show(desktop, index)
        self.set_status(desktop.status())
      }
    PermissionChanged(Audio, on) => {
      desktop.may_hear = on
      self.tell(desktop.allowed())
    }
    PermissionChanged(Clipboard, on) => {
      desktop.may_share_clipboard = on && self.shared.clipboard is Some(_)
      self.tell(desktop.allowed())
    }
    PermissionChanged(File, on) => {
      desktop.may_transfer = on
      // RustDesk does not end the other connection itself, but whoever takes this
      // back there means it.
      if !on && self.files.line is Some(_) {
        self.close_files(error=NO_FILES)
        self.show_files()
      }
      self.tell(desktop.allowed())
    }
    PermissionChanged(Keyboard, on) => {
      session.lift()
      desktop.may_control = on
      self.tell(CanControl(on))
    }
    CursorShape(cursor) => {
      let dropped = session.keep_cursor(cursor)
      if self.page is Some(page) {
        // The picture under a known ID may be another one now.
        page.cursors.remove(cursor.id)
        for id in dropped {
          page.cursors.remove(id)
        }
      }
      self.show_cursor(session, cursor.id)
    }
    CursorSelected(id) => self.show_cursor(session, id)
    AudioFormat(_) | Audio(_) => self.on_sound(desktop, event)
    Clipboard(all) => self.on_clipboard(session, all)
    CursorPosition(x, y) =>
      if desktop.displays.get(desktop.current) is Some(display) {
        let (x, y) = (x - display.x, y - display.y)
        if x >= 0 && y >= 0 && x < display.width && y < display.height {
          self.tell(CursorPosition(x~, y~))
        }
      }
    _ => ()
  }
}

///|
/// Names the cursor to the page, with its shape if the page lacks it.
async fn Control::show_cursor(
  self : Control,
  session : Session,
  id : UInt64,
) -> Unit {
  session.cursor = Some(id)
  guard self.page is Some(page) && page.ready else { return }
  if !page.cursors.contains(id) && session.cursors.get(id) is Some(cursor) {
    page.cursors[id] = ()
    page.send(
      CursorShape(
        id=id.to_string(),
        width=cursor.width,
        height=cursor.height,
        hot_x=cursor.hot_x,
        hot_y=cursor.hot_y,
      ),
    )
  } else {
    page.send(CursorSelected(id=id.to_string()))
  }
}
