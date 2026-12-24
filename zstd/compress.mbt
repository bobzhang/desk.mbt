///|
/// The window of a frame too long to be a single segment. RFC 8878 asks
/// decoders to support 8 MB, so that is also the longest single segment.
const WINDOW_LOG : Int32 = 23

///|
/// Compresses `input` into one Zstandard frame, which says how long the
/// content is and has no checksum.
///
/// Blocks that do not get shorter are stored as they are, so the result is at
/// most 13 bytes longer than the input, plus 3 for every 128 KB.
pub fn compress(input : BytesView) -> Bytes {
  let data = input.data()
  let start = input.start_offset()
  let len = input.length()
  let end = start + len
  let blocks = len / MAX_BLOCK + 1
  let out = FixedArray::make(len + 16 + 3 * blocks, b'\x00')
  out.unsafe_write_uint32_le(0, MAGIC)
  let mut to = 6
  if len > 1 << WINDOW_LOG {
    out[4] = b'\x80'
    out[5] = ((WINDOW_LOG - 10) << 3).to_byte()
    out.unsafe_write_uint32_le(6, len.reinterpret_as_uint())
    to = 10
  } else if len < 256 {
    out[4] = b'\x20'
    out[5] = len.to_byte()
  } else if len < 65536 + 256 {
    out[4] = b'\x60'
    out[5] = (len - 256).to_byte()
    out[6] = ((len - 256) >> 8).to_byte()
    to = 7
  } else {
    out[4] = b'\xA0'
    out.unsafe_write_uint32_le(5, len.reinterpret_as_uint())
    to = 9
  }
  let encoder = Encoder(data, start, end)
  let mut at = start
  for ;; {
    let size = (end - at).min(MAX_BLOCK)
    let last = if at + size == end { 1 } else { 0 }
    let header = (kind, n) => {
      out[to] = (last | (kind << 1) | (n << 3)).to_byte()
      out[to + 1] = (n >> 5).to_byte()
      out[to + 2] = (n >> 13).to_byte()
    }
    if size > 3 &&
      data.range_equal(data, start=at, other_start=at + 1, len=size - 1) {
      header(1, size)
      out[to + 3] = data[at]
      to += 4
    } else {
      let packed = encoder.block(at, at + size)
      if packed > 0 {
        header(2, packed)
        encoder.packed.blit_to(out, len=packed, dst_offset=to + 3)
        to += 3 + packed
      } else {
        header(0, size)
        out.blit_from_bytesview(to + 3, data[at:at + size])
        to += 3 + size
      }
    }
    at += size
    if last == 1 {
      break
    }
  }
  Bytes::from_array(out[:to])
}

///|
priv struct Encoder {
  data : Bytes
  start : Int32
  // Where eight, and five, bytes with a given hash were last seen. Zero also
  // stands for never; what is found is always compared.
  long_log : Int32
  longs : FixedArray[Int32]
  short_log : Int32
  shorts : FixedArray[Int32]
  // The sequences of the current block, and the literals between them.
  literals : FixedArray[Byte]
  mut literal_count : Int32
  literal_lengths : FixedArray[Int32]
  match_lengths : FixedArray[Int32]
  offsets : FixedArray[Int32]
  mut count : Int32
  // The decoder's last three offsets.
  mut rep1 : Int32
  mut rep2 : Int32
  mut rep3 : Int32
  // The finished block.
  packed : FixedArray[Byte]
}

///|
/// The shortest match the finder reports.
const MIN_MATCH : Int32 = 4

///|
fn Encoder::Encoder(data : Bytes, start : Int32, end : Int32) -> Encoder {
  let len = end - start
  let block = len.min(MAX_BLOCK)
  let log = if len < 128 { 6 } else { high_bit(len) }
  let long_log = log.min(17)
  let short_log = log.min(16)
  let sequences = block / MIN_MATCH + 1
  {
    data,
    start,
    long_log,
    longs: FixedArray::make(1 << long_log, 0),
    short_log,
    shorts: FixedArray::make(1 << short_log, 0),
    literals: FixedArray::make(block + 32, b'\x00'),
    literal_count: 0,
    literal_lengths: FixedArray::make(sequences, 0),
    match_lengths: FixedArray::make(sequences, 0),
    offsets: FixedArray::make(sequences, 0),
    count: 0,
    rep1: 1,
    rep2: 4,
    rep3: 8,
    // A sequence covers at least four bytes and never takes more than eleven,
    // a literal at most two; the rest is for headers and tables.
    packed: FixedArray::make(block * 3 + 1024, b'\x00'),
  }
}

///|
/// Compresses one block into `packed` and returns its length, or 0 if the
/// block does not get shorter.
fn Encoder::block(self : Encoder, at : Int32, end : Int32) -> Int32 {
  let size = end - at
  // Not even one match would pay for the headers.
  if size < 12 {
    return 0
  }
  let { rep1, rep2, rep3, .. } = self
  self.literal_count = 0
  self.count = 0
  self.find(at, end)
  let to = write_literals(self.literals, self.literal_count, self.packed)
  let to = if to < size { self.write_sequences(to) } else { to }
  if to < size {
    to
  } else {
    // A stored block leaves the decoder's offsets alone.
    self.rep1 = rep1
    self.rep2 = rep2
    self.rep3 = rep3
    0
  }
}

///|
/// Splits a block into literals and matches. At every position the finder
/// tries the last offset one byte further on, then an earlier place with the
/// same eight bytes, then one with the same five; it takes the first that
/// matches, and moves faster the longer it has found nothing.
fn Encoder::find(self : Encoder, block : Int32, end : Int32) -> Unit {
  let { data, start, longs, shorts, long_log, short_log, .. } = self
  let window = 1 << WINDOW_LOG
  // Hashes read eight bytes, one position ahead.
  let stop = end - 9
  let mut anchor = block
  let mut at = block.max(start + 1)
  while at <= stop {
    let low = read_u32(data, at)
    let high = read_u32(data, at + 4)
    let long = hash_long(low, high, long_log)
    let short = hash_short(low, high, short_log)
    let far = longs.unsafe_get(long)
    let near = shorts.unsafe_get(short)
    longs.unsafe_set(long, at)
    shorts.unsafe_set(short, at)
    let rep = self.rep1
    let mut from = 0
    let mut len = 0
    if rep <= at + 1 - start &&
      read_u32(data, at + 1 - rep) == ((low >> 8) | (high << 24)) {
      at += 1
      from = at - rep
      len = 4 + common(data, from + 4, at + 4, end)
    } else {
      if far >= start &&
        far < at &&
        at - far < window &&
        same8(data, far, low, high) {
        from = far
        len = 8 + common(data, from + 8, at + 8, end)
      } else if near >= start &&
        near < at &&
        at - near < window &&
        read_u32(data, near) == low {
        // Eight equal bytes one position on are worth a literal.
        let low = (low >> 8) | (high << 24)
        let high = read_u32(data, at + 5)
        let long = hash_long(low, high, long_log)
        let next = longs.unsafe_get(long)
        longs.unsafe_set(long, at + 1)
        if next >= start &&
          next <= at &&
          at + 1 - next < window &&
          same8(data, next, low, high) {
          at += 1
          from = next
          len = 8 + common(data, from + 8, at + 8, end)
        } else {
          from = near
          len = 4 + common(data, from + 4, at + 4, end)
        }
      } else {
        at += 1 + ((at - anchor) >> 8)
        continue
      }
      while at > anchor &&
            from > start &&
            data.unsafe_get(at - 1) == data.unsafe_get(from - 1) {
        at -= 1
        from -= 1
        len += 1
      }
    }
    self.emit(anchor, at, at - from, len)
    let middle = at + 2
    at += len
    anchor = at
    if at <= stop {
      self.note(middle)
      self.note(at - 2)
      // Records often go back to the offset before the last.
      while at <= stop &&
            self.rep2 <= at - start &&
            read_u32(data, at) == read_u32(data, at - self.rep2) {
        let rep = self.rep2
        let len = 4 + common(data, at - rep + 4, at + 4, end)
        self.note(at)
        self.emit(at, at, rep, len)
        at += len
        anchor = at
      }
    }
  }
  let rest = end - anchor
  self.literals.blit_from_bytesview(self.literal_count, data[anchor:end])
  self.literal_count += rest
}

///|
/// Adds the literals from `anchor` to `at` and a match there.
fn Encoder::emit(
  self : Encoder,
  anchor : Int32,
  at : Int32,
  offset : Int32,
  len : Int32,
) -> Unit {
  let literals = at - anchor
  let to = self.literal_count
  // The finder stops eight bytes before the end, so reading on is fine.
  copy_loose(self.data, anchor, self.literals, to, literals)
  self.literal_count = to + literals
  let { rep1, rep2, rep3, .. } = self
  // The place of the offset among the decoder's last three, where 4 is none.
  // Without literals the first place means the second, and so on.
  let place = if offset == rep1 && literals > 0 {
    1
  } else if offset == rep2 {
    2
  } else if offset == rep3 {
    3
  } else if literals == 0 && offset == rep1 - 1 {
    4
  } else {
    0
  }
  if place != 1 {
    if place != 2 {
      self.rep3 = rep2
    }
    self.rep2 = rep1
    self.rep1 = offset
  }
  let value = if place == 0 {
    offset + 3
  } else if literals == 0 {
    place - 1
  } else {
    place
  }
  let i = self.count
  self.literal_lengths[i] = literals
  self.match_lengths[i] = len
  self.offsets[i] = value
  self.count = i + 1
}

///|
/// How many bytes from `a` and from `b` on are equal, up to `end`.
#cfg(any(target="native", target="wasm"))
fn common(data : Bytes, a : Int32, b : Int32, end : Int32) -> Int32 {
  let mut n = 0
  while b + n + 8 <= end {
    let x = data.unsafe_read_uint64_le(a + n) ^
      data.unsafe_read_uint64_le(b + n)
    if x != 0 {
      return n + (x.ctz() >> 3)
    }
    n += 8
  }
  while b + n < end && data.unsafe_get(a + n) == data.unsafe_get(b + n) {
    n += 1
  }
  n
}

///|
#cfg(not(any(target="native", target="wasm")))
fn common(data : Bytes, a : Int32, b : Int32, end : Int32) -> Int32 {
  let mut n = 0
  while b + n < end && data.unsafe_get(a + n) == data.unsafe_get(b + n) {
    n += 1
  }
  n
}

///|
/// Eight bytes are held as two little-endian halves, which suits all backends.
#inline
fn same8(data : Bytes, at : Int32, low : UInt32, high : UInt32) -> Bool {
  read_u32(data, at) == low && read_u32(data, at + 4) == high
}

///|
#inline
fn hash_long(low : UInt32, high : UInt32, log : Int32) -> Int32 {
  ((((low * 0x9E3779B1) ^ high) * 0x85EBCA77) >> (32 - log)).reinterpret_as_int()
}

///|
/// Leaves out the last three of the eight bytes.
#inline
fn hash_short(low : UInt32, high : UInt32, log : Int32) -> Int32 {
  hash_long(low, high & 0xff, log)
}

///|
/// Remembers a position for both lengths.
#inline
fn Encoder::note(self : Encoder, at : Int32) -> Unit {
  let low = read_u32(self.data, at)
  let high = read_u32(self.data, at + 4)
  self.longs.unsafe_set(hash_long(low, high, self.long_log), at)
  self.shorts.unsafe_set(hash_short(low, high, self.short_log), at)
}
