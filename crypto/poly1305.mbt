///|
/// Poly1305 over `data[offset..offset + len]`, in radix 2^26.
/// The tag is written to `out[at..at + 16]`.
fn poly1305(
  key : FixedArray[UInt32],
  data : FixedArray[Byte],
  offset : Int32,
  len : Int32,
) -> FixedArray[UInt32] {
  let r0 = key[0] & 0x3ffffff
  let r1 = ((key[0] >> 26) | (key[1] << 6)) & 0x3ffff03
  let r2 = ((key[1] >> 20) | (key[2] << 12)) & 0x3ffc0ff
  let r3 = ((key[2] >> 14) | (key[3] << 18)) & 0x3f03fff
  let r4 = (key[3] >> 8) & 0x00fffff
  let s1 = r1 * 5
  let s2 = r2 * 5
  let s3 = r3 * 5
  let s4 = r4 * 5
  let mut h0 = 0U
  let mut h1 = 0U
  let mut h2 = 0U
  let mut h3 = 0U
  let mut h4 = 0U
  let last = FixedArray::make(16, b'\x00')
  let mut pos = 0
  while pos < len {
    let (block, at, high) = if len - pos >= 16 {
      (data, offset + pos, 1U << 24)
    } else {
      data.blit_to(last, len=len - pos, src_offset=offset + pos)
      last[len - pos] = b'\x01'
      (last, 0, 0U)
    }
    let t0 = load(block, at)
    let t1 = load(block, at + 4)
    let t2 = load(block, at + 8)
    let t3 = load(block, at + 12)
    h0 += t0 & 0x3ffffff
    h1 += ((t0 >> 26) | (t1 << 6)) & 0x3ffffff
    h2 += ((t1 >> 20) | (t2 << 12)) & 0x3ffffff
    h3 += ((t2 >> 14) | (t3 << 18)) & 0x3ffffff
    h4 += (t3 >> 8) | high
    let d0 = mul(h0, r0) + mul(h1, s4) + mul(h2, s3) + mul(h3, s2) + mul(h4, s1)
    let d1 = mul(h0, r1) + mul(h1, r0) + mul(h2, s4) + mul(h3, s3) + mul(h4, s2)
    let d2 = mul(h0, r2) + mul(h1, r1) + mul(h2, r0) + mul(h3, s4) + mul(h4, s3)
    let d3 = mul(h0, r3) + mul(h1, r2) + mul(h2, r1) + mul(h3, r0) + mul(h4, s4)
    let d4 = mul(h0, r4) + mul(h1, r3) + mul(h2, r2) + mul(h3, r1) + mul(h4, r0)
    h0 = d0.to_uint() & 0x3ffffff
    let d1 = d1 + (d0 >> 26)
    h1 = d1.to_uint() & 0x3ffffff
    let d2 = d2 + (d1 >> 26)
    h2 = d2.to_uint() & 0x3ffffff
    let d3 = d3 + (d2 >> 26)
    h3 = d3.to_uint() & 0x3ffffff
    let d4 = d4 + (d3 >> 26)
    h4 = d4.to_uint() & 0x3ffffff
    h0 += (d4 >> 26).to_uint() * 5
    h1 += h0 >> 26
    h0 = h0 & 0x3ffffff
    pos += 16
  }
  // Full carry, then subtract p and keep the result without branching.
  let mut c = h1 >> 26
  h1 = h1 & 0x3ffffff
  h2 += c
  c = h2 >> 26
  h2 = h2 & 0x3ffffff
  h3 += c
  c = h3 >> 26
  h3 = h3 & 0x3ffffff
  h4 += c
  c = h4 >> 26
  h4 = h4 & 0x3ffffff
  h0 += c * 5
  c = h0 >> 26
  h0 = h0 & 0x3ffffff
  h1 += c
  let mut g0 = h0 + 5
  c = g0 >> 26
  g0 = g0 & 0x3ffffff
  let mut g1 = h1 + c
  c = g1 >> 26
  g1 = g1 & 0x3ffffff
  let mut g2 = h2 + c
  c = g2 >> 26
  g2 = g2 & 0x3ffffff
  let mut g3 = h3 + c
  c = g3 >> 26
  g3 = g3 & 0x3ffffff
  let g4 = h4 + c - (1U << 26)
  let take_g = (g4 >> 31) - 1
  let keep_h = take_g ^ 0xffffffff
  h0 = (h0 & keep_h) | (g0 & take_g)
  h1 = (h1 & keep_h) | (g1 & take_g)
  h2 = (h2 & keep_h) | (g2 & take_g)
  h3 = (h3 & keep_h) | (g3 & take_g)
  h4 = (h4 & keep_h) | (g4 & take_g)
  let tag = FixedArray::make(4, 0U)
  let mut f = (h0 | (h1 << 26)).to_uint64() + key[4].to_uint64()
  tag[0] = f.to_uint()
  f = ((h1 >> 6) | (h2 << 20)).to_uint64() + key[5].to_uint64() + (f >> 32)
  tag[1] = f.to_uint()
  f = ((h2 >> 12) | (h3 << 14)).to_uint64() + key[6].to_uint64() + (f >> 32)
  tag[2] = f.to_uint()
  f = ((h3 >> 18) | (h4 << 8)).to_uint64() + key[7].to_uint64() + (f >> 32)
  tag[3] = f.to_uint()
  tag
}

///|
#inline
fn mul(a : UInt32, b : UInt32) -> UInt64 {
  a.to_uint64() * b.to_uint64()
}

///|
#inline
fn load(b : FixedArray[Byte], i : Int32) -> UInt32 {
  b[i].to_uint() |
  (b[i + 1].to_uint() << 8) |
  (b[i + 2].to_uint() << 16) |
  (b[i + 3].to_uint() << 24)
}
