///|
/// Who this machine is to a rendezvous server and to viewers. Keep it: the
/// server gives the ID to nobody else while `uuid` and `seed` stay the same.
pub(all) struct Identity {
  /// What people type to reach this machine.
  id : String
  /// Any random bytes. The server tells machines apart by them.
  uuid : Bytes
  /// 32 random bytes, from which the signing key is made. Whoever has them can
  /// pose as this machine.
  seed : Bytes
}

///|
/// A new identity with a random ID of nine digits, like those of RustDesk.
pub fn Identity::random() -> Identity raise NetError {
  let random = @handshake.system_random(8 + 16 + 32) catch {
    error => raise Unverified(error)
  }
  let mut n = 0UL
  for byte in random[:8] {
    n = (n << 8) | byte.to_int().to_uint64()
  }
  {
    id: (n % 900_000_000UL + 100_000_000UL).to_string(),
    uuid: random[8:24].to_owned(),
    seed: random[24:].to_owned(),
  }
}

///|
/// How it goes with the server.
#derive(Debug, Eq)
pub(all) enum Registration {
  /// Viewers can find this machine.
  Online
  /// The server does not answer, or cannot be reached. `serve` keeps trying.
  Offline
  /// The server answers, but does not take this machine: why, in its own terms.
  /// `serve` keeps trying, for this can change at the server.
  Refused(String)
}

///|
/// Between two signs of life when all is well. Servers forget a machine after
/// 30 seconds.
const REGISTER_EVERY : Int64 = 15_000

///|
/// Until an unanswered one is sent again.
const REGISTER_RETRY : Int64 = 3_000

///|
/// Unanswered ones until the machine counts as offline, and until the name of
/// the server is looked up again.
const MISSES_OFFLINE : Int32 = 2

///|
const MISSES_REOPEN : Int32 = 4

///|
/// Viewers on their way to us at once. Anyone who knows the ID can ask.
const MAX_ARRIVING : Int32 = 16

///|
/// RustDesk's servers and viewers may repeat a request.
const REPEATED_WITHIN : Int64 = 100

///|
/// What `serve` keeps while it runs.
priv struct Server {
  address : (String, UInt16)
  licence_key : String
  identity : Identity
  public_key : Bytes
  timeouts : Timeouts
  on_status : (Registration) -> Unit
  handle : async (Connection, String) -> Unit
  mut status : Registration?
  mut arriving : Int32
  /// The last viewer we were told of, and when.
  mut last : (String, Int64)
  /// The relays this server named lately. We go to no others.
  relays : Map[String, Int64]
}

///|
/// Makes this machine reachable under `identity.id` until the task is
/// cancelled, and calls `handle` for each viewer that arrives, with the IP
/// address it has in our network or else the one the server gives for it. The
/// connection is encrypted and has shown the viewer who we are; the viewer still
/// has to log in. It is closed when `handle` returns.
///
/// A viewer comes directly if it can, for which a port is open for some seconds,
/// and otherwise through a relay. A viewer that does not encrypt is turned away.
///
/// Raises `BadAddress`, `BadServerKey` or `IdTaken`; choose another ID then.
/// Everything else is tried again.
pub async fn serve(
  server~ : String,
  server_key~ : String,
  identity~ : Identity,
  on_status~ : (Registration) -> Unit = _ => (),
  timeouts~ : Timeouts = Timeouts(),
  handle : async (Connection, String) -> Unit,
) -> Unit {
  decode_key(server_key) |> ignore
  let signer = @ed25519.PrivateKey::from_seed(identity.seed) catch {
    _ => raise Unverified(BadKey)
  }
  let server = {
    address: parse_address(server, RENDEZVOUS_PORT),
    licence_key: server_key,
    identity,
    public_key: signer.public_key().to_bytes(),
    timeouts,
    on_status,
    handle,
    status: None,
    arriving: 0,
    last: ("", 0),
    relays: Map([]),
  }
  @async.with_task_group(group => {
    for ;; {
      server.stay_registered(group) catch {
        // What breaks when all is over is no failure.
        _ if @async.is_being_cancelled() => return
        NetError::IdTaken => raise IdTaken
        // No network, or no such name. Both can pass.
        _ => server.set_status(Offline)
      }
      @async.sleep(timeouts.punch)
    }
  })
}

///|
fn Server::set_status(self : Server, status : Registration) -> Unit {
  if self.status != Some(status) {
    self.status = Some(status)
    (self.on_status)(status)
  }
}

///|
/// Registers over one socket. Returns when the server has not answered for so
/// long that it may have moved.
async fn Server::stay_registered(
  self : Server,
  group : @async.TaskGroup,
) -> Unit {
  let (host, port) = self.address
  let address = @async.with_timeout(self.timeouts.connect, () => {
    @socket.Addr::resolve(host, port~)
  })
  // Takes packets from the server's address only.
  let udp = @socket.UdpClient(address)
  defer udp.close()
  // The server has our key.
  let mut known = false
  let mut misses = 0
  let mut waiting = false
  let mut due = @async.now()
  for ;; {
    let left = due - @async.now()
    if left <= 0 {
      if waiting {
        misses += 1
        if misses >= MISSES_OFFLINE {
          self.set_status(Offline)
        }
        if misses >= MISSES_REOPEN {
          return
        }
      }
      let message : @proto.RendezvousMessage_Union = if known {
        RegisterPeer(@proto.RegisterPeer(self.identity.id, 0))
      } else {
        self.key_message()
      }
      udp.send(@proto.encode(@proto.RendezvousMessage(union=message)))
      waiting = true
      due = @async.now() + REGISTER_RETRY.min(self.timeouts.reply.to_int64())
      continue
    }
    // Also after a sleep of the machine, or a clock set back, not too long.
    let left = left.min(REGISTER_EVERY).to_int()
    guard @async.with_timeout_opt(left, () => udp.recv()) is Some(packet) else {
      continue
    }
    let message : @proto.RendezvousMessage = @proto.decode(packet) catch {
      _ => continue
    }
    match message.union {
      RegisterPkResponse(response) => {
        waiting = false
        misses = 0
        due = @async.now() + REGISTER_EVERY
        match response.result {
          OK => {
            known = true
            // The server looks for us from the next one on.
            due = @async.now()
          }
          UUID_MISMATCH | ID_EXISTS => raise IdTaken
          TOO_FREQUENT => self.set_status(Refused("too frequent"))
          INVALID_ID_FORMAT => self.set_status(Refused("invalid ID"))
          NOT_SUPPORT => self.set_status(Refused("not supported"))
          SERVER_ERROR => self.set_status(Refused("server error"))
          NOT_DEPLOYED => self.set_status(Refused("not deployed"))
          Unknown(code) => self.set_status(Refused("unknown result \{code.0}"))
        }
      }
      RegisterPeerResponse(response) => {
        waiting = false
        misses = 0
        if response.request_pk {
          known = false
          due = @async.now()
        } else {
          due = @async.now() + REGISTER_EVERY
          self.set_status(Online)
        }
      }
      // Both sides are behind the same router.
      FetchLocalAddr(request) =>
        self.invite(group, request.socket_addr, request.relay_server, Nearby)
      PunchHole(request) =>
        self.invite(
          group,
          request.socket_addr,
          request.relay_server,
          // A symmetric router gives the viewer another port for us than the one
          // the server has seen. A server says so, too, if it wants the relay.
          if request.force_relay || request.nat_type is SYMMETRIC {
            Relayed
          } else {
            Through
          },
        )
      RequestRelay(request) => self.follow(group, request)
      _ => ()
    }
  }
}

///|
fn Server::key_message(self : Server) -> @proto.RendezvousMessage_Union {
  let message = @proto.RegisterPk::default()
  message.id = self.identity.id
  message.uuid = self.identity.uuid
  message.pk = self.public_key
  RegisterPk(message)
}

///|
/// How a viewer could come.
priv enum Way {
  /// It is in the same network.
  Nearby
  /// Through its router and ours.
  Through
  Relayed
}

///|
/// A viewer wants to come. We say where we are if it can come directly;
/// otherwise we choose the relay ID and go ahead.
fn Server::invite(
  self : Server,
  group : @async.TaskGroup,
  viewer : Bytes,
  relay : String,
  way : Way,
) -> Unit raise {
  guard !self.is_repeated(viewer) else { return }
  let relay = self.relay_name(relay)
  let now = @async.now()
  self.relays.retain((_, since) => now - since < 600_000)
  if self.relays.length() < 32 {
    self.relays[relay_key(relay)] = now
  }
  let uuid = new_uuid()
  let answer = @proto.RelayResponse::default()
  answer.socket_addr = viewer
  answer.version = VERSION
  answer.uuid = uuid
  answer.relay_server = relay
  // The server puts our key in its place.
  answer.union = Id(self.identity.id)
  let from = unpack_address(viewer).0
  let through_relay = () => {
    self.meet(answer, Some((relay, uuid))).map(connection => (connection, from))
  }
  self.arrive(group, () => {
    match way {
      Nearby => {
        let home = self.open_home() catch {
          error if @async.is_being_cancelled() => raise error
          _ => return through_relay()
        }
        defer home.close()
        self.welcome(home, viewer, relay)
      }
      Through => {
        let server = self.open_server()
        // It keeps our port open in the router.
        defer server.close()
        guard outside_address(viewer, server.tcp.remote_addr().ip) is Some(from) &&
          server.share_port() is Some(at) else {
          server.close()
          return through_relay()
        }
        self.let_through(server, at, from, viewer, relay)
      }
      Relayed => through_relay()
    }
  })
}

///|
/// A viewer chose the relay ID, after it had an offer to connect directly.
fn Server::follow(
  self : Server,
  group : @async.TaskGroup,
  request : @proto.RequestRelay,
) -> Unit {
  guard !self.is_repeated(request.socket_addr) else { return }
  let relay = self.relay_name(request.relay_server)
  let answer = @proto.RelayResponse::default()
  answer.socket_addr = request.socket_addr
  answer.version = VERSION
  let target = if !is_relay_uuid(request.uuid) ||
    !(self.relays.contains(relay_key(relay)) ||
    relay_key(relay) == relay_key(self.relay_name(""))) {
    // Not something RustDesk sends, and nobody to tell.
    return
  } else if !request.secure {
    answer.refuse_reason = "This machine only takes encrypted connections. Check the key of the server."
    None
  } else {
    Some((relay, request.uuid))
  }
  let from = unpack_address(request.socket_addr).0
  self.arrive(group, () => {
    self.meet(answer, target).map(connection => (connection, from))
  })
}

///|
/// Whether to leave out a request, because it came just now or makes no sense.
fn Server::is_repeated(self : Server, viewer : Bytes) -> Bool {
  let (host, port) = unpack_address(viewer)
  guard host != "" else { return true }
  let viewer = "\{host} \{port}"
  let now = @async.now()
  let repeated = self.last.0 == viewer && now - self.last.1 < REPEATED_WITHIN
  self.last = (viewer, now)
  repeated
}

///|
fn Server::relay_name(self : Server, name : String) -> String {
  default_relay(self.address, name)
}

///|
/// The same for two spellings of one relay.
fn relay_key(name : String) -> String {
  let (host, port) = parse_address(name, RELAY_PORT) catch { _ => return name }
  "\{host} \{port}"
}

///|
/// Handles the viewer that `meet` gives, with the IP address it comes from.
/// Failures are the viewer's to report: it sees that nobody comes.
fn Server::arrive(
  self : Server,
  group : @async.TaskGroup,
  meet : async () -> (Connection, String)?,
) -> Unit {
  guard self.arriving < MAX_ARRIVING else { return }
  self.arriving += 1
  group.spawn_bg(allow_failure=true, no_wait=true, () => {
    let mut arriving = true
    let arrived = () => {
      if arriving {
        arriving = false
        self.arriving -= 1
      }
    }
    defer arrived()
    guard meet() is Some((connection, address)) else { return }
    defer connection.close()
    arrived()
    (self.handle)(connection, address)
  })
}

///|
/// A port in the network that leads to the server, for one viewer.
async fn Server::open_home(self : Server) -> @socket.TcpServer {
  // Tells which of our addresses that is, and sends nothing.
  let (host, port) = self.address
  let udp = @socket.UdpClient(@socket.Addr::resolve(host, port~))
  let ip = udp.local_addr().ip
  udp.close()
  guard v4_number(ip_text(ip)) is Some(number) &&
    is_nearby(number, Interface::all()) else {
    raise Failed(Peer, "\{ip} is not in a local network")
  }
  @socket.TcpServer(@socket.Addr(ip, 0))
}

///|
/// Tells the viewer through the server where `home` is, and waits for it there.
/// If it does not come, it asks for the relay by itself.
async fn Server::welcome(
  self : Server,
  home : @socket.TcpServer,
  viewer : Bytes,
  relay : String,
) -> (Connection, String)? {
  let server = self.open_server()
  // Left open until the viewer is there, as in `meet`.
  defer server.close()
  let { ip, port, } = home.local_addr()
  let answer = @proto.LocalAddr::default()
  answer.id = self.identity.id
  answer.socket_addr = viewer
  answer.local_addr = pack_address(
    v4_number(ip_text(ip)).unwrap_or(0),
    port,
    @async.now().to_uint(),
  )
  answer.relay_server = relay
  answer.version = VERSION
  server.send_rendezvous(self.timeouts.connect, LocalAddr(answer))
  self.first_viewer(() => {
    let connection = Connection(
      home.accept(),
      Peer,
      max_length=MAX_BEFORE_LOGIN,
    )
    connection.direct = true
    connection
  })
}

///|
/// Lets the viewer at the address `from` in through our router, at the port `at`
/// that our connection to the server uses.
async fn Server::let_through(
  self : Server,
  server : Connection,
  at : (UInt32, UInt16),
  from : (UInt32, UInt16),
  viewer : Bytes,
  relay : String,
) -> (Connection, String)? {
  // Opens the router first: the viewer comes as soon as it hears from us.
  let door = Door(at, from)
  defer door.close()
  let answer = @proto.PunchHoleSent::default()
  answer.id = self.identity.id
  answer.socket_addr = viewer
  answer.relay_server = relay
  answer.nat_type = UNKNOWN_NAT
  answer.version = VERSION
  server.send_rendezvous(self.timeouts.connect, PunchHoleSent(answer))
  self.first_viewer(() => door.next())
}

///|
async fn Server::open_server(self : Server) -> Connection {
  open_shareable(
    self.address,
    Rendezvous,
    self.timeouts.connect,
    max_length=MAX_RENDEZVOUS_LENGTH,
  )
}

///|
/// The first of those who come that goes through our handshake, with its IP
/// address, or `None` if nobody does in time.
async fn Server::first_viewer(
  self : Server,
  next : async () -> Connection,
) -> (Connection, String)? {
  let timeouts = self.timeouts
  @async.with_timeout_opt(timeouts.connect, () => {
    for ;; {
      let connection = next()
      let from = ip_text(connection.tcp.remote_addr().ip)
      let mut proven = false
      defer (if !proven { connection.close() })
      connection.prove(self.identity, {
        ..timeouts,
        reply: timeouts.reply.min(LOCAL_REPLY),
      }) catch {
        error if @async.is_being_cancelled() => raise error
        // Somebody else. The viewer can still come.
        _ => continue
      }
      proven = true
      return (connection, from)
    }
  })
}

///|
async fn Server::meet(
  self : Server,
  answer : @proto.RelayResponse,
  target : (String, String)?,
) -> Connection? {
  let timeouts = self.timeouts
  let server = self.open_server()
  // Left open until the viewer is there: closing it with something of the
  // server unread could discard our answer.
  defer server.close()
  server.send_rendezvous(timeouts.connect, RelayResponse(answer))
  guard target is Some((relay, uuid)) else {
    // The server closes when it has read it, or else we do.
    @async.with_timeout_opt(timeouts.punch, () => {
      while server.receive() is Some(_) {

      }
    })
    |> ignore
    return None
  }
  let connection = open(
    parse_address(relay, RELAY_PORT),
    Relay,
    timeouts.connect,
    max_length=MAX_BEFORE_LOGIN,
  )
  errdefer connection.close()
  let request = @proto.RequestRelay::default()
  request.licence_key = self.licence_key
  request.uuid = uuid
  connection.send_rendezvous(timeouts.connect, RequestRelay(request))
  connection.prove(self.identity, timeouts)
  Some(connection)
}

///|
/// Shows the viewer who we are and agrees on a key with it.
async fn Connection::prove(
  self : Connection,
  identity : Identity,
  timeouts : Timeouts,
) -> Unit {
  let (host, first) = @handshake.Host::start(
    id=identity.id,
    signing_seed=identity.seed,
  ) catch {
    error => raise Unverified(error)
  }
  self.send_within(timeouts.connect, first)
  let reply = self.expect(timeouts.reply)
  self.stage = Peer
  let cipher = host.finish(reply) catch {
    PlaintextRequested => raise NotEncrypted
    Malformed => raise Protocol(Peer, "the message does not parse")
    error => raise Unverified(error)
  }
  self.channel.secure(cipher)
}

///|
/// An IPv4 address, such as 0x7F000001, as rendezvous servers write it.
fn pack_address(ip : UInt32, port : UInt16, time : UInt32) -> Bytes {
  // The first part of the address comes first, in the lowest byte.
  let ip = (ip >> 24) |
    ((ip >> 8) & 0xFF00) |
    ((ip << 8) & 0xFF0000) |
    (ip << 24)
  let time = time.to_uint64()
  let sum = ip.to_uint64() + time
  let low = (sum << 49) |
    (time << 17) |
    (port.to_uint().to_uint64() + (time & 0xFFFF))
  let high = sum >> 15
  let bytes = Bytes::makei(16, i => {
    let word = if i < 8 { low } else { high }
    (word >> (8 * (i % 8))).to_byte()
  })
  let mut length = 16
  while length > 0 && bytes[length - 1] == 0 {
    length -= 1
  }
  bytes[:length].to_owned()
}

///|
/// An address as rendezvous servers write it, mixed with the time. Gives an
/// empty name for nonsense.
fn unpack_address(bytes : Bytes) -> (String, UInt16) {
  if bytes.length() == 18 {
    let ip = @socket.IpAddr::v6(bytes[:16].to_owned())
    let port = bytes[16].to_int() | (bytes[17].to_int() << 8)
    // It writes brackets around it.
    let ip = ip.to_string().trim(char_set="[]").to_owned()
    return (ip, port.to_uint16())
  }
  guard bytes.length() is (1..<=16) else { return ("", 0) }
  let byte = (i : Int32) => {
    if i < bytes.length() {
      bytes[i].to_int().to_uint64()
    } else {
      0
    }
  }
  let mut low = 0UL
  let mut high = 0UL
  for i in 0..<8 {
    low = low | (byte(i) << (8 * i))
    high = high | (byte(i + 8) << (8 * i))
  }
  let time = (low >> 17).to_uint()
  let ip = ((low >> 49) | (high << 15)).to_uint() - time
  let port = low.to_uint() - (time & 0xFFFF)
  let part = (i : Int32) => (ip >> (8 * i)) & 0xFF
  (
    "\{part(0)}.\{part(1)}.\{part(2)}.\{part(3)}",
    (port & 0xFFFF).reinterpret_as_int().to_uint16(),
  )
}
