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
/// XORs `src` with the XSalsa20 stream from byte 32 on, into `dst[at..]`.
/// Returns the first 32 stream bytes, which key Poly1305.
fn xsalsa20_xor(
  key : BytesView,
  nonce : BytesView,
  src : BytesView,
  dst : FixedArray[Byte],
  at : Int32,
) -> FixedArray[UInt32] {
  let s = salsa20_state(hsalsa20(key, nonce[:16]))
  s[6] = read_u32(nonce, 16)
  s[7] = read_u32(nonce, 20)
  let x = FixedArray::make(16, 0U)
  let poly_key = FixedArray::make(8, 0U)
  let len = src.length()
  let mut counter = 0UL
  // Stream position 32 lines up with message byte 0.
  let mut pos = -32
  while pos < len || counter == 0 {
    s[8] = counter.to_uint()
    s[9] = (counter >> 32).to_uint()
    salsa20_rounds(s, x)
    if pos >= 0 && len - pos >= 64 {
      for i in 0..<16 {
        dst.unsafe_write_uint32_le(
          at + pos + i * 4,
          (x[i] + s[i]) ^ read_u32(src, pos + i * 4),
        )
      }
    } else {
      for i in 0..<16 {
        let word = x[i] + s[i]
        let p = pos + i * 4
        if p < 0 {
          poly_key[i] = word
        } else {
          for j in 0..<4 {
            if p + j < len {
              dst[at + p + j] = src[p + j] ^ (word >> (8 * j)).to_byte()
            }
          }
        }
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
  let poly_key = xsalsa20_xor(key, nonce, msg, out, TAG_LEN)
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
  let poly_key = xsalsa20_xor(key, nonce, b"", [], 0)
  let cipher = boxed[TAG_LEN:]
  let buf = FixedArray::make(cipher.length(), b'\x00')
  buf.blit_from_bytes(0, cipher.data(), cipher.start_offset(), cipher.length())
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
  xsalsa20_xor(key, nonce, cipher, buf, 0) |> ignore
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
