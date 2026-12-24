///|
/// One connection's framing and, once a key is agreed, its encryption. It does
/// no I/O: give it what was read, and write what `send` returns.
struct Channel {
  frames : FrameDecoder
  mut cipher : Cipher?
}

///|
pub fn Channel::Channel(max_length~ : Int32 = MAX_FRAME_LENGTH) -> Channel {
  { frames: FrameDecoder(max_length~), cipher: None, }
}

///|
pub fn Channel::set_max_length(self : Channel, n : Int32) -> Unit {
  self.frames.set_max_length(n)
}

///|
/// Encrypts from the next message on, in both directions.
pub fn Channel::secure(self : Channel, cipher : Cipher) -> Unit {
  self.cipher = Some(cipher)
}

///|
pub fn Channel::is_secured(self : Channel) -> Bool {
  self.cipher is Some(_)
}

///|
/// The bytes to write to the network for one message.
pub fn Channel::send(
  self : Channel,
  message : BytesView,
) -> Bytes raise FrameError {
  match self.cipher {
    Some(cipher) => encode_frame(cipher.seal(message))
    None => encode_frame(message)
  }
}

///|
pub fn Channel::receive(self : Channel, bytes : BytesView) -> Unit {
  self.frames.push(bytes)
}

///|
/// The next complete message, or `None` until more bytes arrive. After an error
/// the connection must be closed.
pub fn Channel::next(self : Channel) -> Bytes? raise {
  match (self.frames.next(), self.cipher) {
    (Some(payload), Some(cipher)) => Some(cipher.open(payload))
    (payload, _) => payload
  }
}
