///|
fn header(len : Int32) -> String raise {
  let framed = @wire.encode_frame(Bytes::make(len, b'\x00'))
  @hex.encode(framed[:framed.length() - len])
}

///|
test "headers grow with the payload" {
  // Lengths on both sides of every change of size, as in RustDesk's codec tests.
  inspect(
    header(0),
    content=(
      #|00
    ),
  )
  inspect(
    header(0x3F),
    content=(
      #|fc
    ),
  )
  inspect(
    header(0x40),
    content=(
      #|0101
    ),
  )
  inspect(
    header(0x3FFF),
    content=(
      #|fdff
    ),
  )
  inspect(
    header(0x4000),
    content=(
      #|020001
    ),
  )
  inspect(
    header(0x3FFFFF),
    content=(
      #|feffff
    ),
  )
  inspect(
    header(0x400000),
    content=(
      #|03000001
    ),
  )
}

///|
test "frames survive any split" {
  let payloads = [0, 1, 0x3F, 0x40, 5000, 0x3FFF, 0x4000, 3, 0].mapi((i, len) => {
    Bytes::makei(len, j => (i + j).to_byte())
  })
  let stream = @buffer.Buffer()
  for payload in payloads {
    stream.write_bytesview(@wire.encode_frame(payload))
  }
  let stream = stream.to_bytes()
  for size in [1, 2, 3, 7, 1000, 4096, 100000] {
    let decoder = @wire.FrameDecoder()
    let got = []
    for at = 0; at < stream.length(); at = at + size {
      decoder.push(stream[at:(at + size).min(stream.length())])
      while decoder.next() is Some(payload) {
        got.push(payload)
      }
    }
    assert_true(got == payloads, msg="split \{size}")
  }
}

///|
test "a frame over the limit is refused from its header alone" {
  let decoder = @wire.FrameDecoder(max_length=1000)
  decoder.push(@wire.encode_frame(Bytes::make(1000, b'\x01')))
  assert_true(decoder.next() is Some(_))
  decoder.push(b"\xff\xff\xff\xff")
  let refuse = () => {
    try {
      decoder.next() |> ignore
      false
    } catch {
      TooLong(n) => n == @wire.MAX_FRAME_LENGTH
    }
  }
  assert_true(refuse())
  // It stays refused, whatever follows.
  decoder.push(@wire.encode_frame(b"ok"))
  assert_true(refuse())
}

///|
/// The key and expected bytes are the ones RustDesk's tcp.rs pins in its tests.
test "cipher matches RustDesk's pinned bytes" {
  let key = Bytes::make(32, b'\x11')
  let transcript = @wire.Transcript::{
    initiator_pk: Bytes::make(32, b'\x22'),
    responder_pk: Bytes::make(32, b'\x33'),
    advertised: 0,
    picked: 0,
  }
  let v0 = @wire.Cipher(key, Initiator, transcript)
  assert_eq(
    @hex.encode(v0.seal(b"hello")),
    "3b768f827fdcc4af555b9e42533be6611e2c333481",
  )
}

///|
fn pair(picked : UInt32) -> (@wire.Cipher, @wire.Cipher) raise {
  let key = Bytes::make(32, b'\x11')
  let transcript = @wire.Transcript::{
    initiator_pk: Bytes::make(32, b'\x22'),
    responder_pk: Bytes::make(32, b'\x33'),
    advertised: picked,
    picked,
  }
  (
    @wire.Cipher(key, Initiator, transcript),
    @wire.Cipher(key, Responder, transcript),
  )
}

///|
fn opens(cipher : @wire.Cipher, payload : Bytes) -> Bool {
  try {
    cipher.open(payload) |> ignore
    true
  } catch {
    _ => false
  }
}

///|
test "each message opens once, in order, in its own direction" {
  for version in [0U, 1] {
    let (a, b) = pair(version)
    let first = a.seal(b"first")
    let second = a.seal(b"second")
    assert_true(b.open(first) == b"first")
    assert_true(b.open(second) == b"second")
    // Replayed, and with one skipped.
    assert_true(!opens(b, second))
    let (_, b) = pair(version)
    assert_true(!opens(b, second))
  }
  // Version 1 also refuses a message sent back to its sender; version 0 cannot.
  let (a, _) = pair(1)
  assert_true(!opens(a, a.seal(b"echo")))
  let (a, _) = pair(0)
  assert_true(opens(a, a.seal(b"echo")))
}

///|
test "short payloads pass through uncounted" {
  let (a, b) = pair(1)
  assert_true(b.open(b"") == b"")
  assert_true(b.open(b"x") == b"x")
  assert_true(b.open(a.seal(b"first")) == b"first")
}

///|
test "unknown versions are refused" {
  let refused = try {
    pair(2) |> ignore
    false
  } catch {
    @wire.CipherError::UnknownVersion(2) => true
    _ => false
  }
  assert_true(refused)
}
