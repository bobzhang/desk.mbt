///|
/// macOS's Opus decoder, for 48000 Hz and two channels.
type Decoder

///|
pub extern "c" fn Decoder::Decoder() -> Decoder = "desk_sound_decoder"

///|
#borrow(self, data, out)
extern "c" fn decode_into(
  self : Decoder,
  data : Bytes,
  out : FixedArray[Float],
) -> Int32 = "desk_sound_decode"

///|
/// Adds the sound of a packet to these samples, left and right in turns. Returns
/// how many each channel got, or -1. The first packet gives 120 fewer, which is
/// how much later the decoder's sound is.
pub fn Decoder::decode(
  self : Decoder,
  data : Bytes,
  samples : Array[Float],
) -> Int32 {
  // The longest packet Opus knows has 120 ms.
  let out = FixedArray::make(5760 * 2, (0 : Float))
  let count = decode_into(self, data, out)
  for i in 0..<(count * 2) {
    samples.push(out[i])
  }
  count
}

///|
/// How many threads that make a `Tone` run in this process. Unlike the system's
/// own, they do not come and go by themselves.
pub extern "c" fn tone_threads() -> Int32 = "desk_sound_tone_threads"
