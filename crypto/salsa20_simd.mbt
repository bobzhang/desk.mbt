///|
#cfg(any(target="native", target="wasm"))
#inline
fn rotl4(x : V128, n : Int32) -> V128 {
  @simd.v128_or_(@simd.i32x4_shl(x, n), @simd.i32x4_shr_u(x, 32 - n))
}

///|
/// XORs `v` into the 16 bytes at `buf[at]`.
#cfg(any(target="native", target="wasm"))
#inline
fn xor_at(buf : FixedArray[Byte], at : Int32, v : V128) -> Unit {
  @simd.v128_store(buf, at, @simd.v128_xor(@simd.v128_load(buf, at), v))
}

///|
/// Takes four neighbouring words, each holding one lane per block, and XORs them
/// into the same 16 bytes of four consecutive blocks.
#cfg(any(target="native", target="wasm"))
#inline
fn xor_words4(
  buf : FixedArray[Byte],
  at : Int32,
  a : V128,
  b : V128,
  c : V128,
  d : V128,
) -> Unit {
  let ab_low = @simd.i8x16_shuffle(
    a, b, 0, 1, 2, 3, 16, 17, 18, 19, 4, 5, 6, 7, 20, 21, 22, 23,
  )
  let ab_high = @simd.i8x16_shuffle(
    a, b, 8, 9, 10, 11, 24, 25, 26, 27, 12, 13, 14, 15, 28, 29, 30, 31,
  )
  let cd_low = @simd.i8x16_shuffle(
    c, d, 0, 1, 2, 3, 16, 17, 18, 19, 4, 5, 6, 7, 20, 21, 22, 23,
  )
  let cd_high = @simd.i8x16_shuffle(
    c, d, 8, 9, 10, 11, 24, 25, 26, 27, 12, 13, 14, 15, 28, 29, 30, 31,
  )
  xor_at(
    buf,
    at,
    @simd.i8x16_shuffle(
      ab_low, cd_low, 0, 1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 20, 21, 22, 23,
    ),
  )
  xor_at(
    buf,
    at + 64,
    @simd.i8x16_shuffle(
      ab_low, cd_low, 8, 9, 10, 11, 12, 13, 14, 15, 24, 25, 26, 27, 28, 29, 30, 31,
    ),
  )
  xor_at(
    buf,
    at + 128,
    @simd.i8x16_shuffle(
      ab_high, cd_high, 0, 1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 20, 21, 22, 23,
    ),
  )
  xor_at(
    buf,
    at + 192,
    @simd.i8x16_shuffle(
      ab_high, cd_high, 8, 9, 10, 11, 12, 13, 14, 15, 24, 25, 26, 27, 28, 29, 30,
      31,
    ),
  )
}

///|
/// XORs as many groups of four Salsa20 blocks as fit into `buf[at..end]`, and
/// returns how many blocks that was. The block number stays below 2^32 because
/// `buf` is shorter than 2 GB.
#cfg(any(target="native", target="wasm"))
fn salsa20_xor4(
  s : FixedArray[UInt32],
  counter : UInt32,
  buf : FixedArray[Byte],
  at : Int32,
  end : Int32,
) -> Int32 {
  let s0 = @simd.i32x4_splat(s[0])
  let s1 = @simd.i32x4_splat(s[1])
  let s2 = @simd.i32x4_splat(s[2])
  let s3 = @simd.i32x4_splat(s[3])
  let s4 = @simd.i32x4_splat(s[4])
  let s5 = @simd.i32x4_splat(s[5])
  let s6 = @simd.i32x4_splat(s[6])
  let s7 = @simd.i32x4_splat(s[7])
  let s10 = @simd.i32x4_splat(s[10])
  let s11 = @simd.i32x4_splat(s[11])
  let s12 = @simd.i32x4_splat(s[12])
  let s13 = @simd.i32x4_splat(s[13])
  let s14 = @simd.i32x4_splat(s[14])
  let s15 = @simd.i32x4_splat(s[15])
  let mut done = 0
  let mut p = at
  while end - p >= 256 {
    let s8 = @simd.i32x4_add(
      @simd.i32x4_splat(counter + done.reinterpret_as_uint()),
      @simd.i32x4_const(0, 1, 2, 3),
    )
    let mut x0 = s0
    let mut x1 = s1
    let mut x2 = s2
    let mut x3 = s3
    let mut x4 = s4
    let mut x5 = s5
    let mut x6 = s6
    let mut x7 = s7
    let mut x8 = s8
    let mut x9 = @simd.i32x4_splat(0)
    let mut x10 = s10
    let mut x11 = s11
    let mut x12 = s12
    let mut x13 = s13
    let mut x14 = s14
    let mut x15 = s15
    for _ in 0..<10 {
      x4 = @simd.v128_xor(x4, rotl4(@simd.i32x4_add(x0, x12), 7))
      x8 = @simd.v128_xor(x8, rotl4(@simd.i32x4_add(x4, x0), 9))
      x12 = @simd.v128_xor(x12, rotl4(@simd.i32x4_add(x8, x4), 13))
      x0 = @simd.v128_xor(x0, rotl4(@simd.i32x4_add(x12, x8), 18))
      x9 = @simd.v128_xor(x9, rotl4(@simd.i32x4_add(x5, x1), 7))
      x13 = @simd.v128_xor(x13, rotl4(@simd.i32x4_add(x9, x5), 9))
      x1 = @simd.v128_xor(x1, rotl4(@simd.i32x4_add(x13, x9), 13))
      x5 = @simd.v128_xor(x5, rotl4(@simd.i32x4_add(x1, x13), 18))
      x14 = @simd.v128_xor(x14, rotl4(@simd.i32x4_add(x10, x6), 7))
      x2 = @simd.v128_xor(x2, rotl4(@simd.i32x4_add(x14, x10), 9))
      x6 = @simd.v128_xor(x6, rotl4(@simd.i32x4_add(x2, x14), 13))
      x10 = @simd.v128_xor(x10, rotl4(@simd.i32x4_add(x6, x2), 18))
      x3 = @simd.v128_xor(x3, rotl4(@simd.i32x4_add(x15, x11), 7))
      x7 = @simd.v128_xor(x7, rotl4(@simd.i32x4_add(x3, x15), 9))
      x11 = @simd.v128_xor(x11, rotl4(@simd.i32x4_add(x7, x3), 13))
      x15 = @simd.v128_xor(x15, rotl4(@simd.i32x4_add(x11, x7), 18))
      x1 = @simd.v128_xor(x1, rotl4(@simd.i32x4_add(x0, x3), 7))
      x2 = @simd.v128_xor(x2, rotl4(@simd.i32x4_add(x1, x0), 9))
      x3 = @simd.v128_xor(x3, rotl4(@simd.i32x4_add(x2, x1), 13))
      x0 = @simd.v128_xor(x0, rotl4(@simd.i32x4_add(x3, x2), 18))
      x6 = @simd.v128_xor(x6, rotl4(@simd.i32x4_add(x5, x4), 7))
      x7 = @simd.v128_xor(x7, rotl4(@simd.i32x4_add(x6, x5), 9))
      x4 = @simd.v128_xor(x4, rotl4(@simd.i32x4_add(x7, x6), 13))
      x5 = @simd.v128_xor(x5, rotl4(@simd.i32x4_add(x4, x7), 18))
      x11 = @simd.v128_xor(x11, rotl4(@simd.i32x4_add(x10, x9), 7))
      x8 = @simd.v128_xor(x8, rotl4(@simd.i32x4_add(x11, x10), 9))
      x9 = @simd.v128_xor(x9, rotl4(@simd.i32x4_add(x8, x11), 13))
      x10 = @simd.v128_xor(x10, rotl4(@simd.i32x4_add(x9, x8), 18))
      x12 = @simd.v128_xor(x12, rotl4(@simd.i32x4_add(x15, x14), 7))
      x13 = @simd.v128_xor(x13, rotl4(@simd.i32x4_add(x12, x15), 9))
      x14 = @simd.v128_xor(x14, rotl4(@simd.i32x4_add(x13, x12), 13))
      x15 = @simd.v128_xor(x15, rotl4(@simd.i32x4_add(x14, x13), 18))
    }
    xor_words4(
      buf,
      p,
      @simd.i32x4_add(x0, s0),
      @simd.i32x4_add(x1, s1),
      @simd.i32x4_add(x2, s2),
      @simd.i32x4_add(x3, s3),
    )
    xor_words4(
      buf,
      p + 16,
      @simd.i32x4_add(x4, s4),
      @simd.i32x4_add(x5, s5),
      @simd.i32x4_add(x6, s6),
      @simd.i32x4_add(x7, s7),
    )
    xor_words4(
      buf,
      p + 32,
      @simd.i32x4_add(x8, s8),
      x9,
      @simd.i32x4_add(x10, s10),
      @simd.i32x4_add(x11, s11),
    )
    xor_words4(
      buf,
      p + 48,
      @simd.i32x4_add(x12, s12),
      @simd.i32x4_add(x13, s13),
      @simd.i32x4_add(x14, s14),
      @simd.i32x4_add(x15, s15),
    )
    p += 256
    done += 4
  }
  done
}

///|
/// JS and wasm-gc have no vector instructions, so the scalar loop does it all.
#cfg(not(any(target="native", target="wasm")))
fn salsa20_xor4(
  _ : FixedArray[UInt32],
  _ : UInt32,
  _ : FixedArray[Byte],
  _ : Int32,
  _ : Int32,
) -> Int32 {
  0
}
