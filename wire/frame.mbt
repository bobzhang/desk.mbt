///|
/// The largest payload a RustDesk frame header can describe.
pub const MAX_FRAME_LENGTH : Int32 = 0x3FFFFFFF

///|
#derive(Debug, Eq)
pub(all) suberror FrameError {
  /// The peer announced a frame longer than the limit.
  TooLong(Int32)
}

///|
/// Adds the header: the low two bits of the first byte give the header's length
/// less one, the rest is the payload length, little-endian.
pub fn encode_frame(payload : BytesView) -> Bytes raise FrameError {
  let len = payload.length()
  guard len <= MAX_FRAME_LENGTH else { raise TooLong(len) }
  let head_len = if len <= 0x3F {
    1
  } else if len <= 0x3FFF {
    2
  } else if len <= 0x3FFFFF {
    3
  } else {
    4
  }
  let head = (len.reinterpret_as_uint() << 2) |
    (head_len - 1).reinterpret_as_uint()
  let out = FixedArray::make(head_len + len, b'\x00')
  for i in 0..<head_len {
    out[i] = (head >> (8 * i)).to_byte()
  }
  out.blit_from_bytesview(head_len, payload)
  out.unsafe_reinterpret_as_bytes()
}

///|
/// Cuts a byte stream back into frames. Memory grows with the bytes received,
/// never with the length a header claims.
struct FrameDecoder {
  mut buf : FixedArray[Byte]
  mut start : Int32
  mut end : Int32
  mut max_length : Int32
}

///|
pub fn FrameDecoder::FrameDecoder(
  max_length~ : Int32 = MAX_FRAME_LENGTH,
) -> FrameDecoder {
  { buf: [], start: 0, end: 0, max_length, }
}

///|
/// Applies to the next header read, so set it before reading untrusted data.
pub fn FrameDecoder::set_max_length(self : FrameDecoder, n : Int32) -> Unit {
  self.max_length = n
}

///|
/// Adds bytes as they came from the network, in pieces of any size.
pub fn FrameDecoder::push(self : FrameDecoder, bytes : BytesView) -> Unit {
  let held = self.end - self.start
  let need = held + bytes.length()
  if self.end + bytes.length() > self.buf.length() {
    let buf = if need > self.buf.length() {
      FixedArray::make(need.max(self.buf.length() * 2).max(4096), b'\x00')
    } else {
      self.buf
    }
    self.buf.blit_to(buf, len=held, src_offset=self.start, dst_offset=0)
    self.buf = buf
    self.start = 0
    self.end = held
  }
  self.buf.blit_from_bytesview(self.end, bytes)
  self.end += bytes.length()
}

///|
/// The next complete frame's payload, or `None` until more bytes arrive. After
/// an error the stream cannot be followed any more and must be closed.
pub fn FrameDecoder::next(self : FrameDecoder) -> Bytes? raise FrameError {
  let held = self.end - self.start
  guard held > 0 else { return None }
  let head_len = (self.buf[self.start].to_int() & 3) + 1
  guard held >= head_len else { return None }
  let mut head = 0U
  for i in 0..<head_len {
    head = head | (self.buf[self.start + i].to_uint() << (8 * i))
  }
  let len = (head >> 2).reinterpret_as_int()
  guard len <= self.max_length else { raise TooLong(len) }
  guard held - head_len >= len else { return None }
  let at = self.start + head_len
  let payload = Bytes::from_array(self.buf[at:at + len])
  self.start = at + len
  if self.start == self.end {
    self.start = 0
    self.end = 0
    if self.buf.length() > 1 << 20 {
      // Do not hold on to the memory of one large frame.
      self.buf = []
    }
  }
  Some(payload)
}
