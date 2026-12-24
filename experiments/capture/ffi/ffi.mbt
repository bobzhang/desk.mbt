///|
#borrow(fd)
pub extern "c" fn start(
  source : Int32,
  width : Int32,
  height : Int32,
  fps : Int32,
  fd : FixedArray[Int32],
) -> Int32 = "desk_start"

///|
pub extern "c" fn stop() -> Unit = "desk_stop"

///|
pub extern "c" fn pop() -> Bytes = "desk_pop"

///|
pub extern "c" fn now() -> Int64 = "desk_now"

///|
pub extern "c" fn stat(i : Int32) -> Int64 = "desk_stat"

///|
/// `Fd` is an `Int32` on Unix, as `@types` documents.
pub fn as_fd(fd : Int32) -> @types.Fd = "%identity"

