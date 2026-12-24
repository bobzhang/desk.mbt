///|
#derive(Debug, Eq)
pub(all) suberror MediaError {
  /// macOS does not let this program record the screen, or no longer.
  NotAllowed
  /// No display has this id, or it was unplugged.
  NoDisplay
  /// Someone at this Mac ended the recording from the menu bar. It should not
  /// start again by itself.
  StoppedByUser
  /// The encoder cannot do this size.
  BadSize(Int32, Int32)
  /// Anything else, in the system's or the encoder's words.
  Failed(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Source {
  /// By its id, see `displays`.
  Screen(UInt32)
  /// A generated picture for tests. It moves for this many frames, or for ever,
  /// and then stays still.
  Pattern(frames~ : Int32?)
}

///|
#derive(Debug, Eq)
pub(all) struct Frame {
  /// VP9, profile 0.
  data : Bytes
  key : Bool
  /// The screen is still and this shows the same picture again, sharper or as a
  /// key frame. `QualityControl::count_frames` should not count it as movement.
  repeated : Bool
  /// Milliseconds since the capture started, always increasing.
  pts : Int64
}

///|
/// A screen, or a pattern, as VP9 frames. Capturing and encoding happen on
/// threads of their own, and any number of captures can run at once.
///
/// It must be closed. If it is dropped instead, its threads and its stream end,
/// but the file descriptor `next` waits on stays open.
struct Capture {
  handle : Handle
  pipe : @raw_fd.RawFd
  width : Int32
  height : Int32
  mut bitrate : Int32
  /// Only one task can wait on the pipe.
  turn : @async.Mutex
  mut waiting : Bool
  mut stopped : Bool
  mut failure : MediaError?
}

///|
const MAX_SIDE : Int32 = 16384

///|
/// RustDesk's range.
fn valid_fps(fps : Int32) -> Int32 {
  fps.clamp(min=1, max=120)
}

///|
/// Returns once pictures can come. `width` and `height` should be those of the
/// display, or the picture is scaled to them. `ratio` is what
/// `QualityControl::ratio` gives.
pub async fn Capture::start(
  source : Source,
  width~ : Int32,
  height~ : Int32,
  fps~ : Int32,
  ratio~ : Float,
) -> Capture raise MediaError {
  guard width is (1..<=MAX_SIDE) && height is (1..<=MAX_SIDE) else {
    raise BadSize(width, height)
  }
  let (pattern, display, frames) = match source {
    Screen(id) => {
      // Asking ScreenCaptureKit without permission would show a dialog.
      guard may_record() else { raise NotAllowed }
      (false, id, 0)
    }
    Pattern(frames~) => (true, 0U, frames.unwrap_or(-1))
  }
  let quality = Quality(ratio, width~, height~)
  let fd : FixedArray[Int32] = [-1]
  let handle = open(
    pattern,
    display,
    frames,
    width,
    height,
    valid_fps(fps),
    quality.bitrate,
    quality.q_min,
    quality.q_max,
    quality.repeats,
    fd,
  )
  guard fd[0] >= 0 else { raise Failed("no file descriptors left") }
  errdefer handle.close()
  let pipe = @raw_fd.RawFd(as_fd(fd[0])) catch {
    error => raise Failed("\{error}")
  }
  let capture = {
    handle,
    pipe,
    width,
    height,
    bitrate: quality.bitrate,
    turn: @async.Mutex(),
    waiting: false,
    stopped: false,
    failure: None,
  }
  errdefer capture.close()
  while !handle.is_running() {
    capture.check()
    capture.wait()
  }
  capture
}

///|
/// The next frame, or `None` once the capture was closed. The first one is a key
/// frame. If the capture failed it raises why, now and on every later call, until
/// it is closed. When this is not called often enough, pictures are left out
/// before encoding, so every frame returned can be decoded.
pub async fn Capture::next(self : Capture) -> Frame? raise MediaError {
  self.next_about(FixedArray::make(6, 0))
}

///|
/// The tests look at what else `Handle::take` tells.
async fn Capture::next_about(
  self : Capture,
  about : FixedArray[Int64],
) -> Frame? raise MediaError {
  self.turn.acquire()
  defer self.turn.release()
  for ;; {
    if self.stopped && self.failure is None {
      return None
    }
    let data = self.handle.take(about)
    if data.length() > 0 {
      return Some({
        data,
        key: about[1] != 0,
        repeated: about[2] != 0,
        pts: about[0],
      })
    }
    self.check()
    self.wait()
  }
}

///|
/// Raises why the capture failed, if it did, and frees what it held.
fn Capture::check(self : Capture) -> Unit raise MediaError {
  if self.failure is None {
    let told = self.handle.failure()
    if told.length() > 0 {
      self.failure = Some(failure_of(told))
      self.stop()
    }
  }
  if self.failure is Some(error) {
    raise error
  }
}

///|
/// The numbers are those in capture.h.
fn failure_of(told : Bytes) -> MediaError {
  match told[0] {
    1 => NotAllowed
    2 => NoDisplay
    3 => StoppedByUser
    _ => Failed(@utf8.decode_lossy(told[1:]))
  }
}

///|
/// Until something changed on the C side, or for no reason.
async fn Capture::wait(self : Capture) -> Unit raise MediaError {
  self.waiting = true
  defer {
    self.waiting = false
    if self.stopped {
      self.pipe.close()
    }
  }
  let bytes = FixedArray::make(64, b'\x00')
  let _ = self.pipe.read_into_once(bytes.mut_view()) catch {
    error => raise Failed("\{error}")
  }
}

///|
/// Makes the next picture a key frame. If the screen is still, its last picture
/// is sent as one at once.
pub fn Capture::request_key_frame(self : Capture) -> Unit {
  self.handle.want_key()
}

///|
/// `ratio` is what `QualityControl::ratio` gives.
pub fn Capture::set_quality(self : Capture, ratio : Float) -> Unit {
  let quality = Quality(ratio, width=self.width, height=self.height)
  self.bitrate = quality.bitrate
  self.handle.set_quality(
    quality.bitrate,
    quality.q_min,
    quality.q_max,
    quality.repeats,
  )
}

///|
/// The bitrate aimed for, in kbit/s, for `QualityControl::set_bitrate`.
pub fn Capture::bitrate(self : Capture) -> Int32 {
  self.bitrate
}

///|
/// How many pictures a second to take at most, from 1 to 120.
pub fn Capture::set_fps(self : Capture, fps : Int32) -> Unit {
  self.handle.set_fps(valid_fps(fps))
}

///|
/// Ends the capture and with it a waiting `next`. It can be called twice. It
/// waits for the frame that is being encoded, if any, and then nothing of the
/// capture is left except a stream that the system is still ending.
pub fn Capture::close(self : Capture) -> Unit {
  self.failure = None
  self.stop()
}

///|
fn Capture::stop(self : Capture) -> Unit {
  guard !self.stopped else { return }
  self.stopped = true
  self.handle.close()
  // A waiting `next` sees the end of the pipe and closes it itself. Closing it
  // here would leave it waiting for ever.
  if !self.waiting {
    self.pipe.close()
  }
}
