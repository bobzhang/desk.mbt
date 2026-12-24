///|
/// Seconds between two attempts at most. The first waits one, and each later one
/// twice as long as the one before.
const LONGEST_WAIT : Int32 = 30

///|
/// Seconds after which we give up. A machine that restarts needs a few minutes,
/// and its server calls it offline until then.
const GIVE_UP_AFTER : Int32 = 300

///|
/// A session of at least so many seconds was a success. One that dropped sooner
/// counts as another failed attempt, or a machine that throws us out at once
/// would see us again every second.
const SETTLED_AFTER : Int32 = 10

///|
/// Milliseconds that a task waiting for one second cannot take unless the
/// computer slept.
const NAP : Int64 = 5000

///|
/// Milliseconds after waking up in which a silent machine may still be heard.
/// The network needs a moment, too.
const AFTER_NAP : Int64 = 5000

///|
/// The last releases of keys and buttons to remember.
const MAX_RELEASES : Int32 = 64

///|
/// Milliseconds a release may have been on its way when the machine was last
/// heard.
const ON_ITS_WAY : Int64 = 1000

///|
/// How long to wait for things, in milliseconds. Tests are in more of a hurry.
struct Patience {
  /// The unit of all waiting between attempts.
  second : Int32
  /// A connection on which nothing at all has come for so long is dead. Hosts
  /// send something every second, whatever their screen does. RustDesk's viewer
  /// waits 30 seconds or more, but a host remembers for 30 seconds only that we
  /// passed the second factor, so it pays to be back sooner.
  silence : Int64
}

///|
fn Patience::Patience(
  second~ : Int32 = 1000,
  silence~ : Int64 = 15_000,
) -> Patience {
  { second, silence, }
}

///|
/// Knows whether this computer slept. Its clock goes on meanwhile, but no task
/// runs, and no connection survives it for long.
priv struct Vigil {
  mut last : Int64
  mut woke : Int64?
}

///|
fn Vigil::Vigil(now : Int64) -> Vigil {
  { last: now, woke: None, }
}

///|
/// Call this every second. It tells whether we slept since the last call.
fn Vigil::slept(self : Vigil, now : Int64) -> Bool {
  let slept = now - self.last >= NAP
  self.last = now
  if slept {
    self.woke = Some(now)
  }
  slept
}

///|
/// Whether a machine that has been quiet for so long is gone.
fn Vigil::is_gone(
  self : Vigil,
  now : Int64,
  quiet~ : Int64,
  silence~ : Int64,
) -> Bool {
  quiet >= silence && self.woke.map_or(true, woke => now - woke >= AFTER_NAP)
}

///|
/// Something let go of on the machine.
priv enum Release {
  Key(@proto.KeyEvent)
  Button(@proto.MouseEvent)
}

///|
/// Lets a session take up what an earlier one with the same machine lost.
priv struct Comeback {
  /// Whom the machine proved to be. `None` by address: whoever answers there now
  /// may be somebody else.
  identity : Bytes?
  /// Why the connection was lost.
  error : String
  /// Counts from 1.
  attempt : Int32
  /// Seconds to wait before this attempt.
  mut wait : Int32
  mut hurried : Bool
  hurry : @async.Cond
  /// When the connection was lost, or when this computer woke up after that.
  mut since : Int64
  /// The index and name of the display shown.
  display : (Int32, String)?
  /// What the machine may still hold down for us.
  releases : Array[Release]
}

///|
/// Whether an error is worth another attempt: the network failed, or the machine
/// is away. Whoever refused us or could not prove who they are would do so
/// again.
fn is_passing(error : Error) -> Bool {
  error
  is (@net.NetError::Offline
  | @net.NetError::Timeout(_)
  | @net.NetError::Closed(_)
  | @net.NetError::Failed(_, _))
}

///|
/// The user does not want to wait for the next attempt.
fn Control::reconnect_now(self : Control) -> Unit {
  if self.session is Some({ comeback: Some(comeback), .. }) {
    comeback.go()
  }
}

///|
fn Comeback::go(self : Comeback) -> Unit {
  self.hurried = true
  self.hurry.broadcast()
}

///|
/// Waits for the attempt's turn, and says so every second.
async fn Control::wait_turn(self : Control, session : Session) -> Unit {
  guard session.comeback is Some(comeback) else { return }
  let { error, attempt, .. } = comeback
  for seconds = comeback.wait; seconds > 0 && !comeback.hurried; {
    // Somebody may have left in this very moment.
    guard self.is_current(session) else { return }
    self.set_status(Reconnecting(error~, attempt~, seconds~))
    @async.with_timeout_opt(self.patience.second, () => {
      while !comeback.hurried {
        comeback.hurry.wait()
      }
    })
    |> ignore
    continue seconds - 1
  }
  guard self.is_current(session) else { return }
  self.set_status(Reconnecting(error~, attempt~, seconds=0))
}

///|
/// Brings the session to what the page shows. The login said most of it already,
/// but not what was chosen while it was under way.
fn Control::restore(self : Control, session : Session) -> Unit {
  let quality = self.quality
  session.act(viewer => viewer.set_quality(quality))
  self.set_view_only(self.view_only)
  self.set_sound(self.sound)
  self.set_share_clipboard(self.share_clipboard)
}

///|
/// Watches over a session from its first moment.
async fn Control::keep_vigil(self : Control, session : Session) -> Unit {
  for ;; {
    @async.sleep(self.patience.second)
    session.notice_nap()
    if session.remote is Some(remote) &&
      session.vigil.is_gone(
        @async.now(),
        quiet=remote.quiet_for(),
        silence=self.patience.silence,
      ) {
      session.end_with("The other machine went silent.", lost=true)
      remote.abort()
    }
  }
}

///|
/// The time we slept does not count, and nothing is gained by waiting on.
fn Session::notice_nap(self : Session) -> Unit {
  let now = @async.now()
  if self.vigil.slept(now) && self.comeback is Some(comeback) {
    comeback.since = now
    comeback.wait = 0
    comeback.go()
  }
}

///|
/// Remembers the releases among these events.
fn Session::note(self : Session, release : Release) -> Unit {
  let is_release = match release {
    Key(event) => !event.down && !event.press
    // The low bits are the kind, and 2 is a button that comes up.
    Button(event) => (event.mask & 7) == 2
  }
  guard is_release else { return }
  self.releases.push((@async.now(), release))
  if self.releases.length() > MAX_RELEASES {
    self.releases.remove(0) |> ignore
  }
}

///|
/// What the machine may hold when the connection was lost: what is down, and
/// what we let go of when nothing got through any more.
fn Session::unfinished(
  self : Session,
  desktop : Desktop,
  known~ : Bool,
) -> Array[Release] {
  let all = []
  // A stranger must not learn what was typed last.
  if known {
    let quiet = self.remote.map_or(0L, remote => remote.quiet_for())
    let heard = @async.now() - quiet - ON_ITS_WAY
    for entry in self.releases {
      let (at, release) = entry
      if at >= heard {
        all.push(release)
      }
    }
  }
  for event in desktop.keyboard.release_all() {
    all.push(Key(event))
  }
  for event in desktop.mouse.release_all() {
    all.push(Button(event))
  }
  all
}

///|
/// How the next session begins if this one, which is over, is worth another
/// attempt. A first connection that never worked is not.
fn Control::comeback(self : Control, session : Session, way : Way) -> Comeback? {
  guard session.lost || session.ended is None else { return None }
  session.notice_nap()
  let now = @async.now()
  let identity = match session.remote {
    Some(remote) => remote.identity()
    None => session.comeback.bind(comeback => comeback.identity)
  }
  let second = self.patience.second.to_int64()
  let fresh : Comeback = {
    identity,
    error: session.why(),
    attempt: 1,
    wait: 1,
    hurried: false,
    hurry: @async.Cond(),
    since: now,
    display: None,
    releases: [],
  }
  let next = match (session.desktop, session.comeback) {
    (None, None) => return None
    (Some(_), None) => fresh
    (Some(_), Some(_)) if now - session.logged_in_at >=
      SETTLED_AFTER.to_int64() * second => fresh
    (_, Some(last)) =>
      {
        ..fresh,
        error: last.error,
        attempt: last.attempt + 1,
        wait: (last.wait * 2).max(1).min(LONGEST_WAIT),
        since: last.since,
        display: last.display,
        releases: last.releases,
      }
  }
  let next = match session.desktop {
    Some(desktop) =>
      {
        ..next,
        display: desktop.displays
        .get(desktop.current)
        .map(display => (desktop.current, display.name)),
        releases: session.unfinished(desktop, known=way is Server(..)),
      }
    None => next
  }
  let given_up = now + next.wait.to_int64() * second - next.since >=
    GIVE_UP_AFTER.to_int64() * second
  if given_up {
    None
  } else {
    Some(next)
  }
}

///|
/// The session is over: another one takes its place, or the form.
fn Control::finish(
  self : Control,
  session : Session,
  way : Way,
  config : @session.Config,
) -> Unit {
  // The files belong to this session. What is unfinished waits for "Continue".
  self.close_files()
  guard self.comeback(session, way) is Some(comeback) else {
    let asked = self.status
      is (NeedPassword(_) | NeedCode(_) | WaitingForApproval)
    self.session = None
    self.status = Idle(
      error=if session.ended is None && asked {
        NO_LOGIN
      } else {
        session.why()
      },
    )
    // The session's own task may be cancelled and unable to wait.
    self.group.spawn_bg(no_wait=true, () => self.tell(Status(self.status)))
    return
  }
  let next = Session(with_password=false, comeback~)
  // The machine may name them again without sending them.
  for cursor in session.cursors.values() {
    next.keep_cursor(cursor) |> ignore
  }
  next.cursor = session.cursor
  // It would only play when we are back.
  if self.page is Some(page) {
    page.sound.clear()
  }
  self.status = Reconnecting(
    error=comeback.error,
    attempt=comeback.attempt,
    seconds=comeback.wait,
  )
  let credential = match (way, session.remote) {
    // Nothing proves who answers at an address by now, perhaps on another
    // network. A stranger who knows the salt could guess the password from our
    // answer, or have the machine's challenge answered. So the user decides.
    (Direct(_), _) => None
    (Server(..), Some(remote)) => remote.credential()
    (Server(..), None) => config.credential
  }
  self.start(next, way, {
    ..config,
    password: "",
    credential,
    decoders: self.decoders,
    i444: self.full_colour,
    prefer: self.decoders.get(0),
    quality: self.quality,
    toggles: self.toggles(),
  })
}

///|
/// Logged in again: goes back to where we were.
async fn Control::take_up(
  self : Control,
  session : Session,
  desktop : Desktop,
  comeback : Comeback,
) -> Unit {
  for release in comeback.releases {
    match release {
      Key(event) => session.keys([event])
      Button(event) => session.clicks([event])
    }
  }
  // It let us in without a password, before the user could decide anything.
  if comeback.identity is None &&
    !session.with_password &&
    !session.asked_approval &&
    !self.view_only {
    self.view_only = true
    self.tell(self.watch_state())
    self.tell(
      Notice(
        title="View only",
        text="Something at this address let us in again without a password. Make sure that it is the same machine before you take control.",
      ),
    )
  }
  self.restore(session)
  if comeback.display is Some(shown) &&
    find_display(desktop.displays, shown) is Some(index) &&
    index != desktop.current {
    session.show(desktop, index)
  }
}

///|
/// Where a display is now, given its former index and its name.
fn find_display(
  displays : Array[@session.Display],
  shown : (Int32, String),
) -> Int32? {
  let (index, name) = shown
  if displays.get(index) is Some(display) && display.name == name {
    return Some(index)
  }
  displays.search_by(display => display.name == name)
}
