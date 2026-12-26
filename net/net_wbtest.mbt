///|
async test "through the relay the peer chose" {
  with_fakes(
    async fn(fakes, connection) {
      guard next(connection) is PunchHoleRequest(request) else { fail("") }
      assert_eq(request.id, PEER)
      assert_eq(request.licence_key, public_key_text(1))
      assert_false(request.force_relay)
      assert_true(request.nat_type is UNKNOWN_NAT)
      answer(connection, relay_response(fakes, signed_id=signed_identity()))
    },
    async fn(_, connection) {
      guard next(connection) is RequestRelay(request) else { fail("") }
      assert_eq(request.id, PEER)
      assert_eq(request.uuid, "the-uuid")
      assert_eq(request.licence_key, public_key_text(1))
      become_host(connection)
      while connection.receive() is Some(message) {
        connection.send(message)
      }
    },
    server => {
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
      )
      defer connection.close()
      assert_true(connection.is_encrypted())
      for size in [0, 1, 2, 48, 70_000] {
        let message = Bytes::makei(size, i => (i * 7).to_byte())
        connection.send(message)
        assert_true(connection.receive() == Some(message))
      }
    },
  )
}

///|
/// A peer that offers a direct connection is asked to come to the relay
/// instead, over a new connection to the server.
async test "through a relay we ask for" {
  let uuid = Ref("")
  let visits = Ref(0)
  with_fakes(
    async fn(fakes, connection) {
      visits.val += 1
      match next(connection) {
        PunchHoleRequest(_) => {
          let response = @proto.PunchHoleResponse::default()
          response.socket_addr = b"address"
          response.pk = signed_identity()
          response.relay_server = fakes.relay_name()
          answer(connection, PunchHoleResponse(response))
        }
        RequestRelay(request) => {
          assert_eq(request.id, PEER)
          assert_eq(request.relay_server, fakes.relay_name())
          assert_true(request.secure)
          uuid.val = request.uuid
          answer(connection, RelayResponse(@proto.RelayResponse::default()))
        }
        _ => fail("unexpected")
      }
    },
    async fn(_, connection) {
      guard next(connection) is RequestRelay(request) else { fail("") }
      assert_eq(request.uuid, uuid.val)
      become_host(connection)
    },
    server => {
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
      )
      connection.close()
    },
  )
  assert_eq(visits.val, 2)
  assert_eq(uuid.val.length(), 36)
}

///|
/// The server's first message, as RustDesk's server signs it without versions.
fn key_exchange(
  secret : @ecdh.PrivateKey,
  signer~ : Byte = 1,
) -> @proto.RendezvousMessage_Union raise {
  // The top bit would ask for signed parameters; X25519 ignores it.
  let public_key = secret.public_key().to_bytes()
  KeyExchange(
    @proto.KeyExchange(
      [signing_key(signer).sign(public_key) + public_key],
      0,
      b"",
    ),
  )
}

///|
async test "a token goes out encrypted" {
  let secret = @ecdh.PrivateKey::from_bytes(X25519, Bytes::make(32, b'\x09'))
  with_fakes(
    async fn(fakes, connection) {
      answer(connection, key_exchange(secret))
      guard next(connection) is KeyExchange(exchange) else { fail("") }
      assert_eq(exchange.keys.length(), 2)
      let shared = @crypto.box_key(
        their_public=exchange.keys[0],
        our_secret=Bytes::make(32, b'\x09'),
      )
      let key = @crypto.secretbox_open(
        exchange.keys[1],
        nonce=Bytes::make(24, b'\x00'),
        key=shared,
      )
      connection.channel.secure(
        @wire.Cipher(key, Responder, {
          initiator_pk: exchange.keys[0],
          responder_pk: secret.public_key().to_bytes(),
          advertised: 0,
          picked: 0,
        }),
      )
      guard next(connection) is PunchHoleRequest(request) else { fail("") }
      assert_eq(request.token, "secret")
      answer(connection, relay_response(fakes, signed_id=signed_identity()))
    },
    echoing,
    server => {
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
        token="secret",
      )
      connection.close()
    },
  )
}

///|
/// Without encryption the token must never leave.
async test "a token is not sent in the clear" {
  let secret = @ecdh.PrivateKey::from_bytes(X25519, Bytes::make(32, b'\x09'))
  let first : Ref[@proto.RendezvousMessage_Union?] = Ref(None)
  let run = async fn(expected : NetError) {
    with_fakes(
      async fn(_, connection) {
        if first.val is Some(message) {
          answer(connection, message)
        }
        // The viewer has to hang up without a word.
        assert_true(connection.receive() is None)
      },
      unused,
      server => {
        let timeouts = if first.val is None { quick } else { Timeouts() }
        assert_eq(failure(server, token="secret", timeouts~), expected)
      },
    )
  }
  run(Timeout(Rendezvous))
  first.val = Some(key_exchange(secret, signer=3))
  run(Unverified(BadSignature))
  first.val = Some(PunchHoleResponse(@proto.PunchHoleResponse::default()))
  run(NotEncrypted)
}

///|
async test "a key exchange we did not wait for is skipped" {
  let secret = @ecdh.PrivateKey::from_bytes(X25519, Bytes::make(32, b'\x09'))
  with_fakes(
    async fn(fakes, connection) {
      answer(connection, key_exchange(secret))
      relaying(fakes, connection)
    },
    echoing,
    server => {
      connect(server~, server_key=public_key_text(1), peer_id=PEER).close()
    },
  )
}

///|
async test "every refusal of the server" {
  let refused = async fn(
    change : (@proto.PunchHoleResponse) -> Unit,
    expected : NetError,
  ) {
    with_fakes(
      async fn(_, connection) {
        guard next(connection) is PunchHoleRequest(_) else { fail("") }
        let response = @proto.PunchHoleResponse::default()
        change(response)
        answer(connection, PunchHoleResponse(response))
      },
      unused,
      server => assert_eq(failure(server), expected),
    )
  }
  refused(_ => (), IdNotFound)
  refused(r => r.failure = OFFLINE, Offline)
  refused(r => r.failure = LICENSE_MISMATCH, KeyMismatch)
  refused(r => r.failure = LICENSE_OVERUSE, LicenceOveruse)
  refused(r => r.other_failure = "try later", Refused("try later"))
}

///|
/// Both while looking for the peer and while asking it to relay.
async test "refused relays" {
  for punched in [false, true] {
    with_fakes(
      async fn(fakes, connection) {
        if next(connection) is PunchHoleRequest(_) && punched {
          let response = @proto.PunchHoleResponse::default()
          response.socket_addr = b"address"
          response.pk = signed_identity()
          response.relay_server = fakes.relay_name()
          answer(connection, PunchHoleResponse(response))
        } else {
          let response = @proto.RelayResponse::default()
          response.refuse_reason = "not today"
          answer(connection, RelayResponse(response))
        }
      },
      unused,
      server => assert_eq(failure(server), Refused("not today")),
    )
  }
}

///|
async test "asks again when the answer does not come" {
  let asked = Ref(0)
  with_fakes(
    async fn(fakes, connection) {
      for _ in 0..<2 {
        guard next(connection) is PunchHoleRequest(_) else { fail("") }
        asked.val += 1
      }
      answer(connection, relay_response(fakes, signed_id=signed_identity()))
    },
    echoing,
    server => {
      connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
        timeouts=Timeouts(punch=15),
      ).close()
    },
  )
  assert_eq(asked.val, 2)
}

///|
async test "silence" {
  with_fakes(silent, unused, server => {
    assert_eq(failure(server, timeouts=quick), Timeout(Rendezvous))
  })
  with_fakes(relaying, silent, server => {
    assert_eq(failure(server, timeouts=quick), Timeout(Relay))
  })
  // The peer never answers the request to relay.
  let visits = Ref(0)
  with_fakes(
    async fn(fakes, connection) {
      visits.val += 1
      if next(connection) is PunchHoleRequest(_) {
        let response = @proto.PunchHoleResponse::default()
        response.socket_addr = b"address"
        response.pk = signed_identity()
        response.relay_server = fakes.relay_name()
        answer(connection, PunchHoleResponse(response))
      }
    },
    unused,
    server => assert_eq(failure(server, timeouts=quick), Timeout(Rendezvous)),
  )
  assert_eq(visits.val, 4)
}

///|
async test "closed early or unreachable" {
  with_fakes((_, c) => c.close(), unused, server => {
    assert_eq(failure(server), Closed(Rendezvous))
  })
  // What a relay does with the wrong key or an ID it does not know.
  with_fakes(
    relaying,
    async fn(_, connection) {
      next(connection) |> ignore
      connection.close()
    },
    server => assert_eq(failure(server), Closed(Relay)),
  )
  let gone = listen()
  gone.close()
  let name = "127.0.0.1:\{gone.local_addr().port}"
  assert_eq(failure(name), Failed(Rendezvous, ""))
  with_fakes(
    async fn(_, connection) {
      next(connection) |> ignore
      let response = @proto.RelayResponse::default()
      response.uuid = "u"
      response.relay_server = name
      response.union = Pk(signed_identity())
      answer(connection, RelayResponse(response))
    },
    unused,
    server => assert_eq(failure(server), Failed(Relay, "")),
  )
}

///|
/// The relay must not even be visited when the server's word is not good.
async test "a peer the server did not vouch for" {
  let run = async fn(signed_id : Bytes, expected : NetError) {
    with_fakes(
      async fn(fakes, connection) {
        next(connection) |> ignore
        answer(connection, relay_response(fakes, signed_id~))
      },
      unused,
      server => assert_eq(failure(server), expected),
    )
  }
  run(signed_identity(server=3), Unverified(BadSignature))
  run(signed_identity(id="987654321"), Unverified(WrongPeer("987654321")))
  run(b"", NotEncrypted)
}

///|
async test "a peer that cannot prove itself" {
  let run = async fn(host : async (Connection) -> Unit, expected : NetError) {
    with_fakes(
      relaying,
      async fn(_, connection) {
        next(connection) |> ignore
        host(connection)
      },
      server => assert_eq(failure(server), expected),
    )
  }
  run(c => become_host(c, key=3), Unverified(BadSignature))
  run(c => become_host(c, id="1"), Unverified(WrongPeer("1")))
  // A host without a key pair starts with the login.
  run(
    c => {
      c.send(
        @proto.encode(
          @proto.Message(
            union=@proto.Message_Union::Hash(@proto.Hash::default()),
          ),
        ),
      )
    },
    NotEncrypted,
  )
  run(c => c.send(b"\xff\xff"), Protocol(Peer, "the message does not parse"))
}

///|
async test "garbage and oversized messages" {
  let bad_messages : Array[(Bytes, NetError)] = [
    (b"\x08\xff\xff", Protocol(Rendezvous, "the message does not parse")),
    // Claims 256 MB, of which nothing follows.
    (
      b"\x03\x00\x00\x40",
      Protocol(Rendezvous, "268435456 bytes is over the limit"),
    ),
  ]
  for bad in bad_messages {
    with_fakes((_, c) => c.tcp.write(bad.0), unused, server => {
      assert_eq(failure(server), bad.1)
    })
  }
  with_fakes(
    relaying,
    async fn(_, connection) {
      next(connection) |> ignore
      connection.tcp.write(b"\x03\x00\x00\x40")
    },
    server => {
      assert_eq(
        failure(server),
        Protocol(Relay, "268435456 bytes is over the limit"),
      )
    },
  )
  // An ID that could inject something into the relay's log or protocol.
  with_fakes(
    async fn(fakes, connection) {
      next(connection) |> ignore
      let response = @proto.RelayResponse::default()
      response.uuid = "a b"
      response.relay_server = fakes.relay_name()
      answer(connection, RelayResponse(response))
    },
    unused,
    server => {
      assert_eq(
        failure(server),
        Protocol(Rendezvous, "the relay ID is not valid"),
      )
    },
  )
}

///|
/// `with_fakes` waits for the viewer to close every socket.
async test "cancelling leaves no socket open" {
  let cancel = async fn(
    rendezvous : async (Fakes, Connection) -> Unit,
    relay : async (Fakes, Connection) -> Unit,
  ) {
    with_fakes(rendezvous, relay, server => {
      let connected = @async.with_timeout_opt(300, () => {
        connect(server~, server_key=public_key_text(1), peer_id=PEER)
      })
      assert_true(connected is None)
    })
  }
  cancel(silent, unused)
  cancel(relaying, silent)
  // The answer comes when nobody waits for it any more.
  cancel(
    async fn(fakes, connection) {
      guard next(connection) is PunchHoleRequest(_) else { fail("no request") }
      @async.sleep(350)
      answer(connection, relay_response(fakes, signed_id=signed_identity()))
    },
    unused,
  )
}

///|
/// Two ends of one loopback connection with a shared key.
async fn with_pair(
  body : async (Connection, Connection) -> Unit,
  secured~ : Bool = true,
  limit~ : Int32 = 3000,
) -> Unit {
  let server = listen()
  defer server.close()
  let near = Connection(
    @socket.Tcp::connect(server.local_addr()),
    Peer,
    max_length=1 << 26,
  )
  defer near.close()
  let far = Connection(server.accept(), Peer, max_length=1 << 26)
  defer far.close()
  if secured {
    let key = Bytes::make(32, b'\x05')
    let transcript : @wire.Transcript = {
      initiator_pk: key,
      responder_pk: key,
      advertised: 1,
      picked: 1,
    }
    near.channel.secure(@wire.Cipher(key, Initiator, transcript))
    far.channel.secure(@wire.Cipher(key, Responder, transcript))
  }
  @async.with_timeout(limit, () => body(near, far))
}

///|
/// Long messages fill the socket, so writers have to wait in the middle of one.
/// Any mix-up of bytes or counters stops the far end from decrypting.
async test "many tasks send while one receives" {
  // It encrypts 13 MB, which takes a slow machine a second by itself.
  with_pair(limit=20_000, (near, far) => {
    @async.with_task_group(group => {
      for task in 0..<8 {
        group.spawn_bg(() => {
          for i in 0..<20 {
            let size = if i % 5 == 0 { 400_000 } else { 100 }
            near.send(Bytes::make(size, task.to_byte()))
          }
        })
      }
      group.spawn_bg(() => {
        for _ in 0..<100 {
          far.send(b"other way")
        }
      })
      group.spawn_bg(() => {
        for _ in 0..<100 {
          assert_true(near.receive() is Some(b"other way"))
        }
      })
      let counts = FixedArray::make(8, 0)
      for _ in 0..<160 {
        guard far.receive() is Some(message) else { fail("closed") }
        assert_true(message.iter().all(b => b == message[0]))
        counts[message[0].to_int()] += 1
      }
      assert_true(counts.iter().all(n => n == 20))
    })
  })
}

///|
async test "closing wakes a waiting receive and send" {
  with_pair((near, far) => {
    @async.with_task_group(group => {
      let receiving = group.spawn(() => near.receive())
      // Nobody reads at the far end, so this fills the socket and waits.
      let sending = group.spawn(
        () => {
          near.send(Bytes::make(1 << 24, b'x'))
          "sent"
        },
        allow_failure=true,
      )
      // This one waits for its turn.
      let queued = group.spawn(
        () => {
          near.send(b"y")
          "sent"
        },
        allow_failure=true,
      )
      @async.sleep(30)
      near.close()
      near.close()
      assert_true(receiving.wait() is None)
      for task in [sending, queued] {
        let result = task.wait() catch {
          NetError::Closed(Peer) => "closed"
          error => raise error
        }
        assert_eq(result, "closed")
      }
      assert_true(near.receive() is None)
    })
    ignore(far)
  })
}

///|
/// `receive` starts tasks of its own, which may not have run yet when the
/// connection closes.
async test "closing just after a receive starts" {
  for pauses in 0..<8 {
    with_pair((near, _) => {
      @async.with_task_group(group => {
        let receiving = group.spawn(() => near.receive())
        for _ in 0..<pauses {
          @async.pause()
        }
        near.close()
        assert_true(receiving.wait() is None)
      })
    })
  }
}

///|
/// Half a message may be on its way, so nothing can follow it.
async test "a cancelled send closes, a cancelled receive does not" {
  with_pair((near, far) => {
    assert_true(@async.with_timeout_opt(20, () => far.receive()) is None)
    near.send(b"still here")
    assert_true(far.receive() is Some(b"still here"))
    let sent = @async.with_timeout_opt(20, () => {
      near.send(Bytes::make(1 << 24, b'x'))
    })
    assert_true(sent is None)
    assert_true(near.closed)
    // The far end is left with the beginning of a message.
    let received = far.receive() catch {
      NetError::Closed(Peer) => None
      error => raise error
    }
    assert_true(received is None)
  })
}

///|
async test "a forged message closes the connection" {
  with_pair((near, far) => {
    near.tcp.write(@wire.encode_frame(Bytes::make(40, b'z')))
    let error = try {
      far.receive() |> ignore
      ""
    } catch {
      NetError::Protocol(Peer, why) => why
      error => raise error
    }
    assert_eq(error, "a message did not decrypt")
    assert_true(near.receive() is None)
  })
}

///|
async test "direct connections are unencrypted, so only by choice" {
  let server = listen()
  defer server.close()
  let port = server.local_addr().port
  let refused = try {
    connect_direct("127.0.0.1", port~).close()
    false
  } catch {
    NetError::NotEncrypted => true
    error => raise error
  }
  assert_true(refused)
  let near = connect_direct("127.0.0.1", port~, allow_unencrypted=true)
  defer near.close()
  let far = Connection(server.accept(), Peer, max_length=100)
  defer far.close()
  assert_false(near.is_encrypted())
  far.send(b"hash")
  assert_true(near.receive() is Some(b"hash"))
}

///|
test "addresses" {
  let parsed = (text : String) => {
    try {
      let (host, port) = parse_address(text, 7)
      "\{host} \{port}"
    } catch {
      BadAddress(_) => "bad"
      _ => "?"
    }
  }
  assert_eq(parsed("example.org"), "example.org 7")
  assert_eq(parsed(" example.org:80 "), "example.org 80")
  assert_eq(parsed("::1"), "::1 7")
  assert_eq(parsed("[::1]"), "::1 7")
  assert_eq(parsed("[::1]:80"), "::1 80")
  for
    text in [
      "", ":80", "host:", "host:0", "host:65536", "host:-1", "host:x", "[::1", "[]:1",
      "[::1]80",
    ] {
    assert_eq(parsed(text), "bad")
  }
}

///|
async test "configuration mistakes" {
  let failed = async fn(server : String, server_key : String) {
    try {
      connect(server~, server_key~, peer_id=PEER).close()
      "connected"
    } catch {
      NetError::BadAddress(_) => "address"
      NetError::BadServerKey => "key"
      error => raise error
    }
  }
  assert_eq(failed("host:x", public_key_text(1)), "address")
  assert_eq(failed("host", ""), "key")
  assert_eq(failed("host", "AAAA"), "key")
  assert_eq(failed("host", "not base64!"), "key")
}

///|
/// The server signs whatever key it has for an ID.
async test "only the same machine will do, if asked for" {
  let visits = Ref(0)
  with_fakes(
    relaying,
    async fn(fakes, connection) {
      visits.val += 1
      echoing(fakes, connection)
    },
    server => {
      let connect : async (Bytes?) -> Connection = identity => {
        connect(server~, server_key=public_key_text(1), peer_id=PEER, identity?)
      }
      let first = connect(None)
      let identity = first.identity()
      first.close()
      assert_eq(identity, Some(signing_key(2).public_key().to_bytes()))
      connect(identity).close()
      assert_eq(visits.val, 2)
      let refused = try {
        connect(Some(signing_key(3).public_key().to_bytes())).close()
        false
      } catch {
        OtherIdentity => true
        error => raise error
      }
      assert_true(refused)
      // It never heard of us.
      assert_eq(visits.val, 2)
    },
  )
}

///|
async test "how long a peer has been quiet" {
  with_fakes(
    relaying,
    async fn(_, connection) {
      guard next(connection) is RequestRelay(_) else { fail("no request") }
      become_host(connection)
      // Part of a message counts, too.
      connection.tcp.write(b"\xff")
      connection.receive() |> ignore
      connection.tcp.write(b"\xff")
    },
    server => {
      let connection = connect(
        server~,
        server_key=public_key_text(1),
        peer_id=PEER,
      )
      defer connection.close()
      @async.sleep(50)
      // Nobody listens, so nobody can tell.
      assert_eq(connection.quiet_for(), 0)
      @async.with_timeout_opt(100, () => connection.receive()) |> ignore
      assert_eq(connection.quiet_for(), 0)
      @async.with_task_group(group => {
        group.spawn_bg(no_wait=true, () => connection.receive() |> ignore)
        while connection.quiet_for() < 100 {
          @async.sleep(10)
        }
        connection.send(b"go on")
        while connection.quiet_for() >= 100 {
          @async.sleep(1)
        }
        while connection.quiet_for() < 30 {
          @async.sleep(10)
        }
        connection.close()
        @async.sleep(20)
        assert_true(connection.quiet_for() >= 50)
      })
    },
  )
}

///|
/// The address the server gives is wrong in some way, and the relay still works.
async test "the relay is there when the way through the network is not" {
  let taken = listen()
  let port = taken.local_addr().port
  // Nobody listens there any more.
  taken.close()
  let impostor = listen()
  defer impostor.close()
  let wrong = pack_address(0x7F000001, impostor.local_addr().port, 5)
  for
    address in [
      pack_address(0x7F000001, port, 5),
      wrong,
      // Not in our network, so nobody goes there.
      pack_address(0xCB007109, 443, 5),
      b"address",
    ] {
    let visits = Ref(0)
    with_fakes(
      async fn(fakes, connection) {
        match next(connection) {
          PunchHoleRequest(_) => {
            let response = @proto.PunchHoleResponse::default()
            response.socket_addr = address
            response.pk = signed_identity()
            response.relay_server = fakes.relay_name()
            response.union = IsLocal(true)
            answer(connection, PunchHoleResponse(response))
          }
          RequestRelay(_) =>
            answer(connection, RelayResponse(@proto.RelayResponse::default()))
          _ => fail("unexpected")
        }
      },
      echoing,
      server => {
        @async.with_task_group(group => {
          group.spawn_bg(no_wait=true, allow_failure=true, () => {
            // Another machine with this address: it has another key.
            let connection = Connection(
              impostor.accept(),
              Peer,
              max_length=70_000,
            )
            defer connection.close()
            visits.val += 1
            become_host(connection, key=3)
          })
          let connection = connect(
            server~,
            server_key=public_key_text(1),
            peer_id=PEER,
          )
          defer connection.close()
          assert_false(connection.is_direct())
          match connection.detour() {
            Some(NotPeer(_)) => assert_true(address == wrong)
            Some(OtherNetwork) | Some(NotReachedNearby(_)) =>
              assert_false(address == wrong)
            _ => fail("another reason")
          }
          connection.send(b"hello")
          assert_eq(connection.receive(), Some(b"hello"))
          group.return_immediately()
        })
      },
    )
    assert_eq(visits.val, if address == wrong { 1 } else { 0 })
  }
}
