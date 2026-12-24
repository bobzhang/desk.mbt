// Finite State Entropy tables, RFC 8878 section 4.1.

///|
/// A decoding table. Every state has two slots: `base | bits << 16 |
/// extra << 24`, where the next state is `base` plus `bits` bits and the
/// decoded symbol takes `extra` further bits, and the value those are added
/// to.
priv struct FseTable {
  log : Int32
  slots : FixedArray[Int32]
}

///|
/// Which value a symbol stands for: a base and a number of extra bits. For
/// Huffman weights the symbol is the value.
priv struct Codes {
  base : FixedArray[Int32]
  extra : FixedArray[Int32]
  max_log : Int32
}

///|
let literal_length_codes : Codes = {
  base: [
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 22, 24, 28,
    32, 40, 48, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536,
  ],
  extra: [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 6,
    7, 8, 9, 10, 11, 12, 13, 14, 15, 16,
  ],
  max_log: 9,
}

///|
let match_length_codes : Codes = {
  base: [
    3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23,
    24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 37, 39, 41, 43, 47, 51, 59, 67,
    83, 99, 131, 259, 515, 1027, 2051, 4099, 8195, 16387, 32771, 65539,
  ],
  extra: [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14,
    15, 16,
  ],
  max_log: 9,
}

///|
/// Offset code n is the value 2^n plus n bits. Code 31 would not fit the
/// arithmetic and reaches further back than any output is long, so it is not
/// accepted.
let offset_codes : Codes = {
  base: FixedArray::makei(31, i => 1 << i),
  extra: FixedArray::makei(31, i => i),
  max_log: 8,
}

///|
let weight_codes : Codes = {
  base: FixedArray::makei(12, i => i),
  extra: FixedArray::make(12, 0),
  max_log: 6,
}

///|
let literal_length_default : FixedArray[Int32] = [
  4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2,
  1, 1, 1, 1, 1, -1, -1, -1, -1,
]

///|
let match_length_default : FixedArray[Int32] = [
  1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
  1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, -1,
  -1,
]

///|
let offset_default : FixedArray[Int32] = [
  1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1,
  -1, -1, -1,
]

///|
let literal_length_table : FseTable = FseTable::build(
  literal_length_default, 6, literal_length_codes,
)

///|
let match_length_table : FseTable = FseTable::build(
  match_length_default, 6, match_length_codes,
)

///|
let offset_table : FseTable = FseTable::build(offset_default, 5, offset_codes)

///|
/// Lays out the symbols over the states. A count of -1 means "less than one"
/// and gets a single state at the end of the table. The counts, with -1 taken
/// as 1, must add up to `1 << log`.
fn spread(counts : FixedArray[Int32], log : Int32) -> FixedArray[Int32] {
  let size = 1 << log
  let symbols : FixedArray[Int32] = FixedArray::make(size, 0)
  let mut high = size
  for s, count in counts {
    if count == -1 {
      high -= 1
      symbols[high] = s
    }
  }
  let step = (size >> 1) + (size >> 3) + 3
  let mut at = 0
  for s, count in counts {
    for _ in 0..<count {
      symbols[at] = s
      for ;; {
        at = (at + step) & (size - 1)
        // `high` is at least 1 while a symbol remains to be placed, and
        // state 0 ends the walk, so this stops.
        if at < high || high == 0 {
          break
        }
      }
    }
  }
  symbols
}

///|
fn FseTable::build(
  counts : FixedArray[Int32],
  log : Int32,
  codes : Codes,
) -> FseTable {
  let symbols = spread(counts, log)
  let size = symbols.length()
  let next = counts.map(c => c.abs())
  let slots = FixedArray::make(size * 2, 0)
  for state in 0..<size {
    let s = symbols[state]
    let n = next[s]
    next[s] = n + 1
    let bits = log - high_bit(n)
    slots[state * 2] = ((n << bits) - size) |
      (bits << 16) |
      (codes.extra[s] << 24)
    slots[state * 2 + 1] = codes.base[s]
  }
  { log, slots, }
}

///|
/// The table that always gives one symbol and reads nothing for it.
fn FseTable::single(symbol : Int32, codes : Codes) -> FseTable {
  { log: 0, slots: [codes.extra[symbol] << 24, codes.base[symbol]], }
}

///|
/// Reads the description of a table from `at` and returns it with the
/// position after it.
fn FseTable::read(
  data : Bytes,
  at : Int32,
  end : Int32,
  codes : Codes,
) -> (FseTable, Int32) raise ZstdError {
  let symbols = codes.base.length()
  let limit = (end - at) * 8
  // Fields are at most 10 bits long.
  let bits = (pos, n) => {
    let byte = at + (pos >> 3)
    let mut w = 0
    for i in 0..<3 {
      if byte + i < end {
        w = w | (data[byte + i].to_int() << (8 * i))
      }
    }
    (w >> (pos & 7)) & ((1 << n) - 1)
  }
  let log = bits(0, 4) + 5
  guard log <= codes.max_log else { raise Corrupt("FSE table too large") }
  let counts = FixedArray::make(symbols, 0)
  let mut pos = 4
  let mut left = 1 << log
  let mut s = 0
  while left > 0 {
    guard s < symbols && pos < limit else { raise Corrupt("FSE counts") }
    // The value is at most left + 1. The lowest ones save a bit.
    let n = high_bit(left + 1) + 1
    let short = (1 << n) - 2 - left
    let mut v = bits(pos, n)
    let low = v & ((1 << (n - 1)) - 1)
    if low < short {
      v = low
      pos += n - 1
    } else {
      if v >= 1 << (n - 1) {
        v -= short
      }
      pos += n
    }
    let count = v - 1
    counts[s] = count
    left -= count.abs()
    s += 1
    if count == 0 {
      for ;; {
        guard pos < limit else { raise Corrupt("FSE counts") }
        let zeros = bits(pos, 2)
        pos += 2
        s += zeros
        if zeros < 3 {
          break
        }
      }
    }
  }
  guard left == 0 && pos <= limit else { raise Corrupt("FSE counts") }
  (FseTable::build(counts, log, codes), at + ((pos + 7) >> 3))
}
