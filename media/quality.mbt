///|
/// What the encoder is told for one of RustDesk's quality ratios.
priv struct Quality {
  /// In kbit/s.
  bitrate : Int32
  q_min : Int32
  q_max : Int32
  /// How often a still picture is sent again to sharpen it.
  repeats : Int32
}

///|
/// As RustDesk does it for VP9, in `vpxcodec.rs` and `static_refresh.rs`.
fn Quality::Quality(ratio : Float, width~ : Int32, height~ : Int32) -> Quality {
  let base = Float::from_int(@hosting.base_bitrate(width~, height~))
  let share = Float::from_int((ratio * 100).to_int().clamp(min=0, max=200)) /
    200
  let rest : Float = 1.0 - share
  let between = fn(low : Float, high : Float) -> Int32 {
    (rest * low + share * high).round().to_int()
  }
  {
    // libvpx refuses 0, which is what a tiny picture comes to.
    bitrate: (base * ratio).to_int().max(1),
    q_min: between(36, 0),
    q_max: between(56, 37),
    repeats: if ratio >= 0.5 {
      20
    } else {
      40
    },
  }
}
