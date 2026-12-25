///|
/// A rendezvous server that knows one machine, by UDP, and passes requests of
/// viewers on to it, with a relay that joins whoever names the same ID.
priv struct Hub {
  udp : @socket.UdpServer
  fakes : Fakes
  /// Where the machine registered from.
  mut machine : @socket.Addr?
  /// What the machine sent by UDP.
  heard : Array[@proto.RendezvousMessage_Union]
  /// The viewer that waits for the machine's answer.
  mut viewer : Connection?
  mut asks_for_relay : Bool
  waiting : Map[String, Connection]
}

///|
let us : Identity = {
  id: PEER,
  uuid: b"machine",
  // As in `signing_key(2)`.
  seed: Bytes::make(32, 2),
}

///|
/// 203.0.113.9:50000 as RustDesk packs it, at some time.
fn pack_address(ip : (Int32, Int32, Int32, Int32), port : Int32) -> Bytes {
  let time = 0xFEDC_BA98U
  let ip = (ip.0 | (ip.1 << 8) | (ip.2 << 16) | (ip.3 << 24)).reinterpret_as_uint()
  let sum = ip.to_uint64() + time.to_uint64()
  let low = (sum << 49) |
    (time.to_uint64() << 17) |
    (port.to_uint64() + (time & 0xFFFF).to_uint64())
  let high = sum >> 15
  let bytes = Bytes::makei(16, i => {
    let word = if i < 8 { low } else { high }
    (word >> (8 * (i % 8))).to_byte()
  })
  let mut length = 16
  while bytes[length - 1] == 0 {
    length -= 1
  }
  bytes[:length].to_owned()
}

///|
let viewer_address : Bytes = pack_address((203, 0, 113, 9), 50000)

///|
async fn Hub::tell(
  self : Hub,
  union : @proto.RendezvousMessage_Union,
  to? : @socket.Addr,
) -> Unit {
  let to = match to {
    Some(to) => to
    None => self.machine.unwrap()
  }
  self.udp.send(@proto.encode(@proto.RendezvousMessage(union~)), to)
}

///|
/// Takes what the machine registers and answers `reply` of it.
async fn Hub::hear(
  self : Hub,
  reply : (@proto.RendezvousMessage_Union) -> @proto.RendezvousMessage_Union?,
) -> Unit {
  for ;; {
    let (packet, from) = self.udp.recv()
    let message : @proto.RendezvousMessage = @proto.decode(packet)
    self.heard.push(message.union)
    self.machine = Some(from)
    if reply(message.union) is Some(answer) {
      self.tell(answer, to=from)
    }
  }
}

///|
fn usual(
  union : @proto.RendezvousMessage_Union,
) -> @proto.RendezvousMessage_Union? {
  match union {
    RegisterPk(_) => Some(key_response(OK))
    RegisterPeer(_) =>
      Some(RegisterPeerResponse(@proto.RegisterPeerResponse(false)))
    _ => None
  }
}

///|
fn key_response(
  result : @proto.RegisterPkResponse_Result,
) -> @proto.RendezvousMessage_Union {
  RegisterPkResponse(@proto.RegisterPkResponse(result, 0))
}

///|
/// A connection to the server, from a viewer or from the machine.
async fn Hub::pass_on(self : Hub, connection : Connection) -> Unit {
  while connection.receive() is Some(bytes) {
    let message : @proto.RendezvousMessage = @proto.decode(bytes)
    match message.union {
      PunchHoleRequest(_) => {
        self.viewer = Some(connection)
        if self.asks_for_relay {
          let response = @proto.PunchHoleResponse::default()
          response.socket_addr = b"address"
          response.pk = signed_identity()
          response.relay_server = self.fakes.relay_name()
          answer(connection, PunchHoleResponse(response))
        } else {
          let request = @proto.PunchHole::default()
          request.socket_addr = viewer_address
          request.relay_server = self.fakes.relay_name()
          self.tell(PunchHole(request))
        }
      }
      RequestRelay(request) => {
        self.viewer = Some(connection)
        request.socket_addr = viewer_address
        self.tell(RequestRelay(request))
      }
      RelayResponse(response) => {
        assert_eq(unpack_address(response.socket_addr), ("203.0.113.9", 50000))
        if response.uuid != "" {
          assert_true(response.union is Id(PEER))
        }
        response.union = Pk(signed_identity())
        answer(self.viewer.unwrap(), RelayResponse(response))
      }
      _ => fail("unexpected")
    }
  }
}

///|
async fn Hub::join(self : Hub, connection : Connection) -> Unit {
  guard next(connection) is RequestRelay(request) else { fail("no request") }
  assert_eq(request.licence_key, public_key_text(1))
  match self.waiting.get(request.uuid) {
    None => {
      self.waiting[request.uuid] = connection
      // The other one reads from here on.
      while !connection.closed {
        @async.sleep(5)
      }
    }
    Some(other) => {
      let copy : async (Connection, Connection) -> Unit = (from, to) => {
        while from.receive() is Some(bytes) {
          to.send(bytes)
        }
        to.close()
      }
      @async.with_task_group(group => {
        group.spawn_bg(allow_failure=true, () => copy(connection, other))
        group.spawn_bg(allow_failure=true, () => copy(other, connection))
      })
    }
  }
}

///|
/// Runs `test_` with a hub, and with our machine behind it if there is a
/// `handle`.
async fn with_hub(
  reply~ : (@proto.RendezvousMessage_Union) -> @proto.RendezvousMessage_Union? = usual,
  on_status~ : (Registration) -> Unit = _ => (),
  timeouts~ : Timeouts = Timeouts(punch=20),
  handle : async (Connection, String) -> Unit,
  test_ : async (Hub, String) -> Unit,
) -> Unit {
  // The server is asked by UDP and by TCP on the same port.
  let tcp = listen()
  let port = tcp.local_addr().port
  let hub = {
    udp: @socket.UdpServer(Addr(@socket.IpAddr("127.0.0.1"), port)),
    fakes: { rendezvous: tcp, relay: listen(), },
    machine: None,
    heard: [],
    viewer: None,
    asks_for_relay: false,
    waiting: Map([]),
  }
  defer hub.udp.close()
  defer hub.fakes.rendezvous.close()
  defer hub.fakes.relay.close()
  let server = "127.0.0.1:\{port}"
  @async.with_timeout(4000, () => {
    @async.with_task_group(group => {
      let run = (task : async () -> Unit) => group.spawn_bg(no_wait=true, task)
      run(() => hub.hear(reply))
      let connections = (
        listener : @socket.TcpServer,
        f : async (Connection) -> Unit,
      ) => {
        run(() => {
          for ;; {
            let connection = Connection(
              listener.accept(),
              Rendezvous,
              max_length=1 << 26,
            )
            run(() => {
              defer connection.close()
              f(connection)
            })
          }
        })
      }
      connections(hub.fakes.rendezvous, c => hub.pass_on(c))
      connections(hub.fakes.relay, c => hub.join(c))
      run(() => {
        serve(
          server~,
          server_key=public_key_text(1),
          identity=us,
          on_status~,
          timeouts~,
          handle,
        )
      })
      test_(hub, server)
    })
  })
}

///|
async fn until(condition : () -> Bool) -> Unit {
  while !condition() {
    @async.sleep(5)
  }
}

///|
async fn echo(connection : Connection, _ : String) -> Unit {
  while connection.receive() is Some(message) {
    connection.send(message)
  }
}

///|
async test "registers the key, then the ID" {
  let seen : Array[Registration] = []
  with_hub(on_status=status => seen.push(status), echo, async fn(hub, _) {
    until(() => !seen.is_empty())
    guard hub.heard is [RegisterPk(key), RegisterPeer(peer)] else {
      fail("heard \{@debug.to_string(hub.heard)}")
    }
    assert_eq(key.id, PEER)
    assert_eq(key.uuid, b"machine")
    assert_eq(key.pk, signing_key(2).public_key().to_bytes())
    assert_eq(peer.id, PEER)
  })
  assert_eq(seen, [Online])
}

///|
async test "a server that forgot the key gets it again" {
  let forgot = Ref(true)
  let keys = Ref(0)
  let seen : Array[Registration] = []
  with_hub(
    reply=union => {
      match union {
        RegisterPk(_) => {
          keys.val += 1
          usual(union)
        }
        RegisterPeer(_) if forgot.val => {
          forgot.val = false
          Some(RegisterPeerResponse(@proto.RegisterPeerResponse(true)))
        }
        _ => usual(union)
      }
    },
    on_status=status => seen.push(status),
    echo,
    async fn(_, _) { until(() => !seen.is_empty()) },
  )
  assert_eq(keys.val, 2)
  assert_eq(seen, [Online])
}

///|
async test "a viewer comes through the relay, whoever chose its ID" {
  for asks_for_relay in [false, true] {
    let addresses = []
    with_hub(
      async fn(connection, address) {
        addresses.push(address)
        assert_true(connection.is_encrypted())
        echo(connection, address)
      },
      async fn(hub, server) {
        hub.asks_for_relay = asks_for_relay
        until(() => hub.heard.length() >= 2)
        // Two at once, and none disturbs the other.
        let connect = () => {
          connect(server~, server_key=public_key_text(1), peer_id=PEER)
        }
        let first = connect()
        // What looks like a repeated request is dropped. On a busy machine the first
        // may arrive late, and so closer to the second.
        @async.sleep(REPEATED_WITHIN.to_int() + 400)
        let second = connect()
        assert_true(
          first.identity() == Some(signing_key(2).public_key().to_bytes()),
        )
        for connection in [second, first] {
          let message = Bytes::makei(70_000, i => (i * 7).to_byte())
          connection.send(message)
          assert_true(connection.receive() == Some(message))
          connection.close()
        }
      },
    )
    assert_eq(addresses, ["203.0.113.9", "203.0.113.9"])
  }
}

///|
async test "an ID that somebody else has" {
  let error = try {
    with_hub(
      reply=union => {
        if union is RegisterPk(_) {
          Some(key_response(UUID_MISMATCH))
        } else {
          None
        }
      },
      echo,
      async fn(_, _) { @async.sleep(2000) },
    )
    None
  } catch {
    NetError::IdTaken => Some(NetError::IdTaken)
    error => raise error
  }
  assert_eq(error, Some(IdTaken))
}

///|
async test "goes offline when the server is silent, and comes back" {
  let silent = Ref(false)
  let seen : Array[Registration] = []
  // The first answer asks for the key again, or it would be quiet for 15 s.
  let answered = Ref(0)
  with_hub(
    reply=union => {
      if silent.val {
        return None
      }
      if union is RegisterPeer(_) {
        answered.val += 1
        if answered.val == 2 {
          return Some(RegisterPeerResponse(@proto.RegisterPeerResponse(true)))
        }
      }
      usual(union)
    },
    on_status=status => seen.push(status),
    timeouts=quick,
    echo,
    async fn(hub, _) {
      until(() => seen == [Online])
      silent.val = true
      // As if the server had restarted.
      hub.tell(RegisterPeerResponse(@proto.RegisterPeerResponse(true)))
      until(() => seen == [Online, Offline])
      silent.val = false
      until(() => seen == [Online, Offline, Online])
    },
  )
}

///|
async test "says why the server does not take us" {
  let seen : Array[Registration] = []
  with_hub(
    reply=_ => Some(key_response(NOT_DEPLOYED)),
    on_status=status => seen.push(status),
    echo,
    async fn(_, _) { until(() => !seen.is_empty()) },
  )
  assert_eq(seen, [Refused("not deployed")])
}

///|
/// Nobody may send us to a relay of their own, or have us talk in the clear.
async test "goes to no other relay and turns away who does not encrypt" {
  let arrived = Ref(0)
  let refusals = []
  let handle : async (Connection, String) -> Unit = (_, _) => arrived.val += 1
  let relay_visits = Ref(0)
  let other = listen()
  defer other.close()
  with_hub(handle, async fn(hub, server) {
    until(() => hub.heard.length() >= 2)
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        other.accept().close()
        relay_visits.val += 1
      })
      let request = @proto.RequestRelay::default()
      request.socket_addr = viewer_address
      request.uuid = "some-uuid"
      request.secure = true
      request.relay_server = "127.0.0.1:\{other.local_addr().port}"
      hub.tell(RequestRelay(request))
      @async.sleep(120)
      // The relay is right, but not the ID.
      request.relay_server = ""
      request.uuid = "../x"
      hub.tell(RequestRelay(request))
      @async.sleep(120)
      // A viewer waits for this answer.
      let viewer = open(
        parse_address(server, 0),
        Rendezvous,
        1000,
        max_length=1000,
      )
      defer viewer.close()
      let punch = @proto.PunchHoleRequest::default()
      hub.asks_for_relay = true
      viewer.send_rendezvous(1000, PunchHoleRequest(punch))
      next(viewer) |> ignore
      request.uuid = "some-uuid"
      request.secure = false
      hub.tell(RequestRelay(request))
      guard next(viewer) is RelayResponse(response) else { fail("") }
      refusals.push(response.refuse_reason)
      group.return_immediately()
    })
  })
  assert_eq(arrived.val, 0)
  assert_eq(relay_visits.val, 0)
  assert_true(refusals is [reason] && reason.contains("encrypted"))
}

///|
async test "nonsense from the network changes nothing" {
  let seen : Array[Registration] = []
  with_hub(on_status=status => seen.push(status), echo, async fn(hub, _) {
    until(() => seen == [Online])
    let machine = hub.machine.unwrap()
    for packet in [b"", b"\xff", b"\x00\x00\x00", Bytes::make(9000, 0x8a)] {
      hub.udp.send(packet, machine)
    }
    let request = @proto.PunchHole::default()
    for bytes in [b"", Bytes::make(17, 1), Bytes::make(40, 1)] {
      request.socket_addr = bytes
      request.relay_server = "[nonsense"
      hub.tell(PunchHole(request))
    }
    hub.tell(RegisterPeerResponse(@proto.RegisterPeerResponse(true)))
    until(() => hub.heard.length() >= 4)
    guard hub.heard is [_, _, RegisterPk(_), RegisterPeer(_), ..] else {
      fail("not registered again")
    }
  })
}

///|
test "addresses as servers pack them" {
  assert_eq(unpack_address(viewer_address), ("203.0.113.9", 50000))
  for port in [1, 80, 0x7FFF, 0xFFFF] {
    assert_eq(
      unpack_address(pack_address((255, 254, 0, 1), port)),
      ("255.254.0.1", port.to_uint16()),
    )
  }
  let six = Bytes::makei(18, i => {
    match i {
      0 => 0x20
      1 => 0x01
      15 => 0x07
      16 => 0x34
      17 => 0x12
      _ => 0
    }
  })
  assert_eq(unpack_address(six), ("2001::7", 0x1234))
  assert_eq(unpack_address(b""), ("", 0))
  assert_eq(unpack_address(Bytes::make(17, 0)), ("", 0))
}

///|
test "random identities" {
  let one = Identity::random()
  let other = Identity::random()
  assert_eq(one.id.length(), 9)
  assert_true(one.id != other.id && one.seed != other.seed)
  assert_eq((one.uuid.length(), one.seed.length()), (16, 32))
}
