///|
#derive(Debug, Eq)
pub(all) suberror SoundError {
  /// macOS does not let this program record the screen, which includes the
  /// sound, or no longer.
  NotAllowed
  /// The system gives sound only together with a display, and there is none, or
  /// it was unplugged. With another display it can start again.
  NoDisplay
  /// Someone at this Mac ended the recording from the menu bar. It should not
  /// start again by itself.
  StoppedByUser
  /// Anything else, in the system's words.
  Failed(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Source {
  /// All that this Mac plays, except for this process.
  System
  /// For tests: a tone of half the full level in each ear, in Hz. 0 is silence.
  Tone(left~ : Double, right~ : Double)
}

///|
/// Sound as Opus packets of 10 ms, as RustDesk sends it. Recording happens on a
/// thread of its own, and any number can run at once.
///
/// It must be closed. If it is dropped instead, its thread and its stream end,
/// but the file descriptor `next` waits on stays open.
struct Sound {
  handle : Handle
  pipe : @raw_fd.RawFd
  /// Only one task can wait on the pipe.
  turn : @async.Mutex
  mut waiting : Bool
  mut stopped : Bool
  mut failure : SoundError?
}

///|
/// Returns once sound can come. Without permission it fails at once, and no
/// dialog shows up.
pub async fn Sound::start(source : Source) -> Sound raise SoundError {
  match source {
    System => {
      // Asking ScreenCaptureKit without permission would show a dialog.
      guard may_record() else { raise NotAllowed }
      Sound::open(0, 0, 0)
    }
    Tone(left~, right~) => Sound::open(1, left, right)
  }
}

///|
async fn Sound::open(
  source : Int32,
  left : Double,
  right : Double,
) -> Sound raise SoundError {
  let fd : FixedArray[Int32] = [-1]
  let handle = open(source, left, right, fd)
  guard fd[0] >= 0 else { raise Failed("no file descriptors left") }
  errdefer handle.close()
  let pipe = @raw_fd.RawFd(as_fd(fd[0])) catch {
    error => raise Failed("\{error}")
  }
  let sound = {
    handle,
    pipe,
    turn: @async.Mutex(),
    waiting: false,
    stopped: false,
    failure: None,
  }
  errdefer sound.close()
  while !handle.is_running() {
    sound.check()
    sound.wait()
  }
  sound
}

///|
/// The next Opus packet, or `None` once the sound was closed. If the recording
/// failed it raises why, now and on every later call, until it is closed.
///
/// Up to 100 ms of sound wait for it. When this is not called often enough, the
/// oldest is left out before encoding, so a decoder can go on without noticing.
/// After 8 s of silence none come until there is sound again.
pub async fn Sound::next(self : Sound) -> Bytes? raise SoundError {
  self.next_about(FixedArray::make(2, 0))
}

///|
/// The tests look at what else `Handle::take` tells.
async fn Sound::next_about(
  self : Sound,
  about : FixedArray[Int64],
) -> Bytes? raise SoundError {
  self.turn.acquire()
  defer self.turn.release()
  for ;; {
    if self.stopped && self.failure is None {
      return None
    }
    let packet = self.handle.take(about)
    if packet.length() > 0 {
      return Some(packet)
    }
    self.check()
    self.wait()
  }
}

///|
/// Raises why the recording failed, if it did, and frees what it held.
fn Sound::check(self : Sound) -> Unit raise SoundError {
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
/// The numbers are those in sound.h.
fn failure_of(told : Bytes) -> SoundError {
  match told[0] {
    1 => NotAllowed
    2 => NoDisplay
    3 => StoppedByUser
    _ => Failed(@utf8.decode_lossy(told[1:]))
  }
}

///|
/// Until something changed on the C side, or for no reason: at least every two
/// seconds, as only `Handle::failure` notices that a display was unplugged.
async fn Sound::wait(self : Sound) -> Unit raise SoundError {
  self.waiting = true
  defer {
    self.waiting = false
    if self.stopped {
      self.pipe.close()
    }
  }
  let bytes = FixedArray::make(64, b'\x00')
  let _ = @async.with_timeout_opt(2000, () => {
    self.pipe.read_into_once(bytes.mut_view())
  }) catch {
    error => raise Failed("\{error}")
  }
}

///|
/// For `Host::set_audio_format`. It is always 48000.
pub fn Sound::sample_rate(_ : Sound) -> UInt32 {
  48000
}

///|
/// For `Host::set_audio_format`. It is always 2.
pub fn Sound::channels(_ : Sound) -> UInt32 {
  2
}

///|
/// Ends the recording and with it a waiting `next`. It can be called twice.
/// Then nothing of it is left except a stream that the system is still ending.
pub fn Sound::close(self : Sound) -> Unit {
  self.failure = None
  self.stop()
}

///|
fn Sound::stop(self : Sound) -> Unit {
  guard !self.stopped else { return }
  self.stopped = true
  self.handle.close()
  // A waiting `next` sees the end of the pipe and closes it itself. Closing it
  // here would leave it waiting for ever.
  if !self.waiting {
    self.pipe.close()
  }
}
