///|
/// Twenty Salsa20 rounds from `s` into `x`, without the final feed-forward.
fn salsa20_rounds(s : FixedArray[UInt32], x : FixedArray[UInt32]) -> Unit {
  let mut x0 = s[0]
  let mut x1 = s[1]
  let mut x2 = s[2]
  let mut x3 = s[3]
  let mut x4 = s[4]
  let mut x5 = s[5]
  let mut x6 = s[6]
  let mut x7 = s[7]
  let mut x8 = s[8]
  let mut x9 = s[9]
  let mut x10 = s[10]
  let mut x11 = s[11]
  let mut x12 = s[12]
  let mut x13 = s[13]
  let mut x14 = s[14]
  let mut x15 = s[15]
  for _ in 0..<10 {
    x4 = x4 ^ rotl(x0 + x12, 7)
    x8 = x8 ^ rotl(x4 + x0, 9)
    x12 = x12 ^ rotl(x8 + x4, 13)
    x0 = x0 ^ rotl(x12 + x8, 18)
    x9 = x9 ^ rotl(x5 + x1, 7)
    x13 = x13 ^ rotl(x9 + x5, 9)
    x1 = x1 ^ rotl(x13 + x9, 13)
    x5 = x5 ^ rotl(x1 + x13, 18)
    x14 = x14 ^ rotl(x10 + x6, 7)
    x2 = x2 ^ rotl(x14 + x10, 9)
    x6 = x6 ^ rotl(x2 + x14, 13)
    x10 = x10 ^ rotl(x6 + x2, 18)
    x3 = x3 ^ rotl(x15 + x11, 7)
    x7 = x7 ^ rotl(x3 + x15, 9)
    x11 = x11 ^ rotl(x7 + x3, 13)
    x15 = x15 ^ rotl(x11 + x7, 18)
    x1 = x1 ^ rotl(x0 + x3, 7)
    x2 = x2 ^ rotl(x1 + x0, 9)
    x3 = x3 ^ rotl(x2 + x1, 13)
    x0 = x0 ^ rotl(x3 + x2, 18)
    x6 = x6 ^ rotl(x5 + x4, 7)
    x7 = x7 ^ rotl(x6 + x5, 9)
    x4 = x4 ^ rotl(x7 + x6, 13)
    x5 = x5 ^ rotl(x4 + x7, 18)
    x11 = x11 ^ rotl(x10 + x9, 7)
    x8 = x8 ^ rotl(x11 + x10, 9)
    x9 = x9 ^ rotl(x8 + x11, 13)
    x10 = x10 ^ rotl(x9 + x8, 18)
    x12 = x12 ^ rotl(x15 + x14, 7)
    x13 = x13 ^ rotl(x12 + x15, 9)
    x14 = x14 ^ rotl(x13 + x12, 13)
    x15 = x15 ^ rotl(x14 + x13, 18)
  }
  x[0] = x0
  x[1] = x1
  x[2] = x2
  x[3] = x3
  x[4] = x4
  x[5] = x5
  x[6] = x6
  x[7] = x7
  x[8] = x8
  x[9] = x9
  x[10] = x10
  x[11] = x11
  x[12] = x12
  x[13] = x13
  x[14] = x14
  x[15] = x15
}

///|
#inline
fn rotl(x : UInt32, n : Int32) -> UInt32 {
  (x << n) | (x >> (32 - n))
}

///|
#inline
fn read_u32(b : BytesView, i : Int32) -> UInt32 {
  b[i].to_uint() |
  (b[i + 1].to_uint() << 8) |
  (b[i + 2].to_uint() << 16) |
  (b[i + 3].to_uint() << 24)
}

///|
/// Salsa20 input block for a 32-byte key; words 6 to 9 start as zero.
fn salsa20_state(key : BytesView) -> FixedArray[UInt32] {
  let s = FixedArray::make(16, 0U)
  s[0] = 0x61707865
  s[5] = 0x3320646e
  s[10] = 0x79622d32
  s[15] = 0x6b206574
  for i in 0..<4 {
    s[1 + i] = read_u32(key, i * 4)
    s[11 + i] = read_u32(key, 16 + i * 4)
  }
  s
}

///|
/// HSalsa20: derives a 32-byte key from a 32-byte key and a 16-byte input.
fn hsalsa20(key : BytesView, input : BytesView) -> Bytes {
  let s = salsa20_state(key)
  for i in 0..<4 {
    s[6 + i] = read_u32(input, i * 4)
  }
  let x = FixedArray::make(16, 0U)
  salsa20_rounds(s, x)
  let out = FixedArray::make(32, b'\x00')
  let picks : FixedArray[Int32] = [0, 5, 10, 15, 6, 7, 8, 9]
  for i in 0..<8 {
    out.unsafe_write_uint32_le(i * 4, x[picks[i]])
  }
  Bytes::from_array(out)
}
