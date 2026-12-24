///|
/// A capture on the C side. Dropping the last reference closes it.
priv type Handle

///|
const MAX_DISPLAYS : Int32 = 16

///|
#borrow(numbers)
extern "c" fn list_displays(numbers : FixedArray[Double]) -> Int32 = "desk_media_displays"

///|
#borrow(fd)
extern "c" fn open(
  pattern : Bool,
  display : UInt32,
  frames : Int32,
  width : Int32,
  height : Int32,
  fps : Int32,
  bitrate : Int32,
  q_min : Int32,
  q_max : Int32,
  repeats : Int32,
  fd : FixedArray[Int32],
) -> Handle = "desk_media_open"

///|
#borrow(self)
extern "c" fn Handle::close(self : Handle) -> Unit = "desk_media_close"

///|
#borrow(self)
extern "c" fn Handle::is_running(self : Handle) -> Bool = "desk_media_running"

///|
#borrow(self)
extern "c" fn Handle::failure(self : Handle) -> Bytes = "desk_media_failure"

///|
/// Nothing if there is no frame. `about` receives its time stamp, whether it is
/// a key frame, whether its picture was sent before, the number of its picture as
/// the source counts them, and in nanoseconds when that was captured and how long
/// encoding took.
#borrow(self, about)
extern "c" fn Handle::take(self : Handle, about : FixedArray[Int64]) -> Bytes = "desk_media_take"

///|
#borrow(self)
extern "c" fn Handle::want_key(self : Handle) -> Unit = "desk_media_want_key"

///|
#borrow(self)
extern "c" fn Handle::set_quality(
  self : Handle,
  bitrate : Int32,
  q_min : Int32,
  q_max : Int32,
  repeats : Int32,
) -> Unit = "desk_media_set_quality"

///|
#borrow(self)
extern "c" fn Handle::set_fps(self : Handle, fps : Int32) -> Unit = "desk_media_set_fps"

///|
/// `Fd` is an `Int32` on Unix, as `@types` documents.
fn as_fd(fd : Int32) -> @types.Fd = "%identity"
