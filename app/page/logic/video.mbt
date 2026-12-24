///|
/// The WebCodecs name for a frame's codec, from the codec number and the start
/// of a key frame. `None` for a codec we do not know.
pub fn codec_name(codec : Int32, key_frame : BytesView) -> String? {
  match codec {
    0 => Some("vp8")
    1 =>
      // The first byte holds a marker of two bits, then the profile, low bit
      // first.
      Some(
        match key_frame {
          [b, ..] if ((b >> 5) & 1) == 1 => VP9_FULL_COLOUR
          _ => VP9
        },
      )
    2 => Some(if av1_profile(key_frame) == 1 { AV1_FULL_COLOUR } else { AV1 })
    _ => None
  }
}

///|
pub const VP8 : String = "vp8"

///|
/// Profile 0, level 5.1 for pictures up to 4K, 8 bits.
pub const VP9 : String = "vp09.00.51.08"

///|
pub const VP9_FULL_COLOUR : String = "vp09.01.51.08"

///|
pub const AV1 : String = "av01.0.13M.08"

///|
pub const AV1_FULL_COLOUR : String = "av01.1.13M.08"

///|
/// The profile in an AV1 sequence header, or 0 if there is none.
fn av1_profile(data : BytesView) -> Int32 {
  let mut at = 0
  // The header comes first, after at most a delimiter or some metadata.
  for _ in 0..<4 {
    guard at < data.length() else { return 0 }
    let head = data[at].to_int()
    let has_extension = (head & 4) != 0
    let has_size = (head & 2) != 0
    at += if has_extension { 2 } else { 1 }
    let mut size = 0
    if has_size {
      for shift = 0; shift < 28; shift = shift + 7 {
        guard at < data.length() else { return 0 }
        let b = data[at].to_int()
        at += 1
        size = size | ((b & 0x7F) << shift)
        if b < 0x80 {
          break
        }
      }
    }
    if ((head >> 3) & 15) == 1 {
      return if at < data.length() { data[at].to_int() >> 5 } else { 0 }
    }
    guard has_size else { return 0 }
    at += size
  }
  0
}

///|
/// What `Ready` reports, best first, from what the browser said it supports.
/// Full colour counts only if every codec that can have it does: the machine
/// asks no finer question.
pub fn offer(supported : (String) -> Bool) -> (Array[String], Bool) {
  let names = []
  let mut full_colour = false
  if supported(VP9) {
    names.push("VP9")
    full_colour = supported(VP9_FULL_COLOUR)
  }
  if supported(AV1) {
    names.push("AV1")
    full_colour = (full_colour || names.length() == 1) &&
      supported(AV1_FULL_COLOUR)
  }
  if supported(VP8) {
    names.push("VP8")
  }
  (names, full_colour)
}

///|
/// Decides which frames may go to the decoder. Until the first key frame, and
/// after losing one, delta frames would only show garbage or fail.
///
/// Times are in milliseconds.
struct Gate {
  mut waiting : Bool
  /// A key frame may still come by itself until then.
  mut expected : Double
  /// Do not ask again before.
  mut not_before : Double
  mut patience : Double
}

///|
/// How long to wait for a key frame before asking again. It doubles each time
/// it did not help.
const PATIENCE : Double = 2000

///|
const MAX_PATIENCE : Double = 30000

///|
/// The machine starts every display with a key frame, so nothing is asked for
/// at first.
pub fn Gate::Gate(now : Double) -> Gate {
  {
    waiting: true,
    expected: now + PATIENCE,
    not_before: 0,
    patience: PATIENCE,
  }
}

///|
/// Whether a frame may be decoded.
pub fn Gate::admit(self : Gate, key~ : Bool) -> Bool {
  if key {
    self.waiting = false
  }
  !self.waiting
}

///|
/// The decoder failed, or changed. Only a key frame helps now.
pub fn Gate::lose(self : Gate) -> Unit {
  self.waiting = true
  self.expected = 0
}

///|
/// Whether to ask for a key frame now. Call it after losing track and once in a
/// while, because a still picture sends no frames that could remind us.
pub fn Gate::ask(self : Gate, now : Double) -> Bool {
  guard self.waiting && now >= self.expected && now >= self.not_before else {
    return false
  }
  self.not_before = now + self.patience
  self.patience = (self.patience * 2).min(MAX_PATIENCE)
  true
}

///|
/// A picture came out.
pub fn Gate::succeed(self : Gate) -> Unit {
  self.patience = PATIENCE
}

///|
/// Measures how fast the decoder is.
struct Speed {
  /// The frames still inside, and when they went in.
  entered : Array[(Double, Double)]
  mut last_out : Double
  mut skip : Int32
  /// Milliseconds for each of the last frames.
  times : Array[Double]
}

///|
/// The first frames pay for setting up.
const WARM_UP : Int32 = 3

///|
const MEASURED : Int32 = 10

///|
pub fn Speed::Speed() -> Speed {
  { entered: [], last_out: 0, skip: WARM_UP, times: [], }
}

///|
pub fn Speed::enter(self : Speed, pts~ : Double, now~ : Double) -> Unit {
  self.entered.push((pts, now))
}

///|
/// A frame came out. Its time does not count from before the previous one was
/// done, or waiting in the queue would look like slow decoding. Frames before it
/// that never came out are forgotten.
pub fn Speed::leave(self : Speed, pts~ : Double, now~ : Double) -> Unit {
  guard self.entered.search_by(frame => frame.0 == pts) is Some(at) else {
    return
  }
  let start = self.entered[at].1.max(self.last_out)
  self.entered.drain(0, at + 1) |> ignore
  self.last_out = now
  if self.skip > 0 {
    self.skip -= 1
    return
  }
  self.times.push((now - start).max(0))
  if self.times.length() > MEASURED {
    self.times.remove(0) |> ignore
  }
}

///|
/// Frames it could decode in a second.
pub fn Speed::fps(self : Speed) -> Int32? {
  guard self.times.length() > 0 else { return None }
  let mean = self.times.fold(init=0.0, (sum, time) => sum + time) /
    self.times.length().to_double()
  Some((1000.0 / mean.max(1.0)).to_int())
}

///|
/// Frames not decoded yet.
pub fn Speed::queued(self : Speed) -> Int32 {
  self.entered.length()
}
