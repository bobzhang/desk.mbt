// Data to test and measure compression with. The generators are seeded, so
// every run and backend sees the same.

///|
pub fn generator(seed : Bytes) -> @random.Rand {
  let padded = Bytes::makei(32, i => if i < seed.length() { seed[i] } else { 0 })
  @random.Rand::chacha8(seed=padded)
}

///|
/// Prose-like data: words of a small dictionary, the early ones more often.
pub fn text(size : Int32) -> Bytes {
  let rand = generator(b"text")
  let words = Array::makei(4000, _ => {
    Bytes::makei(rand.int(limit=9) + 2, _ => (97 + rand.int(limit=26)).to_byte())
  })
  let out : FixedArray[Byte] = FixedArray::make(size, b' ')
  let mut at = 0
  while at < size {
    let word = words[rand.int(limit=rand.int(limit=4000) + 1)]
    let n = word.length().min(size - at)
    out.blit_from_bytesview(at, word[:n])
    at += n + 1
  }
  Bytes::from_array(out)
}

///|
/// A picture with smooth areas, noise and repeated rows, four bytes a pixel.
pub fn picture(size : Int32) -> Bytes {
  let rand = generator(b"picture")
  Bytes::makei(size, i => {
    let x = i / 4 % 640
    let y = i / 2560
    match i % 4 {
      0 => (x / 8 + y / 16).to_byte()
      1 =>
        if x < 200 {
          rand.int(limit=16).to_byte()
        } else {
          (y / 16).to_byte()
        }
      2 => (x & y & 0xF0).to_byte()
      _ => b'\xFF'
    }
  })
}

///|
/// Pieces of every kind that compression treats differently: runs, noise over
/// alphabets of all sizes, skewed noise, and copies from near and far. At most
/// `most` bytes, often much less.
pub fn mixed(rand : @random.Rand, most : Int32) -> Bytes {
  let size = rand.int(limit=rand.int(limit=most + 1) + 1)
  let out : FixedArray[Byte] = FixedArray::make(size, 0)
  let mut at = 0
  while at < size {
    let long = [8, 64, 1000, 20000][rand.int(limit=4)]
    let n = (rand.int(limit=long) + 1).min(size - at)
    let kind = rand.int(limit=6)
    if kind == 0 {
      out.fill(rand.int(limit=256).to_byte(), start=at, end=at + n)
    } else if kind == 1 {
      let symbols = 1 << (rand.int(limit=8) + 1)
      for i in at..<(at + n) {
        out[i] = rand.int(limit=symbols).to_byte()
      }
    } else if kind == 2 {
      let limit = rand.int(limit=256) + 1
      for i in at..<(at + n) {
        out[i] = rand.int(limit=rand.int(limit~) + 1).to_byte()
      }
    } else if at > 0 {
      let near = if kind == 3 { at.min(16) } else { at }
      let offset = rand.int(limit=near) + 1
      for i in at..<(at + n) {
        out[i] = out[i - offset]
      }
    }
    at += n
  }
  Bytes::from_array(out)
}
