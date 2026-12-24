///|
fn check_round_trip(content : Bytes) -> Int32 raise {
  let frame = @zstd.compress(content)
  let n = content.length()
  assert_true(frame.length() <= n + 13 + n / 131072 * 3)
  assert_true(@zstd.decompress(frame, limit=n) == content)
  frame.length()
}

///|
test "every short length" {
  let prose = @samples.text(700)
  let zeros = Bytes::make(700, 0)
  for n in 0..<700 {
    ignore(check_round_trip(prose[:n].to_owned()))
    ignore(check_round_trip(zeros[:n].to_owned()))
  }
}

///|
test "lengths around a block, and the header's fields" {
  let data = @samples.text(3 * 131072)
  for
    size in [65535, 65536, 65791, 65792, 131071, 131072, 131073, 262144, 262145] {
    ignore(check_round_trip(data[:size].to_owned()))
  }
}

///|
test "a view into a larger buffer" {
  let data = @samples.text(5000)
  let frame = @zstd.compress(data[1234:4321])
  assert_true(@zstd.decompress(frame, limit=5000) == data[1234:4321].to_owned())
}

///|
test "mixed data" {
  let rand = @samples.generator(b"mixed")
  for _ in 0..<600 {
    ignore(check_round_trip(@samples.mixed(rand, 30_000)))
  }
  for _ in 0..<8 {
    ignore(check_round_trip(@samples.mixed(rand, 600_000)))
  }
}

///|
test "literals that are all the same" {
  let rand = @samples.generator(b"same")
  let noise = Bytes::makei(2000, _ => rand.int(limit=256).to_byte())
  // The second block is made of pieces of the first and nothing but x.
  let mut content = Bytes::make(131072 - 2000, 0) + noise
  for _ in 0..<100 {
    let at = rand.int(limit=1700)
    content = content + noise[at:at + 300].to_owned() + b"xxx"
  }
  assert_true(check_round_trip(content) < 2000 + 600)
}

///|
/// Close to `zstd -3`. The names give the level that made the other number.
test "useful ratios" {
  let sizes = []
  for vector in vectors {
    let (name, _, length, _) = vector
    if length > 1000 {
      let ours = check_round_trip(content_of(name))
      sizes.push(
        "\{length} -> \{ours}, zstd \{frame_of(name).length()}: \{name}",
      )
    }
  }
  inspect(
    sizes.join("\n"),
    content=(
      #|1866 -> 728, zstd 742: html, level 1
      #|1866 -> 728, zstd 740: html, level 3
      #|1866 -> 728, zstd 727: html, level 19
      #|2304 -> 94, zstd 72: cursor, level 19
      #|15000 -> 5593, zstd 5557: prose, level 1
      #|40000 -> 13747, zstd 12743: prose, level 19
      #|150000 -> 21805, zstd 21464: log, level 3
      #|140000 -> 20401, zstd 14972: log, level 19
      #|199244 -> 28893, zstd 20843: log, level 22, stream
      #|8000 -> 4060, zstd 4060: records, level 1
      #|24000 -> 11739, zstd 9147: records, level 19
      #|1286000 -> 3392, zstd 3396: far match, long window
      #|3000 -> 3010, zstd 3014: noise
      #|3000 -> 3010, zstd 3009: noise, stream
      #|1000000 -> 41, zstd 54: zeros
      #|300000 -> 21, zstd 30: zeros, stream
      #|441214 -> 357, zstd 411: runs
      #|9000 -> 3707, zstd 3956: skewed
      #|6000 -> 3515, zstd 3519: small alphabet
      #|1866 -> 728, zstd 1237: fast mode
      #|20000 -> 2984, zstd 3469: small window
      #|2266 -> 891, zstd 1003: two frames
    ),
  )
}

///|
test "longer than the window" {
  // Noise that comes back after more than 8 MB, and after less.
  let rand = @samples.generator(b"window")
  let noise = Bytes::makei(1000, _ => rand.int(limit=256).to_byte())
  let gap = Bytes::make((8 << 20) - 500, b'.')
  let content = noise + gap + noise + gap[:300_000].to_owned() + noise
  let size = check_round_trip(content)
  // Twice the noise is stored, not three times.
  assert_true(size > 2000 && size < 3000)
}
