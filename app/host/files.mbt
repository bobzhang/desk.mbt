///|
/// The least time between two reports on the transfers, in milliseconds.
const REPORT_PAUSE : Int32 = 250

///|
/// Bytes of files from the machine that may wait for the disk. After that we stop
/// reading, and the machine notices the delay.
const MAX_ARRIVED : Int32 = 8 << 20

///|
/// More than anybody can press while the disk is busy.
const MAX_ORDERS : Int32 = 256

///|
const NO_FILES : String = "The other machine does not allow transferring files."

///|
const READ_AGAIN : String = "This folder was read again meanwhile. Choose once more."

///|
/// What one side of the panel shows.
priv struct Pane {
  /// The number of the listing, so that late messages about an earlier one are
  /// not mistaken. 0 before the first.
  mut list : Int32
  mut path : String
  mut entries : Array[@transfer.Entry]
}

///|
fn Pane::Pane() -> Pane {
  { list: 0, path: "", entries: [], }
}

///|
/// Everything about files. The transfers stay when their connection is lost, so
/// that they can go on over the next one.
priv struct Files {
  /// Where this computer's side starts instead of the user's own folders. For
  /// tests.
  start : String?
  /// Where files of this computer go when they are removed.
  trash : @files.Trash?
  here : Pane
  there : Pane
  mut hidden : Bool
  mut state : @link.FilesState
  mut line : Line?
  batches : Array[Batch]
  mut last_batch : Int32
  /// What the page was last told about the transfers.
  mut reported : Array[@link.Transfer]
  mut removal : Removal?
  mut last_removal : Int32
  /// The same for the removal.
  mut reported_removal : @link.Removal?
}

///|
fn Files::Files(start : String?, trash : @files.Trash?) -> Files {
  {
    start,
    trash,
    here: Pane(),
    there: Pane(),
    hidden: false,
    state: Closed(error=""),
    line: None,
    batches: [],
    last_batch: 0,
    reported: [],
    removal: None,
    last_removal: 0,
    reported_removal: None,
  }
}

///|
priv enum Order {
  FromPage(@link.FilesFromPage)
  Goodbye
}

///|
/// The second connection to the machine, for files. It never outlives the session
/// it belongs to.
priv struct Line {
  session : Session
  orders : @deque.Deque[Order]
  arrived : @deque.Deque[@session.Event]
  mut arrived_bytes : Int32
  /// Something came for the task that does the work.
  wake : @async.Cond
  /// There is room for more from the machine.
  room : @async.Cond
  disk : @files.Disk
  mut viewer : @transfer.Viewer?
  mut peer : @transfer.System
  mut hostname : String
  mut task : @async.Task[Unit]?
  mut connected : Bool
  /// The last login carried a password, or what we had of one.
  mut with_password : Bool
  /// That was typed for this connection.
  mut typed : Bool
  mut asked_approval : Bool
  /// Nothing more comes from the machine.
  mut over : Bool
  mut ended : String?
  mut done : Bool
  finished : @async.Cond
}

///|
fn Line::Line(session : Session, home : String?, trash : @files.Trash?) -> Line {
  {
    session,
    orders: Deque([]),
    arrived: Deque([]),
    arrived_bytes: 0,
    wake: @async.Cond(),
    room: @async.Cond(),
    disk: @files.Disk(home?, trash?),
    viewer: None,
    peer: Unix,
    hostname: "",
    task: None,
    connected: false,
    with_password: false,
    typed: false,
    asked_approval: false,
    over: false,
    ended: None,
    done: false,
    finished: @async.Cond(),
  }
}

///|
fn Line::order(self : Line, order : Order) -> Unit {
  if self.orders.length() < MAX_ORDERS || order is Goodbye {
    self.orders.push_back(order)
    self.wake.signal()
  }
}

///|
/// Like `Session::leave`.
fn Line::leave(self : Line, group : @async.TaskGroup) -> Unit {
  guard self.task is Some(task) else { return }
  guard self.connected else {
    task.cancel()
    return
  }
  self.orders.clear()
  self.order(Goodbye)
  group.spawn_bg(no_wait=true, () => {
    @async.with_timeout_opt(GOODBYE, () => self.wait()) |> ignore
    task.cancel()
  })
}

///|
async fn Line::wait(self : Line) -> Unit {
  while !self.done {
    self.finished.wait()
  }
}

///|
async fn Control::on_files(
  self : Control,
  message : @link.FilesFromPage,
) -> Unit {
  let files = self.files
  match message {
    Open => self.open_files()
    Close => {
      self.close_files()
      self.tell_files(State(files.state))
      self.report_transfers()
    }
    Forget(transfer~) => {
      files.batches.retain(batch => batch.id != transfer || !batch.is_over())
      self.report_transfers()
    }
    EndRemoval(id) if files.removal(id) is Some(removal) && removal.is_over() => {
      files.removal = None
      self.report_transfers()
    }
    _ => if files.line is Some(line) { line.order(FromPage(message)) }
  }
}

///|
async fn Control::tell_files(
  self : Control,
  message : @link.FilesToPage,
) -> Unit {
  self.tell(Files(message))
}

///|
async fn Control::set_files_state(
  self : Control,
  state : @link.FilesState,
) -> Unit {
  self.files.state = state
  self.tell_files(State(state))
}

///|
/// Tells a page that just loaded where things stand.
async fn Control::show_files(self : Control) -> Unit {
  let files = self.files
  self.tell_files(State(files.state))
  if files.state is Ready {
    self.show_pane(Here)
    self.show_pane(There)
  }
  // A connection that just ended has stopped some since the last report.
  files.reported = files.report()
  self.tell_files(Transfers(files.reported))
  files.reported_removal = files.removal.map(Removal::to_link)
  self.tell_files(Removing(files.reported_removal))
}

///|
/// Connects for files to the machine being watched, like RustDesk's own viewer:
/// the same way and under the same session number.
async fn Control::open_files(self : Control) -> Unit {
  let files = self.files
  guard files.line is None &&
    self.session is Some({ desktop: Some(desktop), .. } as session) else {
    return
  }
  if !desktop.may_transfer {
    return self.set_files_state(Closed(error=NO_FILES))
  }
  let line = Line(session, files.start, files.trash)
  files.line = Some(line)
  files.state = Connecting
  line.task = Some(
    self.group.spawn(no_wait=true, allow_failure=true, () => {
      self.run_files(line)
    }),
  )
  self.tell_files(State(Connecting))
}

///|
/// Leaves without waiting for the end.
fn Control::close_files(self : Control, error~ : String = "") -> Unit {
  if self.files.line is Some(line) {
    self.files.drop_line(error)
    line.leave(self.group)
  }
}

///|
/// The connection is gone, or as good as.
fn Files::drop_line(self : Files, error : String) -> Unit {
  self.line = None
  self.state = Closed(error~)
  for batch in self.batches {
    batch.stop(Interrupted)
  }
  self.drop_removal()
}

///|
fn Control::has_line(self : Control, line : Line) -> Bool {
  self.files.line is Some(current) && physical_equal(current, line)
}

///|
async fn Control::run_files(self : Control, line : Line) -> Unit {
  defer {
    line.done = true
    line.finished.broadcast()
  }
  self.serve_files(line) catch {
    error if @async.is_being_cancelled() => raise error
    error => line.end_with(reason(error))
  }
  if self.has_line(line) {
    let asked = self.files.state
      is (NeedPassword(_) | NeedCode(_) | WaitingForApproval)
    self.files.drop_line(
      line.ended.unwrap_or(
        if asked {
          NO_LOGIN
        } else {
          "The connection was lost."
        },
      ),
    )
    self.tell_files(State(self.files.state))
    self.report_transfers()
  }
}

///|
async fn Control::serve_files(self : Control, line : Line) -> Unit {
  guard line.session
    is { route: Some((way, config)), remote: Some(watching), .. } else {
    return
  }
  // Asked for when it is needed, it has to be kept nowhere else. By address it
  // could go to a stranger, but no more than the login of a moment ago, which
  // anyone on the way could read as well.
  let credential = watching.credential()
  line.with_password = credential is Some(_)
  let config = {
    ..config,
    // Without a folder, or if it is gone, the machine shows the user's own.
    purpose: Files(folder=self.files.there.path, hidden=self.files.hidden),
    credential,
    toggles: [],
  }
  let remote = way.connect(config, identity?=watching.identity())
  defer remote.abort()
  // After a cancellation. Unfinished files stay.
  defer line.disk.close()
  line.connected = true
  if line.with_password && self.has_line(line) {
    self.set_files_state(LoggingIn)
  }
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => line.listen(remote))
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        @async.sleep(REPORT_PAUSE)
        if self.has_line(line) {
          self.report_transfers()
        }
      }
    })
    let goodbye = self.work(line, remote) catch {
      error if @async.is_being_cancelled() => raise error
      error => {
        // If the other side said why first, that counts.
        @async.sleep(0)
        line.end_with(reason(error))
        false
      }
    }
    if line.viewer is Some(viewer) {
      viewer.stop()
      while viewer.next_operation() is Some((number, operation)) {
        viewer.complete(number, line.disk.run(operation)) |> ignore
      }
    }
    if goodbye {
      remote.disconnect()
    }
  })
}

///|
/// Takes what the machine says until the connection ends.
async fn Line::listen(self : Line, remote : @viewer.Remote) -> Unit {
  defer {
    self.over = true
    self.wake.signal()
  }
  self.take_all(remote) catch {
    error if @async.is_being_cancelled() => raise error
    error => self.end_with(reason(error))
  }
}

///|
async fn Line::take_all(self : Line, remote : @viewer.Remote) -> Unit {
  while remote.next() is Some(events) {
    for event in events {
      match event {
        // Nothing to do for these, and there can be many while the disk is busy.
        Network(_) => ()
        Closed(text) => self.end_with(close_reason(text))
        LoginFailed(text, closed=true) => self.end_with(login_reason(text))
        _ => {
          self.arrived_bytes += size_of(event)
          self.arrived.push_back(event)
          self.wake.signal()
        }
      }
    }
    while self.arrived_bytes > MAX_ARRIVED {
      self.room.wait()
    }
  }
}

///|
/// The first reason counts; later ones follow from it.
fn Line::end_with(self : Line, reason : String) -> Unit {
  if self.ended is None {
    self.ended = Some(reason)
  }
}

///|
/// About how much memory an event holds until its turn.
fn size_of(event : @session.Event) -> Int32 {
  match event {
    File({ union: FileResponse({ union: Block({ data, .. }), }), }) =>
      data.length() + 100
    File({ union: FileResponse({ union: Dir({ entries, .. }), }), }) =>
      (entries.length() + 1) * 100
    _ => 100
  }
}

///|
fn Line::is_quiet(self : Line) -> Bool {
  self.orders.is_empty() && self.arrived.is_empty() && !self.over
}

///|
/// Does what the page and the machine ask for, one thing after the other. Returns
/// whether to say goodbye; otherwise the connection is lost.
async fn Control::work(
  self : Control,
  line : Line,
  remote : @viewer.Remote,
) -> Bool {
  for ;; {
    if line.orders.pop_front() is Some(order) {
      guard order is FromPage(message) else { return true }
      self.on_order(line, remote, message)
    } else if line.arrived.pop_front() is Some(event) {
      line.arrived_bytes -= size_of(event)
      line.room.signal()
      self.on_files_event(line, event)
    } else if line.over {
      return false
    } else if !self.step(line, remote, read=true) {
      // Something may have come during the step.
      while line.is_quiet() {
        line.wake.wait()
      }
      continue
    }
    // Before anything else comes in: it would wait in memory for the disk.
    while self.step(line, remote, read=false) {

    }
    // A long download must not hold up a removal.
    if line.viewer is Some(viewer) {
      self.remove_step(line, viewer) |> ignore
    }
  }
}

///|
/// Sends what there is to send and carries out the next operation, if any.
/// Without `read`, uploads wait.
async fn Control::step(
  self : Control,
  line : Line,
  remote : @viewer.Remote,
  read~ : Bool,
) -> Bool {
  guard line.viewer is Some(viewer) else { return false }
  if self.has_line(line) {
    start_waiting(self.files.batches, viewer, line.peer)
  }
  let messages = viewer.take_outgoing()
  if messages.length() > 0 {
    remote.act(session => {
      for message in messages {
        session.send(message)
      }
    })
  }
  // Not before looking whether the user wants to stop it.
  if read && self.remove_step(line, viewer) {
    return true
  }
  guard viewer.next_operation(read~) is Some((number, operation)) else {
    return false
  }
  let reply = line.disk.run(operation)
  self.on_transfer_events(line, viewer, viewer.complete(number, reply))
  true
}

///|
async fn Control::on_files_event(
  self : Control,
  line : Line,
  event : @session.Event,
) -> Unit {
  guard self.has_line(line) else { return }
  match event {
    PasswordNeeded(wrong~) =>
      // As in `Control::on_event`. What the machine no longer takes was not typed
      // here, so it is not the user's mistake.
      if wrong || !(line.with_password || line.asked_approval) {
        self.set_files_state(NeedPassword(wrong=wrong && line.typed))
      }
    TwoFactorNeeded(wrong~) => self.set_files_state(NeedCode(wrong~))
    WaitingForApproval => self.set_files_state(WaitingForApproval)
    LoginFailed(text, ..) => {
      self.tell(Notice(title="Files", text=login_reason(text)))
      self.set_files_state(NeedPassword(wrong=false))
    }
    MessageBox(title~, text~, ..) => self.tell(Notice(title~, text~))
    LoggedIn(peer) => {
      line.peer = @transfer.System::parse(peer.platform)
      line.hostname = peer.hostname
      line.viewer = Some(
        new_viewer(version=peer.version, platform=peer.platform),
      )
      self.set_files_state(Ready)
      // The machine sends a listing by itself.
      self.list_here(line, self.files.first_folder())
    }
    File(message) =>
      if line.viewer is Some(viewer) {
        self.on_transfer_events(line, viewer, viewer.receive(message))
      }
    _ => ()
  }
}

///|
async fn Control::on_transfer_events(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  events : Array[@transfer.Event],
) -> Unit {
  let files = self.files
  let events = @deque.Deque(events)
  while events.pop_front() is Some(event) {
    guard self.has_line(line) else { return }
    match event {
      Folder(path~, entries~) => {
        files.there.show(path, entries)
        self.forget_question(There, path)
        self.show_pane(There)
        continue
      }
      ListingFailed(reason) => {
        self.trouble(There, file_reason(reason))
        continue
      }
      // Only creating a folder and renaming end like this.
      Completed(_) => {
        viewer.list_folder(files.there.path, hidden=files.hidden)
        continue
      }
      Refused(reason) => {
        self.trouble(There, "Refused: \{reason}.")
        continue
      }
      FolderFailed(path~, reason~) => {
        // It does not say in which transfer.
        if files.batches.iter().find_first(batch => batch.stage is Running)
          is Some(batch) {
          batch.problem("\{shown(path)}: \{file_reason(reason)}")
        }
        continue
      }
      _ => ()
    }
    guard job_of(event) is Some(job) else { continue }
    if files.removal is Some({ inner: None, job: Some(number), .. } as removal) &&
      number == job {
      self.on_removal_event(line, viewer, removal, event)
      continue
    }
    guard files.find_job(job) is Some((batch, item)) else {
      // The same two. The listing may be older than what went wrong.
      if event is Failed(reason~, ..) {
        self.trouble(There, "Not done: \{file_reason(reason)}.")
        viewer.list_folder(files.there.path, hidden=files.hidden)
      }
      continue
    }
    if event is Conflict(conflict) && batch.overwrite is Some(overwrite) {
      let more = viewer.answer(job, conflict.file, overwrite~, remember=true) catch {
        _ => []
      }
      more.each(event => events.push_back(event))
    } else {
      batch.note(item, event)
    }
  }
}

///|
fn job_of(event : @transfer.Event) -> Int32? {
  match event {
    Started(id~, ..)
    | FileDone(id~, ..)
    | FileSkipped(id~, ..)
    | FileFailed(id~, ..)
    | Finished(_, id~)
    | Counted(id~, ..)
    | Failed(id~, ..)
    | Conflict({ id, .. }) => Some(id)
    _ => None
  }
}

///|
fn Files::find_job(self : Files, job : Int32) -> (Batch, Item)? {
  for batch in self.batches {
    if batch.jobs.get(job) is Some(item) {
      return Some((batch, item))
    }
  }
  None
}

///|
fn Files::batch(self : Files, id : Int32) -> Batch? {
  self.batches.iter().find_first(batch => batch.id == id)
}

///|
/// How the transfers stand.
fn Files::report(self : Files) -> Array[@link.Transfer] {
  let progress = match self.line {
    Some({ viewer: Some(viewer), .. }) => viewer.progress(now=@async.now())
    _ => []
  }
  self.batches.map(batch => batch.to_link(progress))
}

///|
/// Tells the page about the transfers and what is removed, if there is news.
async fn Control::report_transfers(self : Control) -> Unit {
  let files = self.files
  let report = files.report()
  if report != files.reported {
    files.reported = report
    self.tell_files(Transfers(report))
  }
  let removal = files.removal.map(Removal::to_link)
  if removal != files.reported_removal {
    files.reported_removal = removal
    self.tell_files(Removing(removal))
  }
}

///|
/// Carries out what the page asks for while there is a connection.
async fn Control::on_order(
  self : Control,
  line : Line,
  remote : @viewer.Remote,
  message : @link.FilesFromPage,
) -> Unit {
  let files = self.files
  match message {
    Login(password~) => {
      guard files.state is (NeedPassword(_) | WaitingForApproval) else {
        return
      }
      line.with_password = password != ""
      line.typed = password != ""
      line.asked_approval = password == ""
      remote.act(viewer => viewer.login(password))
      self.set_files_state(
        if password == "" {
          WaitingForApproval
        } else {
          LoggingIn
        },
      )
      return
    }
    Code(code~) => {
      guard files.state is NeedCode(_) else { return }
      remote.act(viewer => viewer.submit_2fa(code.trim().to_owned()))
      self.set_files_state(LoggingIn)
      return
    }
    _ => ()
  }
  guard line.viewer is Some(viewer) else { return }
  match message {
    Show(side, place) =>
      match files.path(side, place, line.peer) {
        Ok(path) => self.list(line, viewer, side, path)
        Err("") => ()
        Err(reason) => self.trouble(side, reason)
      }
    Hidden(on) => {
      files.hidden = on
      self.list(line, viewer, Here, files.here.path)
      self.list(line, viewer, There, files.there.path)
    }
    Look(side, list~, first~) => {
      let pane = files.pane(side)
      if list == pane.list && first >= 0 && first < pane.entries.length() {
        let rows = pane.rows(first)
        self.tell_files(Rows(side, list~, first~, rows~))
      }
    }
    Copy(from~, list~, rows~, into~) => {
      let (source, target) = match from {
        Here => (files.here, files.there)
        There => (files.there, files.here)
      }
      // The user saw other folders.
      guard source.list == list && target.list == into else { return }
      if from is Here &&
        @transfer.parent_path(target.path, system=line.peer) is None &&
        line.peer is Windows {
        return self.trouble(There, "Choose a drive or a folder first.")
      }
      let items = source.items(
        rows,
        system=if from is Here { Unix } else { line.peer },
      )
      if items.length() > 0 {
        files.add_batch(upload=from is Here, into=target.path, items)
        self.report_transfers()
      }
    }
    CreateFolder(side, name~) =>
      self.create_folder(line, viewer, side, name.trim().to_owned())
    Rename(side, list~, row~, name~) =>
      self.rename(line, viewer, side, list, row, name.trim().to_owned())
    Remove(side, list~, rows~) => {
      self.ask_to_remove(line, side, list, rows)
      self.report_transfers()
    }
    ConfirmRemoval(id) => self.confirm_removal(viewer, id)
    EndRemoval(id) => self.end_removal(line, viewer, id)
    Answer(transfer~, job~, file~, overwrite~, all~) => {
      guard files.batch(transfer) is Some(batch) &&
        batch.questions.search_by(question => {
          question.id == job && question.file == file
        })
        is Some(at) else {
        return
      }
      let questions = if all {
        batch.overwrite = Some(overwrite)
        batch.questions.drain(0, batch.questions.length())
      } else {
        [batch.questions.remove(at)]
      }
      for question in questions {
        let events = viewer.answer(
          question.id,
          question.file,
          overwrite~,
          remember=all,
        ) catch {
          _ => []
        }
        self.on_transfer_events(line, viewer, events)
      }
      self.report_transfers()
    }
    Cancel(transfer~) => {
      guard files.batch(transfer) is Some(batch) else { return }
      for job in batch.jobs.keys().collect() {
        viewer.cancel(job)
      }
      batch.stop(Cancelled)
      self.report_transfers()
    }
    Continue(transfer~) => {
      if files.batch(transfer) is Some(batch) {
        batch.retry()
      }
      self.report_transfers()
    }
    Open | Close | Forget(_) | Login(_) | Code(_) => ()
  }
}

///|
async fn Control::trouble(
  self : Control,
  side : @link.Side,
  text : String,
) -> Unit {
  self.tell_files(Trouble(side, text))
}

///|
async fn Control::list(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  side : @link.Side,
  path : String,
) -> Unit {
  match side {
    Here => self.list_here(line, Some(path))
    There => viewer.list_folder(path, hidden=self.files.hidden)
  }
}

///|
/// Shows a folder of this computer, or without one the user's Downloads if there
/// is such a folder, else the user's own.
async fn Control::list_here(
  self : Control,
  line : Line,
  path : String?,
) -> Unit {
  let path = match path {
    Some(path) => path
    None => downloads().unwrap_or("")
  }
  let pane = self.files.here
  let hidden = self.files.hidden
  match line.disk.run(ListFolder({ folder: path, parts: [], }, hidden~)) {
    Folder(path~, entries~) => {
      pane.show(path, entries)
      self.forget_question(Here, path)
      self.show_pane(Here)
    }
    Failed(reason) => {
      // The user has to see where to go on from.
      if pane.list == 0 {
        pane.show(path, [])
        self.show_pane(Here)
      }
      self.trouble(Here, file_reason(reason))
    }
    _ => ()
  }
}

///|
async fn downloads() -> String? {
  guard @env.get_env_var("HOME") is Some(home) else { return None }
  let path = "\{home}/Downloads"
  let kind = @fs.kind(path) catch {
    error if @async.is_being_cancelled() => raise error
    _ => return None
  }
  if kind is Directory {
    Some(path)
  } else {
    None
  }
}

///|
async fn Control::create_folder(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  side : @link.Side,
  name : String,
) -> Unit {
  let files = self.files
  let pane = files.pane(side)
  guard pane.list > 0 else { return }
  if !is_name(name, side, line.peer) {
    return self.trouble(side, "\{quoted(name)} cannot be the name of a folder.")
  }
  if pane.entries.iter().any(entry => entry.name == name) {
    return self.trouble(side, "\{quoted(name)} is already there.")
  }
  if side is There {
    let path = @transfer.join_path(pane.path, name, system=line.peer)
    viewer.create_folder(path) |> ignore
    return
  }
  let place : @transfer.Place = { folder: pane.path, parts: [name], }
  match line.disk.run(CreateFolder(place)) {
    Failed(reason) => self.trouble(side, file_reason(reason))
    _ => self.list_here(line, Some(pane.path))
  }
}

///|
/// Tells the page which folder a side shows.
async fn Control::show_pane(self : Control, side : @link.Side) -> Unit {
  let pane = self.files.pane(side)
  guard pane.list > 0 else { return }
  let system : @transfer.System = match (side, self.files.line) {
    (There, Some(line)) => line.peer
    _ => Unix
  }
  self.tell_files(
    Folder(
      side,
      list=pane.list,
      path=shown(pane.path),
      rows=pane.entries.length(),
      has_up=@transfer.parent_path(pane.path, system~) is Some(_),
      hidden=self.files.hidden,
    ),
  )
}

///|
fn Files::pane(self : Files, side : @link.Side) -> Pane {
  match side {
    Here => self.here
    There => self.there
  }
}

///|
/// Where this computer's side starts: with what it showed before, if it did.
fn Files::first_folder(self : Files) -> String? {
  if self.here.list > 0 {
    Some(self.here.path)
  } else {
    self.start
  }
}

///|
/// The path a side should show, or why not. An empty path means the user's own
/// folder.
fn Files::path(
  self : Files,
  side : @link.Side,
  place : @link.Where,
  peer : @transfer.System,
) -> Result[String, String] {
  let pane = self.pane(side)
  let system : @transfer.System = if side is Here { Unix } else { peer }
  match place {
    Home => Ok("")
    Again => Ok(pane.path)
    Up =>
      match @transfer.parent_path(pane.path, system~) {
        Some(path) => Ok(path)
        None => Err("")
      }
    Into(list~, row~) => {
      guard list == pane.list && pane.entries.get(row) is Some(entry) else {
        return Err("")
      }
      match entry.kind {
        Folder | FolderLink =>
          Ok(@transfer.join_path(pane.path, entry.name, system~))
        Drive => Ok("\{entry.name}\\")
        File | FileLink => Err("")
      }
    }
    Path(text) => {
      let text = text.trim().to_owned()
      if side is Here && text != "" && !text.has_prefix("/") {
        Err("Enter a whole path, starting with “/”.")
      } else {
        Ok(text)
      }
    }
  }
}

///|
/// Adds a transfer. It starts with the next step.
fn Files::add_batch(
  self : Files,
  upload~ : Bool,
  into~ : String,
  items : Array[Item],
) -> Unit {
  if self.batches.length() >= MAX_TRANSFERS &&
    self.batches.search_by(batch => batch.stage is (Over | Cancelled))
    is Some(old) {
    self.batches.remove(old) |> ignore
  }
  self.last_batch += 1
  self.batches.push(Batch(self.last_batch, upload~, into~, items))
}

///|
/// Shows a new listing: folders first, then by name, without regard to case.
fn Pane::show(
  self : Pane,
  path : String,
  entries : Array[@transfer.Entry],
) -> Unit {
  let keyed = entries.map(entry => {
    (!is_folder(entry), entry.name.to_lower(), entry)
  })
  keyed.sort_by((a, b) => {
    let by_kind = a.0.compare(b.0)
    if by_kind != 0 {
      return by_kind
    }
    let by_name = a.1.lexical_compare(b.1)
    if by_name != 0 {
      by_name
    } else {
      a.2.name.lexical_compare(b.2.name)
    }
  })
  self.list += 1
  self.path = path
  self.entries = keyed.map(entry => entry.2)
}

///|
fn is_folder(entry : @transfer.Entry) -> Bool {
  entry.kind is (Folder | FolderLink | Drive)
}

///|
fn Pane::rows(self : Pane, first : Int32) -> Array[@link.Row] {
  let end = self.entries.length().min(first + @link.ROWS)
  self.entries[first:end].map(entry => {
    let row : @link.Row = {
      name: shown(entry.name),
      folder: is_folder(entry),
      size: if entry.kind is File {
        Some(entry.size.to_double())
      } else {
        None
      },
      modified: entry.modified.to_double(),
    }
    row
  })
}

///|
/// The entries in ranges of rows. Ranges have to come in order.
fn Pane::picked(
  self : Pane,
  ranges : Array[(Int32, Int32)],
) -> Array[@transfer.Entry] {
  let entries = []
  let mut next = 0
  for range in ranges {
    let (first, last) = range
    for row in first.max(next)..<=last.min(self.entries.length() - 1) {
      next = row + 1
      entries.push(self.entries[row])
    }
  }
  entries
}

///|
/// The same, to be copied. A drive cannot be.
fn Pane::items(
  self : Pane,
  ranges : Array[(Int32, Int32)],
  system~ : @transfer.System,
) -> Array[Item] {
  self
  .picked(ranges)
  .filter(entry => !(entry.kind is Drive))
  .map(entry => {
    let item : Item = {
      path: @transfer.join_path(self.path, entry.name, system~),
      name: entry.name,
      state: Waiting,
      size: if entry.kind is File {
        Some(entry.size)
      } else {
        None
      },
      files: no_files,
    }
    item
  })
}

///|
/// Text from a disk as it may be shown. Control characters could garble the page,
/// and marks that turn the direction of writing make `exe.txt` out of `txt.exe`.
fn shown(text : String) -> String {
  if !text.iter().any(is_misleading) {
    return text
  }
  String::from_iter(
    text.iter().map(c => if is_misleading(c) { '\u{fffd}' } else { c }),
  )
}

///|
fn is_misleading(c : Char) -> Bool {
  c
  is ('\u{0}'..<='\u{1f}'
  | '\u{7f}'..<='\u{9f}'
  | '\u{200e}'..<='\u{200f}'
  | '\u{2028}'..<='\u{202e}'
  | '\u{2066}'..<='\u{2069}'
  | '\u{61c}')
}

///|
fn transfer_reason(error : Error) -> String {
  match error {
    @transfer.TransferError::PeerTooOld =>
      "RustDesk on the other machine is too old for this"
    @transfer.TransferError::BadName(why)
    | @transfer.TransferError::BadPath(why) => "refused the name \{shown(why)}"
    error => file_reason(error.to_string())
  }
}

///|
/// Errors of RustDesk's hosts and of this computer in plain words.
fn file_reason(text : String) -> String {
  let known = [
    ("No such file or directory", "it is not there"),
    ("no such file or folder", "it is not there"),
    ("Not exists", "it is not there"),
    ("cannot find the", "it is not there"),
    ("Permission denied", "no permission"),
    ("permission denied", "no permission"),
    ("Operation not permitted", "no permission"),
    ("Access is denied", "no permission"),
    ("No space left", "the disk is full"),
    ("not enough space", "the disk is full"),
    ("Read-only file system", "the disk is read-only"),
    ("Not a directory", "it is not a folder"),
    (
      "one-way-file-transfer-tip", "the other machine only takes files and gives none",
    ),
    ("File exists", "the name is taken"),
    ("too many files", "it holds too many files to do this from here"),
  ]
  for reason in known {
    if text.contains(reason.0) {
      return reason.1
    }
  }
  shown(text)
}
