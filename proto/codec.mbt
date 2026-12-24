///|
/// Parses a whole message. Raises on malformed input.
pub fn[M : @lib.Read] decode(bytes : BytesView) -> M raise {
  @lib.Read::read(
    @lib.BytesReader::from_bytes(bytes.to_owned()) as &@lib.Reader,
  )
}

///|
pub fn[M : @lib.Write] encode(message : M) -> Bytes raise {
  let buffer = @buffer.Buffer()
  message.write(buffer as &@lib.Writer)
  buffer.to_bytes()
}
