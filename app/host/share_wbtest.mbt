///|
/// A rendezvous server that knows one machine, ours, with a relay that joins
/// whoever names the same ID. Everything is on loopback.
priv struct Hub {
  udp : @socket.UdpServer
  tcp : @socket.TcpServer
  relay : @socket.TcpServer
  /// How many more keys it says belong to another machine.
  mut taken : Int32
  mut id : String
  mut key : Bytes
  mut address : @socket.Addr?
  /// The viewers that wait for the machine's answer, by the port they seem to
  /// have.
  viewers : Map[Bytes, Peer]
  mut port : Int32
  /// The first of two that meet at the relay.
  waiting : Map[String, Peer]
}

///|
/// 203.0.113.9 and a port as RustDesk packs them, at the time 0.
fn pack_address(port : Int32) -> Bytes {
  let ip = 203UL | (0UL << 8) | (113UL << 16) | (9UL << 24)
  let low = (ip << 49) | port.to_uint64()
  let high = ip >> 15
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
fn rendezvous(union : @proto.RendezvousMessage_Union) -> Bytes raise {
  @proto.encode(@proto.RendezvousMessage(union~))
}

///|
/// Answers what the machine registers.
async fn Hub::register(self : Hub) -> Unit {
  for ;; {
    let (packet, from) = self.udp.recv()
    let message : @proto.RendezvousMessage = @proto.decode(packet)
    match message.union {
      RegisterPk(request) => {
        let result : @proto.RegisterPkResponse_Result = if self.taken > 0 {
          self.taken -= 1
          ID_EXISTS
        } else {
          self.id = request.id
          self.key = request.pk
          OK
        }
        self.udp.send(
          rendezvous(RegisterPkResponse(@proto.RegisterPkResponse(result, 0))),
          from,
        )
      }
      RegisterPeer(request) => {
        self.address = Some(from)
        self.udp.send(
          rendezvous(
            RegisterPeerResponse(
              @proto.RegisterPeerResponse(request.id != self.id),
            ),
          ),
          from,
        )
      }
      _ => fail("unexpected")
    }
  }
}

///|
/// A viewer that asks for the machine, or the machine with its answer.
async fn Hub::pass_on(self : Hub, peer : Peer) -> Unit {
  while peer.receive() is Some(bytes) {
    let message : @proto.RendezvousMessage = @proto.decode(bytes)
    match message.union {
      PunchHoleRequest(request) => {
        assert_eq(request.id, self.id)
        self.port += 1
        let address = pack_address(self.port)
        self.viewers[address] = peer
        let punch = @proto.PunchHole::default()
        punch.socket_addr = address
        punch.relay_server = "127.0.0.1:\{self.relay.local_addr().port}"
        self.udp.send(rendezvous(PunchHole(punch)), self.address.unwrap())
      }
      RelayResponse(response) => {
        let viewer = self.viewers[response.socket_addr]
        let identity = @proto.encode(@proto.IdPk(self.id, self.key, "", 0))
        response.union = Pk(signing_key(1).sign(identity) + identity)
        viewer.write(rendezvous(RelayResponse(response)))
      }
      _ => fail("unexpected")
    }
  }
}

///|
async fn Hub::join(self : Hub, peer : Peer) -> Unit {
  guard peer.receive() is Some(bytes) else { return }
  let message : @proto.RendezvousMessage = @proto.decode(bytes)
  guard message.union is RequestRelay(request) else { fail("unexpected") }
  guard self.waiting.get(request.uuid) is Some(other) else {
    self.waiting[request.uuid] = peer
    // The other one reads from here on.
    @async.sleep(60_000)
    return
  }
  let copy : async (Peer, Peer) -> Unit = (from, to) => {
    while from.receive() is Some(bytes) {
      to.write(bytes)
    }
  }
  @async.with_task_group(group => {
    for pair in [(peer, other), (other, peer)] {
      group.spawn_bg(no_wait=true, () => {
        copy(pair.0, pair.1) catch {
          error if @async.is_being_cancelled() => raise error
          _ => ()
        }
        group.return_immediately()
      })
    }
    @async.sleep(60_000)
  })
  other.socket.close()
}

///|
/// The server is asked by UDP and by TCP on the same port, which something else
/// may have by UDP.
async fn listen_twice() -> (@socket.UdpServer, @socket.TcpServer) {
  for _ in 0..<20 {
    let tcp = listen()
    let udp = @socket.UdpServer(tcp.local_addr()) catch {
      error if @async.is_being_cancelled() => raise error
      _ => {
        tcp.close()
        continue
      }
    }
    return (udp, tcp)
  }
  fail("no port is free")
}

///|
/// Runs `test_` with a page that is ready and a server for sharing.
async fn with_hub(
  test_ : async (Bench, Client, Hub) -> Unit,
  station? : Station,
) -> Unit {
  with_bench(silent, station?, bench => {
    @async.with_task_group(group => {
      let (udp, tcp) = listen_twice()
      let hub = {
        udp,
        tcp,
        relay: listen(),
        taken: 0,
        id: "",
        key: b"",
        address: None,
        viewers: Map([]),
        port: 50_000,
        waiting: Map([]),
      }
      group.add_defer(() => hub.udp.close())
      group.spawn_bg(no_wait=true, () => hub.register())
      accept_all(group, hub.tcp, peer => hub.pass_on(peer))
      accept_all(group, hub.relay, peer => hub.join(peer))
      test_(bench, bench.page(), hub)
      bench.host.shut_down()
      group.return_immediately()
    })
  })
}

///|
fn Hub::server(self : Hub) -> String {
  "127.0.0.1:\{self.tcp.local_addr().port}"
}

///|
/// Waits until sharing stands like this.
async fn Client::sharing(
  self : Client,
  wanted : (@link.Sharing) -> Bool,
) -> @link.Sharing {
  self.until(got => {
    match got {
      Message(Share(sharing)) if wanted(sharing) => Some(sharing)
      _ => None
    }
  })
}

///|
/// Turns sharing on and waits until viewers can connect.
async fn Hub::share(self : Hub, page : Client) -> @link.Sharing {
  page.send(Share(Start(server=self.server(), key=server_key(), direct=false)))
  page.sharing(sharing => sharing.state is Online)
}

///|
/// Our own viewer, on its way to the machine that shares.
async fn Hub::visit(
  self : Hub,
  password~ : String = "",
  name~ : String = "ann",
) -> @viewer.Remote {
  @viewer.Remote::connect(
    server=self.server(),
    server_key=server_key(),
    config=@session.Config(
      peer_id=self.id,
      my_id="987654321",
      my_name=name,
      platform="Linux",
      session_id=random_id(),
      password~,
      decoders=[VP9],
    ),
  )
}

///|
async fn[X] seen(remote : @viewer.Remote, pick : (@session.Event) -> X?) -> X {
  while remote.next() is Some(events) {
    for event in events {
      if pick(event) is Some(picked) {
        return picked
      }
    }
  }
  fail("the session ended early")
}

///|
fn pictured(event : @session.Event) -> Unit? {
  if event is Video(_) {
    Some(())
  } else {
    None
  }
}

///|
fn closed(event : @session.Event) -> String? {
  if event is Closed(reason) {
    Some(reason)
  } else {
    None
  }
}

///|
/// Whether a password was wrong.
fn refused(event : @session.Event) -> Bool? {
  if event is PasswordNeeded(wrong~) {
    Some(wrong)
  } else {
    None
  }
}

///|
async test "off until turned on, then the one-time password lets one in" {
  with_hub((bench, page, hub) => {
    let before = page.sharing(_ => true)
    assert_eq(before, Sharing())
    // Nothing that only makes sense while it is on.
    for
      message in (
        [NewPassword, Accept(viewer=1), Disconnect(viewer=1)] :
        Array[@link.ShareFromPage]) {
      page.send(Share(message))
    }
    assert_eq(page.sharing(_ => true), before)
    assert_true(hub.address is None)
    let on = hub.share(page)
    assert_eq(on.id, hub.id)
    assert_eq((on.server, on.key), (hub.server(), server_key()))
    assert_eq(on.password.length(), 8)
    assert_true(on.control && on.missing.is_empty())
    let remote = hub.visit(password=on.password)
    defer remote.abort()
    seen(remote, pictured)
    let busy = page.sharing(sharing => {
      !sharing.connected.is_empty() && sharing.password != on.password
    })
    guard busy.connected is [viewer] else { fail("not one viewer") }
    assert_eq(
      (viewer.name, viewer.id, viewer.address, viewer.wrong_password),
      ("ann", "987654321", "203.0.113.9", false),
    )
    assert_eq(bench.counts, [1])
    // Nobody had to be asked.
    assert_eq(bench.came_forward, [])
    let late = hub.visit(password=on.password)
    defer late.abort()
    assert_true(seen(late, refused))
    page.send(Share(Disconnect(viewer=viewer.number)))
    assert_true(seen(remote, closed).contains("manually"))
    page.sharing(sharing => sharing.connected.is_empty()) |> ignore
    assert_eq(bench.counts, [1, 0])
    page.send(Share(NewPassword))
    let fresh = page.sharing(sharing => sharing.password != busy.password)
    assert_eq(fresh.password.length(), 8)
    page.send(Share(Stop))
    let off = page.sharing(sharing => sharing.state is Off(_))
    assert_eq(off, { ..before, server: hub.server(), key: server_key(), })
  })
}

///|
async test "someone asks, and is let in or not" {
  with_hub((bench, page, hub) => {
    hub.share(page) |> ignore
    let first = hub.visit(password="guess")
    defer first.abort()
    assert_true(seen(first, refused))
    guard page.sharing(sharing => !sharing.asking.is_empty()).asking is [guess] else {
      fail("not one that asks")
    }
    assert_true(guess.wrong_password && guess.name == "ann")
    assert_eq(bench.came_forward, [true])
    let second = hub.visit(name="bob")
    defer second.abort()
    assert_false(seen(second, refused))
    guard page.sharing(sharing => sharing.asking.length() == 2).asking
      is [_, bob] else {
      fail("not two that ask")
    }
    assert_true(!bob.wrong_password && bob.name == "bob")
    assert_eq(bench.came_forward, [true, true])
    page.send(Share(Disconnect(viewer=guess.number)))
    // A page that loads again finds the rest.
    let page = bench.page()
    page.sharing(sharing => sharing.asking.map(viewer => viewer.name) == ["bob"])
    |> ignore
    page.send(Share(Accept(viewer=bob.number)))
    // Late, or twice.
    page.send(Share(Accept(viewer=bob.number)))
    page.send(Share(Accept(viewer=guess.number)))
    seen(second, pictured)
    let sharing = page.sharing(sharing => !sharing.connected.is_empty())
    assert_eq(sharing.connected.map(viewer => viewer.name), ["bob"])
    assert_true(sharing.asking.is_empty())
    assert_eq(bench.came_forward, [true, true, false])
    // Someone who gives up does not leave a question behind.
    let third = hub.visit(name="cyd")
    assert_false(seen(third, refused))
    page.sharing(sharing => !sharing.asking.is_empty()) |> ignore
    third.abort()
    page.sharing(sharing => sharing.asking.is_empty()) |> ignore
    page.send(Share(Stop))
    assert_true(seen(second, closed).contains("manually"))
  })
}

///|
async test "closing the window ends every session" {
  with_hub((bench, page, hub) => {
    let on = hub.share(page)
    let remote = hub.visit(password=on.password)
    defer remote.abort()
    seen(remote, pictured)
    bench.host.shut_down()
    assert_true(seen(remote, closed).contains("manually"))
    assert_eq(bench.counts, [1, 0])
  })
}

///|
async test "turning it off and on again at once works" {
  with_hub((_, page, hub) => {
    let on = hub.share(page)
    let remote = hub.visit(password=on.password)
    defer remote.abort()
    seen(remote, pictured)
    page.send(Share(Stop))
    page.send(Share(Start(server=hub.server(), key=server_key(), direct=false)))
    page.sharing(sharing => sharing.state is Starting) |> ignore
    let again = page.sharing(sharing => sharing.state is Online)
    assert_eq(again.id, on.id)
    assert_true(again.connected.is_empty())
    assert_true(seen(remote, closed).contains("manually"))
    let back = hub.visit(password=again.password)
    defer back.abort()
    seen(back, pictured)
  })
}

///|
async test "a fixed password lets in many, and only its hash is kept" {
  with_hub((bench, page, hub) => {
    let password = "Correct-horse-1"
    page.send(Share(SetPassword(password~)))
    page.sharing(sharing => sharing.fixed_password) |> ignore
    let folder = "\{bench.folder}/data"
    for name in @fs.readdir(folder) {
      assert_false(@fs.read_text("\{folder}/\{name}").contains(password))
    }
    let path = "\{folder}/share-password.json"
    assert_eq(
      @process.run("/usr/bin/stat", ["-f", "%Lp", path], stdout=Collect).stdout_text(),
      "600\n",
    )
    let on = hub.share(page)
    assert_true(on.fixed_password)
    for _ in 0..<2 {
      let remote = hub.visit(password~)
      defer remote.abort()
      seen(remote, pictured)
    }
    page.sharing(sharing => sharing.connected.is_empty()) |> ignore
    // Another start of the app.
    let later = Share(
      station=Station::pattern(),
      folder~,
      group=bench.host.control.group,
      come_forward=_ => (),
      count_viewers=_ => (),
    )
    assert_true(later.now().fixed_password)
    assert_eq(later.now().state, Off(error=""))
    page.send(Share(SetPassword(password="Another-horse-2")))
    page.send(Share(Check))
    let old = hub.visit(password~)
    defer old.abort()
    assert_true(seen(old, refused))
    let changed = hub.visit(password="Another-horse-2")
    defer changed.abort()
    seen(changed, pictured)
    page.send(Share(RemovePassword))
    page.sharing(sharing => !sharing.fixed_password) |> ignore
    assert_false(@fs.exists(path))
    let gone = hub.visit(password="Another-horse-2")
    defer gone.abort()
    assert_true(seen(gone, refused))
  })
}

///|
async test "what macOS does not allow" {
  let station = Station::pattern(denied=[ScreenRecording, Accessibility])
  with_hub(station~, (_, page, hub) => {
    assert_eq(page.sharing(_ => true).missing, [ScreenRecording, Accessibility])
    page.send(Share(Start(server=hub.server(), key=server_key(), direct=false)))
    let off = page.sharing(sharing => {
      sharing.state is Off(error~) && error != ""
    })
    guard off.state is Off(error~) else { fail("on") }
    assert_true(error.contains("record the screen"))
    // Trying did not make macOS ask.
    assert_eq(off.missing.length(), 2)
    page.send(Share(AskSystem(ScreenRecording)))
    page.sharing(sharing => sharing.missing == [Accessibility]) |> ignore
    let on = hub.share(page)
    assert_false(on.control)
    page.send(Share(AskSystem(Accessibility)))
    // It counts from the next start on.
    assert_false(page.sharing(sharing => sharing.missing.is_empty()).control)
    page.send(Share(Stop))
    assert_true(hub.share(page).control)
  })
}

///|
async test "another machine has the ID" {
  with_hub((_, page, hub) => {
    hub.taken = 1
    page.send(Share(Start(server=hub.server(), key=server_key(), direct=false)))
    let title = page.until(got => {
      if got is Message(Notice(title~, ..)) {
        Some(title)
      } else {
        None
      }
    })
    assert_eq(title, "New ID")
    let on = page.sharing(sharing => sharing.state is Online)
    assert_eq(on.id, hub.id)
    // A server that never takes us does not keep us busy forever.
    page.send(Share(Stop))
    hub.taken = 100
    page.send(Share(Start(server=hub.server(), key=server_key(), direct=false)))
    page.sharing(sharing => {
      sharing.state is Off(error~) && error.contains("other machines")
    })
    |> ignore
  })
}

///|
async test "what makes no sense is explained" {
  with_hub((bench, page, hub) => {
    let explains : async (String, String, String) -> Unit = (server, key, part) => {
      page.send(Share(Start(server~, key~, direct=false)))
      page.sharing(sharing => {
        sharing.state is Off(error~) && error.contains(part)
      })
      |> ignore
    }
    explains("", server_key(), "Enter")
    explains(hub.server(), "nonsense", "server key")
    // A file that cannot be read is not replaced, or the ID would be lost.
    let folder = "\{bench.folder}/damaged"
    @fs.mkdir(folder)
    let path = "\{folder}/share.json"
    @fs.write_text(path, "{", create_mode=CreateOrTruncate)
    let share = Share(
      station=Station::pattern(),
      folder~,
      group=bench.host.control.group,
      come_forward=_ => (),
      count_viewers=_ => (),
    )
    assert_true(share.state is Off(error~) && error.contains(path))
    share.receive(SetPassword(password="Correct-horse-1"))
    assert_true(share.notices is [("The password was not saved", _)])
    assert_eq(@fs.read_text(path), "{")
  })
}

///|
/// Our own viewer, without a server.
async fn visit_address(address : String, password : String) -> @viewer.Remote {
  @viewer.Remote::connect_direct(
    address,
    config=@session.Config(
      peer_id="",
      my_id="987654321",
      my_name="ann",
      platform="Linux",
      session_id=random_id(),
      password~,
      decoders=[VP9],
    ),
    allow_unencrypted=true,
  )
}

///|
async test "viewers come by address, with a server and without" {
  with_hub((_, page, hub) => {
    // Not unless asked for.
    let sharing = hub.share(page)
    assert_eq(sharing.address, "")
    page.send(Share(Stop))
    for way in [(hub.server(), server_key()), ("", "")] {
      let (server, key) = way
      page.send(Share(Start(server~, key~, direct=true)))
      let sharing = page.sharing(sharing => {
        sharing.state is Online && sharing.address != ""
      })
      assert_true(sharing.address.has_prefix("127.0.0.1:"))
      assert_eq(sharing.id == "", server == "")
      let remote = visit_address(sharing.address, sharing.password)
      seen(remote, event => if event is LoggedIn(_) { Some(()) } else { None })
      let sharing = page.sharing(sharing => !sharing.connected.is_empty())
      assert_eq(sharing.connected[0].address, "127.0.0.1")
      page.send(Share(Stop))
      let sharing = page.sharing(sharing => sharing.state is Off(_))
      assert_eq(sharing.address, "")
      // The session ends with it, and nobody listens any more.
      while remote.next() is Some(_) {

      }
      remote.abort()
    }
  })
}

///|
async test "machines nearby are found, only when the page asks" {
  let ready : @async.Queue[UInt16] = @async.Queue(kind=Unbounded)
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      @net.serve_direct(
        port=0,
        only_here=true,
        announce=@net.Announcement(
          id="123456789",
          hostname="studio",
          platform="Mac OS",
          port=0,
        ),
        on_announced=port => ignore(ready.try_put(port)) catch { _ => () },
        (_, _) => (),
      )
    })
    let station = Station::pattern(look_at=["127.0.0.1:\{ready.get()}"])
    with_bench(station~, _ => (), bench => {
      let page = bench.page()
      page.send(FindNearby)
      // Pressed twice, it still looks once.
      page.send(FindNearby)
      let seen = []
      for ;; {
        if page.next() is Message(Nearby(machines~, looking~)) {
          seen.push((machines.length(), looking))
          if !looking {
            assert_eq(machines[0].hostname, "studio")
            assert_true(machines[0].is_direct)
            break
          }
        }
      }
      assert_eq(seen, [(0, true), (1, true), (1, false)])
    })
    group.return_immediately()
  })
}
