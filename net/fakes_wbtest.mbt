///|
/// A rendezvous server and a relay on loopback. The relay also plays the host
/// behind it. Each closes only after the viewer has, so a socket the viewer
/// leaves open fails the test by timing out.
priv struct Fakes {
  rendezvous : @socket.TcpServer
  relay : @socket.TcpServer
}

///|
const PEER : String = "123456789"

///|
/// Only for tests that wait for one of these to pass, so that a slow machine
/// does not fail the others.
let quick : Timeouts = Timeouts(connect=400, reply=60, punch=15)

///|
fn signing_key(seed : Byte) -> @ed25519.PrivateKey raise {
  @ed25519.PrivateKey::from_seed(Bytes::make(32, seed))
}

///|
fn public_key_text(seed : Byte) -> String raise {
  @base64.encode(signing_key(seed).public_key().to_bytes())
}

///|
/// The host's identity as the server signs it.
fn signed_identity(server~ : Byte = 1, id~ : String = PEER) -> Bytes raise {
  let identity = @proto.encode(
    @proto.IdPk(id, signing_key(2).public_key().to_bytes(), "", 0),
  )
  signing_key(server).sign(identity) + identity
}

///|
async fn listen() -> @socket.TcpServer {
  @socket.TcpServer(Addr(@socket.IpAddr("127.0.0.1"), 0))
}

///|
/// Accepts until the test ends, and waits for the viewer to close each one.
async fn accept_all(
  group : @async.TaskGroup,
  server : @socket.TcpServer,
  stage : Stage,
  handle : async (Connection) -> Unit,
) -> Unit {
  for ;; {
    let connection = Connection(server.accept(), stage, max_length=1 << 26)
    group.spawn_bg(() => {
      defer connection.close()
      handle(connection)
      try {
        while connection.receive() is Some(_) {

        }
      } catch {
        // The viewer had closed before our answer came. The system reports that
        // as a reset, and it is as good as any other way to close.
        NetError::Closed(_) => ()
        error => raise error
      }
    })
  }
}

///|
async fn with_fakes(
  rendezvous : async (Fakes, Connection) -> Unit,
  relay : async (Fakes, Connection) -> Unit,
  viewer : async (String) -> Unit,
) -> Unit {
  let fakes = { rendezvous: listen(), relay: listen(), }
  defer fakes.rendezvous.close()
  defer fakes.relay.close()
  @async.with_timeout(3000, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        accept_all(group, fakes.rendezvous, Rendezvous, c => {
          rendezvous(fakes, c)
        })
      })
      group.spawn_bg(no_wait=true, () => {
        accept_all(group, fakes.relay, Relay, c => relay(fakes, c))
      })
      viewer("127.0.0.1:\{fakes.rendezvous.local_addr().port}")
    })
  })
}

///|
fn Fakes::relay_name(self : Fakes) -> String {
  "127.0.0.1:\{self.relay.local_addr().port}"
}

///|
async fn next(connection : Connection) -> @proto.RendezvousMessage_Union {
  guard connection.receive() is Some(bytes) else { fail("closed") }
  (@proto.decode(bytes) : @proto.RendezvousMessage).union
}

///|
async fn answer(
  connection : Connection,
  union : @proto.RendezvousMessage_Union,
) -> Unit {
  connection.send_rendezvous(1000, union)
}

///|
/// What the server passes on once the host has gone to the relay.
fn relay_response(
  fakes : Fakes,
  signed_id~ : Bytes,
) -> @proto.RendezvousMessage_Union {
  let response = @proto.RelayResponse::default()
  response.uuid = "the-uuid"
  response.relay_server = fakes.relay_name()
  response.union = Pk(signed_id)
  RelayResponse(response)
}

///|
/// The usual server: the host goes to the relay.
async fn relaying(fakes : Fakes, connection : Connection) -> Unit {
  guard next(connection) is PunchHoleRequest(_) else { fail("no request") }
  answer(connection, relay_response(fakes, signed_id=signed_identity()))
}

///|
/// The host behind the relay: proves who it is, then echoes.
async fn echoing(_ : Fakes, connection : Connection) -> Unit {
  guard next(connection) is RequestRelay(_) else { fail("no request") }
  become_host(connection)
  while connection.receive() is Some(message) {
    connection.send(message)
  }
}

///|
async fn become_host(
  connection : Connection,
  id~ : String = PEER,
  key~ : Byte = 2,
) -> Unit {
  let (host, first) = @handshake.Host::start(
    id~,
    signing_seed=signing_key(key).seed(),
  )
  connection.send(first)
  guard connection.receive() is Some(reply) else { return }
  connection.channel.secure(host.finish(reply))
}

///|
#warnings("-unused_async")
async fn silent(_ : Fakes, _ : Connection) -> Unit {

}

///|
#warnings("-unused_async")
async fn unused(_ : Fakes, _ : Connection) -> Unit {
  fail("the viewer should not have come here")
}

///|
/// Why connecting fails.
async fn failure(
  server : String,
  token~ : String = "",
  timeouts~ : Timeouts = Timeouts(),
) -> NetError {
  let connection = connect(
    server~,
    server_key=public_key_text(1),
    peer_id=PEER,
    token~,
    timeouts~,
  ) catch {
    error if @async.is_being_cancelled() => raise error
    error =>
      match error {
        NetError::BadAddress(a) => return BadAddress(a)
        NetError::BadServerKey => return BadServerKey
        NetError::IdNotFound => return IdNotFound
        NetError::Offline => return Offline
        NetError::KeyMismatch => return KeyMismatch
        NetError::LicenceOveruse => return LicenceOveruse
        NetError::Refused(why) => return Refused(why)
        NetError::Timeout(stage) => return Timeout(stage)
        NetError::Closed(stage) => return Closed(stage)
        NetError::Failed(stage, _) => return Failed(stage, "")
        NetError::NotEncrypted => return NotEncrypted
        NetError::Unverified(why) => return Unverified(why)
        NetError::Protocol(stage, why) => return Protocol(stage, why)
        error => raise error
      }
  }
  connection.close()
  fail("connected")
}
