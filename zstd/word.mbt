// Bit streams are read and written a machine word at a time. Native and wasm
// have fast unaligned 64-bit loads; JS boxes 64-bit integers and wasm-gc
// builds them a byte at a time, so those two use 32 bits.

///|
#cfg(any(target="native", target="wasm"))
type Word = UInt64

///|
#cfg(not(any(target="native", target="wasm")))
type Word = UInt32

///|
#cfg(any(target="native", target="wasm"))
const WORD_BYTES : Int32 = 8

///|
#cfg(not(any(target="native", target="wasm")))
const WORD_BYTES : Int32 = 4

///|
/// Bits of a word that are valid whatever the bit position it was loaded for.
const WORD_VALID : Int32 = WORD_BYTES * 8 - 7

///|
/// Reads a buffer that is still being written. Nothing keeps the result
/// beyond the call that made the buffer.
fn as_bytes(buffer : FixedArray[Byte]) -> Bytes = "%identity"

///|
#cfg(any(target="native", target="wasm"))
#inline
fn load(data : Bytes, at : Int32) -> Word {
  data.unsafe_read_uint64_le(at)
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn load(data : Bytes, at : Int32) -> Word {
  data.unsafe_read_uint32_le(at)
}

///|
#cfg(any(target="native", target="wasm"))
#inline
fn store(buffer : FixedArray[Byte], at : Int32, w : Word) -> Unit {
  buffer.unsafe_write_uint64_le(at, w)
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn store(buffer : FixedArray[Byte], at : Int32, w : Word) -> Unit {
  buffer.unsafe_write_uint32_le(at, w)
}

///|
#cfg(any(target="native", target="wasm"))
#inline
fn word(n : Int32) -> Word {
  n.to_uint64()
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn word(n : Int32) -> Word {
  n.reinterpret_as_uint()
}

///|
/// The top `n` bits of a word, for `n` from 0 to 31.
#cfg(any(target="native", target="wasm"))
#inline
fn top(w : Word, n : Int32) -> Int32 {
  (w >> 1 >> (63 - n)).to_int()
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn top(w : Word, n : Int32) -> Int32 {
  (w >> 1 >> (31 - n)).reinterpret_as_int()
}

///|
/// The bits just below bit `pos` of the stream that starts at byte `start`,
/// at the top of a word; at least `WORD_VALID` of them are the stream's, or
/// belong to whatever comes before it.
///
/// This reads up to `WORD_BYTES` before `start`. A bit stream never starts
/// less than nine bytes into the input: magic number, frame descriptor, one
/// byte of window or content size, and block header come first.
#inline
fn load_top(data : Bytes, start : Int32, pos : Int32) -> Word {
  load(data, start + ((pos + 7) >> 3) - WORD_BYTES) << (-pos & 7)
}

///|
/// The `n` bits (at most 31) just below bit `pos`, where `pos >= n`.
fn take(data : Bytes, start : Int32, pos : Int32, n : Int32) -> Int32 {
  if n <= WORD_VALID {
    top(load_top(data, start, pos), n)
  } else {
    let high = n - 16
    (top(load_top(data, start, pos), high) << 16) |
    top(load_top(data, start, pos - high), 16)
  }
}

///|
/// The number of data bits in a backward stream of `len` bytes, which ends
/// with a 1 bit and zero padding.
fn stream_bits(
  data : Bytes,
  start : Int32,
  len : Int32,
) -> Int32 raise ZstdError {
  guard len > 0 else { raise Corrupt("empty bit stream") }
  let last = data[start + len - 1].to_int()
  guard last != 0 else { raise Corrupt("bit stream without an end mark") }
  (len - 1) * 8 + high_bit(last)
}

///|
/// Position of the highest set bit of a positive number.
#inline
fn high_bit(n : Int32) -> Int32 {
  31 - n.clz()
}

///|
#inline
fn read_u32(data : Bytes, at : Int32) -> UInt32 {
  data.unsafe_read_uint32_le(at)
}

///|
/// Copies `len` bytes and may read and write up to seven more. With 64-bit
/// words the source may be the same buffer, at least eight bytes back.
#cfg(any(target="native", target="wasm"))
#inline
fn copy_loose(
  src : Bytes,
  from : Int32,
  dst : FixedArray[Byte],
  to : Int32,
  len : Int32,
) -> Unit {
  let end = to + len
  for s = from, d = to; d < end; s = s + 8, d = d + 8 {
    dst.unsafe_write_uint64_le(d, src.unsafe_read_uint64_le(s))
  }
}

///|
#cfg(not(any(target="native", target="wasm")))
#inline
fn copy_loose(
  src : Bytes,
  from : Int32,
  dst : FixedArray[Byte],
  to : Int32,
  len : Int32,
) -> Unit {
  if len > 40 {
    dst.blit_from_bytesview(to, src[from:from + len])
  } else {
    for i in 0..<len {
      dst.unsafe_set(to + i, src.unsafe_get(from + i))
    }
  }
}

///|
/// Repeats the `len` bytes found `offset` before `to`, within bounds.
fn copy_match(
  out : FixedArray[Byte],
  to : Int32,
  offset : Int32,
  len : Int32,
) -> Unit {
  let from = to - offset
  if offset == 1 {
    out.fill(out[from], start=to, end=to + len)
    return
  }
  if len < 32 {
    for i in 0..<len {
      out.unsafe_set(to + i, out.unsafe_get(from + i))
    }
    return
  }
  // What has been written so far is a whole number of periods, so every round
  // may copy all of it.
  let mut done = 0
  while done < len {
    let n = (len - done).min(offset + done)
    out.blit_to(out, len=n, src_offset=from, dst_offset=to + done)
    done += n
  }
}
