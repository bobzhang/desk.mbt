///|
/// Listens where only this machine can connect, and echoes.
async fn with_listener(act : async (UInt16, Array[String]) -> Unit) -> Unit {
  let from = []
  let ready = @async.Queue(kind=Unbounded)
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      serve_direct(
        port=0,
        only_here=true,
        on_ready=port => ignore(ready.try_put(port)) catch { _ => () },
        (connection, address) => {
          from.push(address)
          while connection.receive() is Some(message) {
            connection.send(message)
          }
        },
      )
    })
    act(ready.get(), from)
    group.return_immediately()
  })
}

///|
async test "a viewer comes by address" {
  with_listener((port, from) => {
    for _ in 0..<2 {
      let connection = connect_direct(
        "127.0.0.1",
        port~,
        allow_unencrypted=true,
      )
      defer connection.close()
      connection.send(b"hello")
      assert_eq(connection.receive(), Some(b"hello"))
      assert_false(connection.is_encrypted())
      assert_true(connection.is_local())
    }
    assert_eq(from, ["127.0.0.1", "127.0.0.1"])
  })
}

///|
async test "a taken port, and one that was just in use" {
  let used = Ref((0 : UInt16))
  with_listener((port, _) => {
    used.val = port
    let taken = try {
      serve_direct(port~, only_here=true, (_, _) => ())
      ""
    } catch {
      NetError::Failed(Peer, why) => why
      error => raise error
    }
    assert_true(taken.contains("port \{port}"))
    // We leave last, so that the port still has something to wait for.
    let connection = connect_direct("127.0.0.1", port~, allow_unencrypted=true)
    connection.send(b"x")
    assert_eq(connection.receive(), Some(b"x"))
  })
  @async.with_task_group(group => {
    let ready = @async.Queue(kind=Unbounded)
    group.spawn_bg(no_wait=true, () => {
      serve_direct(
        port=used.val,
        only_here=true,
        on_ready=port => ignore(ready.try_put(port)) catch { _ => () },
        (_, _) => (),
      )
    })
    assert_eq(ready.get(), used.val)
    group.return_immediately()
  })
}

///|
async test "too many callers are sent away" {
  with_listener((port, from) => {
    let all = []
    defer all.each((connection : Connection) => connection.close())
    for _ in 0..<MAX_CALLERS {
      let connection = connect_direct(
        "127.0.0.1",
        port~,
        allow_unencrypted=true,
      )
      all.push(connection)
      connection.send(b"x")
      assert_eq(connection.receive(), Some(b"x"))
    }
    let late = connect_direct("127.0.0.1", port~, allow_unencrypted=true)
    assert_true(late.receive() is None)
    assert_eq(from.length(), MAX_CALLERS)
    // Room again once one leaves.
    all[0].close()
    @async.sleep(50)
    let next = connect_direct("127.0.0.1", port~, allow_unencrypted=true)
    all.push(next)
    next.send(b"y")
    assert_eq(next.receive(), Some(b"y"))
  })
}

///|
test "how addresses read" {
  let text = (ip : String) => ip_text(@socket.IpAddr(ip))
  assert_eq(text("192.0.2.7"), "192.0.2.7")
  assert_eq(text("::ffff:192.0.2.7"), "192.0.2.7")
  assert_eq(text("2001:db8::7"), "2001:db8::7")
}

///|
/// As another program that knows only IPv4 would have it.
async test "a port taken for IPv4 only" {
  let other = @socket.TcpServer(@socket.Addr::parse("0.0.0.0:0"))
  defer other.close()
  let taken = try {
    open_port(other.local_addr().port, only_here=false).close()
    false
  } catch {
    NetError::Failed(Peer, _) => true
    error => raise error
  }
  assert_true(taken)
}
