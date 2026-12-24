///|
/// Why data could not be decompressed.
#derive(Eq, Debug)
pub(all) suberror ZstdError {
  /// The input ends inside a frame, or is empty.
  Truncated
  /// The input does not start with a Zstandard frame.
  BadMagic
  /// The output would be longer than the caller allows.
  TooLarge
  /// The frame needs a dictionary, which this package does not support.
  Dictionary
  /// The output does not match the checksum in the frame.
  Checksum
  /// The frame breaks the format; the text says where.
  Corrupt(String)
}

///|
const MAX_BLOCK : Int32 = 131072

///|
const MAGIC : UInt32 = 0xFD2FB528

///|
priv struct Decoder {
  data : Bytes
  mut at : Int32
  end : Int32
  limit : Int32
  mut out : FixedArray[Byte]
  mut len : Int32
  // Reused from block to block.
  mut literals : FixedArray[Byte]
  mut literal_count : Int32
  // The frame being decoded: where its output starts and must stop, how long
  // it says its content is (or -1), and its largest block.
  mut origin : Int32
  mut stop : Int32
  mut content : Int32
  mut max_block : Int32
  // What one block of a frame leaves for the next.
  mut rep1 : Int32
  mut rep2 : Int32
  mut rep3 : Int32
  mut huffman : HuffmanTable?
  mut literal_lengths : FseTable?
  mut offsets : FseTable?
  mut match_lengths : FseTable?
}

///|
/// Decompresses one or more Zstandard frames (RFC 8878) into one buffer.
///
/// The input may come from anyone. The output is never longer than `limit`,
/// and memory is taken as output appears, not because a header claims a size:
/// at most twice the output, or a small multiple of the input, plus two blocks
/// of 128 KB. The time taken is bounded by the input and output lengths.
///
/// Frames that need a dictionary are refused. A frame whose window is larger
/// than some decoders allow is accepted, since the output is the window.
pub fn decompress(input : BytesView, limit~ : Int32) -> Bytes raise ZstdError {
  let start = input.start_offset()
  let decoder : Decoder = {
    data: input.data(),
    at: start,
    end: start + input.length(),
    limit,
    out: [],
    len: 0,
    literals: [],
    literal_count: 0,
    origin: 0,
    stop: 0,
    content: -1,
    max_block: MAX_BLOCK,
    rep1: 1,
    rep2: 4,
    rep3: 8,
    huffman: None,
    literal_lengths: None,
    offsets: None,
    match_lengths: None,
  }
  guard limit >= 0 else { raise TooLarge }
  guard input.length() > 0 else { raise Truncated }
  while decoder.at < decoder.end {
    decoder.frame()
  }
  if decoder.len == decoder.out.length() {
    // Nothing else refers to the buffer from here on.
    as_bytes(decoder.out)
  } else {
    Bytes::from_array(decoder.out[:decoder.len])
  }
}

///|
fn Decoder::need(self : Decoder, n : Int32) -> Unit raise ZstdError {
  guard n <= self.end - self.at else { raise Truncated }
}

///|
/// The next `n` bytes, at most four, as a little-endian number.
fn Decoder::number(self : Decoder, n : Int32) -> UInt32 raise ZstdError {
  self.need(n)
  let mut v = 0U
  for i in 0..<n {
    v = v | (self.data[self.at + i].to_uint() << (8 * i))
  }
  self.at += n
  v
}

///|
fn Decoder::frame(self : Decoder) -> Unit raise ZstdError {
  let magic = self.number(4)
  if (magic & 0xFFFFFFF0) == 0x184D2A50 {
    let size = self.number(4)
    guard size <= (self.end - self.at).reinterpret_as_uint() else {
      raise Truncated
    }
    self.at += size.reinterpret_as_int()
    return
  }
  guard magic == MAGIC else { raise BadMagic }
  let descriptor = self.number(1).reinterpret_as_int()
  guard (descriptor & 8) == 0 else { raise Corrupt("reserved frame bit") }
  let single_segment = (descriptor & 0x20) != 0
  let mut max_block = MAX_BLOCK
  if !single_segment {
    let window = self.number(1).reinterpret_as_int()
    let exponent = window >> 3
    if exponent < 7 {
      max_block = (1 << (10 + exponent)) + ((window & 7) << (7 + exponent))
    }
  }
  let dictionary = match descriptor & 3 {
    0 => 0U
    1 => self.number(1)
    2 => self.number(2)
    _ => self.number(4)
  }
  guard dictionary == 0 else { raise Dictionary }
  // The length of the frame's content, or -1.
  let content = match descriptor >> 6 {
    0 => if single_segment { self.number(1).reinterpret_as_int() } else { -1 }
    1 => self.number(2).reinterpret_as_int() + 256
    n => {
      let low = self.number(4)
      let high = if n == 3 { self.number(4) } else { 0 }
      guard high == 0 && low <= 0x7FFFFFFF else { raise TooLarge }
      low.reinterpret_as_int()
    }
  }
  let room = self.limit - self.len
  guard content <= room else { raise TooLarge }
  if single_segment {
    max_block = max_block.min(content)
  }
  self.content = content
  self.max_block = max_block
  self.origin = self.len
  let size = if content >= 0 { content } else { room }
  self.stop = self.origin + size
  if content >= 0 {
    // Believe the header as far as the bytes at hand make it likely.
    self.reserve(size.min((self.end - self.at).min(1 << 26) * 8))
  }
  self.rep1 = 1
  self.rep2 = 4
  self.rep3 = 8
  self.huffman = None
  self.literal_lengths = None
  self.offsets = None
  self.match_lengths = None
  for ;; {
    let header = self.number(3).reinterpret_as_int()
    let size = header >> 3
    guard size <= max_block else { raise Corrupt("block too large") }
    // A block may not pass the end of the content, nor the caller's limit.
    let most = max_block.min(self.stop - self.len)
    let kind = (header >> 1) & 3
    match kind {
      0 | 1 => {
        let stored = if kind == 0 { size } else { 1 }
        self.need(stored)
        guard size <= most else { raise self.overrun(most) }
        self.reserve(size)
        if kind == 0 {
          self.out.blit_from_bytesview(
            self.len,
            self.data[self.at:self.at + size],
          )
        } else if size > 0 {
          self.out.fill(self.data[self.at], start=self.len, end=self.len + size)
        }
        self.at += stored
        self.len += size
      }
      2 => {
        self.need(size)
        self.block(self.at + size, most)
      }
      _ => raise Corrupt("reserved block type")
    }
    if (header & 1) != 0 {
      break
    }
  }
  guard content < 0 || self.len == self.stop else {
    raise Corrupt("content size")
  }
  if (descriptor & 4) != 0 {
    let expected = self.number(4)
    let actual = xxh64(as_bytes(self.out), self.origin, self.len - self.origin)
    guard actual.to_uint() == expected else { raise Checksum }
  }
}

///|
/// The error for a block that gives more than the `most` bytes it may.
fn Decoder::overrun(self : Decoder, most : Int32) -> ZstdError {
  if most == self.max_block {
    Corrupt("block too long")
  } else if self.content >= 0 {
    Corrupt("content size")
  } else {
    TooLarge
  }
}

///|
/// Makes room for `n` more bytes; `stop` is at least that far away.
fn Decoder::reserve(self : Decoder, n : Int32) -> Unit {
  let need = self.len + n
  let have = self.out.length()
  if need > have {
    let twice = if have > self.stop / 2 { self.stop } else { have * 2 }
    let out = FixedArray::make(need.max(twice), b'\x00')
    self.out.blit_to(out, len=self.len)
    self.out = out
  }
}

///|
/// Decodes a compressed block that ends at `end` and gives at most `most`
/// bytes.
fn Decoder::block(
  self : Decoder,
  end : Int32,
  most : Int32,
) -> Unit raise ZstdError {
  self.read_literals(end)
  let data = self.data
  guard self.at < end else { raise Corrupt("no sequences section") }
  let first = data[self.at].to_int()
  self.at += 1
  let count = if first < 128 {
    first
  } else {
    let more = if first < 255 { 1 } else { 2 }
    guard self.at + more <= end else { raise Corrupt("sequence count") }
    let next = data[self.at].to_int()
    let n = if more == 1 {
      ((first - 128) << 8) + next
    } else {
      next + (data[self.at + 1].to_int() << 8) + 0x7F00
    }
    self.at += more
    n
  }
  if count == 0 {
    guard self.at == end else { raise Corrupt("bytes after a block") }
    let n = self.literal_count
    guard n <= most else { raise self.overrun(most) }
    self.reserve(n)
    self.literals.blit_to(self.out, len=n, dst_offset=self.len)
    self.len += n
    return
  }
  guard self.at < end else { raise Corrupt("sequence tables") }
  let modes = data[self.at].to_int()
  self.at += 1
  guard (modes & 3) == 0 else { raise Corrupt("reserved sequence bits") }
  let literal_lengths = self.table(
    modes >> 6,
    end,
    literal_length_codes,
    literal_length_table,
    self.literal_lengths,
  )
  self.literal_lengths = Some(literal_lengths)
  let offsets = self.table(
    (modes >> 4) & 3,
    end,
    offset_codes,
    offset_table,
    self.offsets,
  )
  self.offsets = Some(offsets)
  let match_lengths = self.table(
    (modes >> 2) & 3,
    end,
    match_length_codes,
    match_length_table,
    self.match_lengths,
  )
  self.match_lengths = Some(match_lengths)
  self.reserve(most)
  self.sequences(count, end, literal_lengths, offsets, match_lengths, most)
  self.at = end
}

///|
/// One of the three tables of a sequences section.
fn Decoder::table(
  self : Decoder,
  mode : Int32,
  end : Int32,
  codes : Codes,
  default : FseTable,
  previous : FseTable?,
) -> FseTable raise ZstdError {
  match mode {
    0 => default
    1 => {
      guard self.at < end else { raise Corrupt("sequence tables") }
      let symbol = self.data[self.at].to_int()
      guard symbol < codes.base.length() else { raise Corrupt("sequence code") }
      self.at += 1
      FseTable::single(symbol, codes)
    }
    2 => {
      let (table, next) = FseTable::read(self.data, self.at, end, codes)
      self.at = next
      table
    }
    _ =>
      match previous {
        Some(table) => table
        None => raise Corrupt("no table to repeat")
      }
  }
}

///|
/// Reads the literals section into `literals`.
fn Decoder::read_literals(self : Decoder, end : Int32) -> Unit raise ZstdError {
  guard self.at < end else { raise Corrupt("no literals section") }
  let data = self.data
  let first = data[self.at].to_int()
  let kind = first & 3
  let format = (first >> 2) & 3
  let width = if kind < 2 {
    match format {
      1 => 2
      3 => 3
      _ => 1
    }
  } else {
    match format {
      2 => 4
      3 => 5
      _ => 3
    }
  }
  guard end - self.at >= width else { raise Corrupt("literals header") }
  // The fifth byte only holds the top eight bits of the compressed size.
  let mut header = 0U
  for i in 0..<width.min(4) {
    header = header | (data[self.at + i].to_uint() << (8 * i))
  }
  let fifth = if width == 5 { data[self.at + 4].to_int() } else { 0 }
  self.at += width
  let field = (shift, bits) => {
    ((header >> shift) & ((1U << bits) - 1)).reinterpret_as_int()
  }
  let count = match (kind < 2, format) {
    (true, 1) => field(4, 12)
    (true, 3) => field(4, 20)
    (true, _) => field(3, 5)
    (_, 2) => field(4, 14)
    (_, 3) => field(4, 18)
    _ => field(4, 10)
  }
  guard count <= self.max_block else { raise Corrupt("too many literals") }
  self.literal_count = count
  // Copies of literals may read a little past the last one.
  if self.literals.length() < count + 32 {
    self.literals = FixedArray::make(count + 32, b'\x00')
  }
  if kind == 0 {
    guard end - self.at >= count else { raise Corrupt("literals cut off") }
    self.literals.blit_from_bytesview(0, data[self.at:self.at + count])
    self.at += count
    return
  }
  if kind == 1 {
    guard self.at < end else { raise Corrupt("literals cut off") }
    self.literals.fill(data[self.at], start=0, end=count)
    self.at += 1
    return
  }
  let size = match format {
    2 => field(18, 14)
    3 => field(22, 10) | (fifth << 10)
    _ => field(14, 10)
  }
  guard end - self.at >= size else { raise Corrupt("literals cut off") }
  let stream_end = self.at + size
  let table = if kind == 2 {
    let (table, next) = HuffmanTable::read(data, self.at, stream_end)
    self.at = next
    self.huffman = Some(table)
    table
  } else {
    match self.huffman {
      Some(table) => table
      None => raise Corrupt("no Huffman table to repeat")
    }
  }
  if format == 0 {
    table.decode(data, self.at, stream_end - self.at, self.literals, 0, count)
  } else {
    table.decode4(data, self.at, stream_end, self.literals, count)
  }
  self.at = stream_end
}

///|
/// Decodes and carries out `count` sequences from the bits between the
/// current position and `end`, then appends the literals that are left. There
/// is room for `most` bytes in the output.
fn Decoder::sequences(
  self : Decoder,
  count : Int32,
  end : Int32,
  literal_lengths : FseTable,
  offsets : FseTable,
  match_lengths : FseTable,
  most : Int32,
) -> Unit raise ZstdError {
  let data = self.data
  let start = self.at
  let out = self.out
  let written = as_bytes(out)
  let literals = as_bytes(self.literals)
  let literal_count = self.literal_count
  let ll_slots = literal_lengths.slots
  let of_slots = offsets.slots
  let ml_slots = match_lengths.slots
  let mut pos = stream_bits(data, start, end - start)
  let logs = literal_lengths.log + offsets.log + match_lengths.log
  guard pos >= logs else { raise Corrupt("sequences cut off") }
  let mut ll_state = take(data, start, pos, literal_lengths.log)
  pos -= literal_lengths.log
  let mut of_state = take(data, start, pos, offsets.log)
  pos -= offsets.log
  let mut ml_state = take(data, start, pos, match_lengths.log)
  pos -= match_lengths.log
  let mut rep1 = self.rep1
  let mut rep2 = self.rep2
  let mut rep3 = self.rep3
  let mut to = self.len
  // Matches do not reach into an earlier frame.
  let origin = self.origin
  let stop = to + most
  // Loose copies write up to 7 bytes too many.
  let loose_stop = out.length() - 8
  let mut from = 0
  for left = count; left > 0; left = left - 1 {
    // States are below the table size: that is how tables are built.
    let ll_slot = ll_slots.unsafe_get(ll_state * 2)
    let of_slot = of_slots.unsafe_get(of_state * 2)
    let ml_slot = ml_slots.unsafe_get(ml_state * 2)
    let mut ll = ll_slots.unsafe_get(ll_state * 2 + 1)
    let mut value = of_slots.unsafe_get(of_state * 2 + 1)
    let mut ml = ml_slots.unsafe_get(ml_state * 2 + 1)
    let ll_bits = ll_slot >> 24
    let of_bits = of_slot >> 24
    let ml_bits = ml_slot >> 24
    let bits = ll_bits + of_bits + ml_bits
    guard bits <= pos else { raise Corrupt("sequences cut off") }
    if bits <= WORD_VALID {
      let w = load_top(data, start, pos)
      value += top(w, of_bits)
      let w = w << of_bits
      ml += top(w, ml_bits)
      ll += top(w << ml_bits, ll_bits)
    } else {
      value += take(data, start, pos, of_bits)
      ml += take(data, start, pos - of_bits, ml_bits)
      ll += take(data, start, pos - of_bits - ml_bits, ll_bits)
    }
    pos -= bits
    if left > 1 {
      let ll_bits = (ll_slot >> 16) & 0xff
      let ml_bits = (ml_slot >> 16) & 0xff
      let of_bits = (of_slot >> 16) & 0xff
      let bits = ll_bits + ml_bits + of_bits
      guard bits <= pos else { raise Corrupt("sequences cut off") }
      let w = load_top(data, start, pos)
      ll_state = (ll_slot & 0xffff) + top(w, ll_bits)
      let w = w << ll_bits
      ml_state = (ml_slot & 0xffff) + top(w, ml_bits)
      of_state = (of_slot & 0xffff) +
        (if bits <= WORD_VALID {
          top(w << ml_bits, of_bits)
        } else {
          take(data, start, pos - ll_bits - ml_bits, of_bits)
        })
      pos -= bits
    }
    let mut offset = value - 3
    if value > 3 {
      rep3 = rep2
      rep2 = rep1
      rep1 = offset
    } else {
      // Without literals in between, the last offset itself makes no sense,
      // so the values mean the next ones.
      let which = if ll == 0 { value + 1 } else { value }
      offset = match which {
        1 => rep1
        2 => rep2
        3 => rep3
        _ => rep1 - 1
      }
      if which > 1 {
        if which > 2 {
          rep3 = rep2
        }
        rep2 = rep1
        rep1 = offset
      }
    }
    guard ll <= literal_count - from else { raise Corrupt("literals used up") }
    guard ll + ml <= stop - to else { raise self.overrun(most) }
    let next = to + ll + ml
    if next <= loose_stop {
      copy_loose(literals, from, out, to, ll)
    } else {
      self.literals.blit_to(out, len=ll, src_offset=from, dst_offset=to)
    }
    from += ll
    to += ll
    guard offset > 0 && offset <= to - origin else {
      raise Corrupt("offset too far back")
    }
    if WORD_BYTES == 8 && offset >= 8 && next <= loose_stop {
      copy_loose(written, to - offset, out, to, ml)
    } else {
      copy_match(out, to, offset, ml)
    }
    to = next
  }
  guard pos == 0 else { raise Corrupt("sequences left over") }
  self.rep1 = rep1
  self.rep2 = rep2
  self.rep3 = rep3
  let rest = literal_count - from
  guard rest <= stop - to else { raise self.overrun(most) }
  self.literals.blit_to(out, len=rest, src_offset=from, dst_offset=to)
  self.len = to + rest
}
