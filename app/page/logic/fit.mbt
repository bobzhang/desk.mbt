///|
/// A place on the page in CSS pixels.
#derive(Eq, Debug)
pub(all) struct Rect {
  left : Double
  top : Double
  width : Double
  height : Double
}

///|
/// The largest size with the picture's shape that fits the area, centred and on
/// whole device pixels. `density` is device pixels per CSS pixel. A picture that
/// nearly fits pixel for pixel is shown exactly so, because that is sharper.
pub fn fit(
  area_width~ : Double,
  area_height~ : Double,
  width~ : Int32,
  height~ : Int32,
  density~ : Double,
) -> Rect {
  guard area_width > 0 &&
    area_height > 0 &&
    width > 0 &&
    height > 0 &&
    density > 0 else {
    return { left: 0, top: 0, width: 0, height: 0, }
  }
  // From here on in device pixels.
  let (room_x, room_y) = (area_width * density, area_height * density)
  let (w, h) = (width.to_double(), height.to_double())
  let scale = (room_x / w).min(room_y / h)
  let scale = if scale >= 1 && scale < 1.03 { 1.0 } else { scale }
  let shown_x = (w * scale).round().max(1)
  let shown_y = (h * scale).round().max(1)
  {
    left: ((room_x - shown_x) / 2).max(0).floor() / density,
    top: ((room_y - shown_y) / 2).max(0).floor() / density,
    width: shown_x / density,
    height: shown_y / density,
  }
}

///|
/// Where the pointer is on the picture.
pub fn Rect::place(self : Rect, x : Double, y : Double) -> @link.Place {
  let part = (at : Double, length : Double) => {
    if length > 0 {
      at / length
    } else {
      0.0
    }
  }
  {
    x: part(x - self.left, self.width),
    y: part(y - self.top, self.height),
    width: self.width,
    height: self.height,
  }
}

///|
/// The size to show a cursor at, in CSS pixels, given how much the picture is
/// scaled: like the rest of the picture, but never too small to see, nor larger
/// than browsers allow.
pub fn cursor_scale(
  width : Int32,
  height : Int32,
  picture_scale : Double,
) -> Double {
  let longest = width.max(height).to_double()
  guard longest > 0 && picture_scale > 0 else { return 1 }
  // An arrow in a box of 32 is about 20 high.
  let smallest = longest.min(24) / longest
  picture_scale.max(smallest).min(128 / longest)
}
