///|
/// What the encoder is told for one of RustDesk's quality ratios.
priv struct Quality {
  /// In kbit/s.
  bitrate : Int32
  /// The finest quantizer. The coarsest is VP9's own, not RustDesk's; see
  /// `open_encoder` in capture.c.
  q_min : Int32
  /// How often a still picture is sent again to sharpen it.
  repeats : Int32
}

///|
/// As RustDesk does it for VP9 in `vpxcodec.rs`, except for the coarsest quantizer.
/// After that one, 20 repeats, RustDesk's number, leave small text blurred for good.
fn Quality::Quality(ratio : Float, width~ : Int32, height~ : Int32) -> Quality {
  let base = Float::from_int(@hosting.base_bitrate(width~, height~))
  let share = Float::from_int((ratio * 100).to_int().clamp(min=0, max=200)) /
    200
  let rest : Float = 1.0 - share
  {
    // libvpx refuses 0, which is what a tiny picture comes to.
    bitrate: (base * ratio).to_int().max(1),
    q_min: (rest * 36).round().to_int(),
    repeats: 45,
  }
}
