///|
/// More than this waiting to be sent means the other machine takes nothing.
const MAX_TODO : Int32 = 4096

///|
/// How long a goodbye may take, in milliseconds.
const GOODBYE : Int32 = 1000

///|
/// The least time between two requests for a key frame, in milliseconds. They are
/// large.
const KEY_FRAME_PAUSE : Int32 = 1000

///|
/// Enough for the cursors of a busy desktop. Each is at most about 1 MiB.
const MAX_CURSORS : Int32 = 256

///|
const MAX_CURSOR_BYTES : Int32 = 32 << 20

///|
/// Something to send to the other machine, in order.
priv enum Todo {
  /// Pointer moves, which a later one replaces while they wait.
  Move(Array[@proto.MouseEvent])
  Act((@session.Viewer) -> Unit raise)
  Goodbye
}

///|
/// What only exists once we are logged in.
priv struct Desktop {
  peer : @session.Peer
  platform : @input.Platform
  encrypted : Bool
  direct : Bool
  detour : String
  keyboard : @input.Keyboard
  mouse : @input.Mouse
  mut displays : Array[@session.Display]
  mut current : Int32
  mut may_control : Bool
  mut may_hear : Bool
  mut may_share_clipboard : Bool
  mut may_transfer : Bool
  /// It named a sound format that makes sense.
  mut plays : Bool
  /// Frames are useless until the next key frame.
  mut needs_key : Bool
  mut asked_at : Int64
}

///|
/// One attempt to reach a machine, and the session that follows.
priv struct Session {
  /// How we got there, for another connection to the same machine. Without the
  /// password.
  mut route : (Way, @session.Config)?
  /// Once connected.
  mut remote : @viewer.Remote?
  todo : @deque.Deque[Todo]
  wake : @async.Cond
  mut task : @async.Task[Unit]?
  mut connected : Bool
  /// Known once connected.
  mut encrypted : Bool
  mut direct : Bool
  mut detour : String
  /// The other machine is the one we are on.
  mut to_self : Bool
  mut desktop : Desktop?
  /// The page's picture has the keyboard.
  mut focused : Bool
  /// Our clipboard's count when both sides last had the same.
  mut clipboard_count : Int64?
  /// Newest last.
  cursors : Map[UInt64, @session.Cursor]
  mut cursor_bytes : Int32
  mut cursor : UInt64?
  /// The last login carried a password.
  mut with_password : Bool
  mut asked_approval : Bool
  /// What it takes up, if it follows a lost one.
  comeback : Comeback?
  mut logged_in_at : Int64
  vigil : Vigil
  /// The last ones and when they were sent, newest last.
  releases : Array[(Int64, Release)]
  /// Why it ended, once that is known.
  mut ended : String?
  /// The connection failed, rather than somebody ending it.
  mut lost : Bool
  mut done : Bool
  finished : @async.Cond
}

///|
fn Session::Session(with_password~ : Bool, comeback? : Comeback) -> Session {
  {
    route: None,
    remote: None,
    todo: Deque([]),
    wake: @async.Cond(),
    task: None,
    connected: false,
    encrypted: false,
    direct: false,
    detour: "",
    to_self: false,
    desktop: None,
    focused: false,
    clipboard_count: None,
    cursors: Map([]),
    cursor_bytes: 0,
    cursor: None,
    with_password,
    asked_approval: false,
    comeback,
    logged_in_at: 0,
    vigil: Vigil(@async.now()),
    releases: [],
    ended: None,
    lost: false,
    done: false,
    finished: @async.Cond(),
  }
}

///|
fn Session::add(self : Session, todo : Todo) -> Unit {
  if todo is Move(_) && self.todo.back() is Some(Move(_)) {
    self.todo.pop_back() |> ignore
  }
  if self.todo.length() >= MAX_TODO {
    self.end_with("The other machine stopped taking input.", lost=true)
    if self.task is Some(task) {
      task.cancel()
    }
    return
  }
  self.todo.push_back(todo)
  self.wake.signal()
}

///|
fn Session::act(
  self : Session,
  action : (@session.Viewer) -> Unit raise,
) -> Unit {
  self.add(Act(action))
}

///|
/// The first reason counts; later ones follow from it.
fn Session::end_with(
  self : Session,
  reason : String,
  lost~ : Bool = false,
) -> Unit {
  if self.ended is None {
    self.ended = Some(reason)
    self.lost = lost
  }
}

///|
/// Without a reason, the other side just closed the connection.
fn Session::why(self : Session) -> String {
  self.ended.unwrap_or("The connection was lost.")
}

///|
/// Sends what is added until the goodbye.
async fn Session::send_all(self : Session, remote : @viewer.Remote) -> Unit {
  for ;; {
    match self.todo.pop_front() {
      None => self.wake.wait()
      Some(Goodbye) => {
        remote.disconnect()
        return
      }
      Some(Move(events)) =>
        remote.act(viewer => send_mouse(viewer, events) catch { _ => () })
      // An action can come too late, for example after a display went away.
      Some(Act(action)) =>
        remote.act(viewer => action(viewer) catch { _ => () })
    }
  }
}

///|
fn send_mouse(
  viewer : @session.Viewer,
  events : Array[@proto.MouseEvent],
) -> Unit raise {
  for event in events {
    viewer.send(@proto.Message(union=MouseEvent(event)))
    trace(() => describe_mouse(event))
  }
}

///|
fn send_keys(
  viewer : @session.Viewer,
  events : Array[@proto.KeyEvent],
) -> Unit raise {
  for event in events {
    viewer.send(@proto.Message(union=KeyEvent(event)))
  }
}

///|
fn Session::keys(self : Session, events : Array[@proto.KeyEvent]) -> Unit {
  if events.length() > 0 {
    events.each(event => self.note(Key(event)))
    self.act(viewer => send_keys(viewer, events))
  }
}

///|
fn Session::clicks(self : Session, events : Array[@proto.MouseEvent]) -> Unit {
  if events.length() > 0 {
    events.each(event => self.note(Button(event)))
    self.act(viewer => send_mouse(viewer, events))
  }
}

///|
/// Lifts every key and button the other machine holds for us.
fn Session::lift(self : Session) -> Unit {
  if self.desktop is Some(desktop) {
    self.keys(desktop.keyboard.release_all())
    self.clicks(desktop.mouse.release_all())
  }
}

///|
/// Starts to leave: at once while connecting, else with a goodbye that gets a
/// limited time.
fn Session::leave(self : Session, group : @async.TaskGroup) -> Unit {
  guard self.task is Some(task) else { return }
  guard self.connected else {
    task.cancel()
    return
  }
  self.lift()
  self.add(Goodbye)
  group.spawn_bg(no_wait=true, () => {
    @async.with_timeout_opt(GOODBYE, () => self.wait()) |> ignore
    task.cancel()
  })
}

///|
async fn Session::wait(self : Session) -> Unit {
  while !self.done {
    self.finished.wait()
  }
}

///|
/// Returns the IDs of the cursors that had to go for this one, oldest first.
fn Session::keep_cursor(
  self : Session,
  cursor : @session.Cursor,
) -> Array[UInt64] {
  let dropped = []
  if self.cursors.get(cursor.id) is Some(old) {
    self.cursor_bytes -= old.compressed_rgba.length()
    self.cursors.remove(cursor.id)
  }
  self.cursors[cursor.id] = cursor
  self.cursor_bytes += cursor.compressed_rgba.length()
  while self.cursors.length() > MAX_CURSORS ||
        self.cursor_bytes > MAX_CURSOR_BYTES {
    guard self.cursors.iter().next() is Some((id, old)) && id != cursor.id else {
      break
    }
    self.cursor_bytes -= old.compressed_rgba.length()
    self.cursors.remove(id)
    dropped.push(id)
  }
  dropped
}

///|
/// Asks for a key frame, unless one was asked for just now.
fn Session::ask_key(self : Session, desktop : Desktop) -> Unit {
  desktop.needs_key = true
  let now = @async.now()
  if now - desktop.asked_at < KEY_FRAME_PAUSE.to_int64() {
    return
  }
  desktop.asked_at = now
  let index = desktop.current
  self.act(viewer => viewer.refresh_video(index))
}

///|
/// Turns to another display, as the user or the other machine wants.
fn Session::show(self : Session, desktop : Desktop, index : Int32) -> Unit {
  self.lift()
  desktop.current = index
  self.act(viewer => viewer.switch_display(index))
  desktop.asked_at = 0
  self.ask_key(desktop)
}

///|
fn Desktop::status(self : Desktop) -> @link.Status {
  Watching(
    hostname=self.peer.hostname,
    username=self.peer.username,
    platform=self.peer.platform,
    screens=self.displays.map(display => {
      let screen : @link.Screen = {
        name: display.name,
        width: display.width,
        height: display.height,
      }
      screen
    }),
    current=self.current,
    encrypted=self.encrypted,
    direct=self.direct,
    detour=self.detour,
  )
}

///|
fn Desktop::allowed(self : Desktop) -> @link.ToPage {
  Allowed(
    sound=self.may_hear,
    clipboard=self.may_share_clipboard,
    files=self.may_transfer,
  )
}

///|
/// The position on the other machine under a place on the picture.
fn Desktop::position(self : Desktop, place : @link.Place) -> (Int32, Int32)? {
  guard self.displays.get(self.current) is Some(display) else { return None }
  let view = @input.View(
    display,
    platform=self.platform,
    left=0,
    top=0,
    width=place.width,
    height=place.height,
  )
  Some(view.to_remote(place.x * place.width, place.y * place.height))
}
