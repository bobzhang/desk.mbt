///|
/// A recording on the C side. Dropping the last reference closes it.
priv type Handle

///|
extern "c" fn may_record() -> Bool = "desk_sound_may_record"

///|
/// `source` is 0 for the system, 1 for a tone of these two frequencies and 2 for
/// what the tests feed.
#borrow(fd)
extern "c" fn open(
  source : Int32,
  left : Double,
  right : Double,
  fd : FixedArray[Int32],
) -> Handle = "desk_sound_open"

///|
#borrow(self)
extern "c" fn Handle::close(self : Handle) -> Unit = "desk_sound_close"

///|
#borrow(self)
extern "c" fn Handle::is_running(self : Handle) -> Bool = "desk_sound_running"

///|
#borrow(self)
extern "c" fn Handle::failure(self : Handle) -> Bytes = "desk_sound_failure"

///|
/// Nothing if there is no packet. `about` receives its number, counting also
/// those left out, and in nanoseconds when its sound came.
#borrow(self, about)
extern "c" fn Handle::take(self : Handle, about : FixedArray[Int64]) -> Bytes = "desk_sound_take"

///|
/// `Fd` is an `Int32` on Unix, as `@types` documents.
fn as_fd(fd : Int32) -> @types.Fd = "%identity"
