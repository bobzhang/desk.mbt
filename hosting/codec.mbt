///|
#derive(Debug, Eq)
pub(all) enum Codec {
  VP8
  VP9
  AV1
  H264
  H265
}

///|
/// What a viewer can decode, and what it would like.
#derive(Debug, Eq)
pub(all) struct Decoding {
  codecs : Array[Codec]
  /// Those it can decode with full colour (4:4:4).
  full_colour : Array[Codec]
  prefer : Codec?
  prefer_full_colour : Bool
}

///|
/// What RustDesk assumes of viewers that say nothing.
fn Decoding::assumed() -> Decoding {
  { codecs: [VP9], full_colour: [], prefer: None, prefer_full_colour: false, }
}

///|
fn Decoding::of_message(message : @proto.SupportedDecoding) -> Decoding {
  let codecs = []
  if message.ability_vp8 > 0 {
    codecs.push(VP8)
  }
  if message.ability_vp9 > 0 {
    codecs.push(VP9)
  }
  if message.ability_av1 > 0 {
    codecs.push(AV1)
  }
  if message.ability_h264 > 0 {
    codecs.push(H264)
  }
  if message.ability_h265 > 0 {
    codecs.push(H265)
  }
  let full_colour = []
  if message.i444 is Some(i444) {
    if i444.vp9 {
      full_colour.push(VP9)
    }
    if i444.av1 {
      full_colour.push(AV1)
    }
  }
  {
    codecs,
    full_colour,
    prefer: match message.prefer {
      VP8 => Some(VP8)
      VP9 => Some(VP9)
      AV1 => Some(AV1)
      H264 => Some(H264)
      H265 => Some(H265)
      Auto | Unknown(_) => None
    },
    prefer_full_colour: message.prefer_chroma is I444,
  }
}

///|
/// The codec for all viewers together, for each display is encoded once, and
/// whether to use full colour. `encoders` are those this machine has;
/// `full_colour` those of them that can do that.
///
/// It is the one most viewers prefer, among those all can decode. With no
/// preference it is the first of H.265, H.264, AV1, VP9 and VP8. If viewers have
/// nothing in common it is VP9, as RustDesk expects everyone to know that.
pub fn choose_codec(
  viewers : Array[Decoding],
  encoders~ : Array[Codec],
  full_colour~ : Array[Codec] = [],
) -> (Codec, Bool) {
  let usable = [H265, H264, AV1, VP9, VP8].filter(codec => {
    encoders.contains(codec) &&
    viewers.all(viewer => viewer.codecs.contains(codec))
  })
  let mut best = usable.get(0).unwrap_or(VP9)
  let mut votes = 0
  for viewer in viewers {
    guard viewer.prefer is Some(codec) && usable.contains(codec) else {
      continue
    }
    let count = viewers.filter(viewer => viewer.prefer == Some(codec)).length()
    if count > votes {
      best = codec
      votes = count
    }
  }
  let full = full_colour.contains(best) &&
    !viewers.is_empty() &&
    viewers.all(viewer => {
      viewer.prefer_full_colour && viewer.full_colour.contains(best)
    })
  (best, full)
}
