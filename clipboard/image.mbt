///|
/// The largest side of an image we take.
const MAX_SIDE : Int32 = 1 << 15

///|
/// The most pixels we take. A small file can claim any size, and whoever pastes
/// it needs four bytes for each.
const MAX_PIXELS : Int32 = 1 << 26

///|
fn is_size(width : Int32, height : Int32) -> Bool {
  width >= 1 &&
  width <= MAX_SIDE &&
  height >= 1 &&
  height <= MAX_SIDE &&
  width * height <= MAX_PIXELS
}

///|
fn big_endian(data : BytesView, at : Int32) -> Int32 {
  (data[at].to_int() << 24) |
  (data[at + 1].to_int() << 16) |
  (data[at + 2].to_int() << 8) |
  data[at + 3].to_int()
}

///|
/// Whether this is a PNG of sane size with all its chunks, and nothing after
/// them. Whoever pastes it still has to unpack the pixels with care.
fn is_png(data : Bytes) -> Bool {
  guard data[:].has_prefix(b"\x89PNG\r\n\x1A\n\x00\x00\x00\x0DIHDR") &&
    data.length() >= 33 &&
    is_size(big_endian(data, 16), big_endian(data, 20)) else {
    return false
  }
  for at = 8 {
    // Length, name and checksum of a chunk take 12 bytes.
    guard data.length() - at >= 12 else { break false }
    let length = big_endian(data, at)
    guard length >= 0 && length <= data.length() - at - 12 else { break false }
    let next = at + 12 + length
    if data[at + 4:at + 8] == b"IEND" {
      break next == data.length()
    }
    continue next
  }
}

///|
const TIFF_HEAD_LENGTH : Int32 = 144

///|
/// What makes a TIFF of the RGBA pixels that follow. It needs no compression,
/// and every program on macOS takes it.
fn tiff_head(width : Int32, height : Int32) -> Bytes {
  let head = FixedArray::make(TIFF_HEAD_LENGTH, b'\x00')
  let mut at = 0
  let put = (size : Int32, value : Int32) => {
    for i in 0..<size {
      head[at + i] = (value >> (8 * i)).to_byte()
    }
    at += size
  }
  // Little-endian, with the only directory right after this.
  put(4, 0x002A4949)
  put(4, 8)
  let bits_at = 134
  // Tag, type (3 is 16 bits, 4 is 32 bits), count and value.
  let entries = [
    // Width and height.
    (256, 4, 1, width),
    (257, 4, 1, height),
    // Bits in each sample: four numbers, which do not fit here.
    (258, 3, 4, bits_at),
    // Not compressed, RGB.
    (259, 3, 1, 1),
    (262, 3, 1, 2),
    // Everything in one strip.
    (273, 4, 1, TIFF_HEAD_LENGTH),
    (277, 3, 1, 4),
    (278, 4, 1, height),
    (279, 4, 1, width * height * 4),
    // The fourth sample is alpha, and the colours are not multiplied with it.
    (338, 3, 1, 2),
  ]
  put(2, entries.length())
  for entry in entries {
    put(2, entry.0)
    put(2, entry.1)
    put(4, entry.2)
    put(4, entry.3)
  }
  // No further directory.
  put(4, 0)
  for _ in 0..<4 {
    put(2, 8)
  }
  Bytes::from_array(head)
}
