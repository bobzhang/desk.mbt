// Huffman coded literals, RFC 8878 section 4.2.

///|
const HUFFMAN_MAX_LOG : Int32 = 11

///|
/// Indexed by the next `log` bits; each entry is `symbol << 8 | bits`.
priv struct HuffmanTable {
  log : Int32
  entries : FixedArray[Int32]
}

///|
/// Reads the description of a table from `at` and returns it with the
/// position after it.
fn HuffmanTable::read(
  data : Bytes,
  at : Int32,
  end : Int32,
) -> (HuffmanTable, Int32) raise ZstdError {
  guard at < end else { raise Corrupt("Huffman table cut off") }
  let head = data[at].to_int()
  let at = at + 1
  let weights = FixedArray::make(256, 0)
  if head >= 128 {
    let n = head - 127
    let next = at + (n + 1) / 2
    guard next <= end else { raise Corrupt("Huffman table cut off") }
    for i in 0..<n {
      let pair = data[at + i / 2].to_int()
      weights[i] = if i % 2 == 0 { pair >> 4 } else { pair & 15 }
    }
    (HuffmanTable::build(weights, n), next)
  } else {
    let next = at + head
    guard next <= end else { raise Corrupt("Huffman table cut off") }
    let (table, stream) = FseTable::read(data, at, next, weight_codes)
    let n = read_weights(data, stream, next - stream, table, weights)
    (HuffmanTable::build(weights, n), next)
  }
}

///|
/// Decodes weights with two states that take turns. The stream ends when a
/// state asks for more bits than are left; the other state then still holds
/// one weight.
fn read_weights(
  data : Bytes,
  start : Int32,
  len : Int32,
  table : FseTable,
  weights : FixedArray[Int32],
) -> Int32 raise ZstdError {
  let { log, slots, } = table
  let mut pos = stream_bits(data, start, len)
  guard pos >= 2 * log else { raise Corrupt("Huffman weights cut off") }
  let mut state = take(data, start, pos, log)
  let mut other = take(data, start, pos - log, log)
  pos -= 2 * log
  let mut n = 0
  for ;; {
    // One more weight follows from the others, so at most 255 are listed.
    guard n < 254 else { raise Corrupt("too many Huffman weights") }
    weights[n] = slots[state * 2 + 1]
    n += 1
    let slot = slots[state * 2]
    let bits = (slot >> 16) & 0xff
    if bits > pos {
      weights[n] = slots[other * 2 + 1]
      return n + 1
    }
    let next = (slot & 0xffff) + take(data, start, pos, bits)
    pos -= bits
    state = other
    other = next
  }
}

///|
/// Completes `n` weights with the one that is left out, and lays out the
/// table: longest codes first, and symbols in order for each length.
fn HuffmanTable::build(
  weights : FixedArray[Int32],
  n : Int32,
) -> HuffmanTable raise ZstdError {
  let counts = FixedArray::make(HUFFMAN_MAX_LOG + 2, 0)
  let mut sum = 0
  for i in 0..<n {
    let w = weights[i]
    guard w <= HUFFMAN_MAX_LOG else { raise Corrupt("Huffman weight") }
    counts[w] += 1
    sum += 1 << w >> 1
  }
  guard sum > 0 else { raise Corrupt("no Huffman weights") }
  let log = high_bit(sum) + 1
  guard log <= HUFFMAN_MAX_LOG else { raise Corrupt("Huffman code too long") }
  let size = 1 << log
  let rest = size - sum
  guard (rest & (rest - 1)) == 0 else { raise Corrupt("Huffman weights") }
  let last = high_bit(rest) + 1
  weights[n] = last
  counts[last] += 1
  guard counts[1] >= 2 else { raise Corrupt("Huffman weights") }
  let starts = FixedArray::make(HUFFMAN_MAX_LOG + 2, 0)
  for w in 1..<=log {
    starts[w + 1] = starts[w] + (counts[w] << (w - 1))
  }
  let entries = FixedArray::make(size, 0)
  for s in 0..<=n {
    let w = weights[s]
    if w > 0 {
      let span = 1 << (w - 1)
      entries.fill(
        (s << 8) | (log + 1 - w),
        start=starts[w],
        end=starts[w] + span,
      )
      starts[w] += span
    }
  }
  { log, entries, }
}

///|
/// Decodes one stream of exactly `count` symbols into `out` from `to`.
fn HuffmanTable::decode(
  self : HuffmanTable,
  data : Bytes,
  start : Int32,
  len : Int32,
  out : FixedArray[Byte],
  to : Int32,
  count : Int32,
) -> Unit raise ZstdError {
  let pos = stream_bits(data, start, len)
  self.decode_rest(data, start, pos, out, to, to + count)
}

///|
/// Decodes up to `end`, which must use up the stream.
fn HuffmanTable::decode_rest(
  self : HuffmanTable,
  data : Bytes,
  start : Int32,
  pos : Int32,
  out : FixedArray[Byte],
  to : Int32,
  end : Int32,
) -> Unit raise ZstdError {
  let { log, entries, } = self
  let mut pos = pos
  let mut to = to
  while pos >= WORD_VALID && end - to >= HUFFMAN_STEP {
    pos = huffman_step(entries, log, data, start, pos, out, to)
    to += HUFFMAN_STEP
  }
  while to < end {
    // Near the end the index also takes in bits that are not the stream's.
    // They do not matter: they only choose between entries for the same code,
    // or codes too long for what is left.
    let e = entries[top(load_top(data, start, pos), log)]
    pos -= e & 0xff
    guard pos >= 0 else { raise Corrupt("literals cut off") }
    out[to] = (e >> 8).to_byte()
    to += 1
  }
  guard pos == 0 else { raise Corrupt("literals left over") }
}

///|
/// Symbols decoded from one word.
const HUFFMAN_STEP : Int32 = WORD_VALID / HUFFMAN_MAX_LOG

///|
/// Decodes `HUFFMAN_STEP` symbols and returns the new position. There must be
/// `WORD_VALID` bits left, and room for the symbols.
#cfg(any(target="native", target="wasm"))
#inline
fn huffman_step(
  entries : FixedArray[Int32],
  log : Int32,
  data : Bytes,
  start : Int32,
  pos : Int32,
  out : FixedArray[Byte],
  to : Int32,
) -> Int32 {
  // Indexes have `log` bits and the table 2^log entries.
  let shift = 64 - log
  let w = load_top(data, start, pos)
  let a = entries.unsafe_get((w >> shift).to_int())
  let w = w << (a & 0xff)
  let b = entries.unsafe_get((w >> shift).to_int())
  let w = w << (b & 0xff)
  let c = entries.unsafe_get((w >> shift).to_int())
  let w = w << (c & 0xff)
  let d = entries.unsafe_get((w >> shift).to_int())
  let w = w << (d & 0xff)
  let e = entries.unsafe_get((w >> shift).to_int())
  out.unsafe_set(to, (a >> 8).to_byte())
  out.unsafe_set(to + 1, (b >> 8).to_byte())
  out.unsafe_set(to + 2, (c >> 8).to_byte())
  out.unsafe_set(to + 3, (d >> 8).to_byte())
  out.unsafe_set(to + 4, (e >> 8).to_byte())
  pos - ((a + b + c + d + e) & 0xff)
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn huffman_step(
  entries : FixedArray[Int32],
  log : Int32,
  data : Bytes,
  start : Int32,
  pos : Int32,
  out : FixedArray[Byte],
  to : Int32,
) -> Int32 {
  let shift = 32 - log
  let w = load_top(data, start, pos)
  let a = entries.unsafe_get((w >> shift).reinterpret_as_int())
  let w = w << (a & 0xff)
  let b = entries.unsafe_get((w >> shift).reinterpret_as_int())
  out.unsafe_set(to, (a >> 8).to_byte())
  out.unsafe_set(to + 1, (b >> 8).to_byte())
  pos - ((a + b) & 0xff)
}

///|
/// Decodes four streams that lie one behind the other. All but the last give
/// a quarter of the literals, rounded up.
fn HuffmanTable::decode4(
  self : HuffmanTable,
  data : Bytes,
  at : Int32,
  end : Int32,
  out : FixedArray[Byte],
  count : Int32,
) -> Unit raise ZstdError {
  guard end - at >= 10 && count >= 6 else { raise Corrupt("literal streams") }
  let size = i => {
    data[at + i * 2].to_int() | (data[at + i * 2 + 1].to_int() << 8)
  }
  let s1 = at + 6
  let s2 = s1 + size(0)
  let s3 = s2 + size(1)
  let s4 = s3 + size(2)
  guard s4 < end else { raise Corrupt("literal streams") }
  let part = (count + 3) / 4
  let { log, entries, } = self
  let mut p1 = stream_bits(data, s1, s2 - s1)
  let mut p2 = stream_bits(data, s2, s3 - s2)
  let mut p3 = stream_bits(data, s3, s4 - s3)
  let mut p4 = stream_bits(data, s4, end - s4)
  // The streams do not depend on each other, so the processor can work on all
  // of them at once.
  let mut i = 0
  let last = count - 3 * part
  while i + HUFFMAN_STEP <= last &&
        p1 >= WORD_VALID &&
        p2 >= WORD_VALID &&
        p3 >= WORD_VALID &&
        p4 >= WORD_VALID {
    p1 = huffman_step(entries, log, data, s1, p1, out, i)
    p2 = huffman_step(entries, log, data, s2, p2, out, part + i)
    p3 = huffman_step(entries, log, data, s3, p3, out, 2 * part + i)
    p4 = huffman_step(entries, log, data, s4, p4, out, 3 * part + i)
    i += HUFFMAN_STEP
  }
  self.decode_rest(data, s1, p1, out, i, part)
  self.decode_rest(data, s2, p2, out, part + i, 2 * part)
  self.decode_rest(data, s3, p3, out, 2 * part + i, 3 * part)
  self.decode_rest(data, s4, p4, out, 3 * part + i, count)
}
