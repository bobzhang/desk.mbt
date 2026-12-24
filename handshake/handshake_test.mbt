///|
/// One handshake as RustDesk's code runs it, with every random value fixed.
priv struct Recorded {
  kind : String
  advertised : UInt32
  picked : UInt32
  first : String
  reply : String
  from_initiator : String
  from_responder : String
}

///|
const PEER_ID : String = "123456789"

///|
let server_key : Bytes = public_key(1)

///|
let host_key : Bytes = public_key(2)

///|
/// The oracle's signing keys all have a seed of one repeated byte.
fn public_key(seed : Byte) -> Bytes {
  @ed25519.PrivateKey::from_seed(Bytes::make(32, seed)).public_key().to_bytes() catch {
    _ => abort("bad seed")
  }
}

///|
/// Gives the viewer's fixed secret, then the fixed stream key.
fn initiator_random() -> @handshake.Random {
  let next = [Bytes::make(32, b'\x53'), Bytes::make(32, b'\x31')]
  _ => next.pop().unwrap()
}

///|
/// Checks the first two frames each way, as RustDesk's cipher makes them.
fn check_stream(
  recorded : Recorded,
  cipher : @wire.Cipher,
  is_initiator : Bool,
) -> Unit raise {
  let (ours, theirs, us, them) = if is_initiator {
    (recorded.from_initiator, recorded.from_responder, "initiator", "responder")
  } else {
    (recorded.from_responder, recorded.from_initiator, "responder", "initiator")
  }
  let channel = @wire.Channel()
  channel.secure(cipher)
  let padding = Bytes::make(100, b'x')
  let sent = channel.send(@utf8.encode("hello from the \{us}")) +
    channel.send(padding)
  assert_eq(@hex.encode(sent), ours)
  // One byte at a time, as a slow network might deliver it.
  let received = []
  for byte in @hex.decode(theirs) {
    channel.receive([byte])
    while channel.next() is Some(message) {
      received.push(message)
    }
  }
  assert_true(received == [@utf8.encode("hello from the \{them}"), padding])
}

///|
test "initiator matches RustDesk byte for byte" {
  let mut runs = 0
  for r in handshakes {
    // We always pick the highest shared version, so skip the forced lower pick.
    if r.picked != @wire.kx_version_for(r.advertised) {
      continue
    }
    let first = @hex.decode(r.first)
    let random = initiator_random()
    let (reply, cipher) = if r.kind == "peer" {
      @handshake.viewer_reply(
        first,
        peer_id=PEER_ID,
        peer_key=host_key,
        random~,
      )
    } else {
      @handshake.server_reply(first, server_key~, random~)
    }
    assert_eq(@hex.encode(reply), r.reply)
    check_stream(r, cipher, true)
    runs += 1
  }
  assert_eq(runs, 6)
}

///|
test "responder matches RustDesk byte for byte" {
  let mut runs = 0
  for r in handshakes {
    if r.kind != "peer" || r.advertised != @wire.KX_VERSION_LATEST {
      continue
    }
    let (host, first) = @handshake.Host::start(
      id=PEER_ID,
      signing_seed=Bytes::make(32, b'\x02'),
      random=_ => Bytes::make(32, b'\x42'),
    )
    assert_eq(@hex.encode(first), r.first)
    check_stream(r, host.finish(@hex.decode(r.reply)), false)
    runs += 1
  }
  // One for each version a viewer may pick.
  assert_eq(runs, 2)
}

///|
test "tampered key exchanges are refused" {
  assert_eq(refused.length(), 14)
  let errors = refused.map(case => {
    let error = try {
      @handshake.server_reply(
        @hex.decode(case.1),
        server_key~,
        random=initiator_random(),
      )
      |> ignore
      "ACCEPTED"
    } catch {
      e => @debug.to_string(e)
    }
    "\{case.0}: \{error}"
  })
  inspect(
    errors.join("\n"),
    content=(
      #|missing_signature: BadParameters
      #|stripped_version_and_signature: BadParameters
      #|cleared_marker_and_stripped_fields: BadSignature
      #|lowered_version: BadParameters
      #|raised_version: BadParameters
      #|replaced_public_key: BadParameters
      #|invalid_signature: BadParameters
      #|wrong_signer: BadParameters
      #|unstructured_payload: BadParameters
      #|undomained_params: BadParameters
      #|signed_id_pk_as_params: BadParameters
      #|no_keys: Unexpected
      #|short_key: BadKey
      #|low_order_key: BadKey
    ),
  )
}

///|
fn error_of(f : () -> Unit raise) -> String {
  try {
    f()
    "accepted"
  } catch {
    e => @debug.to_string(e)
  }
}

///|
fn signed_identity(id : String, seed : Byte) -> Bytes raise {
  let identity = @proto.encode(@proto.IdPk(id, host_key, "", 0))
  @ed25519.PrivateKey::from_seed(Bytes::make(32, seed)).sign(identity) +
  identity
}

///|
test "a peer's identity must be signed by the server and carry its ID" {
  let good = signed_identity(PEER_ID, 1)
  assert_eq(
    @handshake.verify_peer(good, server_key~, peer_id=PEER_ID),
    host_key,
  )
  let check = (signed : Bytes) => {
    error_of(() => {
      @handshake.verify_peer(signed, server_key~, peer_id=PEER_ID) |> ignore
    })
  }
  inspect(
    check(signed_identity(PEER_ID, 3)),
    content=(
      #|BadSignature
    ),
  )
  inspect(
    check(signed_identity("987654321", 1)),
    content=(
      #|WrongPeer("987654321")
    ),
  )
  inspect(
    check(b""),
    content=(
      #|BadSignature
    ),
  )
  inspect(
    check(good[:63].to_owned()),
    content=(
      #|BadSignature
    ),
  )
}

///|
test "viewer refuses anything but its peer's identity" {
  let first = @hex.decode(handshakes[1].first)
  let check = (message : Bytes, peer_id : String, peer_key : Bytes) => {
    error_of(() => {
      @handshake.viewer_reply(
        message,
        peer_id~,
        peer_key~,
        random=initiator_random(),
      )
      |> ignore
    })
  }
  inspect(
    check(first, PEER_ID, host_key),
    content=(
      #|accepted
    ),
  )
  inspect(
    check(first, "987654321", host_key),
    content=(
      #|WrongPeer("123456789")
    ),
  )
  inspect(
    check(first, PEER_ID, server_key),
    content=(
      #|BadSignature
    ),
  )
  inspect(
    check(b"", PEER_ID, host_key),
    content=(
      #|Unexpected
    ),
  )
  inspect(
    check(b"\xff\xff", PEER_ID, host_key),
    content=(
      #|Malformed
    ),
  )
  inspect(
    check(@handshake.decline_encryption(), PEER_ID, host_key),
    content=(
      #|Unexpected
    ),
  )
}

///|
test "host refuses bad answers" {
  let check = (message : Bytes) => {
    error_of(() => {
      let (host, _) = @handshake.Host::start(
        id=PEER_ID,
        signing_seed=Bytes::make(32, b'\x02'),
        random=_ => Bytes::make(32, b'\x42'),
      )
      host.finish(message) |> ignore
    })
  }
  let answer = (a, s, v) => {
    @proto.encode(
      @proto.Message(
        union=@proto.Message_Union::PublicKey(@proto.PublicKey(a, s, v)),
      ),
    )
  }
  let good : @proto.Message = @proto.decode(@hex.decode(handshakes[1].reply))
  guard good.union is PublicKey(pk) else { fail("not a public key") }
  let (a, s) = (pk.asymmetric_value, pk.symmetric_value)
  inspect(
    check(answer(a, s, 1)),
    content=(
      #|accepted
    ),
  )
  // A viewer that could not verify us, in both of the forms RustDesk sends.
  inspect(
    check(b""),
    content=(
      #|PlaintextRequested
    ),
  )
  inspect(
    check(@handshake.decline_encryption()),
    content=(
      #|PlaintextRequested
    ),
  )
  // A version we never offered.
  inspect(
    check(answer(a, s, 2)),
    content=(
      #|UnofferedVersion(2)
    ),
  )
  // Wrong lengths, a key that gives no secrecy, and a damaged seal.
  inspect(
    check(answer(a[:31].to_owned(), s, 1)),
    content=(
      #|BadKey
    ),
  )
  inspect(
    check(answer(Bytes::make(32, b'\x00'), s, 1)),
    content=(
      #|BadKey
    ),
  )
  inspect(
    check(answer(a, s[:47].to_owned(), 1)),
    content=(
      #|BadSeal
    ),
  )
  inspect(
    check(answer(a, b"", 1)),
    content=(
      #|BadSeal
    ),
  )
  inspect(
    check(b"\xff\xff"),
    content=(
      #|Malformed
    ),
  )
  inspect(
    check(@hex.decode(handshakes[1].first)),
    content=(
      #|Unexpected
    ),
  )
}

///|
test "any flipped bit in the first message is refused" {
  let first = @hex.decode(handshakes[1].first)
  for i in 0..<first.length() {
    let bad = Bytes::makei(first.length(), j => {
      if i == j {
        first[j] ^ b'\x04'
      } else {
        first[j]
      }
    })
    let error = error_of(() => {
      @handshake.viewer_reply(
        bad,
        peer_id=PEER_ID,
        peer_key=host_key,
        random=initiator_random(),
      )
      |> ignore
    })
    assert_true(error != "accepted", msg="byte \{i}")
  }
}
