///|
let blake2b_iv : ReadOnlyArray[UInt64] = [
  0x6a09e667f3bcc908, 0xbb67ae8584caa73b, 0x3c6ef372fe94f82b, 0xa54ff53a5f1d36f1,
  0x510e527fade682d1, 0x9b05688c2b3e6c1f, 0x1f83d9abfb41bd6b, 0x5be0cd19137e2179,
]

///|
let blake2b_sigma : ReadOnlyArray[ReadOnlyArray[Int32]] = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
  [14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3],
  [11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4],
  [7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8],
  [9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13],
  [2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9],
  [12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11],
  [13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10],
  [6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5],
  [10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0],
]

///|
fn rotr64(x : UInt64, n : Int32) -> UInt64 {
  (x >> n) | (x << (64 - n))
}

///|
fn blake2b_block(
  h : FixedArray[UInt64],
  block : FixedArray[Byte],
  count : UInt64,
  is_last : Bool,
) -> Unit {
  let m = FixedArray::makei(16, i => {
    let lo = load(block, i * 8).to_uint64()
    lo | (load(block, i * 8 + 4).to_uint64() << 32)
  })
  let v = FixedArray::makei(16, i => {
    if i < 8 {
      h[i]
    } else {
      blake2b_iv[i - 8]
    }
  })
  v[12] = v[12] ^ count
  if is_last {
    v[14] = v[14] ^ 0xffffffffffffffff
  }
  fn mix(a : Int32, b : Int32, c : Int32, d : Int32, x : UInt64, y : UInt64) {
    v[a] = v[a] + v[b] + x
    v[d] = rotr64(v[d] ^ v[a], 32)
    v[c] = v[c] + v[d]
    v[b] = rotr64(v[b] ^ v[c], 24)
    v[a] = v[a] + v[b] + y
    v[d] = rotr64(v[d] ^ v[a], 16)
    v[c] = v[c] + v[d]
    v[b] = rotr64(v[b] ^ v[c], 63)
  }

  for round in 0..<12 {
    let s = blake2b_sigma[round % 10]
    mix(0, 4, 8, 12, m[s[0]], m[s[1]])
    mix(1, 5, 9, 13, m[s[2]], m[s[3]])
    mix(2, 6, 10, 14, m[s[4]], m[s[5]])
    mix(3, 7, 11, 15, m[s[6]], m[s[7]])
    mix(0, 5, 10, 15, m[s[8]], m[s[9]])
    mix(1, 6, 11, 12, m[s[10]], m[s[11]])
    mix(2, 7, 8, 13, m[s[12]], m[s[13]])
    mix(3, 4, 9, 14, m[s[14]], m[s[15]])
  }
  for i in 0..<8 {
    h[i] = h[i] ^ v[i] ^ v[i + 8]
  }
}

///|
/// BLAKE2b with a 32-byte digest and an optional key of up to 64 bytes,
/// which is libsodium's `crypto_generichash`.
pub fn blake2b_256(
  data : BytesView,
  key~ : BytesView = b"",
) -> Bytes raise CryptoError {
  guard key.length() <= 64 else { raise BadLength("key") }
  let h = FixedArray::makei(8, i => blake2b_iv[i])
  h[0] = h[0] ^ (0x01010020UL | (key.length().to_uint64() << 8))
  // A key counts as a first block of its own, padded with zeros.
  let prefix = if key.length() > 0 { 128 } else { 0 }
  let total = prefix + data.length()
  let block = FixedArray::make(128, b'\x00')
  let mut pos = 0
  while pos < total || pos == 0 {
    for i in 0..<128 {
      let p = pos + i
      block[i] = if p < key.length() && prefix > 0 {
        key[p]
      } else if p >= prefix && p < total {
        data[p - prefix]
      } else {
        b'\x00'
      }
    }
    let end = if pos + 128 < total { pos + 128 } else { total }
    blake2b_block(h, block, end.to_uint64(), end == total)
    pos += 128
  }
  let out = FixedArray::make(32, b'\x00')
  for i in 0..<4 {
    out.unsafe_write_uint64_le(i * 8, h[i])
  }
  Bytes::from_array(out)
}
