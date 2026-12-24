///|
/// The longest message accepted after the login; RustDesk sets no lower limit,
/// and a full-screen key frame can take several megabytes.
const MAX_AFTER_LOGIN : Int32 = 1 << 26

///|
/// A session with a remote machine: the connection and what goes over it.
///
/// One task calls `next` in a loop. Any task may call `act`.
struct Remote {
  connection : @net.Connection
  session : @session.Viewer
  /// Held from taking messages out of the session until they are sent, so that
  /// two tasks cannot swap a key press with its release.
  flushing : @async.Mutex
}

///|
/// Reaches `config.peer_id` through the server and its relay. The login follows
/// with the first calls of `next`.
pub async fn Remote::connect(
  server~ : String,
  server_key~ : String,
  config~ : @session.Config,
  token~ : String = "",
  timeouts~ : @net.Timeouts = @net.Timeouts(),
) -> Remote {
  let session = @session.Viewer(config)
  let connection = @net.connect(
    server~,
    server_key~,
    peer_id=config.peer_id,
    token~,
    timeouts~,
  )
  { connection, session, flushing: @async.Mutex(), }
}

///|
/// Waits for the next message and gives what it means, which can be nothing.
/// `None` once the session is over; the connection is then closed.
pub async fn Remote::next(self : Remote) -> Array[@session.Event]? {
  if self.session.is_closed() {
    self.connection.close()
    return None
  }
  errdefer self.connection.close()
  guard self.connection.receive() is Some(message) else {
    self.connection.close()
    return None
  }
  let events = self.session.receive(message)
  if self.session.is_logged_in() {
    self.connection.set_max_length(MAX_AFTER_LOGIN)
  }
  self.flush()
  Some(events)
}

///|
/// Changes the session and sends what that takes, for example
/// `remote.act(session => session.login(password))`.
pub async fn Remote::act(
  self : Remote,
  action : (@session.Viewer) -> Unit raise,
) -> Unit {
  action(self.session)
  self.flush()
}

///|
/// Tells the other machine that we leave, then closes the connection.
pub async fn Remote::disconnect(self : Remote) -> Unit {
  defer self.connection.close()
  self.act(session => session.close())
}

///|
/// Closes the connection at once and ends a `next` in progress.
pub fn Remote::abort(self : Remote) -> Unit {
  self.connection.close()
}

///|
async fn Remote::flush(self : Remote) -> Unit {
  self.flushing.acquire()
  defer self.flushing.release()
  for message in self.session.take_outgoing() {
    self.connection.send(message)
  }
}
