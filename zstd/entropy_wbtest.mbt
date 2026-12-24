///|
test "XXH64 of every length" {
  // The specification's examples, and enough lengths for every tail.
  let sum = (s : Bytes) => xxh64(s, 0, s.length()).to_string(radix=16)
  inspect(sum(b""), content="ef46db3751d8e999")
  inspect(sum(b"a"), content="d24ec4f1a98c6e5b")
  inspect(sum(b"abc"), content="44bc2cf5ad770999")
  let data = @samples.text(300)
  let mut all = 0UL
  for n in 0..<290 {
    all = rotl64(all, 1) ^ xxh64(data, n % 7, n)
  }
  inspect(
    all,
    content=(
      #|12157613241196955221
    ),
  )
}

///|
test "table descriptions read back" {
  let rand = @samples.generator(b"tables")
  for _ in 0..<3000 {
    let codes = [literal_length_codes, match_length_codes, offset_codes][rand.int(
        limit=3,
      )]
    let symbols = codes.base.length()
    // Few or many symbols, even or lopsided.
    let some = rand.int(limit=symbols) + 1
    let most = 1 << rand.int(limit=12)
    let counts = FixedArray::makei(symbols, i => {
      if rand.int(limit=symbols) < some {
        rand.int(limit=rand.int(limit=most) + 1)
      } else {
        i / (symbols - 1)
      }
    })
    counts[rand.int(limit=symbols - 1)] += 1
    let kinds = counts.iter().filter(c => c > 0).count()
    guard kinds > 1 else { continue }
    let total = counts.iter().fold(init=0, (a, b) => a + b)
    let mut log = 5 + rand.int(limit=codes.max_log - 4)
    while 1 << log < kinds {
      log += 1
    }
    let norm = normalize(counts, total, log)
    assert_eq(norm.iter().fold(init=0, (a, b) => a + b), 1 << log)
    for s, count in counts {
      assert_eq(count > 0, norm[s] > 0)
    }
    let out = FixedArray::make(200, b'\x00')
    let end = write_counts(norm, log, out, 3)
    let data = Bytes::from_array(out)
    let (table, next) = FseTable::read(data, 3, end, codes)
    assert_eq(next, end)
    assert_eq(table.slots, FseTable::build(norm, log, codes).slots)
  }
}

///|
test "code lengths are complete and bounded" {
  let check = (counts : FixedArray[Int32]) => {
    let lengths = code_lengths(counts)
    let mut used = 0
    for s, n in lengths {
      assert_eq(n > 0, counts[s] > 0)
      assert_true(n <= 11)
      if n > 0 {
        used += 2048 >> n
      }
    }
    assert_eq(used, 2048)
  }
  // Fibonacci numbers make the longest codes.
  let fibonacci = FixedArray::make(256, 0)
  fibonacci[0] = 1
  fibonacci[1] = 1
  for i in 2..<25 {
    fibonacci[i] = fibonacci[i - 1] + fibonacci[i - 2]
  }
  check(fibonacci)
  // All symbols, one of them nearly always.
  check(FixedArray::makei(256, i => if i == 77 { 130_000 } else { 1 }))
  let rand = @samples.generator(b"lengths")
  for _ in 0..<1000 {
    let most = 1 << rand.int(limit=16)
    let counts = FixedArray::makei(256, _ => {
      rand.int(limit=rand.int(limit=rand.int(limit=most) + 1) + 1)
    })
    counts[3] += 1
    counts[200] += 1
    check(counts)
  }
}

///|
test "bits taken from a stream" {
  let rand = @samples.generator(b"bits")
  let data = Bytes::makei(60, _ => rand.int(limit=256).to_byte())
  for _ in 0..<5000 {
    let n = rand.int(limit=32)
    let pos = n + rand.int(limit=50 * 8 - n + 1)
    let mut expected = 0
    for i = pos - 1; i >= pos - n; i = i - 1 {
      expected = (expected << 1) | ((data[9 + i / 8].to_int() >> (i % 8)) & 1)
    }
    assert_eq(take(data, 9, pos, n), expected)
  }
}

///|
/// Puts a block that was made by hand into a frame of `size` bytes.
fn frame_of_block(encoder : Encoder, packed : Int32, size : Int32) -> Bytes {
  let out = FixedArray::make(12 + packed, b'\x00')
  out.unsafe_write_uint32_le(0, MAGIC)
  out[4] = b'\xA0'
  out.unsafe_write_uint32_le(5, size.reinterpret_as_uint())
  let header = 5 | (packed << 3)
  for i in 0..<3 {
    out[9 + i] = (header >> (8 * i)).to_byte()
  }
  encoder.packed.blit_to(out, len=packed, dst_offset=12)
  Bytes::from_array(out)
}

///|
test "as many sequences as a block can hold" {
  let content = b"abcd".repeat(MAX_BLOCK / 4)
  let encoder = Encoder(content, 0, MAX_BLOCK)
  for at = 4; at < MAX_BLOCK; at = at + 4 {
    encoder.emit(if at == 4 { 0 } else { at }, at, 4, 4)
  }
  assert_eq(encoder.count, 32767)
  let to = write_literals(
    encoder.literals,
    encoder.literal_count,
    encoder.packed,
  )
  let end = encoder.write_sequences(to)
  let frame = frame_of_block(encoder, end, MAX_BLOCK)
  assert_true(decompress(frame, limit=MAX_BLOCK) == content)
}

///|
test "few sequences of many kinds" {
  // Every length code once or twice, so that a small table would be too small
  // for them, and every place an offset can have among the last ones.
  let rand = @samples.generator(b"kinds")
  let size = MAX_BLOCK
  for _ in 0..<50 {
    let content = FixedArray::makei(size, _ => rand.int(limit=256).to_byte())
    let plan = []
    let mut at = 3000
    let recent = [1, 4, 8]
    for i in 0..<(36 + rand.int(limit=30)) {
      let literals = if i % 3 == 0 {
        0
      } else {
        literal_length_codes.base[rand.int(limit=28)]
      }
      let len = match_length_codes.base[i % 45] + rand.int(limit=2)
      let offset = match rand.int(limit=8) {
        0 => recent[0]
        1 => recent[1]
        2 => recent[2]
        3 => (recent[0] - 1).max(1)
        _ => rand.int(limit=at) + 1
      }
      if at + literals + len > size {
        break
      }
      plan.push((at, at + literals, offset, len))
      at += literals
      for j in at..<(at + len) {
        content[j] = content[j - offset]
      }
      at += len
      if offset != recent[0] {
        recent[2] = recent[1]
        recent[1] = recent[0]
        recent[0] = offset
      }
    }
    let content = Bytes::from_array(content[:at])
    let encoder = Encoder(content, 0, at)
    for i, step in plan {
      encoder.emit(if i == 0 { 0 } else { step.0 }, step.1, step.2, step.3)
    }
    let to = write_literals(
      encoder.literals,
      encoder.literal_count,
      encoder.packed,
    )
    let end = encoder.write_sequences(to)
    guard end < at else { continue }
    assert_true(
      decompress(frame_of_block(encoder, end, at), limit=at) == content,
    )
  }
}
