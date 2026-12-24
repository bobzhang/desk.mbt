///|
const P1 : UInt64 = 0x9E3779B185EBCA87

///|
const P2 : UInt64 = 0xC2B2AE3D27D4EB4F

///|
const P3 : UInt64 = 0x165667B19E3779F9

///|
const P4 : UInt64 = 0x85EBCA77C2B2AE63

///|
const P5 : UInt64 = 0x27D4EB2F165667C5

///|
#inline
fn rotl64(x : UInt64, n : Int32) -> UInt64 {
  (x << n) | (x >> (64 - n))
}

///|
#inline
fn xxh_round(acc : UInt64, lane : UInt64) -> UInt64 {
  rotl64(acc + lane * P2, 31) * P1
}

///|
/// XXH64 with seed 0 of `len` bytes from `start`; frames keep its low half.
fn xxh64(data : Bytes, start : Int32, len : Int32) -> UInt64 {
  let end = start + len
  let stripes = len / 32
  let mut at = start + stripes * 32
  let mut h = P5
  if stripes > 0 {
    let lanes = xxh_stripes(data, start, stripes)
    h = rotl64(lanes[0], 1) +
      rotl64(lanes[1], 7) +
      rotl64(lanes[2], 12) +
      rotl64(lanes[3], 18)
    for lane in lanes {
      h = (h ^ xxh_round(0, lane)) * P1 + P4
    }
  }
  h += len.to_uint64()
  while at + 8 <= end {
    h = rotl64(h ^ xxh_round(0, data.unsafe_read_uint64_le(at)), 27) * P1 + P4
    at += 8
  }
  if at + 4 <= end {
    h = rotl64(h ^ (read_u32(data, at).to_uint64() * P1), 23) * P2 + P3
    at += 4
  }
  while at < end {
    h = rotl64(h ^ (data[at].to_uint64() * P5), 11) * P1
    at += 1
  }
  h = (h ^ (h >> 33)) * P2
  h = (h ^ (h >> 29)) * P3
  h ^ (h >> 32)
}

///|
#cfg(not(target="js"))
fn xxh_stripes(
  data : Bytes,
  start : Int32,
  stripes : Int32,
) -> FixedArray[UInt64] {
  let mut a = P1 + P2
  let mut b = P2
  let mut c = 0UL
  let mut d = 0UL - P1
  for i in 0..<stripes {
    let at = start + i * 32
    a = xxh_round(a, data.unsafe_read_uint64_le(at))
    b = xxh_round(b, data.unsafe_read_uint64_le(at + 8))
    c = xxh_round(c, data.unsafe_read_uint64_le(at + 16))
    d = xxh_round(d, data.unsafe_read_uint64_le(at + 24))
  }
  [a, b, c, d]
}

///|
/// JS boxes 64-bit integers, so each lane is worked out in 32-bit halves.
#cfg(target="js")
fn xxh_stripes(
  data : Bytes,
  start : Int32,
  stripes : Int32,
) -> FixedArray[UInt64] {
  [
    xxh_lane(data, start, stripes, P1 + P2),
    xxh_lane(data, start + 8, stripes, P2),
    xxh_lane(data, start + 16, stripes, 0),
    xxh_lane(data, start + 24, stripes, 0UL - P1),
  ]
}

///|
#cfg(target="js")
fn xxh_lane(
  data : Bytes,
  start : Int32,
  stripes : Int32,
  seed : UInt64,
) -> UInt64 {
  let mut hi = (seed >> 32).to_uint()
  let mut lo = seed.to_uint()
  for i in 0..<stripes {
    let at = start + i * 32
    let x = read_u32(data, at)
    let y = read_u32(data, at + 4)
    // acc + lane * P2
    let p = x * 0x27D4EB4F
    let q = mul_high(x, 0x27D4EB4F) + x * 0xC2B2AE3D + y * 0x27D4EB4F
    let l = lo + p
    let h = hi + q + (if l < p { 1U } else { 0 })
    // rotated left by 31, times P1
    let r = (h << 31) | (l >> 1)
    let s = (l << 31) | (h >> 1)
    lo = s * 0x85EBCA87
    hi = mul_high(s, 0x85EBCA87) + s * 0x9E3779B1 + r * 0x85EBCA87
  }
  (hi.to_uint64() << 32) | lo.to_uint64()
}

///|
/// The high half of a 32 by 32 bit product.
#cfg(target="js")
#inline
fn mul_high(a : UInt32, b : UInt32) -> UInt32 {
  let al = a & 0xFFFF
  let ah = a >> 16
  let bl = b & 0xFFFF
  let bh = b >> 16
  let mid = ah * bl + ((al * bl) >> 16)
  let low = (mid & 0xFFFF) + al * bh
  ah * bh + (mid >> 16) + (low >> 16)
}
