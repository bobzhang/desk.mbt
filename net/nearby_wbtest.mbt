///|
/// A machine of ours that only this machine can find.
async fn with_machine(
  id : String,
  act : async (UInt16, UInt16) -> Unit,
) -> Unit {
  let ready : @async.Queue[UInt16] = @async.Queue(kind=Unbounded)
  let put = port => ignore(ready.try_put(port)) catch { _ => () }
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      serve_direct(
        port=0,
        only_here=true,
        announce=Announcement(id~, hostname="mac", platform="Mac OS", port=0),
        on_ready=put,
        on_announced=put,
        (_, _) => (),
      )
    })
    let direct = ready.get()
    act(direct, ready.get())
    group.return_immediately()
  })
}

///|
async fn search(port : UInt16) -> Array[Nearby] {
  let found = []
  find_nearby(lasting=900, at=["127.0.0.1:\{port}"], machine => {
    found.push(machine)
  })
  found
}

///|
async test "a machine is found once, with where to connect" {
  with_machine("123456789", (direct, port) => {
    assert_eq(search(port), [
      {
        id: "123456789",
        hostname: "mac",
        username: "",
        platform: "Mac OS",
        address: "127.0.0.1:\{direct}",
        is_direct: true,
      },
    ])
  })
}

///|
async test "without an ID the address is one" {
  with_machine("", (direct, port) => {
    guard search(port) is [machine] else { fail("not found") }
    assert_eq(machine.id, "127.0.0.1:\{direct}")
    assert_eq(machine.id, machine.address)
  })
}

///|
async test "viewers can connect although nobody can find the machine" {
  let taken = @socket.UdpServer(@socket.Addr::parse("127.0.0.1:0"))
  defer taken.close()
  let hidden = @async.Queue(kind=Unbounded)
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      serve_direct(
        port=0,
        only_here=true,
        announce=Announcement(
          hostname="mac",
          platform="Mac OS",
          port=taken.local_addr().port,
        ),
        on_ready=port => ignore(hidden.try_put("\{port}")) catch { _ => () },
        on_hidden=why => ignore(hidden.try_put(why)) catch { _ => () },
        (connection, _) => connection.send(b"hello"),
      )
    })
    let port = @string.parse_int(hidden.get()).to_uint16()
    assert_true(hidden.get().has_prefix("port \{taken.local_addr().port}: "))
    let connection = connect_direct("127.0.0.1", port~, allow_unencrypted=true)
    defer connection.close()
    assert_eq(connection.receive(), Some(b"hello"))
    group.return_immediately()
  })
}

///|
/// Whatever comes, answers stay few and only questions get one.
async test "a machine does not answer everything" {
  with_machine("123456789", (_, port) => {
    let udp = @socket.UdpServer(@socket.Addr::parse("127.0.0.1:0"))
    defer udp.close()
    let machine = @socket.Addr::parse("127.0.0.1:\{port}")
    let message = @proto.PeerDiscovery::default()
    message.cmd = "pong"
    udp.send(packed(message), machine)
    udp.send(b"", machine)
    udp.send(b"\xff\xff\xff", machine)
    udp.send(@proto.encode(@proto.RendezvousMessage::default()), machine)
    message.cmd = "ping"
    for _ in 0..<100 {
      udp.send(packed(message), machine)
    }
    let mut answers = 0
    @async.with_timeout_opt(300, () => {
      for ;; {
        udp.recv() |> ignore
        answers += 1
      }
    })
    |> ignore
    // Two seconds may have begun meanwhile.
    assert_true(answers >= 1 && answers <= 2 * MAX_ANSWERS)
  })
}

///|
test "what a machine says is not trusted" {
  let answer = @proto.PeerDiscovery::default()
  answer.cmd = "pong"
  answer.id = "123456789"
  answer.hostname = " a\nb\u{202e}c "
  answer.username = "x".repeat(1000)
  answer.misc = "not JSON"
  guard read_answer(answer, "10.0.0.2") is Some(machine) else {
    fail("refused")
  }
  assert_eq(machine.hostname, "abc")
  assert_eq(machine.username.length(), 64)
  assert_eq(machine.address, "10.0.0.2")
  assert_false(machine.is_direct)
  for port in ["0", "65536", "-1", "1.5", "\"21118\"", "null"] {
    answer.misc = "{\"direct_port\":\{port}}"
    guard read_answer(answer, "10.0.0.2") is Some(machine) else {
      fail("refused")
    }
    assert_false(machine.is_direct)
  }
  answer.misc = "{\"direct_port\":21118}"
  guard read_answer(answer, "10.0.0.2") is Some(machine) else {
    fail("refused")
  }
  assert_true(machine.is_direct)
  assert_eq(machine.address, "10.0.0.2")
  for id in ["", "a b", "<b>", "é", "1".repeat(65)] {
    answer.id = id
    assert_true(read_answer(answer, "10.0.0.2") is None)
  }
  answer.id = "123456789"
  answer.cmd = "ping"
  assert_true(read_answer(answer, "10.0.0.2") is None)
}

///|
test "which addresses are nearby" {
  let number = text => v4_number(text).unwrap()
  let ours : Array[Interface] = [
    {
      ip: number("203.0.113.10"),
      mask: number("255.255.255.0"),
      broadcast: number("203.0.113.255"),
    },
    { ip: number("8.8.8.8"), mask: 0, broadcast: 0, },
  ]
  // As in RustDesk's own test.
  for
    ip in [
      "203.0.113.20", "10.77.2.20", "172.16.0.1", "192.168.0.1", "169.254.1.2", "100.64.0.1",
      "127.0.0.1",
    ] {
    assert_true(is_nearby(number(ip), ours))
  }
  for
    ip in [
      "198.51.100.20", "172.32.0.1", "172.15.0.1", "100.128.0.1", "192.169.0.1",
      "11.0.0.1",
    ] {
    assert_false(is_nearby(number(ip), ours))
  }
  for
    text in [
      "", "1.2.3", "1.2.3.4.5", "1.2.3.256", "1.2.3.-1", "::1", "a.b.c.d",
    ] {
    assert_true(v4_number(text) is None)
  }
  assert_eq(v4_text(number("203.0.113.10")), "203.0.113.10")
  assert_eq(our_address(number("203.0.113.20"), ours), "203.0.113.10")
  assert_eq(our_address(number("127.0.0.1"), ours), "127.0.0.1")
}

///|
async test "the system lets us ask everybody" {
  let udp = @socket.UdpServer(@socket.Addr::parse("0.0.0.0:0"))
  defer udp.close()
  assert_eq(allow_broadcast(udp.fd()), 0)
  for one in Interface::all() {
    assert_true(one.ip != 0 && one.ip >> 24 != 127)
  }
}
