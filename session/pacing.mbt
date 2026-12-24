///|
/// How the page's decoder for one display is doing.
#derive(Debug, Eq)
pub(all) struct Decoder {
  display : Int32
  /// Frames it could decode in a second: 1000 over the mean milliseconds each
  /// takes, over the last 10 or so and without the first 3. `None` until known.
  fps : Int32?
  /// Frames received and not decoded yet.
  queued : Int32
}

///|
/// RustDesk's rule for asking the host to slow down when decoding cannot keep
/// up. The host watches the network itself.
priv struct Pacing {
  /// The last limit we sent.
  mut last : Int32?
  displays : Map[Int32, DisplayPacing]
}

///|
priv struct DisplayPacing {
  mut received : Int32
  /// Seconds in a row without video.
  mut inactive : Int32
  /// Seconds with an empty queue.
  mut idle : Int32
  mut refreshes : Int32
  mut since_refresh : Int32
}

///|
fn Pacing::Pacing() -> Pacing {
  { last: None, displays: Map([]), }
}

///|
fn Pacing::display(self : Pacing, index : Int32) -> DisplayPacing {
  self.displays.get_or_init(index, () => {
    received: 0,
    inactive: 0,
    idle: 0,
    refreshes: 0,
    since_refresh: 0,
  })
}

///|
fn Pacing::count_frame(self : Pacing, index : Int32) -> Unit {
  self.display(index).received += 1
}

///|
const DEFAULT_FPS : Int32 = 30

///|
const INACTIVE_AFTER : Int32 = 15

///|
/// Call this once a second with every decoder in use. It lowers or raises the
/// frame rate asked of the host, and asks for a key frame when too many frames
/// wait. `direct` means the connection does not go through a relay.
pub fn Viewer::adjust_fps(
  self : Viewer,
  decoders : Array[Decoder],
  direct~ : Bool,
) -> Unit {
  guard self.state is LoggedIn else { return }
  let decoders = decoders.filter(decoder => self.has_display(decoder.display))
  let mut slowest : Int32? = None
  let mut unknown = false
  let mut longest = 0
  for decoder in decoders {
    let pacing = self.pacing.display(decoder.display)
    pacing.since_refresh += 1
    if pacing.received == 0 {
      pacing.inactive += 1
    } else {
      pacing.inactive = 0
    }
    pacing.received = 0
    longest = longest.max(decoder.queued)
    if pacing.inactive < INACTIVE_AFTER {
      match (decoder.fps, slowest) {
        (None, _) => unknown = true
        (Some(fps), Some(least)) => slowest = Some(fps.min(least))
        (Some(_), None) => slowest = decoder.fps
      }
    }
  }
  guard !unknown && slowest is Some(slowest) else { return }
  let slowest = slowest.max(0).min(1000)
  let wanted = self.fps.unwrap_or(DEFAULT_FPS)
  let limit = wanted.min(
    if direct {
      slowest * 9 / 10
    } else {
      slowest * 4 / 5
    },
  )
  let last = self.pacing.last.unwrap_or(wanted)
  let mut slower = false
  let mut faster = false
  for decoder in decoders {
    let pacing = self.pacing.display(decoder.display)
    guard decoder.fps is Some(fps) && pacing.inactive <= INACTIVE_AFTER else {
      continue
    }
    if (decoder.queued > 1 && last > limit) || decoder.queued > (fps / 2).max(1) {
      pacing.idle = 0
      slower = true
    } else if decoder.queued <= 1 {
      pacing.idle += 1
      if pacing.idle > 3 && last + 3 <= limit {
        faster = true
      }
    } else {
      pacing.idle = 0
    }
  }
  if self.pacing.last is None || slower || faster {
    let fps = if slower && limit < longest { limit / 2 } else { limit }
    let fps = fps.max(1)
    if self.pacing.last != Some(fps) {
      self.queue_fps(fps)
      self.pacing.last = Some(fps)
    }
  }
  // 60 is half of RustDesk's queue. A refresh costs a large frame, so there are
  // at most 20, over 10 seconds apart.
  for decoder in decoders {
    let pacing = self.pacing.display(decoder.display)
    if decoder.queued > slowest.min(60) &&
      pacing.refreshes < 20 &&
      (pacing.refreshes == 0 || pacing.since_refresh > 10) {
      self.queue_refresh(decoder.display)
      pacing.refreshes += 1
      pacing.since_refresh = 0
    }
  }
}
