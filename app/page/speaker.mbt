///|
/// Plays the machine's sound. Packets go from the socket to the speakers without
/// passing through the model.
struct Speaker {
  mut watching : Bool
  mut enabled : Bool
  /// Both exist only while there is something to play, because an open output
  /// keeps the sound device running.
  mut output : Output?
  mut decoder : SoundDecoder?
  mut pace : Pace
  /// Grows with every decoder, to ignore what older ones still say.
  mut generation : Int32
  /// Not to try again before, after an error.
  mut not_before : Double
  mut received : Int32
  mut decoded : Int32
  mut played : Int32
  mut dropped : Int32
  mut errors : Int32
  /// How often everything waiting was too old to play.
  mut cleared : Int32
  mut gaps : Int32
  /// How long the last piece had to wait, in milliseconds.
  mut wait : Double
}

///|
/// How long to be silent after an error, in milliseconds. A machine that sends
/// nonsense would keep us busy opening decoders.
const PAUSE : Double = 500

///|
fn Speaker::Speaker() -> Speaker {
  let speaker = {
    watching: false,
    enabled: true,
    output: None,
    decoder: None,
    pace: Pace(),
    generation: 0,
    not_before: 0,
    received: 0,
    decoded: 0,
    played: 0,
    dropped: 0,
    errors: 0,
    cleared: 0,
    gaps: 0,
    wait: 0,
  }
  publish_stats(
    "deskSound",
    [
      "received", "decoded", "played", "dropped", "errors", "cleared", "gaps", "delay",
      "level",
    ],
    i => {
      match i {
        0 => speaker.received.to_double()
        1 => speaker.decoded.to_double()
        2 => speaker.played.to_double()
        3 => speaker.dropped.to_double()
        4 => speaker.errors.to_double()
        5 => speaker.cleared.to_double()
        6 => (speaker.gaps + speaker.pace.gaps()).to_double()
        7 => speaker.output.map_or(0, output => speaker.wait + output.delay())
        _ => speaker.output.map_or(0, output => output.level())
      }
    },
  )
  speaker
}

///|
/// A machine is being watched.
fn Speaker::start(self : Speaker) -> Unit {
  self.watching = true
}

///|
fn Speaker::stop(self : Speaker) -> Unit {
  self.watching = false
  self.silence()
}

///|
fn Speaker::enable(self : Speaker, on : Bool) -> Unit {
  self.enabled = on
  if !on {
    self.silence()
  }
}

///|
/// Stops at once and forgets what waits.
fn Speaker::silence(self : Speaker) -> Unit {
  self.close_decoder()
  if self.output is Some(output) {
    output.close()
  }
  self.output = None
  self.gaps += self.pace.gaps()
  self.pace = Pace()
}

///|
fn Speaker::close_decoder(self : Speaker) -> Unit {
  self.generation += 1
  if self.decoder is Some(decoder) {
    decoder.close()
  }
  self.decoder = None
}

///|
fn Speaker::receive(self : Speaker, bytes : Bytes) -> Unit {
  self.received += 1
  // What was on its way when the sound was turned off still comes.
  guard self.watching && self.enabled && now() >= self.not_before else {
    self.dropped += 1
    return
  }
  let decoder = match self.decoder {
    Some(decoder) => decoder
    None => self.open_decoder()
  }
  if !decoder.decode(bytes, @link.SOUND_HEAD_LENGTH) {
    self.dropped += 1
    self.fail()
  }
}

///|
fn Speaker::open_decoder(self : Speaker) -> SoundDecoder {
  let generation = self.generation
  let decoder = new_sound_decoder(
    @logic.SOUND_RATE,
    samples => {
      if generation == self.generation {
        self.play(samples)
      }
      samples.close()
    },
    () => if generation == self.generation { self.fail() },
  )
  self.decoder = Some(decoder)
  decoder
}

///|
fn Speaker::fail(self : Speaker) -> Unit {
  self.errors += 1
  self.close_decoder()
  self.not_before = now() + PAUSE
}

///|
fn Speaker::play(self : Speaker, samples : Samples) -> Unit {
  self.decoded += 1
  let output = match self.output {
    Some(output) => output
    None => {
      let output = open_output(@logic.SOUND_RATE)
      self.output = Some(output)
      output
    }
  }
  // Until its clock runs, sound would only pile up.
  guard output.wake() else {
    self.dropped += 1
    return
  }
  let now = output.now()
  let turn = self.pace.place(now~, length=samples.length())
  if turn.clear {
    output.clear()
    self.cleared += 1
  }
  output.play(samples, turn.at, turn.length)
  self.played += 1
  self.wait = (turn.at - now) * 1000 / @logic.SOUND_RATE.to_double()
}
