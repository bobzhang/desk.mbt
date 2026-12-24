///|
fn content_of(name : String) -> Bytes raise {
  let frame = frame_of(name)
  @zstd.decompress(frame, limit=1 << 21)
}

///|
fn frame_of(name : String) -> Bytes raise {
  for vector in vectors {
    if vector.0 == name {
      return @base64.decode(vector.1, ignore_whitespace=true)
    }
  }
  fail("no vector \{name}")
}

///|
/// What comes of `frame`, as text.
fn outcome(frame : Bytes, limit~ : Int32 = 1 << 21) -> String {
  let content = @zstd.decompress(frame, limit~) catch {
    Truncated => return "Truncated"
    BadMagic => return "BadMagic"
    TooLarge => return "TooLarge"
    Dictionary => return "Dictionary"
    Checksum => return "Checksum"
    Corrupt(where_) => return "Corrupt: \{where_}"
  }
  "\{content.length()} bytes"
}

///|
test "frames made by the zstd command" {
  for vector in vectors {
    let (name, _, length, digest) = vector
    let frame = frame_of(name)
    // The limit may be reached but not passed, and need not be a guess.
    let content = @zstd.decompress(frame, limit=length) catch {
      e => fail("\{name}: \{Repr(e)}")
    }
    assert_eq(content.length(), length, msg=name)
    assert_eq(@hex.encode(@sha256.sum256(content)), digest, msg=name)
    if length > 0 {
      assert_eq(outcome(frame, limit=length - 1), "TooLarge", msg=name)
    }
  }
}

///|
test "a frame inside a larger buffer" {
  let frame = frame_of("html, level 3")
  let buffer = b"before" + frame + b"after"
  assert_eq(
    @zstd.decompress(buffer[6:6 + frame.length()], limit=5000),
    content_of("html, level 3"),
  )
}

///|
test "every cut is noticed" {
  for name in ["empty", "one byte", "html, level 3", "zeros", "two frames"] {
    let frame = frame_of(name)
    for n in 0..<frame.length() {
      let result = outcome(frame[:n].to_owned())
      // The first of two frames may stand alone.
      if result != "Truncated" {
        assert_eq((name, result), ("two frames", "400 bytes"))
      }
    }
  }
}

///|
test "a wrong checksum" {
  let frame = frame_of("html, level 19")
  let n = frame.length()
  let wrong = Bytes::makei(n, i => {
    if i == n - 2 {
      frame[i] ^ 1
    } else {
      frame[i]
    }
  })
  inspect(outcome(wrong), content="Checksum")
}

///|
test "headers that are refused" {
  let head = b"\x28\xB5\x2F\xFD"
  inspect(outcome(b""), content="Truncated")
  inspect(outcome(b"\x28\xB5\x2F"), content="Truncated")
  inspect(outcome(b"hello, world"), content="BadMagic")
  // Garbage behind a good frame.
  inspect(outcome(frame_of("one byte") + b"hello"), content="BadMagic")
  // A skippable frame of 4 GB.
  inspect(outcome(b"\x50\x2A\x4D\x18\xFF\xFF\xFF\xFFx"), content="Truncated")
  // The reserved bit, and a dictionary's number.
  inspect(
    outcome(head + b"\x28\x00\x01\x00\x00"),
    content="Corrupt: reserved frame bit",
  )
  inspect(outcome(head + b"\x21\x07\x00\x01\x00\x00"), content="Dictionary")
  // Number 0 means none.
  inspect(outcome(head + b"\x21\x00\x00\x01\x00\x00"), content="0 bytes")
  // 4 GB of content, and more than that.
  inspect(
    outcome(head + b"\xA0\xFF\xFF\xFF\xFF\x01\x00\x00", limit=0x7FFFFFFF),
    content="TooLarge",
  )
  inspect(
    outcome(head + b"\xE0\x01\x00\x00\x00\x01\x00\x00\x00\x01\x00\x00"),
    content="TooLarge",
  )
  // A window of 3.75 TB with an empty block; nothing is allocated for it.
  inspect(outcome(head + b"\x00\xFF\x01\x00\x00"), content="0 bytes")
  // Less and more content than the header says.
  inspect(
    outcome(head + b"\x20\x05\x01\x00\x00"),
    content="Corrupt: content size",
  )
  inspect(
    outcome(head + b"\x20\x05\x18\x00\x00abc\x19\x00\x00def"),
    content="Corrupt: content size",
  )
  // Reserved block type, and a block larger than the window.
  inspect(
    outcome(head + b"\x00\x58\x07\x00\x00"),
    content="Corrupt: reserved block type",
  )
  inspect(
    outcome(head + b"\x00\x00\x0B\x20\x00x"),
    content="Corrupt: block too large",
  )
  inspect(outcome(b"", limit=-1), content="TooLarge")
}

///|
test "runs stop at the limit" {
  // Blocks of 128 KB in four bytes each: 128 MB in 4 KB.
  let blocks = b"\x02\x00\x10x".repeat(1000)
  let bomb = b"\x28\xB5\x2F\xFD\x00\x58" + blocks + b"\x01\x00\x00"
  inspect(outcome(bomb, limit=1_000_000), content="TooLarge")
  inspect(outcome(bomb, limit=131072 * 1000), content="131072000 bytes")
}

///|
test "matches do not reach into another frame" {
  // Made with `zstd -D` and 200 bytes of raw dictionary, which leaves no trace
  // in the frame: its only match starts before its own content.
  let frame = @hex.decode("28b52ffd20cb5d000020fd6162630100c4256584")
  inspect(outcome(frame), content="Corrupt: offset too far back")
  let other = @zstd.compress(content_of("noise")[:200])
  inspect(outcome(other + frame), content="Corrupt: offset too far back")
}

///|
test "the longest codes" {
  // One literal and one sequence, whose three codes each always give the
  // largest number: 62 bits of ones behind them.
  let block = b"\x08x\x01\x54\x23\x1E\x34" + b"\xFF".repeat(7) + b"\x7F"
  let head = b"\x28\xB5\x2F\xFD\x00\x58"
  let size = [(5 | (block.length() << 3)).to_byte(), 0, 0]
  inspect(
    outcome(head + Bytes::from_array(size) + block),
    content="Corrupt: literals used up",
  )
}

///|
test "damaged frames" {
  let rand = @samples.generator(b"damage")
  let mut survived = 0
  let mut refused = 0
  for vector in vectors {
    let (name, _, length, _) = vector
    let frame = frame_of(name)
    // Large contents take their share of the time.
    let rounds = if length > 50_000 { 20 } else { 250 }
    let limit = length + 1000
    for _ in 0..<rounds {
      let damaged = frame.to_fixedarray()
      let n = damaged.length()
      for _ in 0..<=rand.int(limit=3) {
        let at = rand.int(limit=n)
        match rand.int(limit=3) {
          0 => damaged[at] = damaged[at] ^ (1 << rand.int(limit=8)).to_byte()
          1 => damaged[at] = rand.int(limit=256).to_byte()
          _ => {
            // Bytes from elsewhere in the frame.
            let from = rand.int(limit=n)
            let len = rand.int(limit=20).min(n - at).min(n - from)
            damaged.blit_to(damaged, len~, src_offset=from, dst_offset=at)
          }
        }
      }
      let cut = if rand.int(limit=8) == 0 { rand.int(limit=n + 1) } else { n }
      let content = @zstd.decompress(Bytes::from_array(damaged[:cut]), limit~) catch {
        _ => {
          refused += 1
          continue
        }
      }
      assert_true(content.length() <= limit)
      survived += 1
    }
  }
  // The same on every backend.
  inspect(
    "\{refused} refused, \{survived} passed",
    content=(
      #|5012 refused, 378 passed
    ),
  )
}

///|
test "random bytes behind good headers" {
  let rand = @samples.generator(b"noise")
  let mut survived = 0
  for round in 0..<6000 {
    let n = rand.int(limit=200)
    let body = Bytes::makei(n, _ => rand.int(limit=256).to_byte())
    let size = [n & 0xff, n >> 5]
    // A frame without content size, then half of the time one compressed block.
    let head = b"\x28\xB5\x2F\xFD\x00\x58"
    let block = Bytes::from_array([
      (5 | ((size[0] & 31) << 3)).to_byte(),
      size[1].to_byte(),
      0,
    ])
    let input = match round % 4 {
      0 => body
      1 => head + body
      _ => head + block + body
    }
    let content = @zstd.decompress(input, limit=100_000) catch { _ => continue }
    assert_true(content.length() <= 100_000)
    survived += 1
  }
  inspect(
    survived,
    content=(
      #|1
    ),
  )
}
