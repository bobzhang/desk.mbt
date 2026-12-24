///|
/// RustDesk's rule for the frame rate and bitrate of a machine's video, from how
/// long probes take to come back, for all its viewers together. There is one
/// stream per display, so the slowest viewer decides.
///
/// Probes share the connection with video, so their delay measures the queue in
/// front of them. Each viewer has a baseline, its lowest recent delay; what is
/// above it is congestion. The bitrate comes down first and then the frame rate,
/// and both only once several replies agree.
///
/// Every `now` is in milliseconds, from the same clock as for `Host`.
struct QualityControl {
  mut fps : Int32
  /// Of the bitrate `base_bitrate` gives.
  mut ratio : Float
  mut bitrate : Int32
  mut adjusted_at : Int64
  mut adaptive : Bool
  first_reply_adjusts : Bool
  users : Map[Int32, User]
  displays : Map[Int32, Stream]
  /// Counts choices of quality, to know the latest.
  mut choices : Int32
}

///|
const DEFAULT_FPS : Int32 = 30

///|
const MIN_FPS : Int32 = 1

///|
const MAX_FPS : Int32 = 120

///|
const INIT_FPS : Int32 = 15

///|
/// Congestion alone does not lower the frame rate further.
const MIN_AUTO_FPS : Int32 = 5

///|
const RATIO_BEST : Float = 1.5

///|
const RATIO_BALANCED : Float = 0.67

///|
const RATIO_LOW : Float = 0.5

///|
const MAX_RATIO : Float = 40

///|
const MIN_RATIO : Float = 0.2

///|
/// For large pictures, where `MIN_RATIO` is still a lot.
const MIN_RATIO_LARGE : Float = 0.1

///|
const ADJUST_INTERVAL : Int64 = 3000

///|
/// Frames in `ADJUST_INTERVAL` from which the screen counts as moving.
const MOVING_FRAMES : Int32 = 6

///|
/// Milliseconds above the baseline from which a reply is bad.
const BAD_DELAY : Int32 = 150

///|
/// A restored frame rate that congests within this many replies was too high.
const RESTORE_GUARD : Int32 = 5

///|
/// Keeps sums of delays small: an hour.
const MAX_DELAY : Int64 = 3_600_000

///|
priv enum Quality {
  Low
  Balanced
  Best
  Custom(Float)
}

///|
fn Quality::ratio(self : Quality) -> Float {
  match self {
    Low => RATIO_LOW
    Balanced => RATIO_BALANCED
    Best => RATIO_BEST
    Custom(ratio) => ratio
  }
}

///|
/// From `image_quality` or `custom_image_quality`, which share their numbers.
fn Quality::of_wire(value : Int32) -> Quality {
  match value {
    2 => Low
    3 => Balanced
    4 => Best
    _ => {
      let ratio = Float::from_int(((value >> 8) & 0xFFF) * 2) / 100
      Custom(ratio.clamp(min=MIN_RATIO, max=MAX_RATIO))
    }
  }
}

///|
priv struct Stream {
  mut frames : Int32
  adjustable : Bool
}

///|
priv struct User {
  mut custom_fps : Int32?
  mut auto_fps : Int32?
  mut quality : (Int32, Quality)?
  joined_at : Int64?
  delay : Delay
}

///|
fn User::User(joined_at : Int64?) -> User {
  {
    custom_fps: None,
    auto_fps: None,
    quality: None,
    joined_at,
    delay: Delay(),
  }
}

///|
fn User::cap(self : User) -> Int32 {
  let fps = self.custom_fps.unwrap_or(DEFAULT_FPS)
  match self.auto_fps {
    Some(auto) if auto < fps => auto
    _ => fps
  }
}

///|
/// Where one viewer starts: `INIT_FPS`, or less if it asked for less.
fn User::fps(self : User) -> Int32 {
  self.delay.fps.unwrap_or(INIT_FPS.min(self.cap()))
}

///|
pub fn QualityControl::QualityControl(
  now~ : Int64,
  adaptive~ : Bool = true,
  first_reply_adjusts~ : Bool = true,
) -> QualityControl {
  {
    fps: DEFAULT_FPS,
    ratio: RATIO_BALANCED,
    bitrate: 0,
    adjusted_at: now,
    adaptive,
    first_reply_adjusts,
    users: Map([]),
    displays: Map([]),
    choices: 0,
  }
}

///|
/// Frames a second to capture and encode.
pub fn QualityControl::fps(self : QualityControl) -> Int32 {
  self.fps
}

///|
/// What to multiply `base_bitrate` with.
pub fn QualityControl::ratio(self : QualityControl) -> Float {
  self.ratio
}

///|
/// In kbit/s, as the encoder was last told.
pub fn QualityControl::bitrate(self : QualityControl) -> Int32 {
  self.bitrate
}

///|
/// Tell it the bitrate given to the encoder, for all displays together.
pub fn QualityControl::set_bitrate(
  self : QualityControl,
  kbits : Int32,
) -> Unit {
  self.bitrate = kbits.max(0)
}

///|
/// Whether the bitrate follows the network. The frame rate always does.
pub fn QualityControl::set_adaptive(self : QualityControl, on : Bool) -> Unit {
  self.adaptive = on
}

///|
/// Call this when capture of a display starts, with whether its encoder can
/// change the bitrate while it runs.
pub fn QualityControl::add_display(
  self : QualityControl,
  index : Int32,
  adjustable~ : Bool,
) -> Unit {
  self.displays[index] = { frames: 0, adjustable, }
}

///|
pub fn QualityControl::remove_display(
  self : QualityControl,
  index : Int32,
) -> Unit {
  self.displays.remove(index)
}

///|
/// Call this once a second for each display, with the frames encoded since.
pub fn QualityControl::count_frames(
  self : QualityControl,
  index : Int32,
  frames : Int32,
  now~ : Int64,
) -> Unit {
  if self.displays.get(index) is Some(display) {
    display.frames += frames
  }
  self.follow_slowest(now)
  if !self.adjusts_bitrate() {
    self.ratio = self.latest_quality().ratio()
  } else if now - self.adjusted_at >= ADJUST_INTERVAL {
    let moving = self.displays
      .values()
      .any(display => display.frames >= MOVING_FRAMES)
    self.adjust_ratio(moving, now)
  }
}

///|
/// A viewer logged in. `id` is the caller's, unique among its connections.
pub fn QualityControl::join(
  self : QualityControl,
  id : Int32,
  now~ : Int64,
) -> Unit {
  self.users[id] = User(Some(now))
}

///|
/// After the last viewer everything starts anew, displays included.
pub fn QualityControl::leave(
  self : QualityControl,
  id : Int32,
  now~ : Int64,
) -> Unit {
  self.users.remove(id)
  if self.users.is_empty() {
    self.fps = DEFAULT_FPS
    self.ratio = RATIO_BALANCED
    self.bitrate = 0
    self.adjusted_at = now
    self.displays.clear()
  } else {
    self.follow_slowest(now)
  }
}

///|
/// A viewer's `image_quality` or `custom_image_quality`. The latest choice of
/// any viewer counts.
pub fn QualityControl::set_quality(
  self : QualityControl,
  id : Int32,
  value : Int32,
) -> Unit {
  if self.users.get(id) is Some(user) {
    self.choices += 1
    user.quality = Some((self.choices, Quality::of_wire(value)))
    self.ratio = self.latest_quality().ratio()
  }
}

///|
/// A viewer's `custom_fps`. Out of 1 to 120 it is ignored.
pub fn QualityControl::set_fps(
  self : QualityControl,
  id : Int32,
  fps : Int32,
) -> Unit {
  if fps >= MIN_FPS && fps <= MAX_FPS && self.users.get(id) is Some(user) {
    user.custom_fps = Some(fps)
  }
}

///|
/// The limit older viewers send when they decode too slowly.
pub fn QualityControl::set_auto_fps(
  self : QualityControl,
  id : Int32,
  fps : Int32,
) -> Unit {
  if fps >= MIN_FPS && fps <= MAX_FPS && self.users.get(id) is Some(user) {
    user.auto_fps = Some(fps)
  }
}

///|
/// A probe came back after `delay` milliseconds.
pub fn QualityControl::on_reply(
  self : QualityControl,
  id : Int32,
  delay~ : Int64,
  now~ : Int64,
) -> Unit {
  let delay = delay.max(10).min(MAX_DELAY).to_int()
  let target = self.latest_quality().ratio()
  // Encoders with a target bitrate send as many bytes in fewer frames, so the
  // bitrate has to come down first.
  let bitrate_first = self.can_reduce_bitrate()
  // Higher quality accepts fewer frames.
  let (min_fps, normal_fps) = if target >= RATIO_BEST {
    (8, 16)
  } else if target >= RATIO_BALANCED {
    (10, 20)
  } else {
    (12, 24)
  }
  let mut first = false
  let mut reduce = false
  if self.users.get(id) is Some(user) {
    let state = user.delay
    state.stalled = 0
    let braked = state.before_stall is Some(_)
    state.before_stall = None
    let old_average = state.average()
    if !braked {
      state.baseline.update(delay)
    }
    state.add(delay)
    let average = state.average().max(10)
    let cap = user.cap()
    let current = user.fps()
    let wanted = state
      .wanted_fps(current, average, old_average, min_fps, normal_fps)
      .max(if bitrate_first { min_fps } else { 0 })
      .max(MIN_AUTO_FPS.min(cap))
    let fps = state.limit_change(current, wanted, delay, bitrate_first, braked)
    let fps = state.speed_up(current, fps, cap, delay, braked)
    reduce = bitrate_first &&
      state.wants_lower_bitrate() &&
      state.since_bitrate_cut is None
    first = state.fps is None
    state.fps = Some(fps.max(MIN_FPS).min(cap))
  }
  self.follow_slowest(now)
  if ((first && self.first_reply_adjusts) || reduce) &&
    now - self.adjusted_at >= ADJUST_INTERVAL {
    self.adjust_ratio(false, now)
  }
}

///|
/// Call this once a second while a probe is on its way, with the milliseconds
/// since it was sent.
pub fn QualityControl::on_waiting(
  self : QualityControl,
  id : Int32,
  elapsed~ : Int64,
  now~ : Int64,
) -> Unit {
  guard elapsed > 2000 && self.users.get(id) is Some(user) else { return }
  let elapsed = elapsed.min(MAX_DELAY).to_int()
  let state = user.delay
  state.stalled = (state.stalled + 1).min(255)
  state.add(elapsed)
  let reference = match state.before_stall {
    Some(fps) => fps
    None => {
      let fps = user.fps()
      state.before_stall = Some(fps)
      state.on_reduction(fps)
      fps
    }
  }
  // Halved for each second beyond the first.
  let divisor = 1 << (elapsed / 1000 - 1).max(0).min(5)
  let cap = user.cap()
  let fps = (reference / divisor).max(MIN_AUTO_FPS.min(cap)).min(cap)
  // The floor does not lift a rate that is already below it.
  state.fps = Some(fps.min(state.fps.unwrap_or(reference)))
  self.follow_slowest(now)
}

///|
fn QualityControl::adjusts_bitrate(self : QualityControl) -> Bool {
  self.adaptive && self.displays.values().all(display => display.adjustable)
}

///|
fn QualityControl::latest_quality(self : QualityControl) -> Quality {
  let mut latest = (-1, Balanced)
  for user in self.users.values() {
    if user.quality is Some((order, _) as choice) && order > latest.0 {
      latest = choice
    }
  }
  latest.1
}

///|
/// The lowest ratio the latest quality allows, which leaves large pictures about
/// 1 Mbit/s.
fn QualityControl::min_ratio(self : QualityControl) -> Float {
  let limit = (least : Float) => {
    if self.bitrate > 0 {
      least.min(
        (self.ratio * 1000 / Float::from_int(self.bitrate)).max(MIN_RATIO_LARGE),
      )
    } else {
      least
    }
  }
  match self.latest_quality() {
    Best => limit(RATIO_BEST / 2.5).max(MIN_RATIO)
    Balanced => limit((RATIO_BALANCED / 2).min(0.4)).max(MIN_RATIO_LARGE)
    Low | Custom(_) => MIN_RATIO_LARGE
  }
}

///|
/// A step within two percent of the lowest is not worth the wait it costs.
fn QualityControl::can_reduce_bitrate(self : QualityControl) -> Bool {
  self.adjusts_bitrate() &&
  !self.displays.is_empty() &&
  self.ratio > self.min_ratio() * 1.02
}

///|
fn QualityControl::adjust_ratio(
  self : QualityControl,
  moving : Bool,
  now : Int64,
) -> Unit {
  guard self.adjusts_bitrate() && !self.users.is_empty() else { return }
  let mut longest = 0
  // The strongest step any one viewer has its own evidence for.
  let mut step : Float? = None
  for user in self.users.values() {
    longest = longest.max(user.delay.average())
    match (user.delay.bitrate_step(), step) {
      (Some(a), Some(b)) => step = Some(a.min(b))
      (Some(_) as a, None) => step = a
      (None, _) => ()
    }
  }
  if step is None && longest >= BAD_DELAY {
    // High but not confirmed: the next reply may act at once.
    self.reset_frames()
    return
  }
  let current = self.ratio
  let wanted = match step {
    Some(step) => current * step
    None if !moving => current
    None if longest < 50 => current * 1.15
    None if longest < 100 => current * 1.1
    None => current * 1.05
  }
  // Grow by at most 150 kbit/s at a time.
  let wanted = if self.bitrate > 0 && current >= RATIO_LOW {
    let limit = Float::from_int(self.bitrate + 150) *
      current /
      Float::from_int(self.bitrate)
    if wanted > limit && limit > current {
      limit
    } else {
      wanted
    }
  } else {
    wanted
  }
  let ratio = wanted.clamp(
    min=self.min_ratio(),
    max=self.latest_quality().ratio(),
  )
  if step is Some(_) {
    for user in self.users.values() {
      let state = user.delay
      if state.wants_lower_bitrate() && state.since_bitrate_cut is None {
        // The probe on its way may have left before the change.
        state.since_bitrate_cut = Some(if ratio < current { 0 } else { 2 })
      }
    }
  }
  self.ratio = ratio
  self.reset_frames()
  self.adjusted_at = now
}

///|
fn QualityControl::reset_frames(self : QualityControl) -> Unit {
  for display in self.displays.values() {
    display.frames = 0
  }
}

///|
fn QualityControl::follow_slowest(self : QualityControl, now : Int64) -> Unit {
  let mut fps : Int32? = None
  let mut cap : Int32? = None
  let mut starting = false
  for user in self.users.values() {
    let own = user.delay.fps.unwrap_or(INIT_FPS)
    fps = Some(own.min(fps.unwrap_or(own)))
    let limit = user.cap()
    cap = Some(limit.min(cap.unwrap_or(limit)))
    // Its first second is for finding out about the network.
    if user.joined_at is Some(joined) && now - joined < 1000 {
      starting = true
    }
  }
  let fps = fps.unwrap_or(INIT_FPS)
  let fps = if starting { fps.min(INIT_FPS) } else { fps }
  self.fps = fps.max(MIN_FPS).min(cap.unwrap_or(DEFAULT_FPS))
}

///|
/// What the replies of one viewer say.
priv struct Delay {
  /// Seconds the current probe is out beyond the second.
  mut stalled : Int32
  /// The last two delays.
  mut last : Int32?
  mut before_last : Int32?
  mut fps : Int32?
  baseline : Baseline
  mut quick_good : Int32
  mut steady_good : Int32
  mut bad : Int32
  /// Bad replies since the frame rate last came down.
  mut bad_since_cut : Int32
  /// Good ones since then.
  mut good : Int32
  /// Bad replies since the bitrate came down, up to 2.
  mut since_bitrate_cut : Int32?
  /// The frame rate to return to.
  mut before_congestion : Int32?
  /// Replies since the last return.
  mut since_restore : Int32?
  mut before_stall : Int32?
  /// Clean replies while starting up, or `None` when that is over.
  mut startup : Int32?
}

///|
fn Delay::Delay() -> Delay {
  {
    stalled: 0,
    last: None,
    before_last: None,
    fps: None,
    baseline: Baseline(),
    quick_good: 0,
    steady_good: 0,
    bad: 0,
    bad_since_cut: 0,
    good: 0,
    since_bitrate_cut: None,
    before_congestion: None,
    since_restore: None,
    before_stall: None,
    startup: Some(0),
  }
}

///|
fn Delay::add(self : Delay, delay : Int32) -> Unit {
  self.before_last = self.last
  self.last = Some(delay)
}

///|
/// Above the baseline.
fn Delay::average(self : Delay) -> Int32 {
  let average = match (self.last, self.before_last) {
    (Some(a), Some(b)) => (a + b) / 2
    (Some(a), None) => a
    _ => return BAD_DELAY
  }
  self.excess(average)
}

///|
fn Delay::excess(self : Delay, delay : Int32) -> Int32 {
  (delay - self.baseline.value.unwrap_or(0)).max(0)
}

///|
/// The frame rate the average delay calls for, before evidence is weighed.
fn Delay::wanted_fps(
  self : Delay,
  current : Int32,
  average : Int32,
  old_average : Int32,
  min_fps : Int32,
  normal_fps : Int32,
) -> Int32 {
  let divided = (Float::from_int(current) /
    (Float::from_int(average) / Float::from_int(BAD_DELAY)))
    .ceil()
    .to_int()
  let product = BAD_DELAY * min_fps
  let mut fps = if average < 50 {
    self.quick_good += 1
    let step = if self.quick_good >= 3 {
      self.quick_good = 0
      5
    } else if current < normal_fps {
      1
    } else {
      0
    }
    min_fps.max(current + step)
  } else if average < 100 {
    let step = if average < old_average && current < normal_fps { 1 } else { 0 }
    min_fps.max(current + step)
  } else if average < BAD_DELAY {
    min_fps.max(current)
  } else if average < 200 {
    min_fps.max(divided)
  } else if average < 300 {
    min_fps.min(divided)
  } else if average < 600 {
    product / average
  } else {
    (product / average).min(divided)
  }
  if average < BAD_DELAY {
    self.steady_good += 1
  } else {
    self.steady_good = 0
  }
  if self.steady_good >= 3 {
    self.steady_good = 0
    fps += 1
  }
  if average > 50 {
    self.quick_good = 0
  }
  fps
}

///|
/// Lets the frame rate fall only on confirmed congestion, and not too far. The
/// average holds a spike for two replies, so this looks at the newest one.
fn Delay::limit_change(
  self : Delay,
  current : Int32,
  fps : Int32,
  delay : Int32,
  bitrate_first : Bool,
  braked : Bool,
) -> Int32 {
  let excess = self.excess(delay)
  if self.since_restore is Some(replies) {
    self.since_restore = Some((replies + 1).min(255))
  }
  if excess < BAD_DELAY {
    self.bad = 0
    self.bad_since_cut = 0
    self.since_bitrate_cut = None
    self.good = (self.good + 1).min(3)
    return self.recover(current, fps)
  }
  self.bad = (self.bad + 1).min(3)
  self.bad_since_cut = (self.bad_since_cut + 1).min(3)
  if self.since_bitrate_cut is Some(replies) {
    self.since_bitrate_cut = Some((replies + 1).min(2))
  }
  let just_restored = self.since_restore is Some(replies) &&
    replies <= RESTORE_GUARD
  let failed_restore = excess >= 600 && just_restored
  if just_restored && (failed_restore || self.bad >= 3) {
    self.before_congestion = Some(current - current / 4)
    self.since_restore = None
  }
  // `on_waiting` already reduced for the probe this answers.
  if fps >= current || braked {
    return current
  }
  // A whole second cannot wait to be confirmed.
  if !failed_restore &&
    excess < 1000 &&
    (
      self.bad_since_cut < 3 ||
      (bitrate_first && self.since_bitrate_cut.unwrap_or(0) < 2)
    ) {
    return current
  }
  let divisor = if excess >= 1000 || failed_restore { 2 } else { 5 }
  self.on_reduction(current)
  fps.max((current - (current / divisor).max(1)).max(0))
}

///|
/// A little at first, then back to where it was before.
fn Delay::recover(self : Delay, current : Int32, fps : Int32) -> Int32 {
  match self.before_congestion {
    Some(level) if level > current && self.good >= 2 => {
      self.before_congestion = None
      self.since_restore = Some(0)
      fps.max(level)
    }
    Some(level) if level > current => current + (current / 10).max(1)
    _ if self.good >= 3 => {
      self.before_congestion = None
      fps.max(current + (current / 5).max(2))
    }
    _ => current + (current / 10).max(1)
  }
}

///|
/// Doubles the frame rate for every two clean replies until the first that is
/// not.
fn Delay::speed_up(
  self : Delay,
  current : Int32,
  fps : Int32,
  cap : Int32,
  delay : Int32,
  braked : Bool,
) -> Int32 {
  guard self.startup is Some(clean) else { return fps }
  if braked || self.excess(delay) >= 50 || current >= cap {
    self.startup = None
    return fps
  }
  if clean < 1 {
    self.startup = Some(clean + 1)
    return fps
  }
  let doubled = fps.max(current * 2).min(cap)
  self.startup = if doubled >= cap { None } else { Some(0) }
  doubled
}

///|
fn Delay::on_reduction(self : Delay, current : Int32) -> Unit {
  self.startup = None
  self.good = 0
  self.bad_since_cut = 0
  if self.before_congestion is None {
    self.before_congestion = Some(current)
  }
}

///|
/// One slow reply or one short stall is jitter. A screen that does not move
/// would never earn the bitrate back.
fn Delay::wants_lower_bitrate(self : Delay) -> Bool {
  self.bad >= 2 || self.stalled >= 2
}

///|
fn Delay::bitrate_step(self : Delay) -> Float? {
  guard self.wants_lower_bitrate() else { return None }
  let excess = self.average()
  let confirmed = self.bad >= 3
  Some(
    if excess < 200 {
      0.95
    } else if excess < 300 {
      0.9
    } else if excess < 500 {
      if confirmed {
        0.7
      } else {
        0.85
      }
    } else if confirmed {
      0.5
    } else {
      0.8
    },
  )
}

///|
/// The lowest recent delay. It follows a lower one at once, and a higher one
/// slowly when that has settled, for a growing queue looks alike at first.
priv struct Baseline {
  mut value : Int32?
  samples : Array[Int32]
}

///|
const BASELINE_SAMPLES : Int32 = 20

///|
fn Baseline::Baseline() -> Baseline {
  { value: None, samples: [], }
}

///|
fn Baseline::update(self : Baseline, delay : Int32) -> Unit {
  if self.samples.length() >= BASELINE_SAMPLES {
    self.samples.remove(0) |> ignore
  }
  self.samples.push(delay)
  let value = delay.min(self.value.unwrap_or(delay))
  self.value = Some(value)
  guard self.samples.length() >= BASELINE_SAMPLES else { return }
  let half = BASELINE_SAMPLES / 2
  let mut older = self.samples[0]
  let mut recent = self.samples[half]
  for i in 0..<half {
    older = older.min(self.samples[i])
    recent = recent.min(self.samples[half + i])
  }
  // Still rising.
  guard recent <= older + 10 else { return }
  let rise = older.min(recent) - value
  if rise > 0 {
    self.value = Some(value + (rise / 2).max(1).min(50))
  }
}

///|
/// The kbit/s RustDesk spends on a picture of this size at ratio 1.
pub fn base_bitrate(width~ : Int32, height~ : Int32) -> Int32 {
  let pixels = width * height
  let mut best = presets[0]
  let mut distance = (best.0 - pixels).abs()
  for preset in presets {
    let away = (preset.0 - pixels).abs()
    if away < distance {
      best = preset
      distance = away
    }
  }
  let share = Float::from_int(pixels) / Float::from_int(best.0)
  (Float::from_int(best.1) * share).round().to_int()
}

///|
/// Pixels and kbit/s.
let presets : Array[(Int32, Int32)] = [
  (640 * 480, 400),
  (800 * 600, 500),
  (1024 * 768, 800),
  (1280 * 720, 1000),
  (1366 * 768, 1100),
  (1440 * 900, 1300),
  (1600 * 900, 1500),
  (1920 * 1080, 2073),
  (2048 * 1080, 2200),
  (2560 * 1440, 3000),
  (3440 * 1440, 4000),
  (3840 * 2160, 5000),
  (7680 * 4320, 12000),
]
