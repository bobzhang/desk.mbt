///|
/// Messages over TCP, encrypted once a key is agreed.
///
/// Any number of tasks may `send` while one task calls `receive`; only one task
/// at a time may receive.
struct Connection {
  tcp : Tcp
  channel : @wire.Channel
  /// Held while writing, because the message counter must follow the order on
  /// the wire and the runtime aborts on two writes at once.
  writing : @async.Mutex
  /// Wakes whoever waits on the socket. The runtime would leave them asleep.
  closing : @async.Cond
  mut closed : Bool
  mut stage : Stage
  /// Nothing is in between but the network.
  mut direct : Bool
  mut detour : Detour?
  /// The key the peer proved to have.
  mut identity : Bytes?
  /// When `receive` began to wait for the bytes that have not come yet.
  mut waiting_since : Int64?
}

///|
fn Connection::Connection(
  tcp : @socket.Tcp,
  stage : Stage,
  max_length~ : Int32,
) -> Connection {
  Connection::over(Usual(tcp), stage, max_length~)
}

///|
fn Connection::over(
  tcp : Tcp,
  stage : Stage,
  max_length~ : Int32,
) -> Connection {
  {
    tcp,
    channel: @wire.Channel(max_length~),
    writing: @async.Mutex(),
    closing: @async.Cond(),
    closed: false,
    stage,
    direct: false,
    detour: None,
    identity: None,
    waiting_since: None,
  }
}

///|
/// Closes the connection and ends any `receive` or `send` in progress. Calling
/// it again does nothing.
pub fn Connection::close(self : Connection) -> Unit {
  guard !self.closed else { return }
  self.closed = true
  self.tcp.close()
  self.closing.broadcast()
}

///|
pub fn Connection::is_encrypted(self : Connection) -> Bool {
  self.channel.is_secured()
}

///|
/// Whether it leads straight to the peer, and not through a relay.
pub fn Connection::is_direct(self : Connection) -> Bool {
  self.direct
}

///|
/// Why it is not direct, for a connection through a relay that we made.
pub fn Connection::detour(self : Connection) -> Detour? {
  self.detour
}

///|
/// The key by which the peer proved who it is, or `None` if it did not have to.
pub fn Connection::identity(self : Connection) -> Bytes? {
  self.identity
}

///|
/// For how many milliseconds `receive` has been waiting without getting a single
/// byte. 0 while nobody receives, since then nothing can be said about the
/// peer. The time this machine slept counts, too. Once the connection has ended
/// it tells how long before now the peer was last heard.
pub fn Connection::quiet_for(self : Connection) -> Int64 {
  match self.waiting_since {
    Some(since) => (@async.now() - since).max(0)
    None => 0
  }
}

///|
/// Whether both ends of the connection are at this machine.
pub fn Connection::is_local(self : Connection) -> Bool {
  // Whatever address leads here, the system uses the same one for our end.
  self.tcp.local_addr().ip == self.tcp.remote_addr().ip
}

///|
/// The longest message to accept. `connect` sets `MAX_BEFORE_LOGIN`; raise it
/// after the login, since a video frame can be longer.
pub fn Connection::set_max_length(self : Connection, n : Int32) -> Unit {
  self.channel.set_max_length(n)
}

///|
/// The other side closed while we still had something to say. TCP reports that
/// as an error, but it means the same as an ordinary close.
fn is_reset(error : Error) -> Bool {
  let error = match error {
    @io.ReaderError::TransportError(error, context=_)
    | @io.WriterError::TransportError(error, context=_) => error
    error => error
  }
  // EPIPE, then ECONNRESET on macOS, on Linux and on Windows.
  error is @os_error.OsError(_, raw_code=32 | 54 | 104 | 10054, context=_)
}

///|
/// Runs one socket operation, giving `None` if the connection is closed
/// meanwhile.
async fn[X] Connection::until_closed(
  self : Connection,
  operation : async () -> X,
) -> X? {
  let mut result : X? = None
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      // It may be closed before this task first runs.
      if !self.closed {
        self.closing.wait()
      }
      group.return_immediately()
    })
    result = Some(operation())
  }) catch {
    error if @async.is_being_cancelled() => raise error
    _ if self.closed => return None
    error if is_reset(error) => raise Closed(self.stage)
    error => raise Failed(self.stage, error.to_string())
  }
  result
}

///|
/// Sends one message. If this fails or is cancelled the connection is closed,
/// because part of the message may be on its way.
pub async fn Connection::send(self : Connection, message : BytesView) -> Unit {
  self.writing.acquire()
  defer self.writing.release()
  guard !self.closed else { raise Closed(self.stage) }
  errdefer self.close()
  let bytes = self.channel.send(message) catch {
    @wire.FrameError::TooLong(n) =>
      raise Protocol(self.stage, "\{n} bytes is too long to send")
  }
  guard self.until_closed(() => self.tcp.write(bytes)) is Some(_) else {
    raise Closed(self.stage)
  }
}

///|
/// The next message, or `None` once either side has closed the connection. TCP
/// does not say who closed it, so `None` does not prove that the peer did.
/// Cancelling this loses no data.
pub async fn Connection::receive(self : Connection) -> Bytes? {
  while !self.closed {
    let message = self.channel.next() catch {
      error => {
        self.close()
        raise Protocol(
          self.stage,
          match error {
            @wire.FrameError::TooLong(n) => "\{n} bytes is over the limit"
            _ => "a message did not decrypt"
          },
        )
      }
    }
    if message is Some(_) {
      return message
    }
    guard self.read() is Some(bytes) else { break }
    self.waiting_since = None
    self.channel.receive(bytes)
  }
  None
}

///|
/// The next bytes from the socket. If this is cancelled, nobody waits any more.
async fn Connection::read(self : Connection) -> Bytes? {
  self.waiting_since = Some(@async.now())
  errdefer (if !self.closed && @async.is_being_cancelled() {
    self.waiting_since = None
  })
  self.until_closed(() => self.tcp.read()).flatten()
}

///|
/// Like `receive`, for a message that must come.
async fn Connection::expect(self : Connection, timeout : Int32) -> Bytes {
  let message = @async.with_timeout(
    timeout,
    () => self.receive(),
    error=NetError::Timeout(self.stage),
  )
  guard message is Some(message) else { raise Closed(self.stage) }
  message
}

///|
async fn Connection::send_within(
  self : Connection,
  timeout : Int32,
  message : BytesView,
) -> Unit {
  @async.with_timeout(
    timeout,
    () => self.send(message),
    error=NetError::Timeout(self.stage),
  )
}

///|
async fn open(
  address : (String, UInt16),
  stage : Stage,
  timeout : Int32,
  max_length~ : Int32,
) -> Connection {
  let (host, port) = address
  let tcp = @async.with_timeout(
    timeout,
    () => @socket.Tcp::connect_to_host(host, port~),
    error=NetError::Timeout(stage),
  ) catch {
    error if @async.is_being_cancelled() => raise error
    NetError::Timeout(stage) => raise Timeout(stage)
    error => raise Failed(stage, "\{host}:\{port}: \{error}")
  }
  Connection(tcp, stage, max_length~)
}
