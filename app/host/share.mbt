///|
/// Sharing this Mac with others, as `host/main` does in a terminal. It is off
/// until someone at this Mac turns it on, and goes on without the page.
priv struct Share {
  station : Station
  /// Of `@mac.Settings`: the server, this Mac's ID and what proves it.
  path : String
  /// Of `FixedPassword`.
  password_path : String
  group : @async.TaskGroup
  /// Shows the window to whoever is at this Mac, or lets others cover it again.
  come_forward : (Bool) -> Unit
  /// Is told how many viewers are connected.
  count_viewers : (Int32) -> Unit
  mut state : @link.ShareState
  /// As last read or written.
  mut settings : @mac.Settings?
  /// The hash.
  mut fixed_password : Bytes?
  /// One at a time writes the files.
  saving : @async.Mutex
  mut run : Run?
  /// The run that may use the ID. An earlier one says goodbye first.
  turn : @async.Mutex
  mut one_time_password : String
  asking : Map[Int32, @link.Viewer]
  connected : Map[Int32, @link.Viewer]
  /// Those that tried a wrong password.
  mistaken : Map[Int32, Unit]
  /// Titles and texts the page has not been told.
  notices : Array[(String, String)]
  /// The page has not seen everything.
  mut stale : Bool
  news : @async.Cond
}

///|
/// From turning it on to turning it off.
priv struct Run {
  mut task : @async.Task[Unit]?
  mut open : (@desk_host.Service, @hosting.Access)?
  /// Whether viewers may use mouse and keyboard.
  mut control : Bool
  /// Whether viewers may connect by address, which is not encrypted.
  direct : Bool
  /// Where they can, once that works.
  mut address : String
}

///|
/// How often another machine may have our ID before we give up.
const MAX_IDS : Int32 = 5

///|
/// The longest that ending takes.
const LAST_WORDS : Int32 = 1500

///|
/// Kept in a file of its own, because `@mac.Settings` has no place for it.
/// Whoever reads the hash can log in with it.
#derive(ToJson, FromJson)
priv struct FixedPassword {
  /// The one it was hashed with. With another one it is of no use.
  salt : String
  /// In hexadecimal.
  hash : String
}

///|
async fn Share::Share(
  station~ : Station,
  folder~ : String,
  group~ : @async.TaskGroup,
  come_forward~ : (Bool) -> Unit,
  count_viewers~ : (Int32) -> Unit,
) -> Share {
  let share = {
    station,
    path: @path.Path(folder).join("share.json").to_string(),
    password_path: @path.Path(folder).join("share-password.json").to_string(),
    group,
    come_forward,
    count_viewers,
    state: Off(error=""),
    settings: None,
    fixed_password: None,
    saving: @async.Mutex(),
    run: None,
    turn: @async.Mutex(),
    one_time_password: "",
    asking: Map([]),
    connected: Map([]),
    mistaken: Map([]),
    notices: [],
    stale: false,
    news: @async.Cond(),
  }
  ignore(share.load()) catch {
    error if @async.is_being_cancelled() => raise error
    error => share.state = Off(error=unreadable(share.path, error))
  }
  share
}

///|
/// Reads the files if that has not been done.
async fn Share::load(self : Share) -> @mac.Settings? {
  if self.settings is Some(_) {
    return self.settings
  }
  self.settings = @mac.Settings::load(self.path)
  if self.settings is Some(settings) {
    // Without it nobody gets in who should not.
    self.fixed_password = read_password(self.password_path, settings.salt) catch {
      error if @async.is_being_cancelled() => raise error
      _ => None
    }
  }
  self.settings
}

///|
/// Makes new settings only when there are none: with others this Mac would lose
/// its ID, and the fixed password its salt.
async fn Share::load_or_make(self : Share) -> @mac.Settings {
  self.saving.acquire()
  defer self.saving.release()
  if self.load() is Some(settings) {
    return settings
  }
  let settings = @mac.Settings::fresh()
  settings.save(self.path)
  self.settings = Some(settings)
  settings
}

///|
async fn read_password(path : String, salt : String) -> Bytes? {
  guard @fs.exists(path) else { return None }
  let saved : FixedPassword = @json.from_json(@json.parse(@fs.read_text(path)))
  let hash = @hex.decode(saved.hash)
  if saved.salt == salt && hash.length() == 32 {
    Some(hash)
  } else {
    None
  }
}

///|
fn unreadable(path : String, error : Error) -> String {
  "The settings for sharing cannot be used: \{error}. Restore \{path}, or move it away to start with a new ID."
}

///|
/// The page should hear of a change.
fn Share::changed(self : Share) -> Unit {
  self.stale = true
  self.news.broadcast()
}

///|
fn Share::notice(self : Share, title : String, text : String) -> Unit {
  self.notices.push((title, text))
  self.changed()
}

///|
/// Tells the page every change, several at once if they come fast.
async fn Share::report(
  self : Share,
  tell : async (@link.ToPage) -> Unit,
) -> Unit {
  for ;; {
    while !self.stale {
      self.news.wait()
    }
    self.stale = false
    let notices = self.notices.copy()
    self.notices.clear()
    for notice in notices {
      tell(Notice(title=notice.0, text=notice.1))
    }
    tell(Share(self.now()))
  }
}

///|
fn Share::now(self : Share) -> @link.Sharing {
  let id = match (self.run, self.settings) {
    (Some(_), Some(settings)) if settings.server != "" => settings.id
    _ => ""
  }
  {
    state: self.state,
    server: self.settings.map_or("", settings => settings.server),
    key: self.settings.map_or("", settings => settings.key),
    id,
    address: self.run.map_or("", run => run.address),
    password: self.one_time_password,
    fixed_password: self.fixed_password is Some(_),
    missing: (self.station.missing)(),
    control: self.run.map_or(true, run => run.control),
    asking: self.asking.values().collect(),
    connected: self.connected.values().collect(),
  }
}

///|
async fn Share::receive(self : Share, message : @link.ShareFromPage) -> Unit {
  match message {
    Start(server~, key~, direct~) => self.start(server, key, direct~)
    Stop => self.stop()
    NewPassword => self.new_password()
    Accept(viewer~) =>
      if self.run is Some({ open: Some((service, _)), .. }) {
        service.accept(viewer)
      }
    Disconnect(viewer~) =>
      if self.run is Some({ open: Some((service, _)), .. }) {
        service.disconnect(viewer)
      }
    SetPassword(password~) => self.set_password(password)
    RemovePassword => self.remove_password()
    AskSystem(permission) => (self.station.ask)(permission)
    Check => ()
  }
  self.changed()
}

///|
fn Share::start(
  self : Share,
  server : String,
  key : String,
  direct~ : Bool,
) -> Unit {
  guard self.run is None else { return }
  let run = { task: None, open: None, control: true, direct, address: "", }
  self.run = Some(run)
  self.state = Starting
  run.task = Some(
    self.group.spawn(no_wait=true, allow_failure=true, () => {
      self.turn.acquire()
      defer self.turn.release()
      self.serve(run, server, key) catch {
        error if @async.is_being_cancelled() => raise error
        error => self.fail(run, reason(error))
      }
    }),
  )
}

///|
/// Whether this has not been turned off.
fn Share::is_current(self : Share, run : Run) -> Bool {
  self.run is Some(current) && physical_equal(current, run)
}

///|
/// It ended by itself.
fn Share::fail(self : Share, run : Run, error : String) -> Unit {
  guard self.is_current(run) else { return }
  self.forget() |> ignore
  self.state = Off(error~)
  self.changed()
}

///|
/// Leaves nothing of a run to be seen.
fn Share::forget(self : Share) -> Run? {
  let run = self.run
  self.run = None
  self.state = Off(error="")
  self.one_time_password = ""
  for number in self.asking.keys().collect() {
    self.asks_no_more(number)
  }
  self.mistaken.clear()
  if !self.connected.is_empty() {
    self.connected.clear()
    (self.count_viewers)(0)
  }
  run
}

///|
/// Turns it off and ends every session, without waiting for that.
fn Share::stop(self : Share) -> Unit {
  if self.forget() is Some(run) {
    self.group.spawn_bg(no_wait=true, allow_failure=true, () => run.end())
  }
}

///|
/// Turns it off and ends every session, which takes at most about a second.
async fn Share::shut_down(self : Share) -> Unit {
  let run = self.forget()
  @async.with_timeout_opt(LAST_WORDS, () => {
    if run is Some(run) {
      run.end()
    }
    // One that was turned off a moment ago may still say goodbye.
    self.turn.acquire()
    self.turn.release()
  })
  |> ignore
}

///|
async fn Run::end(self : Run) -> Unit {
  if self.open is Some((service, access)) {
    // Nobody may slip in while the others hear that it is over.
    access.set_approval(Password)
    access.set_temporary_password("")
    access.set_permanent_password(None)
    service.close()
  }
  if self.task is Some(task) {
    task.cancel()
  }
}

///|
/// Until the task is cancelled, or it cannot go on.
async fn Share::serve(
  self : Share,
  run : Run,
  server : String,
  key : String,
) -> Unit {
  let server = server.trim().to_owned()
  let key = key.trim().to_owned()
  // By address alone it takes no server, but half of one is a mistake.
  let by_server = server != "" || key != ""
  if (by_server || !run.direct) && (server == "" || key == "") {
    return self.fail(run, "Enter the address of the server and its key.")
  }
  let old = self.load_or_make() catch {
    error if @async.is_being_cancelled() => raise error
    error => return self.fail(run, unreadable(self.path, error))
  }
  guard self.is_current(run) else { return }
  guard (self.station.open)() is Some((desktop, permissions)) else {
    return self.fail(
      run, "macOS does not let desk record the screen, so there is nothing to share.",
    )
  }
  run.control = permissions.keyboard
  let machine = @mac.describe()
  let mut settings = { ..old, server, key, }
  for _ in 0..<MAX_IDS {
    // Without the file this Mac would have another ID tomorrow.
    self.save(settings) catch {
      error if @async.is_being_cancelled() => raise error
      error =>
        return self.fail(
          run,
          "The settings for sharing cannot be saved: \{error}",
        )
    }
    guard self.is_current(run) else { return }
    self.serve_as(run, settings, desktop, permissions, machine) catch {
      @net.NetError::IdTaken => {
        settings = { ..settings, id: @net.Identity::random().id, }
        self.notice(
          "New ID", "Another machine has the ID this Mac had, so it takes a new one.",
        )
        continue
      }
      // Only by address, and that does not work.
      @net.NetError::Failed(_, why) =>
        return self.fail(run, "Nobody can connect by address: \{why}")
      error => raise error
    }
  }
  self.fail(run, "The server says that other machines have every ID we tried.")
}

///|
async fn Share::save(self : Share, settings : @mac.Settings) -> Unit {
  self.saving.acquire()
  defer self.saving.release()
  settings.save(self.path)
  self.settings = Some(settings)
}

///|
/// Never returns by itself.
async fn Share::serve_as(
  self : Share,
  run : Run,
  settings : @mac.Settings,
  desktop : &@desk_host.Desktop,
  permissions : @hosting.Permissions,
  machine : @hosting.Machine,
) -> Unit {
  let access = @hosting.Access(
    id=settings.id,
    salt=settings.salt,
    permanent?=self.fixed_password,
  )
  @async.with_task_group(group => {
    let service = @desk_host.Service(
      group,
      desktop,
      machine~,
      access~,
      permissions~,
      on_notice=notice => if self.is_current(run) { self.on_notice(notice) },
    )
    run.open = Some((service, access))
    self.new_password()
    self.changed()
    if settings.server == "" {
      return self.serve_direct(run, service, machine)
    }
    if run.direct {
      group.spawn_bg(no_wait=true, () => {
        self.serve_direct(run, service, machine) catch {
          // The server is still there.
          @net.NetError::Failed(_, why) =>
            self.notice("Nobody can connect by address", why)
          error => raise error
        }
      })
    }
    @net.serve(
      server=settings.server,
      server_key=settings.key,
      identity=settings.identity(),
      on_status=status => {
        if self.is_current(run) {
          self.state = match status {
            Online => Online
            Offline => Offline
            Refused(why) => Refused(why~)
          }
          self.changed()
        }
      },
      (connection, address) => service.serve(connection, address),
    )
  })
}

///|
/// For viewers that connect to an address of this Mac. Never returns by itself.
async fn Share::serve_direct(
  self : Share,
  run : Run,
  service : @desk_host.Service,
  machine : @hosting.Machine,
) -> Unit {
  let { port, only_here, nearby_port, .. } = self.station
  // Without a server this Mac's ID means nothing to anybody.
  let id = match self.settings {
    Some({ server, id, .. }) if server != "" => id
    _ => ""
  }
  let address = if only_here {
    "127.0.0.1"
  } else {
    @net.own_address().unwrap_or("this Mac's address")
  }
  @net.serve_direct(
    port~,
    only_here~,
    announce=@net.Announcement(
      id~,
      hostname=machine.hostname,
      platform=machine.platform,
      port=nearby_port,
    ),
    on_hidden=why => {
      if self.is_current(run) {
        self.notice(
          "Others cannot find this Mac by its name",
          "They can still type its address. If RustDesk runs here, it answers in place of desk (\{why}).",
        )
      }
    },
    on_ready=port => {
      guard self.is_current(run) else { return }
      run.address = if port == @net.DIRECT_PORT {
        address
      } else {
        "\{address}:\{port}"
      }
      // A server has its own say.
      if self.settings is Some({ server: "", .. }) {
        self.state = Online
      }
      self.changed()
    },
    (connection, address) => service.serve(connection, address),
  )
}

///|
/// Makes a new one-time password. Without one, viewers can still ask.
fn Share::new_password(self : Share) -> Unit {
  guard self.run is Some({ open: Some((_, access)), .. }) else { return }
  let password = @mac.random_text(8) catch {
    error => {
      self.notice("No one-time password", "\{error}")
      ""
    }
  }
  access.set_temporary_password(password)
  self.one_time_password = password
}

///|
fn Share::on_notice(self : Share, notice : @desk_host.Notice) -> Unit {
  match notice {
    Asking(number, caller) => {
      self.asking[number] = self.viewer(number, caller)
      (self.come_forward)(true)
    }
    LoggedIn(number, caller) => {
      self.asks_no_more(number)
      self.connected[number] = self.viewer(number, caller)
      (self.count_viewers)(self.connected.length())
    }
    // This comes before it asks.
    Refused(number, _) => {
      self.mistaken[number] = ()
      if self.asking.get(number) is Some(viewer) {
        self.asking[number] = { ..viewer, wrong_password: true, }
      }
    }
    Left(number, _) => {
      self.asks_no_more(number)
      self.mistaken.remove(number)
      if self.connected.contains(number) {
        self.connected.remove(number)
        (self.count_viewers)(self.connected.length())
      }
    }
    TemporaryPasswordSpent => self.new_password()
    Chat(number, text) => {
      let from = match self.connected.get(number) {
        Some({ name, .. }) if name != "" => name
        Some({ id, .. }) => id
        None => return
      }
      self.notice("Message from \{from}", text)
    }
    CaptureFailed(why) => self.notice("The screen cannot be shown", why)
    SoundFailed(why) => self.notice("The sound cannot be sent", why)
  }
  self.changed()
}

///|
fn Share::asks_no_more(self : Share, number : Int32) -> Unit {
  guard self.asking.contains(number) else { return }
  self.asking.remove(number)
  if self.asking.is_empty() {
    (self.come_forward)(false)
  }
}

///|
fn Share::viewer(
  self : Share,
  number : Int32,
  caller : @hosting.Caller,
) -> @link.Viewer {
  {
    number,
    name: caller.name,
    id: caller.id,
    address: caller.address,
    files: caller.files,
    wrong_password: self.mistaken.contains(number),
  }
}

///|
/// Keeps only the hash. Sessions go on.
async fn Share::set_password(self : Share, password : String) -> Unit {
  guard password != "" else { return }
  let hash = (() => {
    let settings = self.load_or_make()
    let hash = @hosting.hash_password(password, salt=settings.salt)
    let saved : FixedPassword = {
      salt: settings.salt,
      hash: @hex.encode(hash),
    }
    self.saving.acquire()
    defer self.saving.release()
    write_private(
      self.password_path,
      ToJson::to_json(saved).stringify(indent=2),
    )
    hash
  })() catch {
    error if @async.is_being_cancelled() => raise error
    error => return self.notice("The password was not saved", "\{error}")
  }
  self.use_password(Some(hash))
}

///|
async fn Share::remove_password(self : Share) -> Unit {
  // It must not let anybody in from now on, even if the file stays.
  self.use_password(None)
  self.saving.acquire()
  defer self.saving.release()
  (() => if @fs.exists(self.password_path) { @fs.remove(self.password_path) })() catch {
    error if @async.is_being_cancelled() => raise error
    error =>
      self.notice(
        "The password will be back",
        "It does not work now, but its file cannot be removed: \{error}",
      )
  }
}

///|
fn Share::use_password(self : Share, hash : Bytes?) -> Unit raise {
  self.fixed_password = hash
  if self.run is Some({ open: Some((_, access)), .. }) {
    access.set_permanent_password(hash)
  }
}
