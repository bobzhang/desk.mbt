///|
#derive(Debug)
pub suberror CryptoError {
  /// A key, nonce or message has the wrong length.
  BadLength(String)
  /// The authentication tag does not match.
  Forged
}

///|
const TAG_LEN : Int32 = 16

///|
/// XORs `buf[at..at + len]` with the XSalsa20 stream from byte 32 on.
/// Returns the first 32 stream bytes, which key Poly1305.
fn xsalsa20_xor(
  key : BytesView,
  nonce : BytesView,
  buf : FixedArray[Byte],
  at : Int32,
  len : Int32,
) -> FixedArray[UInt32] {
  let s = salsa20_state(hsalsa20(key, nonce[:16]))
  s[6] = read_u32(nonce, 16)
  s[7] = read_u32(nonce, 20)
  let x = FixedArray::make(16, 0U)
  let poly_key = FixedArray::make(8, 0U)
  // The first block gives the key, then the first 32 bytes of the message.
  salsa20_rounds(s, x)
  for i in 0..<8 {
    poly_key[i] = x[i] + s[i]
  }
  for i in 0..<len.min(32) {
    let word = x[8 + i / 4] + s[8 + i / 4]
    buf[at + i] = buf[at + i] ^ (word >> (8 * (i % 4))).to_byte()
  }
  if len <= 32 {
    return poly_key
  }
  let blocks = salsa20_xor4(s, 1, buf, at + 32, at + len)
  let mut pos = 32 + blocks * 64
  let mut counter = 1U + blocks.reinterpret_as_uint()
  while pos < len {
    s[8] = counter
    salsa20_rounds(s, x)
    if len - pos >= 64 {
      for i in 0..<16 {
        let p = at + pos + i * 4
        buf.unsafe_write_uint32_le(p, (x[i] + s[i]) ^ load(buf, p))
      }
    } else {
      for i in 0..<(len - pos) {
        let word = x[i / 4] + s[i / 4]
        let p = at + pos + i
        buf[p] = buf[p] ^ (word >> (8 * (i % 4))).to_byte()
      }
    }
    counter += 1
    pos += 64
  }
  poly_key
}

///|
fn check_lengths(key : BytesView, nonce : BytesView) -> Unit raise CryptoError {
  guard key.length() == 32 else { raise BadLength("key") }
  guard nonce.length() == 24 else { raise BadLength("nonce") }
}

///|
/// NaCl `crypto_secretbox`: the 16-byte tag followed by the ciphertext.
pub fn secretbox_seal(
  msg : BytesView,
  nonce~ : BytesView,
  key~ : BytesView,
) -> Bytes raise CryptoError {
  check_lengths(key, nonce)
  let out = FixedArray::make(msg.length() + TAG_LEN, b'\x00')
  out.blit_from_bytesview(TAG_LEN, msg)
  let poly_key = xsalsa20_xor(key, nonce, out, TAG_LEN, msg.length())
  let tag = poly1305(poly_key, out, TAG_LEN, msg.length())
  for i in 0..<4 {
    out.unsafe_write_uint32_le(i * 4, tag[i])
  }
  Bytes::from_array(out)
}

///|
/// Opens what `secretbox_seal` made. Nothing is decrypted before the tag matches.
pub fn secretbox_open(
  boxed : BytesView,
  nonce~ : BytesView,
  key~ : BytesView,
) -> Bytes raise CryptoError {
  check_lengths(key, nonce)
  guard boxed.length() >= TAG_LEN else { raise BadLength("boxed") }
  let poly_key = xsalsa20_xor(key, nonce, [], 0, 0)
  let cipher = boxed[TAG_LEN:]
  let buf = FixedArray::make(cipher.length(), b'\x00')
  buf.blit_from_bytesview(0, cipher)
  let tag = poly1305(poly_key, buf, 0, cipher.length())
  let expected = FixedArray::make(TAG_LEN, b'\x00')
  for i in 0..<4 {
    expected.unsafe_write_uint32_le(i * 4, tag[i])
  }
  guard @subtle.constant_time_compare(
      Bytes::from_array(expected),
      boxed[:TAG_LEN],
    ) ==
    1 else {
    raise Forged
  }
  xsalsa20_xor(key, nonce, buf, 0, cipher.length()) |> ignore
  Bytes::from_array(buf)
}

///|
/// NaCl `crypto_box_beforenm`: the shared key of an X25519 pair.
pub fn box_key(
  their_public~ : BytesView,
  our_secret~ : BytesView,
) -> Bytes raise {
  let secret = @ecdh.PrivateKey::from_bytes(X25519, our_secret)
  let public_key = @ecdh.PublicKey::from_bytes(X25519, their_public)
  hsalsa20(secret.ecdh(public_key), Bytes::make(16, b'\x00'))
}
