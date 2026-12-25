///|
/// The longest message accepted after the login; RustDesk sets no lower limit,
/// and a full-screen key frame can take several megabytes.
const MAX_AFTER_LOGIN : Int32 = 1 << 26

///|
/// What a direct login names instead of an ID. Hosts take anything of this form
/// for a login by address, but not every name that leads to them: RustDesk
/// refuses `localhost` and `::1`, for example.
const DIRECT_PEER_ID : String = "127.0.0.1"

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
/// with the first calls of `next`. With `identity`, from an earlier connection,
/// it has to be the same machine.
pub async fn Remote::connect(
  server~ : String,
  server_key~ : String,
  config~ : @session.Config,
  token~ : String = "",
  identity? : Bytes,
  timeouts~ : @net.Timeouts = @net.Timeouts(),
) -> Remote {
  let session = @session.Viewer(config)
  let connection = @net.connect(
    server~,
    server_key~,
    peer_id=config.peer_id,
    conn_type=match config.purpose {
      Desktop => DEFAULT_CONN
      Files(_) => FILE_TRANSFER
    },
    token~,
    identity?,
    timeouts~,
  )
  { connection, session, flushing: @async.Mutex(), }
}

///|
/// Reaches a machine by its address, without a server, if it allows that. Such
/// a connection is **not encrypted**; see `@net.connect_direct`. The ID in
/// `config` is not used.
pub async fn Remote::connect_direct(
  address : String,
  config~ : @session.Config,
  allow_unencrypted~ : Bool = false,
  timeouts~ : @net.Timeouts = @net.Timeouts(),
) -> Remote {
  let session = @session.Viewer({ ..config, peer_id: DIRECT_PEER_ID, })
  let connection = @net.connect_direct(address, allow_unencrypted~, timeouts~)
  { connection, session, flushing: @async.Mutex(), }
}

///|
pub fn Remote::is_encrypted(self : Remote) -> Bool {
  self.connection.is_encrypted()
}

///|
/// Whether nothing is in between, or else a relay.
pub fn Remote::is_direct(self : Remote) -> Bool {
  self.connection.is_direct()
}

///|
/// Why it goes through a relay, if it does.
pub fn Remote::detour(self : Remote) -> @net.Detour? {
  self.connection.detour()
}

///|
/// The key by which the machine proved who it is, for `connect` to ask for
/// later. `None` for a connection by address.
pub fn Remote::identity(self : Remote) -> Bytes? {
  self.connection.identity()
}

///|
/// What got us in, for another session with the machine of the same `identity`.
/// See `@session.Credential`.
pub fn Remote::credential(self : Remote) -> @session.Credential? {
  self.session.credential()
}

///|
/// How long nothing has come, in milliseconds, although `next` was waiting for
/// it. A RustDesk host sends something about every second.
pub fn Remote::quiet_for(self : Remote) -> Int64 {
  self.connection.quiet_for()
}

///|
/// Whether the connection leads to the machine we are on, or to a tunnel there.
/// Not for connections through a relay, which can be local, too.
pub fn Remote::is_local(self : Remote) -> Bool {
  self.connection.is_local()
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
