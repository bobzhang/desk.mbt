///|
/// Where a remote display appears on the canvas, in canvas units.
struct View {
  remote_left : Double
  remote_top : Double
  remote_width : Double
  remote_height : Double
  /// The furthest position allowed past the last pixel.
  overshoot : Double
  left : Double
  top : Double
  width : Double
  height : Double
}

///|
/// Places the display's picture at `left`, `top` with the given size.
pub fn View::View(
  display : @proto.DisplayInfo,
  platform~ : Platform,
  left~ : Double,
  top~ : Double,
  width~ : Double,
  height~ : Double,
) -> View {
  // Linux peers take positions in scaled units, although they report pixels.
  let scale = if platform is Linux && display.scale > 1 {
    display.scale
  } else {
    1.0
  }
  {
    remote_left: display.x.to_double(),
    remote_top: display.y.to_double(),
    remote_width: (display.width.to_double() / scale).trunc(),
    remote_height: (display.height.to_double() / scale).trunc(),
    // Windows snaps windows only when the pointer is past the edge.
    overshoot: if platform is Windows {
      0
    } else {
      1
    },
    left,
    top,
    width,
    height,
  }
}

///|
/// Centres the display on a canvas, as large as fits with its shape kept.
pub fn View::fit(
  display : @proto.DisplayInfo,
  platform~ : Platform,
  canvas_width~ : Double,
  canvas_height~ : Double,
) -> View {
  let width = display.width.to_double()
  let height = display.height.to_double()
  let scale = if width > 0 && height > 0 {
    (canvas_width / width).min(canvas_height / height)
  } else {
    0
  }
  let (width, height) = (width * scale, height * scale)
  View(
    display,
    platform~,
    left=(canvas_width - width) / 2,
    top=(canvas_height - height) / 2,
    width~,
    height~,
  )
}

///|
/// The position on the peer's desktop under a canvas position, moved to the
/// nearest edge when it is outside the display.
pub fn View::to_remote(self : View, x : Double, y : Double) -> (Int32, Int32) {
  (
    remote(
      x - self.left,
      self.width,
      self.remote_left,
      self.remote_width,
      self.overshoot,
    ),
    remote(
      y - self.top,
      self.height,
      self.remote_top,
      self.remote_height,
      self.overshoot,
    ),
  )
}

///|
/// Whether a canvas position is on the picture.
pub fn View::contains(self : View, x : Double, y : Double) -> Bool {
  x >= self.left &&
  x < self.left + self.width &&
  y >= self.top &&
  y < self.top + self.height
}

///|
fn remote(
  at : Double,
  shown : Double,
  origin : Double,
  length : Double,
  overshoot : Double,
) -> Int32 {
  let max = (length - overshoot).max(0)
  guard shown > 0 && !at.is_nan() else { return origin.to_int() }
  let pixel = length / shown
  let mut position = at * pixel
  if pixel > 1 && shown - at < 3 {
    // A shrunk picture's last canvas pixel stands for several remote ones. Reach
    // the very edge, where hidden docks and taskbars open.
    position += pixel - 1
  }
  (origin + clamp(position.floor(), 0, max)).to_int()
}
