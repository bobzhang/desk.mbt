///|
/// Sound is counted in samples at this rate, the same on both sides of a stereo
/// pair, whatever the machine recorded.
pub const SOUND_RATE : Int32 = 48000

///|
/// Samples in a millisecond.
const MS : Double = 48

///|
/// How long the first sound waits before it plays, so that later sound may be
/// late by as much. All these are in samples.
const CUSHION : Double = 60 * MS

///|
/// With less than this to spare at the worst moment, sound is about to run out.
const TOO_LITTLE : Double = 15 * MS

///|
/// With more than this to spare even at the worst moment, it plays later than it
/// needs to.
const TOO_MUCH : Double = 75 * MS

///|
/// The most that may wait. It gets there when the network or the page stood still
/// and everything comes at once.
const LONGEST : Double = 160 * MS

///|
/// Sound this close to its time may miss it: the browser renders 128 samples at
/// once.
const MARGIN : Double = 3 * MS

///|
/// The machine stops sending after some seconds of silence, so a longer break is
/// no sign of a bad network.
const BREAK : Double = 500 * MS

///|
/// How often to judge.
const WINDOW : Double = 2000 * MS

///|
/// Decides when each piece of sound plays. The clocks of the two machines never
/// run equally fast, so what waits slowly grows or runs out. Playing one percent
/// faster or slower for a while makes up for it, which nobody hears.
struct Pace {
  /// When everything placed so far has played, or `None` at first.
  mut end : Double?
  /// The least there was to spare since `since`.
  mut spare : Double
  mut since : Double
  /// 1 plays faster and -1 slower.
  mut hurry : Int32
  mut gaps : Int32
}

///|
/// Where a piece of sound goes.
#derive(Eq, Debug)
pub(all) struct Turn {
  /// In samples of the output's own clock.
  at : Double
  /// How many samples it has to last.
  length : Int32
  /// Forget all that waits, because it is old by now.
  clear : Bool
}

///|
pub fn Pace::Pace() -> Pace {
  { end: None, spare: LONGEST, since: 0, hurry: 0, gaps: 0, }
}

///|
/// Places the next piece, of `length` samples. `now` is what the output plays at
/// this moment.
pub fn Pace::place(self : Pace, now~ : Double, length~ : Int32) -> Turn {
  match self.end {
    None => self.start(now, length, clear=false)
    Some(end) if end - now < MARGIN =>
      if now - end < BREAK {
        self.gaps += 1
        let turn = self.start(now, length, clear=false)
        // The network needs more than there was.
        self.spare = 0
        turn
      } else {
        self.start(now, length, clear=false)
      }
    Some(end) if end - now > LONGEST => self.start(now, length, clear=true)
    Some(end) => {
      self.spare = self.spare.min(end - now)
      if now - self.since >= WINDOW {
        self.hurry = if self.spare > TOO_MUCH {
          1
        } else if self.spare < TOO_LITTLE {
          -1
        } else {
          0
        }
        self.spare = LONGEST
        self.since = now
      }
      let length = length - self.hurry * ((length + 50) / 100)
      self.end = Some(end + length.to_double())
      { at: end, length, clear: false, }
    }
  }
}

///|
fn Pace::start(
  self : Pace,
  now : Double,
  length : Int32,
  clear~ : Bool,
) -> Turn {
  // On a whole sample, or every piece would be cut between two.
  let at = (now + CUSHION).ceil()
  self.end = Some(at + length.to_double())
  self.spare = LONGEST
  self.since = now
  self.hurry = 0
  { at, length, clear, }
}

///|
/// How often sound ran out while more was on its way.
pub fn Pace::gaps(self : Pace) -> Int32 {
  self.gaps
}
