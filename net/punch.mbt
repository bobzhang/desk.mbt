///|
/// Going through the routers that both sides are behind. A router lets a stranger
/// in at a port only after something went out to them from that port. So each side
/// connects to the other from the port that its connection to the server uses,
/// which is the one that the server has seen and told the other about. Whoever
/// comes first through is the connection; the one before only opened the door.
///
/// It works with IPv4 and with routers that keep one port outside for one port
/// inside. The others need the relay.
#borrow(socket)
extern "c" fn share_port_ffi(socket : @types.Fd) -> Int32 = "desk_net_share_port"

///|
extern "c" fn socket_ffi(ip : UInt32, port : Int32) -> Int32 = "desk_net_socket"

///|
extern "c" fn dial_ffi(socket : Int32, ip : UInt32, port : Int32) -> Int32 = "desk_net_dial"

///|
extern "c" fn dialed_ffi(socket : Int32) -> Int32 = "desk_net_dialed"

///|
extern "c" fn listen_ffi(socket : Int32) -> Int32 = "desk_net_listen"

///|
extern "c" fn accept_ffi(socket : Int32) -> Int32 = "desk_net_accept"

///|
extern "c" fn peer_ffi(socket : Int32) -> Int64 = "desk_net_peer"

///|
extern "c" fn here_ffi(socket : Int32) -> Int64 = "desk_net_here"

///|
extern "c" fn close_ffi(socket : Int32) -> Unit = "desk_net_close"

///|
extern "c" fn as_fd(socket : Int32) -> @types.Fd = "desk_net_as_fd"

///|
/// How often to look whether something has happened to a socket, in milliseconds.
const LOOK_EVERY : Int32 = 5

///|
/// How long to wait before the second try to get through, in milliseconds. Every
/// further one waits half as long again, up to `LONGEST_PAUSE`.
const FIRST_PAUSE : Int64 = 100

///|
const LONGEST_PAUSE : Int64 = 2_000

///|
/// A TCP connection: the library's, or one from a port that is in use.
priv enum Tcp {
  Usual(@socket.Tcp)
  Shared(@raw_fd.RawFdStream, here~ : @socket.Addr, remote~ : @socket.Addr)
}

///|
fn Tcp::close(self : Tcp) -> Unit {
  match self {
    Usual(tcp) => tcp.close()
    Shared(stream, ..) => stream.close()
  }
}

///|
async fn Tcp::read(self : Tcp) -> Bytes? {
  match self {
    Usual(tcp) => tcp.read()
    Shared(stream, ..) => stream.read()
  }
}

///|
async fn Tcp::write(self : Tcp, bytes : BytesView) -> Unit {
  match self {
    Usual(tcp) => tcp.write(bytes)
    Shared(stream, ..) => stream.write(bytes)
  }
}

///|
fn Tcp::local_addr(self : Tcp) -> @socket.Addr {
  match self {
    Usual(tcp) => tcp.local_addr()
    Shared(_, here~, ..) => here
  }
}

///|
fn Tcp::remote_addr(self : Tcp) -> @socket.Addr {
  match self {
    Usual(tcp) => tcp.remote_addr()
    Shared(_, remote~, ..) => remote
  }
}

///|
/// Takes over a connected socket at our address `at`.
async fn shared(socket : Int32, at : (UInt32, UInt16)) -> Connection? {
  let peer = peer_ffi(socket)
  if peer < 0 {
    close_ffi(socket)
    return None
  }
  let remote = as_addr(peer)
  let here = @socket.Addr(@socket.IpAddr::v4(at.0), at.1)
  let stream = @raw_fd.RawFdStream(as_fd(socket))
  let connection = Connection::over(
    Shared(stream, here~, remote~),
    Peer,
    max_length=MAX_BEFORE_LOGIN,
  )
  connection.direct = true
  Some(connection)
}

///|
fn as_addr(end : Int64) -> @socket.Addr {
  @socket.Addr(@socket.IpAddr::v4((end >> 16).to_uint()), end.to_uint16())
}

///|
/// Like `open`, from a port that more sockets can use later. That has to be
/// settled before connecting: Linux gives a connection that did not ask for it a
/// port that others may still use for something else.
async fn open_shareable(
  address : (String, UInt16),
  stage : Stage,
  timeout : Int32,
  max_length~ : Int32,
) -> Connection {
  // It tries every address of a name, and says best what is wrong.
  let usual = () => open(address, stage, timeout, max_length~)
  let (host, port) = address
  let connected = @async.with_timeout(
    timeout,
    () => {
      let there = @socket.Addr::resolve(host, port~) catch {
        error if @async.is_being_cancelled() => raise error
        _ => return None
      }
      guard v4_number(ip_text(there.ip)) is Some(ip) else { return None }
      let socket = socket_ffi(0, 0)
      guard socket >= 0 else { return None }
      errdefer close_ffi(socket)
      let mut state = dial_ffi(socket, ip, port.to_int())
      while state == 0 {
        state = dialed_ffi(socket)
        if state == 0 {
          @async.sleep(1)
        }
      }
      let here = here_ffi(socket)
      if state < 0 || here < 0 {
        close_ffi(socket)
        return None
      }
      Some((socket, as_addr(here), there))
    },
    error=NetError::Timeout(stage),
  )
  guard connected is Some((socket, here, remote)) else { return usual() }
  let stream = @raw_fd.RawFdStream(as_fd(socket))
  Connection::over(Shared(stream, here~, remote~), stage, max_length~)
}

///|
/// Our address and port at a connection to the server, now open to more sockets.
/// `None` if there is no way to do that.
fn Connection::share_port(self : Connection) -> (UInt32, UInt16)? {
  let { ip, port, } = match self.tcp {
    Shared(_, here~, ..) => here
    Usual(tcp) => {
      guard share_port_ffi(tcp.fd()) == 0 else { return None }
      tcp.local_addr()
    }
  }
  v4_number(ip_text(ip)).map(ip => (ip, port))
}

///|
/// Tries again and again to reach the other side from our port.
priv struct Dialer {
  from : (UInt32, UInt16)
  to : (UInt32, UInt16)
  mut socket : Int32?
  /// When to try next.
  mut next : Int64
  mut pause : Int64
}

///|
fn Dialer::Dialer(from : (UInt32, UInt16), to : (UInt32, UInt16)) -> Dialer {
  let dialer = { from, to, socket: None, next: 0, pause: FIRST_PAUSE, }
  dialer.start()
  dialer
}

///|
fn Dialer::start(self : Dialer) -> Unit {
  self.next = @async.now() + self.pause
  self.pause = (self.pause * 3 / 2).min(LONGEST_PAUSE)
  let socket = socket_ffi(self.from.0, self.from.1.to_int())
  guard socket >= 0 else { return }
  if dial_ffi(socket, self.to.0, self.to.1.to_int()) == 0 {
    self.socket = Some(socket)
  } else {
    close_ffi(socket)
  }
}

///|
/// The connected socket, if there is one now. It is the caller's then.
fn Dialer::look(self : Dialer) -> Int32? {
  match self.socket {
    // A try goes on for as long as it can: while we knock, the door is open, and
    // the other side may meet us there.
    Some(socket) =>
      match dialed_ffi(socket) {
        0 => ()
        1 => {
          self.socket = None
          return Some(socket)
        }
        _ => self.close()
      }
    None => if @async.now() >= self.next { self.start() }
  }
  None
}

///|
fn Dialer::close(self : Dialer) -> Unit {
  if self.socket is Some(socket) {
    self.socket = None
    close_ffi(socket)
  }
}

///|
/// The viewer's side: reaches `to` from our port `from`, or gives up in time.
async fn dial(
  from : (UInt32, UInt16),
  to : (UInt32, UInt16),
  within : Int32,
) -> Connection? {
  let dialer = Dialer(from, to)
  defer dialer.close()
  let end = @async.now() + within.to_int64()
  while @async.now() < end {
    if dialer.look() is Some(socket) {
      return shared(socket, from)
    }
    @async.sleep(LOOK_EVERY)
  }
  None
}

///|
/// The host's side: waits at our port, and knocks from it so that the router lets
/// the viewer in.
priv struct Door {
  at : (UInt32, UInt16)
  listening : Int32?
  dialer : Dialer
}

///|
fn Door::Door(at : (UInt32, UInt16), viewer : (UInt32, UInt16)) -> Door {
  let socket = socket_ffi(at.0, at.1.to_int())
  let listening = if socket < 0 {
    None
  } else if listen_ffi(socket) == 0 {
    Some(socket)
  } else {
    close_ffi(socket)
    None
  }
  { at, listening, dialer: Dialer(at, viewer), }
}

///|
fn Door::close(self : Door) -> Unit {
  self.dialer.close()
  if self.listening is Some(socket) {
    close_ffi(socket)
  }
}

///|
/// Whoever comes next.
async fn Door::next(self : Door) -> Connection {
  for ;; {
    let socket = match self.dialer.look() {
      Some(socket) => socket
      None =>
        match self.listening {
          Some(listening) => accept_ffi(listening)
          None => -1
        }
    }
    if socket >= 0 {
      if shared(socket, self.at) is Some(connection) {
        return connection
      }
    } else {
      @async.sleep(LOOK_EVERY)
    }
  }
}

///|
/// Whether an address belongs to a network that is not the internet.
fn is_private(ip : UInt32) -> Bool {
  match (ip >> 24, (ip >> 16) & 255) {
    (10, _) | (127, _) | (169, 254) | (192, 168) => true
    (172, second) => second >= 16 && second < 32
    // Between a provider and its customers, and in some private networks.
    (100, second) => second >= 64 && second < 128
    _ => false
  }
}

///|
/// Where the server at `server` says that the other side is, seen from outside.
/// A server in the internet has no business sending us into our own network, and
/// one that is with us cannot know how we look from outside.
fn outside_address(
  packed : Bytes,
  server : @socket.IpAddr,
) -> (UInt32, UInt16)? {
  let (host, port) = unpack_address(packed)
  if port != 0 &&
    v4_number(host) is Some(ip) &&
    v4_number(ip_text(server)) is Some(server) &&
    is_private(ip) == is_private(server) {
    Some((ip, port))
  } else {
    None
  }
}
