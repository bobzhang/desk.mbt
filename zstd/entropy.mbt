// The entropy coding side of compression: tables are made to fit each block
// and used where they pay for their description.

///|
/// Bits written upwards; readers take them from the end.
priv struct BitWriter {
  out : FixedArray[Byte]
  mut to : Int32
  mut held : Word
  mut count : Int32
}

///|
/// Appends the low `n` bits of `v`, at most 24, which must have no others.
#inline
fn BitWriter::put(self : BitWriter, v : Int32, n : Int32) -> Unit {
  let held = self.held | (word(v) << self.count)
  let count = self.count + n
  store(self.out, self.to, held)
  self.to += count >> 3
  self.held = held >> (count & 0x18)
  self.count = count & 7
}

///|
/// Ends a stream that is read backwards and returns the position after it.
fn BitWriter::finish(self : BitWriter) -> Int32 {
  self.put(1, 1)
  self.to + (if self.count > 0 { 1 } else { 0 })
}

///|
/// 256 times the binary logarithm of 1 to 512, to weigh one coding against
/// another. Slot 0 is not used.
let log2 : FixedArray[Int32] = FixedArray::makei(513, i => {
  if i == 0 {
    return 0
  }
  let whole = high_bit(i)
  // Squaring a number in [1, 2) shifts out one more bit of its logarithm.
  let mut x = i << 14 >> whole
  let mut bits = whole
  for _ in 0..<8 {
    x = (x * x) >> 14
    bits = bits << 1
    if x >= 1 << 15 {
      x = x >> 1
      bits = bits | 1
    }
  }
  bits
})

///|
/// Scales counts so that they add up to `1 << log` and none that occurs is
/// lost. There must be at least two symbols and no more than `1 << log`.
fn normalize(
  counts : FixedArray[Int32],
  total : Int32,
  log : Int32,
) -> FixedArray[Int32] {
  let size = 1 << log
  let mut left = size
  let mut largest = 0
  let norm = counts.map(count => {
    if count == 0 {
      0
    } else {
      // Counts are below 2^17 and tables below 2^10.
      let n = ((count * size + total / 2) / total).max(1)
      left -= n
      n
    }
  })
  for s, n in norm {
    if n > norm[largest] {
      largest = s
    }
  }
  if left > 0 {
    norm[largest] += left
  }
  while left < 0 {
    // Take from where one less changes the least.
    let mut most = 0
    for s, n in norm {
      if n > norm[most] {
        most = s
      }
    }
    norm[most] -= 1
    left += 1
  }
  norm
}

///|
/// Writes the description that `FseTable::read` reads.
fn write_counts(
  norm : FixedArray[Int32],
  log : Int32,
  out : FixedArray[Byte],
  to : Int32,
) -> Int32 {
  let bits = BitWriter::{ out, to, held: 0, count: 0, }
  bits.put(log - 5, 4)
  let mut left = 1 << log
  let mut s = 0
  while left > 0 {
    let count = norm[s]
    let n = high_bit(left + 1) + 1
    let short = (1 << n) - 2 - left
    let v = count + 1
    if v < short {
      bits.put(v, n - 1)
    } else if v < 1 << (n - 1) {
      bits.put(v, n)
    } else {
      bits.put(v + short, n)
    }
    left -= count
    s += 1
    if count == 0 {
      let mut zeros = 0
      while norm[s + zeros] == 0 {
        zeros += 1
      }
      s += zeros
      while zeros >= 3 {
        bits.put(3, 2)
        zeros -= 3
      }
      bits.put(zeros, 2)
    }
  }
  bits.to + (if bits.count > 0 { 1 } else { 0 })
}

///|
/// An encoding table. A state is a decoder's state plus the table size; a
/// symbol with n states takes the bits that bring it into [n, 2n), which then
/// says which of the n states to go to.
priv struct FseEncoder {
  log : Int32
  states : FixedArray[Int32]
  // For each symbol: where its states begin in `states`; the same less n; and
  // a number that gives the bits to take when added to a state and shifted
  // by 16.
  begin : FixedArray[Int32]
  first : FixedArray[Int32]
  bits : FixedArray[Int32]
}

///|
/// Also takes counts of -1, as the predefined tables have them.
fn FseEncoder::FseEncoder(
  counts : FixedArray[Int32],
  log : Int32,
) -> FseEncoder {
  let size = 1 << log
  let symbols = counts.length()
  let first = FixedArray::make(symbols, 0)
  let bits = FixedArray::make(symbols, 0)
  let begin = FixedArray::make(symbols, 0)
  let mut sum = 0
  for s, count in counts {
    let n = count.abs()
    begin[s] = sum
    first[s] = sum - n
    if n > 0 {
      let most = if n == 1 { log } else { log - high_bit(n - 1) }
      bits[s] = (most << 16) - (n << most)
    }
    sum += n
  }
  let states = FixedArray::make(size, 0)
  let next = begin.copy()
  for state, s in spread(counts, log) {
    states[next[s]] = size + state
    next[s] += 1
  }
  { log, states, begin, first, bits, }
}

///|
/// A table for a single symbol, which takes no bits.
fn FseEncoder::single(symbols : Int32) -> FseEncoder {
  {
    log: 0,
    states: [1],
    begin: FixedArray::make(symbols, 0),
    first: FixedArray::make(symbols, -1),
    bits: FixedArray::make(symbols, 0),
  }
}

///|
/// Some state that decodes to `s`.
fn FseEncoder::start(self : FseEncoder, s : Int32) -> Int32 {
  self.states[self.begin[s]]
}

///|
/// Writes the bits that take the decoder from the state for `s` returned here
/// to `state`.
#inline
fn FseEncoder::step(
  self : FseEncoder,
  writer : BitWriter,
  state : Int32,
  s : Int32,
) -> Int32 {
  let n = (state + self.bits[s]) >> 16
  writer.put(state & ((1 << n) - 1), n)
  self.states[(state >> n) + self.first[s]]
}

///|
/// Writes a literals section to the start of `out` and returns its end.
fn write_literals(
  literals : FixedArray[Byte],
  count : Int32,
  out : FixedArray[Byte],
) -> Int32 {
  let counts = FixedArray::make(256, 0)
  for i in 0..<count {
    let s = literals.unsafe_get(i).to_int()
    counts.unsafe_set(s, counts.unsafe_get(s) + 1)
  }
  if count > 3 && counts[literals[0].to_int()] == count {
    let to = write_plain_header(1, count, out)
    out[to] = literals[0]
    return to + 1
  }
  if write_huffman(literals, count, counts, out) is Some(to) {
    return to
  }
  let to = write_plain_header(0, count, out)
  literals.blit_to(out, len=count, dst_offset=to)
  to + count
}

///|
fn write_plain_header(
  kind : Int32,
  count : Int32,
  out : FixedArray[Byte],
) -> Int32 {
  if count < 32 {
    out[0] = (kind | (count << 3)).to_byte()
    1
  } else if count < 4096 {
    out[0] = (kind | 4 | (count << 4)).to_byte()
    out[1] = (count >> 4).to_byte()
    2
  } else {
    out[0] = (kind | 12 | (count << 4)).to_byte()
    out[1] = (count >> 4).to_byte()
    out[2] = (count >> 12).to_byte()
    3
  }
}

///|
/// Writes a section with Huffman coded literals, unless that saves too little
/// to be worth decoding.
fn write_huffman(
  literals : FixedArray[Byte],
  count : Int32,
  counts : FixedArray[Int32],
  out : FixedArray[Byte],
) -> Int32? {
  guard count >= 24 else { return None }
  let lengths = code_lengths(counts)
  let mut last = 255
  while counts[last] == 0 {
    last -= 1
  }
  let mut log = 0
  let mut total = 0
  for s in 0..<=last {
    log = log.max(lengths[s])
    total += counts[s] * lengths[s]
  }
  guard (total >> 3) + 16 + (count >> 6) < count else { return None }
  let weights = FixedArray::makei(last + 1, s => {
    if lengths[s] == 0 {
      0
    } else {
      log + 1 - lengths[s]
    }
  })
  let streams = if count < 256 { 1 } else { 4 }
  let width = if count < 1024 { 3 } else if count < 16384 { 4 } else { 5 }
  let to = write_weights(weights, last, out, width)
  guard to > 0 else { return None }
  // Codes in the order of the decoder's table; each is `code | length << 16`.
  let codes = FixedArray::make(256, 0)
  let mut start = 0
  for w in 1..<=log {
    for s, weight in weights {
      if weight == w {
        codes[s] = (start >> (w - 1)) | ((log + 1 - w) << 16)
        start += 1 << (w - 1)
      }
    }
  }
  let source = as_bytes(literals)
  let end = if streams == 1 {
    write_stream(source, 0, count, codes, out, to)
  } else {
    let part = (count + 3) / 4
    let mut end = to + 6
    for i in 0..<4 {
      let start = end
      end = write_stream(
        source,
        i * part,
        count.min((i + 1) * part),
        codes,
        out,
        start,
      )
      if i < 3 {
        // At most 11 bits for each of 32768 literals.
        out[to + 2 * i] = (end - start).to_byte()
        out[to + 2 * i + 1] = ((end - start) >> 8).to_byte()
      }
    }
    end
  }
  let size = end - width
  guard size < count else { return None }
  let (format, bits) = match width {
    3 => (if streams == 1 { 0 } else { 1 }, 10)
    4 => (2, 14)
    _ => (3, 18)
  }
  // Kind, format, count and size, 40 bits at most.
  let head = 2 | (format << 2) | (count << 4) | (size << (bits + 4))
  for i in 0..<width.min(4) {
    out[i] = (head >> (8 * i)).to_byte()
  }
  if width == 5 {
    out[4] = (size >> 10).to_byte()
  }
  Some(end)
}

///|
/// Lengths of a complete prefix code of at most `HUFFMAN_MAX_LOG` bits. There
/// must be at least two symbols.
fn code_lengths(counts : FixedArray[Int32]) -> FixedArray[Int32] {
  // Counts are below 2^18, so a symbol fits below them.
  let order : Array[Int32] = []
  for s, count in counts {
    if count > 0 {
      order.push((count << 8) | s)
    }
  }
  order.sort()
  let n = order.length()
  // Leaves come first, then the inner nodes; both in order of weight.
  let weight = FixedArray::makei(2 * n - 1, i => {
    if i < n {
      order[i] >> 8
    } else {
      0
    }
  })
  let parent = FixedArray::make(2 * n - 1, 0)
  let mut leaf = 0
  let mut inner = n
  for node in n..<(2 * n - 1) {
    for _ in 0..<2 {
      let least = if leaf < n &&
        (inner == node || weight[leaf] <= weight[inner]) {
        leaf += 1
        leaf - 1
      } else {
        inner += 1
        inner - 1
      }
      weight[node] += weight[least]
      parent[least] = node
    }
  }
  let depth = FixedArray::make(2 * n - 1, 0)
  for i = 2 * n - 3; i >= 0; i = i - 1 {
    depth[i] = depth[parent[i]] + 1
  }
  // Cut the codes that are too long, and count the code space that is used in
  // units of the longest ones.
  let space = 1 << HUFFMAN_MAX_LOG
  let mut used = 0
  for i in 0..<n {
    depth[i] = depth[i].min(HUFFMAN_MAX_LOG)
    used += space >> depth[i]
  }
  // Make the rarest symbols that can still take it longer, until all fit.
  let mut i = 0
  while used > space {
    if depth[i] == HUFFMAN_MAX_LOG {
      i += 1
    } else {
      depth[i] += 1
      used -= space >> depth[i]
    }
  }
  // Hand out what that left over, to the most frequent ones first.
  while used < space {
    for i = n - 1; i >= 0; i = i - 1 {
      if space >> depth[i] <= space - used {
        used += space >> depth[i]
        depth[i] -= 1
      }
    }
  }
  let lengths = FixedArray::make(256, 0)
  for i in 0..<n {
    lengths[order[i] & 0xff] = depth[i]
  }
  lengths
}

///|
/// Writes the first `n` weights, the last one being implied, and returns the
/// position after them; 0 if the format cannot express them.
fn write_weights(
  weights : FixedArray[Int32],
  n : Int32,
  out : FixedArray[Byte],
  to : Int32,
) -> Int32 {
  let counts = FixedArray::make(HUFFMAN_MAX_LOG + 1, 0)
  let mut kinds = 0
  for i in 0..<n {
    let w = weights[i]
    if counts[w] == 0 {
      kinds += 1
    }
    counts[w] += 1
  }
  if n > 1 && kinds > 1 {
    let log = (high_bit(n) - 1).max(5).min(weight_codes.max_log)
    let norm = normalize(counts, n, log)
    let start = write_counts(norm, log, out, to + 1)
    let encoder = FseEncoder(norm, log)
    let writer = BitWriter::{ out, to: start, held: 0, count: 0, }
    // Two states take turns; the final weights are what they start from.
    let mut state = encoder.start(weights[n - 1])
    let mut other = encoder.start(weights[n - 2])
    for i = n - 3; i >= 0; i = i - 1 {
      let next = encoder.step(writer, state, weights[i])
      state = other
      other = next
    }
    // `other` belongs to the first weight.
    writer.put(state - (1 << log), log)
    writer.put(other - (1 << log), log)
    let end = writer.finish()
    let size = end - to - 1
    if size < 128 && (n > 128 || size < (n + 1) / 2) {
      out[to] = size.to_byte()
      return end
    }
  }
  if n > 128 {
    return 0
  }
  out[to] = (127 + n).to_byte()
  for i = 0; i < n; i = i + 2 {
    // `weights` also holds the implied one, so there is one after `i`.
    let low = if i + 1 < n { weights[i + 1] } else { 0 }
    out[to + 1 + i / 2] = ((weights[i] << 4) | low).to_byte()
  }
  to + 1 + (n + 1) / 2
}

///|
/// Writes one stream of literals, the last one first, and returns its end.
fn write_stream(
  literals : Bytes,
  from : Int32,
  end : Int32,
  codes : FixedArray[Int32],
  out : FixedArray[Byte],
  to : Int32,
) -> Int32 {
  let mut held = word(0)
  let mut count = 0
  let mut to = to
  let mut at = end
  let put = i => {
    let code = codes.unsafe_get(literals.unsafe_get(i).to_int())
    held = held | (word(code & 0xffff) << count)
    count += code >> 16
  }
  while at > from {
    if at - from >= HUFFMAN_STEP {
      put(at - 1)
      put(at - 2)
      if WORD_BYTES == 8 {
        put(at - 3)
        put(at - 4)
        put(at - 5)
      }
      at -= HUFFMAN_STEP
    } else {
      put(at - 1)
      at -= 1
    }
    store(out, to, held)
    to += count >> 3
    held = held >> (count & -8)
    count = count & 7
  }
  held = held | (word(1) << count)
  store(out, to, held)
  to + 1
}

///|
/// The smallest code whose range holds `v`: the last base that is not above.
fn code_table(codes : Codes, from : Int32, n : Int32) -> FixedArray[Int32] {
  let table = FixedArray::make(n, 0)
  let mut code = 0
  for i in 0..<n {
    while code + 1 < codes.base.length() && codes.base[code + 1] <= i + from {
      code += 1
    }
    table[i] = code
  }
  table
}

///|
let short_literal_lengths : FixedArray[Int32] = code_table(
  literal_length_codes, 0, 64,
)

///|
let short_match_lengths : FixedArray[Int32] = code_table(
  match_length_codes, 3, 128,
)

///|
#inline
fn literal_length_code(n : Int32) -> Int32 {
  if n < 64 {
    short_literal_lengths.unsafe_get(n)
  } else {
    high_bit(n) + 19
  }
}

///|
#inline
fn match_length_code(n : Int32) -> Int32 {
  if n < 131 {
    short_match_lengths.unsafe_get(n - 3)
  } else {
    high_bit(n - 3) + 36
  }
}

///|
/// How to code one of the three numbers in a sequence: the mode, the table,
/// and where its description, written at `to`, ends.
fn choose_table(
  counts : FixedArray[Int32],
  total : Int32,
  codes : Codes,
  default : FixedArray[Int32],
  default_encoder : FseEncoder,
  out : FixedArray[Byte],
  to : Int32,
) -> (Int32, FseEncoder, Int32) {
  let mut kinds = 0
  let mut only = 0
  let mut plain = 0
  for s, count in counts {
    if count > 0 {
      kinds += 1
      only = s
      // Offsets stay below code 24, so the predefined tables have them all.
      plain += count * ((default_encoder.log << 8) - log2[default[s].abs()])
    }
  }
  if kinds == 1 {
    if plain <= 8 << 8 {
      return (0, default_encoder, to)
    }
    out[to] = only.to_byte()
    return (1, FseEncoder::single(counts.length()), to + 1)
  }
  let mut log = (high_bit(total) - 1).max(5).min(codes.max_log)
  while 1 << log < kinds {
    log += 1
  }
  let norm = normalize(counts, total, log)
  let end = write_counts(norm, log, out, to)
  let mut fitted = (end - to) << 11
  for s, count in counts {
    if count > 0 {
      fitted += count * ((log << 8) - log2[norm[s]])
    }
  }
  if plain <= fitted {
    (0, default_encoder, to)
  } else {
    (2, FseEncoder(norm, log), end)
  }
}

///|
let literal_length_encoder : FseEncoder = FseEncoder(literal_length_default, 6)

///|
let match_length_encoder : FseEncoder = FseEncoder(match_length_default, 6)

///|
let offset_encoder : FseEncoder = FseEncoder(offset_default, 5)

///|
/// Writes the sequences section from `to` on and returns its end.
fn Encoder::write_sequences(self : Encoder, to : Int32) -> Int32 {
  let { packed: out, count, literal_lengths, match_lengths, offsets, .. } = self
  let mut to = to
  if count < 128 {
    out[to] = count.to_byte()
    to += 1
  } else if count < 0x7F00 {
    out[to] = ((count >> 8) + 128).to_byte()
    out[to + 1] = count.to_byte()
    to += 2
  } else {
    out[to] = b'\xFF'
    out[to + 1] = (count - 0x7F00).to_byte()
    out[to + 2] = ((count - 0x7F00) >> 8).to_byte()
    to += 3
  }
  if count == 0 {
    return to
  }
  let ll_counts = FixedArray::make(literal_length_codes.base.length(), 0)
  let ml_counts = FixedArray::make(match_length_codes.base.length(), 0)
  let of_counts = FixedArray::make(offset_codes.base.length(), 0)
  for i in 0..<count {
    ll_counts[literal_length_code(literal_lengths[i])] += 1
    ml_counts[match_length_code(match_lengths[i])] += 1
    of_counts[high_bit(offsets[i])] += 1
  }
  let modes = to
  let (ll_mode, ll, to) = choose_table(
    ll_counts,
    count,
    literal_length_codes,
    literal_length_default,
    literal_length_encoder,
    out,
    to + 1,
  )
  let (of_mode, of_, to) = choose_table(
    of_counts, count, offset_codes, offset_default, offset_encoder, out, to,
  )
  let (ml_mode, ml, to) = choose_table(
    ml_counts, count, match_length_codes, match_length_default, match_length_encoder,
    out, to,
  )
  out[modes] = ((ll_mode << 6) | (of_mode << 4) | (ml_mode << 2)).to_byte()
  let writer = BitWriter::{ out, to, held: 0, count: 0, }
  // Backwards, the reader being a decoder that goes forwards.
  let mut ll_state = 0
  let mut of_state = 0
  let mut ml_state = 0
  for i = count - 1; i >= 0; i = i - 1 {
    let literals = literal_lengths.unsafe_get(i)
    let len = match_lengths.unsafe_get(i)
    let offset = offsets.unsafe_get(i)
    let ll_code = literal_length_code(literals)
    let ml_code = match_length_code(len)
    let of_code = high_bit(offset)
    if i == count - 1 {
      ll_state = ll.start(ll_code)
      of_state = of_.start(of_code)
      ml_state = ml.start(ml_code)
    } else {
      of_state = of_.step(writer, of_state, of_code)
      ml_state = ml.step(writer, ml_state, ml_code)
      ll_state = ll.step(writer, ll_state, ll_code)
    }
    writer.put(
      literals - literal_length_codes.base[ll_code],
      literal_length_codes.extra[ll_code],
    )
    writer.put(
      len - match_length_codes.base[ml_code],
      match_length_codes.extra[ml_code],
    )
    writer.put(offset - (1 << of_code), of_code)
  }
  writer.put(ml_state - (1 << ml.log), ml.log)
  writer.put(of_state - (1 << of_.log), of_.log)
  writer.put(ll_state - (1 << ll.log), ll.log)
  writer.finish()
}
