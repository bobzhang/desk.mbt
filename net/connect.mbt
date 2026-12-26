///|
const RENDEZVOUS_PORT : UInt16 = 21116

///|
const RELAY_PORT : UInt16 = 21117

///|
/// Where RustDesk listens for connections by address.
pub const DIRECT_PORT : UInt16 = 21118

///|
/// The longest message accepted from a peer that has not logged us in yet.
pub const MAX_BEFORE_LOGIN : Int32 = 1 << 20

///|
/// Enough for anything a rendezvous server sends to a viewer.
const MAX_RENDEZVOUS_LENGTH : Int32 = 1 << 17

///|
/// The RustDesk version whose rendezvous protocol this follows.
const VERSION : String = "1.5.5"

///|
const ATTEMPTS : Int32 = 3

///|
/// How long a peer in the same network may take, in milliseconds. After that it
/// is the relay's turn, so a wrong address costs no more than this.
const LOCAL_CONNECT : Int32 = 1_000

///|
const LOCAL_REPLY : Int32 = 3_000

///|
/// How long to try to get through routers, in milliseconds: six times as long as
/// the peer took to answer, as RustDesk does it, but within these bounds.
const LEAST_THROUGH : Int64 = 1_000

///|
const MOST_THROUGH : Int64 = 3_000

///|
/// How long to wait, in milliseconds. The defaults are RustDesk's.
pub(all) struct Timeouts {
  /// For a TCP connection to open, and for a message to go out.
  connect : Int32
  /// For a message that must come.
  reply : Int32
  /// For the peer's answer through the server, times the number of the attempt.
  punch : Int32
}

///|
pub fn Timeouts::Timeouts(
  connect~ : Int32 = 18_000,
  reply~ : Int32 = 18_000,
  punch~ : Int32 = 3_000,
) -> Timeouts {
  { connect, reply, punch, }
}

///|
/// What one attempt to reach a peer needs throughout.
priv struct Request {
  server : (String, UInt16)
  /// As configured. The server and the relay compare it with their own.
  licence_key : String
  /// The same key, decoded.
  server_key : Bytes
  peer_id : String
  token : String
  conn_type : @proto.ConnType
  timeouts : Timeouts
}

///|
/// What the server says about the way to a peer.
priv struct Route {
  /// The peer's identity, signed by the server.
  signed_id : Bytes
  /// As the server wrote it, because the peer compares it with what it offered.
  relay : String
  /// Joins both sides at the relay. `None` if the peer did not ask for a relay
  /// itself, in which case we must.
  uuid : String?
  direct : Result[Direct, Detour]
}

///|
/// How to reach the peer without the relay.
priv enum Direct {
  /// Where it waits for us in the network that both of us are in.
  Nearby((String, UInt16))
  /// From our port to its port, both as the routers have them, for some
  /// milliseconds.
  Through(from~ : (UInt32, UInt16), to~ : (UInt32, UInt16), within~ : Int32)
}

///|
/// Connects to `peer_id`, encrypted, and checked to be that peer: directly, in
/// the network that both are in or through their routers, and if that does not
/// work, through the relay. `server` is a host with an optional port,
/// and `server_key` its public key in base64. The caller closes the connection.
///
/// With `identity`, from an earlier connection, only the same machine will do:
/// the server could name another one for this ID by now.
///
/// Raises `NetError`, or the runtime's signal when cancelled; no socket stays
/// open in either case.
pub async fn connect(
  server~ : String,
  server_key~ : String,
  peer_id~ : String,
  token~ : String = "",
  conn_type~ : @proto.ConnType = DEFAULT_CONN,
  identity? : Bytes,
  timeouts~ : Timeouts = Timeouts(),
) -> Connection {
  let request = {
    server: parse_address(server, RENDEZVOUS_PORT),
    licence_key: server_key,
    server_key: decode_key(server_key),
    peer_id,
    token,
    conn_type,
    timeouts,
  }
  // It keeps our port open in the router until we are through.
  let rendezvous = request.open_rendezvous()
  defer rendezvous.close()
  let route = request.find_peer(rendezvous)
  // Checked before going to the relay, since we would not go on without it.
  guard route.signed_id.length() > 0 else { raise NotEncrypted }
  let peer_key = @handshake.verify_peer(
    route.signed_id,
    server_key=request.server_key,
    peer_id~,
  ) catch {
    error => raise Unverified(error)
  }
  guard identity is None || identity == Some(peer_key) else {
    raise OtherIdentity
  }
  let detour = match route.direct {
    Ok(way) =>
      match request.go_directly(way, peer_key) {
        Ok(connection) => return connection
        Err(detour) => detour
      }
    Err(detour) => detour
  }
  rendezvous.close()
  let uuid = match route.uuid {
    Some(uuid) => uuid
    None => request.request_relay(route.relay)
  }
  let connection = request.join_relay(route.relay, uuid)
  errdefer connection.close()
  connection.secure(peer_id~, peer_key~, timeouts)
  connection.identity = Some(peer_key)
  connection.detour = Some(detour)
  connection
}

///|
/// The peer without the relay, or why it cannot be reached like that. It can be
/// another machine, which has the same address in another network.
async fn Request::go_directly(
  self : Request,
  way : Direct,
  peer_key : Bytes,
) -> Result[Connection, Detour] {
  let connection = try {
    match way {
      Nearby(address) =>
        open(
          address,
          Peer,
          self.timeouts.connect.min(LOCAL_CONNECT),
          max_length=MAX_BEFORE_LOGIN,
        )
      Through(from~, to~, within~) => {
        guard dial(from, to, within) is Some(connection) else {
          return Err(NotLetThrough)
        }
        connection
      }
    }
  } catch {
    error if @async.is_being_cancelled() => raise error
    NetError::Timeout(stage) => return Err(NotReachedNearby(Timeout(stage)))
    NetError::Failed(stage, why) =>
      return Err(NotReachedNearby(Failed(stage, why)))
    error => return Err(NotReachedNearby(Failed(Peer, error.to_string())))
  }
  let reply = self.timeouts.reply.min(LOCAL_REPLY)
  connection.secure(peer_id=self.peer_id, peer_key~, { ..self.timeouts, reply, }) catch {
    error => {
      connection.close()
      if @async.is_being_cancelled() {
        raise error
      }
      return Err(NotPeer(Failed(Peer, error.to_string())))
    }
  }
  connection.identity = Some(peer_key)
  connection.direct = true
  Ok(connection)
}

///|
/// Connects to a RustDesk host by address, without a server. RustDesk sends no
/// identity and does not encrypt such connections, so this raises
/// `NotEncrypted` unless `allow_unencrypted` is set: anyone in between can read
/// and change everything, the keystrokes included.
pub async fn connect_direct(
  host : String,
  port~ : UInt16 = DIRECT_PORT,
  allow_unencrypted~ : Bool = false,
  timeouts~ : Timeouts = Timeouts(),
) -> Connection {
  let address = parse_address(host, port)
  guard allow_unencrypted else { raise NotEncrypted }
  let connection = open(
    address,
    Peer,
    timeouts.connect,
    max_length=MAX_BEFORE_LOGIN,
  )
  connection.direct = true
  connection
}

///|
fn decode_key(text : String) -> Bytes raise NetError {
  let key = @base64.decode(text) catch { _ => raise BadServerKey }
  guard key.length() == 32 else { raise BadServerKey }
  key
}

///|
/// Opens a connection to the rendezvous server. RustDesk's viewer encrypts it
/// only when it has a token to protect; servers from before the exchange send
/// nothing first, so waiting for one without need would only cost time.
async fn Request::open_rendezvous(self : Request) -> Connection {
  let connection = open_shareable(
    self.server,
    Rendezvous,
    self.timeouts.connect,
    max_length=MAX_RENDEZVOUS_LENGTH,
  )
  errdefer connection.close()
  if self.token != "" {
    let message = connection.expect(self.timeouts.reply)
    let (reply, cipher) = @handshake.server_reply(
      message,
      server_key=self.server_key,
    ) catch {
      Malformed => raise Protocol(Rendezvous, "the message does not parse")
      Unexpected => raise NotEncrypted
      error => raise Unverified(error)
    }
    connection.send_within(self.timeouts.connect, reply)
    connection.channel.secure(cipher)
  }
  connection
}

///|
async fn Connection::send_rendezvous(
  self : Connection,
  timeout : Int32,
  union : @proto.RendezvousMessage_Union,
) -> Unit {
  self.send_within(timeout, @proto.encode(@proto.RendezvousMessage(union~)))
}

///|
/// The first message that `pick` takes, or `None` after `timeout`. Others are
/// skipped, such as a key exchange that we did not wait for.
async fn[X] Connection::pick_rendezvous(
  self : Connection,
  timeout : Int32,
  pick : (@proto.RendezvousMessage_Union) -> X? raise NetError,
) -> X? {
  @async.with_timeout_opt(timeout, () => {
    for ;; {
      guard self.receive() is Some(bytes) else { raise Closed(Rendezvous) }
      let message : @proto.RendezvousMessage = @proto.decode(bytes) catch {
        _ => raise Protocol(Rendezvous, "the message does not parse")
      }
      if pick(message.union) is Some(picked) {
        return picked
      }
    }
  })
}

///|
/// Asks the server for the peer, over this connection to it. We do not know how
/// our router treats ports, so the peer tries to let us in.
async fn Request::find_peer(self : Request, connection : Connection) -> Route {
  let request = @proto.PunchHoleRequest::default()
  request.id = self.peer_id
  request.nat_type = UNKNOWN_NAT
  request.licence_key = self.licence_key
  request.conn_type = self.conn_type
  request.token = self.token
  request.version = VERSION
  let started = @async.now()
  for attempt in 1..<=ATTEMPTS {
    connection.send_rendezvous(self.timeouts.connect, PunchHoleRequest(request))
    let route = connection.pick_rendezvous(self.timeouts.punch * attempt, union => {
      match union {
        PunchHoleResponse(response) =>
          Some(self.punched(response, connection, @async.now() - started))
        RelayResponse(response) => Some(self.relayed(response))
        _ => None
      }
    })
    if route is Some(route) {
      return route
    }
  }
  raise Timeout(Rendezvous)
}

///|
/// The peer offers a direct connection, or the server refuses. An address is
/// what tells them apart: without one, the failure counts even if it is zero.
fn check_refusal(response : @proto.PunchHoleResponse) -> Unit raise NetError {
  if response.socket_addr.length() == 0 {
    guard response.other_failure == "" else {
      raise Refused(response.other_failure)
    }
    match response.failure {
      ID_NOT_EXIST => raise IdNotFound
      OFFLINE => raise Offline
      LICENSE_MISMATCH => raise KeyMismatch
      LICENSE_OVERUSE => raise LicenceOveruse
      Unknown(code) => raise Refused("unknown failure \{code.0}")
    }
  }
}

///|
/// The peer says where it is, unless the server refuses.
fn Request::punched(
  self : Request,
  response : @proto.PunchHoleResponse,
  connection : Connection,
  took : Int64,
) -> Route raise NetError {
  check_refusal(response)
  {
    signed_id: response.pk,
    relay: self.relay_address(response.relay_server),
    uuid: None,
    direct: match response.union {
      IsLocal(true) =>
        match local_address(response.socket_addr) {
          Some(address) => Ok(Nearby(address))
          None => Err(OtherNetwork)
        }
      // Its router gives it another port for us than for the server.
      NatType(SYMMETRIC) => Err(PeerRouter)
      _ =>
        if outside_address(
            response.socket_addr,
            connection.tcp.remote_addr().ip,
          )
          is Some(to) &&
          connection.share_port() is Some(from) {
          let within = (took * 6).max(LEAST_THROUGH).min(MOST_THROUGH).to_int()
          Ok(Through(from~, to~, within=within.min(self.timeouts.connect)))
        } else {
          Err(NoWay)
        }
    },
  }
}

///|
/// The peer is on its way to the relay.
fn Request::relayed(
  self : Request,
  response : @proto.RelayResponse,
) -> Route raise NetError {
  guard response.refuse_reason == "" else {
    raise Refused(response.refuse_reason)
  }
  guard is_relay_uuid(response.uuid) else {
    raise Protocol(Rendezvous, "the relay ID is not valid")
  }
  {
    signed_id: if response.union is Pk(pk) {
      pk
    } else {
      b""
    },
    relay: self.relay_address(response.relay_server),
    uuid: Some(response.uuid),
    direct: Err(PeerWent),
  }
}

///|
/// Where the server says that a peer in our network is. Only an address that can
/// be in one: a server has no business sending us elsewhere.
fn local_address(packed : Bytes) -> (String, UInt16)? {
  let (host, port) = unpack_address(packed)
  if port != 0 && v4_number(host) is Some(ip) && is_nearby(ip, Interface::all()) {
    Some((host, port))
  } else {
    None
  }
}

///|
fn Request::relay_address(self : Request, name : String) -> String {
  default_relay(self.server, name)
}

///|
/// Without a name, the relay is next to the server, as both sides assume.
fn default_relay(server : (String, UInt16), name : String) -> String {
  guard name == "" else { return name }
  let (host, port) = server
  if host.contains(":") {
    "[\{host}]:\{port + 1}"
  } else {
    "\{host}:\{port + 1}"
  }
}

///|
/// RustDesk's rule for the ID that joins both sides at the relay.
fn is_relay_uuid(uuid : String) -> Bool {
  uuid.length() is (1..<=128) &&
  uuid.iter().all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '-' | '_'))
}

///|
/// Asks the peer to come to the relay, and gives the ID to use there. Each
/// attempt opens a new connection, because the server tells viewers apart by
/// their address.
async fn Request::request_relay(self : Request, relay : String) -> String {
  for _ in 0..<ATTEMPTS {
    let connection = self.open_rendezvous()
    defer connection.close()
    let uuid = new_uuid()
    let request = @proto.RequestRelay::default()
    request.id = self.peer_id
    request.token = self.token
    request.uuid = uuid
    request.relay_server = relay
    // The peer sends its identity only when asked to.
    request.secure = true
    connection.send_rendezvous(self.timeouts.connect, RequestRelay(request))
    let accepted = connection.pick_rendezvous(self.timeouts.reply, union => {
      match union {
        RelayResponse(response) => {
          guard response.refuse_reason == "" else {
            raise Refused(response.refuse_reason)
          }
          Some(())
        }
        PunchHoleResponse(response) => {
          check_refusal(response)
          None
        }
        _ => None
      }
    })
    if accepted is Some(_) {
      return uuid
    }
  }
  raise Timeout(Rendezvous)
}

///|
/// Tells the relay which peer to join us with. It sends no answer: the next
/// message comes from the peer.
async fn Request::join_relay(
  self : Request,
  relay : String,
  uuid : String,
) -> Connection {
  let connection = open(
    parse_address(relay, RELAY_PORT),
    Relay,
    self.timeouts.connect,
    max_length=MAX_BEFORE_LOGIN,
  )
  errdefer connection.close()
  let request = @proto.RequestRelay::default()
  request.licence_key = self.licence_key
  request.id = self.peer_id
  request.uuid = uuid
  request.conn_type = self.conn_type
  connection.send_rendezvous(self.timeouts.connect, RequestRelay(request))
  connection
}

///|
/// Checks the peer's identity and agrees on a key with it.
async fn Connection::secure(
  self : Connection,
  peer_id~ : String,
  peer_key~ : Bytes,
  timeouts : Timeouts,
) -> Unit {
  let message = self.expect(timeouts.reply)
  self.stage = Peer
  let (reply, cipher) = @handshake.viewer_reply(message, peer_id~, peer_key~) catch {
    Malformed => raise Protocol(Peer, "the message does not parse")
    // A host without a key pair goes straight to the login.
    Unexpected => raise NotEncrypted
    error => raise Unverified(error)
  }
  self.send_within(timeouts.connect, reply)
  self.channel.secure(cipher)
}

///|
/// A random UUID, version 4.
fn new_uuid() -> String raise NetError {
  let random = @handshake.system_random(16) catch {
    error => raise Unverified(error)
  }
  let bytes = Bytes::makei(16, i => {
    match i {
      6 => (random[i] & b'\x0f') | b'\x40'
      8 => (random[i] & b'\x3f') | b'\x80'
      _ => random[i]
    }
  })
  let hex = @hex.encode(bytes)
  "\{hex[:8]}-\{hex[8:12]}-\{hex[12:16]}-\{hex[16:20]}-\{hex[20:]}"
}
