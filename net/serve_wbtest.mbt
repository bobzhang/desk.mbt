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
  /// Whether it takes the viewer and the machine for neighbours.
  mut same_network : Bool
  /// Whether it tells both how they look from outside.
  mut punches : Bool
  /// Leads the viewer to a port where nobody listens.
  mut misleads : Bool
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
/// 203.0.113.9:50000.
let viewer_address : Bytes = pack_address(0xCB007109, 50000, 0xFEDCBA98)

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
/// Where a connection to the server comes from.
fn seen_from(connection : Connection) -> Bytes {
  let { ip, port, } = connection.tcp.remote_addr()
  pack_address(v4_number(ip_text(ip)).unwrap_or(0), port, 99)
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
        } else if self.same_network {
          let request = @proto.FetchLocalAddr::default()
          request.socket_addr = viewer_address
          request.relay_server = self.fakes.relay_name()
          self.tell(FetchLocalAddr(request))
        } else if self.punches {
          let request = @proto.PunchHole::default()
          request.socket_addr = seen_from(connection)
          request.relay_server = self.fakes.relay_name()
          self.tell(PunchHole(request))
        } else {
          let request = @proto.PunchHole::default()
          request.socket_addr = viewer_address
          request.relay_server = self.fakes.relay_name()
          self.tell(PunchHole(request))
        }
      }
      RequestRelay(request) => {
        self.viewer = Some(connection)
        // The viewer asks over a new connection, so from another port.
        request.socket_addr = pack_address(0xCB007109, 50001, 7)
        self.tell(RequestRelay(request))
      }
      RelayResponse(response) => {
        assert_eq(unpack_address(response.socket_addr).0, "203.0.113.9")
        if response.uuid != "" {
          assert_true(response.union is Id(PEER))
        }
        response.union = Pk(signed_identity())
        answer(self.viewer.unwrap(), RelayResponse(response))
      }
      PunchHoleSent(sent) => {
        assert_eq(sent.id, PEER)
        assert_eq(sent.socket_addr, seen_from(self.viewer.unwrap()))
        let response = @proto.PunchHoleResponse::default()
        response.socket_addr = if self.misleads {
          pack_address(0x7F000001, 1, 0)
        } else {
          seen_from(connection)
        }
        response.pk = signed_identity()
        response.relay_server = sent.relay_server
        response.union = NatType(sent.nat_type)
        answer(self.viewer.unwrap(), PunchHoleResponse(response))
      }
      LocalAddr(local) => {
        assert_eq(local.socket_addr, viewer_address)
        assert_eq(local.id, PEER)
        let response = @proto.PunchHoleResponse::default()
        response.socket_addr = if self.misleads {
          pack_address(0x7F000001, 1, 0)
        } else {
          local.local_addr
        }
        response.pk = signed_identity()
        response.relay_server = local.relay_server
        response.union = IsLocal(true)
        answer(self.viewer.unwrap(), PunchHoleResponse(response))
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
/// One port for a server by TCP and UDP, and the next one for its relay, where a
/// machine looks for it. They are below those that systems hand out by
/// themselves, which other tests get at the same time.
async fn listen_thrice() -> (
  @socket.TcpServer,
  @socket.UdpServer,
  @socket.TcpServer,
) {
  for left = 20; ; left = left - 1 {
    let random = @handshake.system_random(2)
    let at = 20_000 + ((random[0].to_int() << 8) | random[1].to_int()) % 12_000
    let ip = @socket.IpAddr("127.0.0.1")
    let mut tcp = None
    let mut udp = None
    let relay = try {
      tcp = Some(@socket.TcpServer(Addr(ip, at.to_uint16())))
      udp = Some(@socket.UdpServer(Addr(ip, at.to_uint16())))
      @socket.TcpServer(Addr(ip, (at + 1).to_uint16()))
    } catch {
      error => {
        if tcp is Some(tcp) {
          tcp.close()
        }
        if udp is Some(udp) {
          udp.close()
        }
        guard left > 0 && !@async.is_being_cancelled() else { raise error }
        continue left - 1
      }
    }
    return (tcp.unwrap(), udp.unwrap(), relay)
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
  let (tcp, udp, relay) = listen_thrice()
  let port = tcp.local_addr().port
  let hub = {
    udp,
    fakes: { rendezvous: tcp, relay, },
    machine: None,
    heard: [],
    viewer: None,
    asks_for_relay: false,
    same_network: false,
    punches: false,
    misleads: false,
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
      // Not a repeated request, also when the first arrives late.
      @async.sleep(REPEATED_WITHIN.to_int() + 400)
      // The relay is right, but not the ID.
      request.relay_server = ""
      request.uuid = "../x"
      hub.tell(RequestRelay(request))
      @async.sleep(REPEATED_WITHIN.to_int() + 400)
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
  for port in ([1, 80, 0x7FFF, 0xFFFF] : Array[UInt16]) {
    assert_eq(
      unpack_address(pack_address(0xFFFE0001, port, 0xFEDCBA98)),
      ("255.254.0.1", port),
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

///|
async test "a viewer in the same network comes directly" {
  let addresses = []
  with_hub(
    async fn(connection, address) {
      addresses.push(address)
      assert_true(connection.is_direct())
      echo(connection, address)
    },
    async fn(hub, server) {
      hub.same_network = true
      until(() => hub.heard.length() >= 2)
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
      )
      defer connection.close()
      assert_true(connection.is_direct())
      assert_true(connection.is_encrypted())
      assert_eq(
        connection.identity(),
        Some(signing_key(2).public_key().to_bytes()),
      )
      connection.send(b"hello")
      assert_eq(connection.receive(), Some(b"hello"))
      // Nobody went to the relay.
      assert_true(hub.waiting.is_empty())
    },
  )
  assert_eq(addresses, ["127.0.0.1"])
}

///|
/// It is refused at once, and asks for the relay while the machine still waits
/// for it at its port.
async test "a viewer that cannot get through takes the relay" {
  for same_network in [true, false] {
    with_hub(echo, async fn(hub, server) {
      hub.same_network = same_network
      hub.punches = !same_network
      hub.misleads = true
      until(() => hub.heard.length() >= 2)
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
      )
      defer connection.close()
      assert_false(connection.is_direct())
      match connection.detour() {
        Some(NotReachedNearby(Failed(Peer, why))) =>
          assert_true(same_network && why.contains("Connection refused"))
        Some(NotLetThrough) => assert_false(same_network)
        _ => fail("another reason")
      }
      assert_true(connection.is_encrypted())
      connection.send(b"hello")
      assert_eq(connection.receive(), Some(b"hello"))
    })
  }
}

///|
/// Someone else in the network who finds the port first does not keep the viewer
/// out.
async test "a stranger at the open port" {
  let handled = Ref(0)
  with_hub(
    async fn(connection, address) {
      handled.val += 1
      echo(connection, address)
    },
    async fn(hub, server) {
      hub.same_network = true
      until(() => hub.heard.length() >= 2)
      let viewer = open(
        parse_address(server, 0),
        Rendezvous,
        1000,
        max_length=1000,
      )
      defer viewer.close()
      viewer.send_rendezvous(
        1000,
        PunchHoleRequest(@proto.PunchHoleRequest::default()),
      )
      guard next(viewer) is PunchHoleResponse(response) else { fail("") }
      let (host, port) = local_address(response.socket_addr).unwrap()
      let stranger = open((host, port), Peer, 1000, max_length=1000)
      stranger.send(b"nonsense")
      let connection = open((host, port), Peer, 1000, max_length=70_000)
      defer connection.close()
      connection.secure(
        peer_id=PEER,
        peer_key=signing_key(2).public_key().to_bytes(),
        Timeouts(),
      )
      connection.send(b"hello")
      assert_eq(connection.receive(), Some(b"hello"))
      stranger.close()
    },
  )
  assert_eq(handled.val, 1)
}

///|
test "packing addresses as servers do" {
  for port in ([1, 80, 0x7FFF, 0xFFFF] : Array[UInt16]) {
    for time in [0U, 1, 0xFFFF, 0xFFFF_FFFF] {
      let packed = pack_address(0xC0000207, port, time)
      assert_eq(unpack_address(packed), ("192.0.2.7", port))
    }
  }
}

///|
/// Each side connects from the port that the server has seen.
async test "through the routers of both" {
  let ports = []
  with_hub(
    async fn(connection, address) {
      assert_eq(address, "127.0.0.1")
      assert_true(connection.is_direct())
      ports.push(connection.tcp.local_addr().port)
      echo(connection, address)
    },
    async fn(hub, server) {
      hub.punches = true
      until(() => hub.heard.length() >= 2)
      for _ in 0..<3 {
        let connection = connect(
          server~,
          server_key=public_key_text(1),
          peer_id=PEER,
        )
        assert_true(connection.is_direct())
        assert_true(connection.is_encrypted())
        // Ours is the port that the server knows.
        let viewer = hub.viewer.unwrap().tcp.remote_addr()
        assert_true(connection.tcp.local_addr() == viewer)
        let message = Bytes::makei(300_000, i => (i * 7).to_byte())
        connection.send(message)
        assert_true(connection.receive() == Some(message))
        assert_true(ports.last() == Some(connection.tcp.remote_addr().port))
        connection.close()
      }
      assert_true(hub.waiting.is_empty())
    },
  )
  assert_eq(ports.length(), 3)
}

///|
/// A door that nobody came through leaves no socket at its port.
async test "a door closes" {
  let server = listen()
  defer server.close()
  // The port stays ours for as long as this is open.
  let connection = open_shareable(
    ("127.0.0.1", server.local_addr().port),
    Rendezvous,
    1000,
    max_length=1000,
  )
  defer connection.close()
  let at = connection.share_port().unwrap()
  let door = Door(at, (0x7F000001, 1))
  let knock = () => {
    @socket.Tcp::connect(connection.tcp.local_addr()).close()
    true
  }
  assert_true(@async.with_timeout_opt(400, () => door.next()) is None)
  assert_true(knock())
  door.close()
  assert_false(knock() catch { _ => false })
}

///|
test "who may be where" {
  let at = (text : String) => @socket.IpAddr(text)
  let packed = (ip : UInt32) => pack_address(ip, 7000, 1)
  // Both in the internet.
  assert_eq(
    outside_address(packed(0xCB007109), at("198.51.100.1")),
    Some((0xCB007109, 7000)),
  )
  for ip in ([0x7F000001, 0x0A000001, 0xAC1F0001, 0xC0A80001] : Array[UInt32]) {
    assert_eq(outside_address(packed(ip), at("198.51.100.1")), None)
    assert_eq(outside_address(packed(ip), at("10.1.1.1")), Some((ip, 7000)))
  }
  assert_eq(outside_address(packed(0xCB007109), at("192.168.0.2")), None)
  assert_eq(outside_address(b"", at("198.51.100.1")), None)
  assert_eq(outside_address(packed(0xCB007109), at("2001:db8::1")), None)
}
