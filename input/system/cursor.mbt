///|
extern "c" fn seed_c() -> Int64 = "desk_cursor_seed"

///|
extern "c" fn picture_c(scale : Double, limit : Int32) -> Bytes = "desk_cursor_picture"

///|
/// What viewers take.
const MAX_SIDE : Int32 = 512

///|
/// Enough for the cursors in use at one time, and for some animated ones.
const MAX_SHAPES : Int32 = 128

///|
/// Watches the cursor macOS shows, whichever program has set it. One is enough for
/// all viewers.
struct CursorWatch {
  /// A number that changes with the cursor, or -1 if that is not known.
  seed : () -> Int64
  /// See `desk_cursor_picture`.
  picture : (Double, Int32) -> Bytes
  mut seen : (Int64, Double)?
  mut shown : @session.Cursor?
  shapes : Map[UInt64, @session.Cursor]
}

///|
pub fn CursorWatch::CursorWatch() -> CursorWatch {
  CursorWatch::on(seed_c, picture_c)
}

///|
fn CursorWatch::on(
  seed : () -> Int64,
  picture : (Double, Int32) -> Bytes,
) -> CursorWatch {
  { seed, picture, seen: None, shown: None, shapes: Map([]), }
}

///|
/// The cursor, if it is another one than last time. Cheap while it stays the
/// same.
///
/// `scale` is how many pixels the host sends for a point on the display the
/// pointer is on: 1, or 2 if it sends a Retina display in full.
pub fn CursorWatch::poll(
  self : CursorWatch,
  scale~ : Double = 1,
) -> @session.Cursor? {
  let scale = if scale > 0 { scale.min(8) } else { 1 }
  // Before the picture: if the cursor changes in between, we look again.
  let seed = (self.seed)()
  if seed >= 0 && self.seen == Some((seed, scale)) {
    return None
  }
  let picture = (self.picture)(scale, MAX_SIDE)
  // No cursor is not remembered, so the next poll tries again.
  guard picture.length() > 0 else { return None }
  self.seen = Some((seed, scale))
  let id = content_id(picture)
  if self.shown is Some(shown) && shown.id == id {
    return None
  }
  if !self.shapes.contains(id) && read(picture, id) is Some(cursor) {
    if self.shapes.length() >= MAX_SHAPES {
      self.shapes.clear()
    }
    self.shapes[id] = cursor
  }
  self.shown = self.shapes.get(id)
  self.shown
}

///|
/// What `poll` last found, for a viewer that has just come.
pub fn CursorWatch::shown(self : CursorWatch) -> @session.Cursor? {
  self.shown
}

///|
/// An earlier cursor, for a viewer that asks for it again.
pub fn CursorWatch::find(self : CursorWatch, id : UInt64) -> @session.Cursor? {
  self.shapes.get(id)
}

///|
fn read(picture : Bytes, id : UInt64) -> @session.Cursor? {
  guard picture is [u32le(width), u32le(height), u32le(hot_x), u32le(hot_y), ..] else {
    return None
  }
  Some({
    id,
    hot_x: hot_x.reinterpret_as_int(),
    hot_y: hot_y.reinterpret_as_int(),
    width: width.reinterpret_as_int(),
    height: height.reinterpret_as_int(),
    compressed_rgba: @zstd.compress(straight(picture[16:])),
  })
}

///|
/// A number that is the same for the same picture and hotspot, on any day. Like
/// RustDesk's it has 53 bits, because some viewers are written in JavaScript.
fn content_id(picture : Bytes) -> UInt64 {
  let mut hash = 0xCBF2_9CE4_8422_2325UL
  for byte in picture {
    hash = (hash ^ byte.to_uint64()) * 0x100_0000_01B3
  }
  hash = (hash ^ (hash >> 32)) & 0x1F_FFFF_FFFF_FFFF
  if hash == 0 {
    1
  } else {
    hash
  }
}

///|
/// Divides by alpha: CoreGraphics draws multiplied, and viewers want it straight.
fn straight(pixels : BytesView) -> Bytes {
  Bytes::makei(pixels.length(), i => {
    let alpha = pixels[i / 4 * 4 + 3].to_int()
    if i % 4 == 3 || alpha == 0 || alpha == 255 {
      pixels[i]
    } else {
      ((pixels[i].to_int() * 255 + alpha / 2) / alpha).min(255).to_byte()
    }
  })
}
