///|
/// What a viewer is connected with: `@net.Connection`, or something in memory
/// for tests.
pub(open) trait Link {
  /// `None` once it is closed.
  async fn receive(Self) -> Bytes?
  async fn send(Self, BytesView) -> Unit
  fn set_max_length(Self, Int32) -> Unit
  fn close(Self) -> Unit
}

///|
pub impl Link for @net.Connection with fn receive(self) {
  @net.Connection::receive(self)
}

///|
pub impl Link for @net.Connection with fn send(self, message) {
  @net.Connection::send(self, message)
}

///|
pub impl Link for @net.Connection with fn set_max_length(self, n) {
  @net.Connection::set_max_length(self, n)
}

///|
pub impl Link for @net.Connection with fn close(self) {
  @net.Connection::close(self)
}

///|
/// `Desktop::show` and `Video::next` raise this when someone at the machine
/// stopped the capture through the system. Every session ends then.
pub(all) suberror SharingEnded

///|
/// The screen, mouse and keyboard of the machine a `Service` shares.
pub(open) trait Desktop {
  /// All displays, and which is the primary one. It is asked every second.
  fn displays(Self) -> (Array[@hosting.Display], Int32)
  /// Starts video of a display. `ratio` is as `@hosting.QualityControl` has it.
  /// An error is shown to the people at the machine, so it should say what to do.
  /// After any but `SharingEnded` it is tried again.
  async fn show(Self, Int32, fps~ : Int32, ratio~ : Float) -> &Video
  /// For one viewer. It knows what that viewer holds down.
  fn input(Self) -> &Input
  /// The cursor as it looks now. It is asked 30 times a second.
  fn cursor(Self) -> @session.Cursor?
  fn cursor_position(Self) -> (Int32, Int32)?
  fn lock(Self) -> Unit
  /// Whether the system lets us use the mouse and keyboard now. It is asked every
  /// second, for people can change that while someone watches.
  fn may_control(Self) -> Bool = _
  /// `None` if there is none to share. It is asked once.
  fn clipboard(Self) -> @clipboard.Clipboard? = _
  /// Whether `listen` can be called.
  fn has_sound(Self) -> Bool = _
  /// Starts recording what the machine plays. Errors are as with `show`.
  async fn listen(Self) -> &Sound = _
}

///|
impl Desktop with fn may_control(_) {
  true
}

///|
impl Desktop with fn has_sound(_) {
  false
}

///|
#warnings("-unused_async")
impl Desktop with fn listen(_) {
  fail("no sound")
}

///|
impl Desktop with fn clipboard(_) {
  None
}

///|
/// A frame of VP9. The first one of a `Video` is a key frame.
pub(all) struct Frame {
  data : Bytes
  key : Bool
  /// The picture stands still, and this only makes it sharper.
  repeated : Bool
  /// In milliseconds.
  pts : Int64
}

///|
pub(open) trait Video {
  /// Waits for the next frame. While nobody asks, the source must leave frames
  /// out before encoding them, for what is encoded cannot be skipped. `None`
  /// once it is closed.
  async fn next(Self) -> Frame?
  /// Also when the picture stands still.
  fn request_key_frame(Self) -> Unit
  fn set_rate(Self, fps~ : Int32, ratio~ : Float) -> Unit
  fn close(Self) -> Unit
}

///|
pub(open) trait Input {
  fn mouse(Self, @proto.MouseEvent) -> Unit
  fn pointer(Self, @proto.PointerDeviceEvent) -> Unit
  fn key(Self, @proto.KeyEvent) -> Unit
  /// Lifts every key and button this viewer holds.
  fn release_all(Self) -> Unit
}

///|
/// Opus packets.
pub(open) trait Sound {
  fn sample_rate(Self) -> UInt32
  fn channels(Self) -> UInt32
  /// Waits for the next packet. While nobody asks, the source must leave old
  /// sound out. `None` once it is closed.
  async fn next(Self) -> Bytes?
  fn close(Self) -> Unit
}
