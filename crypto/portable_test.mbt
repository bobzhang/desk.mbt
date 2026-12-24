///|
/// Expected values from libsodium 1.0.22 (the `vector` package prints them).
test "fixed vectors on every backend" {
  let key = Bytes::makei(32, i => (i * 7 + 1).to_byte())
  let nonce = Bytes::makei(24, i => (i * 5 + 3).to_byte())
  let msg = Bytes::makei(150, i => (i * 3).to_byte())
  assert_eq(
    @hex.encode(@crypto.secretbox_seal(msg, nonce~, key~)),
    "29da3af82964c9a730db2fbd62a2656baa5d079ba38ff5da27541dd040a00f79d1e7fd580d50c938ad193bfc78b8b4485df3b5ac2050f3a19dc11d2521dcdd94bf78752a857cb627c2634965e55ff8db2f3249cbef21c04af67992849b0675cf7e91192d4871f3fa25c45bd1b962ad27b97659c214952f8e59f9667b4ff7c792ec58473fe54b4ca55c06bd3de687852b8d7ea3acb1ab5fce5f421b27c2070ac865ee8f0591c2",
  )
  assert_eq(
    @hex.encode(@crypto.blake2b_256(msg, key~)),
    "cd81558f796ffc518da24f92c50c34292309b88293736c75dff1ce37eb809dc3",
  )
}

///|
/// Long enough for several groups of blocks in the vector code, plus a tail.
test "long message on every backend" {
  let key = Bytes::makei(32, i => (i * 7 + 1).to_byte())
  let nonce = Bytes::makei(24, i => (i * 5 + 3).to_byte())
  let msg = Bytes::makei(3001, i => (i * i + i / 256).to_byte())
  let boxed = @crypto.secretbox_seal(msg, nonce~, key~)
  assert_eq(
    @hex.encode(@crypto.blake2b_256(boxed)),
    "67e637c51a16f17f39f88293240a98043d1692de9dd65c2616f68dad85b69b7c",
  )
  assert_eq(@crypto.secretbox_open(boxed, nonce~, key~), msg)
}
