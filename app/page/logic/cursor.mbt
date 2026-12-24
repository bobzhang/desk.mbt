///|
/// A machine's cursor, ready to use.
priv struct Cursor {
  /// Empty while the pixels are on their way, and if they never came.
  mut image : String
  width : Int32
  height : Int32
  hot_x : Int32
  hot_y : Int32
}

///|
/// The cursors seen lately. A machine sends each only once, but some draw new
/// ones all the time.
struct Cursors {
  /// The oldest first.
  known : Map[String, Cursor]
  mut selected : String
}

///|
const MAX_CURSORS : Int32 = 200

///|
/// Larger cursors are not worth the memory; browsers show at most 128.
const MAX_CURSOR_SIDE : Int32 = 1024

///|
pub fn Cursors::Cursors() -> Cursors {
  { known: Map([]), selected: "", }
}

///|
/// Adds and selects a cursor. Returns whether to fetch its pixels.
pub fn Cursors::add(
  self : Cursors,
  id~ : String,
  width~ : Int32,
  height~ : Int32,
  hot_x~ : Int32,
  hot_y~ : Int32,
) -> Bool {
  self.known.remove(id)
  self.known[id] = { image: "", width, height, hot_x, hot_y, }
  self.selected = id
  while self.known.length() > MAX_CURSORS {
    guard self.known.keys().next() is Some(oldest) else { break }
    self.known.remove(oldest)
  }
  width is (1..<=MAX_CURSOR_SIDE) && height is (1..<=MAX_CURSOR_SIDE)
}

///|
pub fn Cursors::select(self : Cursors, id : String) -> Unit {
  self.selected = id
  if self.known.get(id) is Some(cursor) {
    self.known.remove(id)
    self.known[id] = cursor
  }
}

///|
/// The pixels came, and are now an image at this address.
pub fn Cursors::fill(self : Cursors, id : String, image : String) -> Unit {
  if self.known.get(id) is Some(cursor) {
    cursor.image = image
  }
}

///|
/// The CSS for the current cursor. `scale` is how many CSS pixels one pixel of
/// the machine's screen takes.
pub fn Cursors::css(self : Cursors, scale : Double) -> String {
  guard self.known.get(self.selected) is Some(cursor) && cursor.image != "" else {
    return "default"
  }
  let scale = cursor_scale(cursor.width, cursor.height, scale)
  let hot = (at : Int32, size : Int32) => {
    (at.max(0).min(size - 1).to_double() * scale).round().to_int()
  }
  let x = hot(cursor.hot_x, cursor.width)
  let y = hot(cursor.hot_y, cursor.height)
  "image-set(url(\"\{cursor.image}\") \{1.0 / scale}x) \{x} \{y}, default"
}
