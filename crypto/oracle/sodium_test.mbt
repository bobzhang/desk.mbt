///|
/// Every length through several blocks, then sizes around real frames.
fn lengths() -> Array[Int32] {
  let all = Array::makei(700, i => i)
  all.append([1023, 1024, 1025, 65535, 65536, 65537, 1 << 20])
  all
}

///|
test "secretbox matches libsodium and opens again" {
  for len in lengths() {
    let key = @oracle.random(32)
    let nonce = @oracle.random(24)
    let msg = @oracle.random(len)
    let theirs = @oracle.sodium_secretbox(msg, nonce, key)
    assert_eq(@crypto.secretbox_seal(msg, nonce~, key~), theirs)
    assert_eq(@crypto.secretbox_open(theirs, nonce~, key~), msg)
  }
}

///|
/// Extreme Poly1305 inputs: random data almost never reaches the final reduction.
test "secretbox matches for all-zero and all-one inputs" {
  for fill in [b'\x00', b'\xff'] {
    for len in 0..<200 {
      let key = Bytes::make(32, fill)
      let nonce = Bytes::make(24, fill)
      let msg = Bytes::make(len, fill)
      assert_eq(
        @crypto.secretbox_seal(msg, nonce~, key~),
        @oracle.sodium_secretbox(msg, nonce, key),
      )
    }
  }
}

///|
test "any flipped byte is refused" {
  let key = @oracle.random(32)
  let nonce = @oracle.random(24)
  let good = @crypto.secretbox_seal(@oracle.random(100), nonce~, key~)
  for i in 0..<good.length() {
    let bad = Bytes::makei(good.length(), j => {
      if i == j {
        good[j] ^ b'\x01'
      } else {
        good[j]
      }
    })
    let refused = try @crypto.secretbox_open(bad, nonce~, key~) catch {
      Forged => true
      _ => false
    } noraise {
      _ => false
    }
    assert_true(refused)
  }
}

///|
test "box matches libsodium" {
  for _ in 0..<50 {
    let theirs = @oracle.sodium_box_keypair()
    let ours = @oracle.sodium_box_keypair()
    let nonce = Bytes::make(24, b'\x00')
    let msg = @oracle.random(32)
    let their_public = theirs[:32].to_owned()
    let our_secret = ours[32:].to_owned()
    let key = @crypto.box_key(their_public~, our_secret~)
    assert_eq(
      @crypto.secretbox_seal(msg, nonce~, key~),
      @oracle.sodium_box(msg, nonce, their_public, our_secret),
    )
    // The server sets bit 255 of its public key as a marker; X25519 ignores it.
    let marked = Bytes::makei(32, i => {
      if i == 31 {
        their_public[i] | b'\x80'
      } else {
        their_public[i]
      }
    })
    assert_eq(@crypto.box_key(their_public=marked, our_secret~), key)
  }
}

///|
test "blake2b matches generichash, keyed and not" {
  for len in 0..<400 {
    let msg = @oracle.random(len)
    let key = @oracle.random(32)
    assert_eq(
      @crypto.blake2b_256(msg, key~),
      @oracle.sodium_generichash(msg, key),
    )
    assert_eq(@crypto.blake2b_256(msg), @oracle.sodium_generichash(msg, b""))
  }
}

///|
test "core ed25519 agrees with crypto_sign" {
  for len in [0, 1, 32, 72, 1000] {
    let msg = @oracle.random(len)
    let out = @oracle.sodium_sign(msg)
    let public_key = @ed25519.PublicKey::from_bytes(out[:32])
    let secret = @ed25519.PrivateKey::from_seed(out[32:64])
    assert_true(public_key.verify(msg, signature=out[96:160]))
    assert_eq(secret.sign(msg), out[96:160].to_owned())
  }
}

///|
/// Gives the value that crypto/portable_test.mbt expects on every backend.
test "long message for the portable test" {
  let key = Bytes::makei(32, i => (i * 7 + 1).to_byte())
  let nonce = Bytes::makei(24, i => (i * 5 + 3).to_byte())
  let msg = Bytes::makei(3001, i => (i * i + i / 256).to_byte())
  inspect(
    @hex.encode(@crypto.blake2b_256(@oracle.sodium_secretbox(msg, nonce, key))),
    content=(
      #|67e637c51a16f17f39f88293240a98043d1692de9dd65c2616f68dad85b69b7c
    ),
  )
}
