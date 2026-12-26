///|
/// What the people at the machine should know. Numbers are those of viewers.
#derive(Debug)
pub(all) enum Notice {
  /// Someone wants in without a password: call `Service::accept`
  /// or `Service::disconnect`.
  Asking(Int32, @hosting.Caller)
  LoggedIn(Int32, @hosting.Caller)
  /// A login failed, and why. The viewer may try again.
  Refused(Int32, String)
  /// The viewer is gone, whether or not it was logged in.
  Left(Int32, String)
  /// Set a new temporary password; see `@hosting.Event`.
  TemporaryPasswordSpent
  Chat(Int32, String)
  /// A display cannot be shown. It is tried again.
  CaptureFailed(String)
  /// The sound cannot be recorded. It is tried again.
  SoundFailed(String)
  /// The system now lets viewers use the mouse and keyboard, or no longer does.
  ControlChanged(Bool)
}

///|
/// Shares one machine with any number of viewers. Each display is captured and
/// encoded once, for all who look at it.
struct Service {
  group : @async.TaskGroup
  desktop : &Desktop
  machine : @hosting.Machine
  /// What viewers may do while the system lets them use mouse and keyboard.
  granted : @hosting.Permissions
  /// Whether it does.
  mut control : Bool
  access : @hosting.Access
  quality : @hosting.QualityControl
  on_notice : (Notice) -> Unit
  clients : Map[Int32, Client]
  screens : Map[Int32, Screen]
  mut displays : Array[@hosting.Display]
  mut primary : Int32
  clipboard : @clipboard.Clipboard?
  /// The count of what need not be sent: it was, or it came from a viewer, or
  /// was there before anyone could want it.
  mut copied : Int64
  /// All that viewers can reach of the files here, if not everything.
  files_in : String?
  mut sound : &Sound?
  mut listening : Bool
  /// Some viewer took what we sent it, answered or left.
  progress : @async.Cond
}

///|
priv struct Client {
  host : @hosting.Host
  link : &Link
  input : &Input
  /// Something is to be sent, or the session is over.
  wake : @async.Cond
  /// Nothing is left to be sent.
  mut idle : Bool
  /// It is too slow for the others to wait for, and gets no video until it has
  /// caught up.
  mut behind : Bool
  /// The displays it looks at.
  mut watching : Array[Int32]
  /// Displays of which it cannot decode anything before the next key frame.
  needs_key : Map[Int32, Unit]
  mut streams : @hosting.Streams?
  /// What it was last sent of the cursor.
  mut cursor : UInt64?
  mut position : (Int32, Int32)?
  /// When it last used the mouse.
  mut moved_at : Int64
  files : @files.FileServer
  /// Packets of sound that the connection has not taken.
  mut unheard : Int32
  /// Its session knows how the present sound comes.
  mut hears : Bool
}

///|
/// A display that someone looks at.
priv struct Screen {
  index : Int32
  mut video : &Video?
  mut stopped : Bool
  /// Encoded since the last tick.
  mut frames : Int32
  /// What the encoder was last told.
  mut rate : (Int32, Float)
}

///|
/// Viewers that have not logged in yet. Each may take three minutes.
const MAX_WAITING : Int32 = 8

///|
/// How long everybody waits for a slow viewer before it is `behind`.
const PATIENCE : Int32 = 3000

///|
/// For the last words to a viewer.
const FAREWELL : Int32 = 1000

///|
/// Longer than anything a viewer has reason to send, which is a clipboard.
const MAX_AFTER_LOGIN : Int32 = 1 << 26

///|
/// Works until `group` ends. `access` says who gets in; set its passwords at any
/// time. Of `permissions`, those for the keyboard and for files only hold while
/// `Desktop::may_control` does. With `files_in`, an absolute path without symbolic links, viewers reach
/// only the files in that folder, and else all that this user can.
pub fn Service::Service(
  group : @async.TaskGroup,
  desktop : &Desktop,
  machine~ : @hosting.Machine,
  access~ : @hosting.Access,
  permissions~ : @hosting.Permissions = @hosting.Permissions(),
  on_notice~ : (Notice) -> Unit = _ => (),
  files_in? : String,
) -> Service {
  let (displays, primary) = desktop.displays()
  let clipboard = desktop.clipboard()
  let service = {
    group,
    desktop,
    machine,
    granted: {
      ..permissions,
      clipboard: permissions.clipboard && clipboard is Some(_),
      audio: permissions.audio && desktop.has_sound(),
    },
    control: desktop.may_control(),
    access,
    quality: @hosting.QualityControl(now=@async.now()),
    on_notice,
    clients: Map([]),
    screens: Map([]),
    displays,
    primary,
    clipboard,
    copied: 0,
    files_in,
    sound: None,
    listening: false,
    progress: @async.Cond(),
  }
  group.spawn_bg(no_wait=true, () => {
    for ;; {
      @async.sleep(1000)
      service.tick()
    }
  })
  group.spawn_bg(no_wait=true, () => {
    for ;; {
      @async.sleep(33)
      service.watch_cursor()
    }
  })
  if clipboard is Some(clipboard) {
    group.spawn_bg(no_wait=true, () => service.watch_clipboard(clipboard))
  }
  service
}

///|
/// Who may only watch must not get at files either.
fn Service::permissions(self : Service) -> @hosting.Permissions {
  let { granted, control, .. } = self
  {
    ..granted,
    keyboard: granted.keyboard && control,
    file: granted.file && control,
  }
}

///|
/// How many viewers are logged in.
pub fn Service::viewers(self : Service) -> Int32 {
  self.clients.values().filter(client => client.host.is_logged_in()).count()
}

///|
/// Lets in a viewer that is `Asking`, which may have left meanwhile.
pub fn Service::accept(self : Service, id : Int32) -> Unit {
  guard self.clients.get(id) is Some(client) else { return }
  // It may also have got in with a password.
  let events = client.host.accept(now=@async.now()) catch { _ => return }
  self.handle(client, events)
}

///|
/// Turns away a viewer that is `Asking`, or ends its session. RustDesk's
/// viewers do not come back by themselves then.
pub fn Service::disconnect(self : Service, id : Int32) -> Unit {
  guard self.clients.get(id) is Some(client) else { return }
  let reason = if client.host.is_logged_in() {
    "Closed manually by the peer"
  } else {
    "Connection not allowed"
  }
  self.handle(client, client.host.close(reason~))
}

///|
fn Service::disconnect_all(self : Service) -> Unit {
  for id in self.clients.keys().collect() {
    self.disconnect(id)
  }
}

///|
/// Ends everything, and gives the viewers a moment to hear of it.
pub async fn Service::close(self : Service) -> Unit {
  self.disconnect_all()
  @async.with_timeout_opt(FAREWELL, () => {
    while !self.clients.is_empty() {
      self.progress.wait()
    }
  })
  |> ignore
}

///|
/// Serves one viewer until it leaves, and closes `link`. `address` is its IP
/// address, for which failed logins count.
pub async fn Service::serve(
  self : Service,
  link : &Link,
  address : String,
) -> Unit {
  defer link.close()
  let waiting = self.clients.length() - self.viewers()
  guard waiting < MAX_WAITING else { return }
  let host = @hosting.Host(
    @hosting.Config(
      machine=self.machine,
      displays=self.displays,
      primary=self.primary,
      permissions=self.permissions(),
      address~,
    ),
    access=self.access,
    quality=self.quality,
    now=@async.now(),
  )
  let files = @files.FileServer(
    host,
    on_output=() => {
      if self.clients.get(host.id()) is Some(client) {
        client.idle = false
        client.wake.broadcast()
      }
    },
    home?=self.files_in,
    root?=self.files_in,
  )
  let client = {
    host,
    link,
    input: self.desktop.input(),
    wake: @async.Cond(),
    idle: false,
    behind: false,
    watching: [],
    needs_key: Map([]),
    streams: None,
    cursor: None,
    position: None,
    moved_at: 0,
    files,
    unheard: 0,
    hears: false,
  }
  self.clients[host.id()] = client
  defer self.forget(client)
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      self.write(client) catch {
        // The connection broke, which `receive` below sees, too. This can come
        // after the session ended, and must not make a failure of it.
        _ => link.close()
      }
    })
    group.spawn_bg(no_wait=true, () => files.run())
    group.spawn_bg(no_wait=true, () => {
      while !host.is_closed() {
        client.wake.wait()
      }
      // A viewer that takes nothing any more must not keep us.
      @async.with_timeout_opt(FAREWELL, () => {
        while !client.idle {
          self.progress.wait()
        }
      })
      |> ignore
      link.close()
    })
    while !host.is_closed() && self.receive(client) is Some(message) {
      self.handle(client, host.receive(message, now=@async.now()))
      if host.is_logged_in() {
        link.set_max_length(MAX_AFTER_LOGIN)
      }
      files.wait_for_room()
    }
    // Lets the farewell out, or finds that the viewer is gone already.
    while self.receive(client) is Some(_) {

    }
    group.return_immediately()
  })
}

///|
async fn Service::receive(_ : Service, client : Client) -> Bytes? {
  client.link.receive() catch {
    // It broke, or sent something that does not decrypt.
    _ => None
  }
}

///|
/// Also when the task is cancelled.
fn Service::forget(self : Service, client : Client) -> Unit {
  self.handle(client, client.host.lost())
  client.input.release_all()
  self.clients.remove(client.host.id())
  self.choose_screens()
  self.choose_sound()
  self.progress.broadcast()
}

///|
/// Sends what the session has to say, in order.
async fn Service::write(self : Service, client : Client) -> Unit {
  for ;; {
    let messages = client.host.take_outgoing()
    let heard = client.unheard
    if !messages.is_empty() {
      client.idle = false
      for message in messages {
        client.link.send(message)
      }
      client.unheard -= heard
      continue
    }
    client.idle = true
    client.files.sent()
    if client.behind {
      client.behind = false
      self.restart_video(client, client.host.capturing())
    }
    self.progress.broadcast()
    client.wake.wait()
  }
}

///|
fn Service::handle(
  self : Service,
  client : Client,
  events : Array[@hosting.Event],
) -> Unit {
  let id = client.host.id()
  for event in events {
    match event {
      ApprovalNeeded(caller) => (self.on_notice)(Asking(id, caller))
      LoginRefused(reason) => (self.on_notice)(Refused(id, reason))
      TemporaryPasswordSpent => (self.on_notice)(TemporaryPasswordSpent)
      LoggedIn(caller) => (self.on_notice)(LoggedIn(id, caller))
      Capture(displays) => {
        let before = client.watching
        client.watching = displays
        self.choose_screens()
        self.restart_video(client, displays.filter(i => !before.contains(i)))
      }
      KeyFrameNeeded(displays) =>
        for index in displays {
          self.request_key_frame(index)
        }
      Streams(streams) => {
        // Whoever starts to look needs the present state.
        if !(client.streams is Some({ cursor: true, .. })) {
          client.cursor = None
        }
        if !(client.streams is Some({ cursor_position: true, .. })) {
          client.position = None
        }
        client.streams = Some(streams)
        self.choose_sound()
      }
      Mouse(event) => {
        client.moved_at = @async.now()
        client.input.mouse(event)
      }
      Pointer(event) => client.input.pointer(event)
      Key(event) => client.input.key(event)
      ReleaseInput => client.input.release_all()
      BlockInput(on) => client.host.block_input_failed(on, "Not supported")
      CursorWanted(_) => client.cursor = None
      Chat(text) => (self.on_notice)(Chat(id, text))
      LockScreen => self.desktop.lock()
      Clipboard(all) =>
        // The key that pastes it may be the next event.
        if self.clipboard is Some(clipboard) {
          let items = @clipboard.received(all)
          if !items.is_empty() {
            self.copied = (clipboard.put)(items)
          }
        }
      Closed(reason) => {
        (self.on_notice)(Left(id, reason))
        self.choose_screens()
        self.choose_sound()
      }
      // VP9 is all we have, and every viewer knows it.
      DecodingChanged => ()
      // Not done yet, and not permitted by those who use this.
      FileClipboard(_) | Restart | ResolutionWanted(..) | Recording(_) => ()
    }
  }
  client.files.update()
  client.idle = false
  client.wake.broadcast()
  self.progress.broadcast()
}

///|
/// The viewer has nothing yet that a later frame could build on.
fn Service::restart_video(
  self : Service,
  client : Client,
  displays : Array[Int32],
) -> Unit {
  for index in displays {
    client.needs_key[index] = ()
    self.request_key_frame(index)
  }
}

///|
/// One that starts only now begins with a key frame anyway.
fn Service::request_key_frame(self : Service, index : Int32) -> Unit {
  if self.screens.get(index) is Some({ video: Some(video), .. }) {
    video.request_key_frame()
  }
}

///|
/// Starts and stops capture so that exactly what someone looks at is captured.
fn Service::choose_screens(self : Service) -> Unit {
  let wanted : Map[Int32, Unit] = Map([])
  for client in self.clients.values() {
    if client.host.is_logged_in() {
      for index in client.host.capturing() {
        wanted[index] = ()
      }
    }
  }
  for screen in self.screens.values().collect() {
    if !wanted.contains(screen.index) {
      self.stop_screen(screen)
    }
  }
  for index in wanted.keys().collect() {
    if !self.screens.contains(index) {
      let screen = {
        index,
        video: None,
        stopped: false,
        frames: 0,
        rate: (0, 0),
      }
      self.screens[index] = screen
      self.group.spawn_bg(no_wait=true, () => self.show(screen))
    }
  }
}

///|
fn Service::stop_screen(self : Service, screen : Screen) -> Unit {
  screen.stopped = true
  self.screens.remove(screen.index)
  self.quality.remove_display(screen.index)
  if screen.video is Some(video) {
    video.close()
  }
  self.progress.broadcast()
}

///|
/// Captures one display until nobody looks any more.
async fn Service::show(self : Service, screen : Screen) -> Unit {
  let mut told = ""
  while !screen.stopped {
    self.show_once(screen) catch {
      // What breaks when all is over is no failure.
      _ if @async.is_being_cancelled() => return
      SharingEnded => {
        self.disconnect_all()
        return
      }
      error => {
        let reason = "\{error}"
        if !screen.stopped && reason != told {
          told = reason
          (self.on_notice)(CaptureFailed(reason))
        }
      }
    }
    if !screen.stopped {
      @async.sleep(2000)
    }
  }
}

///|
async fn Service::show_once(self : Service, screen : Screen) -> Unit {
  screen.rate = (self.quality.fps(), self.quality.ratio())
  let video = self.desktop.show(
    screen.index,
    fps=screen.rate.0,
    ratio=screen.rate.1,
  )
  defer video.close()
  guard !screen.stopped else { return }
  screen.video = Some(video)
  defer {
    screen.video = None
  }
  self.quality.add_display(screen.index, adjustable=true)
  self.report_bitrate()
  // This may not be the first try.
  for client in self.clients.values() {
    client.needs_key[screen.index] = ()
  }
  for ;; {
    self.wait_for_viewers(screen)
    guard video.next() is Some(frame) else { return }
    if !frame.repeated {
      screen.frames += 1
    }
    let encoded = @proto.EncodedVideoFrame(frame.data, frame.key, frame.pts)
    for client in self.clients.values() {
      guard self.watches(client, screen) else { continue }
      if frame.key {
        client.needs_key.remove(screen.index)
      } else if client.needs_key.contains(screen.index) {
        continue
      }
      client.host.send_video(screen.index, VP9, [encoded], now=@async.now())
      client.idle = false
      client.wake.broadcast()
    }
  }
}

///|
fn Service::watches(_ : Service, client : Client, screen : Screen) -> Bool {
  !client.behind &&
  client.host.is_logged_in() &&
  client.host.capturing().contains(screen.index)
}

///|
/// Until each has taken what it was sent. A frame that is left out before it is
/// encoded costs nothing, while one in a queue makes everything after it late.
async fn Service::wait_for_viewers(self : Service, screen : Screen) -> Unit {
  let is_slow = (client : Client) => {
    self.watches(client, screen) &&
    !(client.idle && client.host.wants_video(now=@async.now()))
  }
  let ready = () => screen.stopped || !self.clients.values().any(is_slow)
  guard !ready() else { return }
  // The condition belongs inside: this starts a task, and what happens before it
  // runs would go unnoticed.
  let in_time = @async.with_timeout_opt(PATIENCE, () => {
    while !ready() {
      self.progress.wait()
    }
  })
  if in_time is None {
    for client in self.clients.values() {
      if is_slow(client) {
        client.behind = !client.idle
      }
    }
  }
}

///|
/// Once a second.
fn Service::tick(self : Service) -> Unit {
  let now = @async.now()
  let (displays, primary) = self.desktop.displays()
  if displays != self.displays || primary != self.primary {
    self.displays = displays
    self.primary = primary
    // A number may stand for another display now, or one of another size.
    for screen in self.screens.values().collect() {
      self.stop_screen(screen)
    }
    for client in self.clients.values().collect() {
      self.handle(client, client.host.set_displays(displays, primary~))
    }
    self.choose_screens()
  }
  self.check_control()
  for client in self.clients.values().collect() {
    self.handle(client, client.host.tick(now~))
  }
  for screen in self.screens.values() {
    self.quality.count_frames(screen.index, screen.frames, now~)
    screen.frames = 0
  }
  let rate = (self.quality.fps(), self.quality.ratio())
  for screen in self.screens.values() {
    if screen.video is Some(video) && screen.rate != rate {
      screen.rate = rate
      video.set_rate(fps=rate.0, ratio=rate.1)
    }
  }
  self.report_bitrate()
}

///|
/// Tells the viewers and the people here when the system's answer changes.
fn Service::check_control(self : Service) -> Unit {
  let control = self.desktop.may_control()
  guard control != self.control else { return }
  self.control = control
  let { keyboard, file, .. } = self.permissions()
  for client in self.clients.values().collect() {
    for
      change in [
        (@proto.PermissionInfo_Permission::Keyboard, keyboard),
        (File, file),
      ] {
      // Only permissions that do not exist are refused.
      let events = client.host.set_permission(change.0, change.1) catch {
        _ => []
      }
      self.handle(client, events)
    }
  }
  (self.on_notice)(ControlChanged(control))
}

///|
/// Viewers show it.
fn Service::report_bitrate(self : Service) -> Unit {
  let mut kbits : Float = 0
  for screen in self.screens.values() {
    if screen.video is Some(_) &&
      self.displays.get(screen.index) is Some(display) {
      kbits += Float::from_int(
          @hosting.base_bitrate(width=display.width, height=display.height),
        ) *
        screen.rate.1
    }
  }
  self.quality.set_bitrate(kbits.to_int())
}

///|
/// How long after a viewer's last movement the cursor is taken to be where it
/// put it, in milliseconds. As in RustDesk.
const OWN_MOVEMENT : Int64 = 300

///|
fn Service::watch_cursor(self : Service) -> Unit {
  let wants = (stream : (@hosting.Streams) -> Bool) => {
    self.clients
    .values()
    .filter(client => client.streams is Some(streams) && stream(streams))
    .collect()
  }
  let looking = wants(streams => streams.cursor)
  if !looking.is_empty() && self.desktop.cursor() is Some(cursor) {
    for client in looking {
      if client.cursor != Some(cursor.id) {
        client.cursor = Some(cursor.id)
        // One no viewer takes, perhaps too large. They keep the last.
        client.host.send_cursor(cursor) catch {
          _ => ()
        }
        client.wake.broadcast()
      }
    }
  }
  let following = wants(streams => streams.cursor_position)
  if !following.is_empty() && self.desktop.cursor_position() is Some(position) {
    for client in following {
      // Its own movements would come back late, and pull its cursor back.
      if client.position != Some(position) &&
        @async.now() - client.moved_at >= OWN_MOVEMENT {
        client.position = Some(position)
        client.host.send_cursor_position(position.0, position.1)
        client.wake.broadcast()
      }
    }
  }
}

///|
/// How often to look for a new copy, in milliseconds.
const CLIPBOARD_PAUSE : Int32 = 150

///|
/// Sends what is copied here to every viewer that wants it. What was copied
/// before they came is none of their business, nor is what another viewer put
/// there; RustDesk does the same.
async fn Service::watch_clipboard(
  self : Service,
  clipboard : @clipboard.Clipboard,
) -> Unit {
  let mut last = None
  for ;; {
    let wanting = self.clients
      .values()
      .filter(client => client.streams is Some({ clipboard: true, .. }))
      .collect()
    let count = (clipboard.count)()
    if wanting.is_empty() {
      self.copied = count
    } else if count != self.copied && last == Some(count) {
      // Not at first sight, since the program may still be adding to it. `None`
      // if it is changing right now, and the next look finds it.
      if clipboard.read(relayed=false) is Some(items) {
        self.copied = count
        let entries = Lazy(() => @clipboard.packed(items))
        let with_pixels = Lazy(() => {
          @clipboard.packed(items, pixels=clipboard.pixels)
        })
        for client in wanting {
          let on_windows = client.host.caller()
            is Some({ platform: "Windows", .. })
          client.host.send_clipboard(
            (if on_windows { with_pixels } else { entries }).force(),
          )
          client.idle = false
          client.wake.broadcast()
        }
      }
    }
    last = Some(count)
    @async.sleep(CLIPBOARD_PAUSE)
  }
}

///|
/// The most sound that waits for a slow connection, in packets of 10 ms. More of
/// it would only make everything after it late.
const MAX_UNHEARD : Int32 = 20

///|
fn Service::listeners(self : Service) -> Array[Client] {
  self.clients
  .values()
  .filter(client => {
    client.host.is_logged_in() && client.streams is Some({ audio: true, .. })
  })
  .collect()
}

///|
/// Records sound exactly while someone listens.
fn Service::choose_sound(self : Service) -> Unit {
  if self.listeners().is_empty() {
    if self.sound is Some(sound) {
      sound.close()
    }
  } else if !self.listening {
    self.listening = true
    self.group.spawn_bg(no_wait=true, () => {
      defer {
        self.listening = false
      }
      self.listen()
    })
  }
}

///|
/// Until nobody listens any more.
async fn Service::listen(self : Service) -> Unit {
  let mut told = ""
  while !self.listeners().is_empty() {
    self.listen_once() catch {
      // What breaks when all is over is no failure.
      _ if @async.is_being_cancelled() => return
      SharingEnded => {
        self.disconnect_all()
        return
      }
      error => {
        let reason = "\{error}"
        if !self.listeners().is_empty() {
          if reason != told {
            told = reason
            (self.on_notice)(SoundFailed(reason))
          }
          @async.sleep(2000)
        }
      }
    }
  }
}

///|
async fn Service::listen_once(self : Service) -> Unit {
  let sound = self.desktop.listen()
  defer sound.close()
  self.sound = Some(sound)
  defer {
    self.sound = None
  }
  // The decoder must begin anew, too.
  for client in self.clients.values() {
    client.hears = false
  }
  // They may have left while it started.
  while !self.listeners().is_empty() {
    guard sound.next() is Some(packet) else { return }
    for client in self.listeners() {
      if !client.hears {
        client.hears = true
        client.host.set_audio_format(
          sample_rate=sound.sample_rate(),
          channels=sound.channels(),
        )
      }
      if client.unheard < MAX_UNHEARD {
        client.unheard += 1
        client.host.send_audio(packet)
      }
      client.idle = false
      client.wake.broadcast()
    }
  }
}
