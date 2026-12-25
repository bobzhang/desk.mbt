///|
/// libvpx's VP9 decoder, which keeps the last picture for comparing.
type Decoder

///|
pub extern "c" fn Decoder::Decoder() -> Decoder = "desk_media_decoder"

///|
/// Whether the frame gave one 4:2:0 picture.
#borrow(self, data)
pub extern "c" fn Decoder::decode(self : Decoder, data : Bytes) -> Bool = "desk_media_decode"

///|
#borrow(self)
pub extern "c" fn Decoder::width(self : Decoder) -> Int32 = "desk_media_width"

///|
#borrow(self)
pub extern "c" fn Decoder::height(self : Decoder) -> Int32 = "desk_media_height"

///|
/// The declared colour space; 1 is BT.601.
#borrow(self)
pub extern "c" fn Decoder::colours(self : Decoder) -> Int32 = "desk_media_colours"

///|
#borrow(self, out)
extern "c" fn compare_with(
  self : Decoder,
  number : Int32,
  out : FixedArray[Double],
) -> Unit = "desk_media_compare"

///|
/// How like its picture is to the pattern's with this number: the PSNR of Y, U
/// and V in dB.
pub fn Decoder::compare(
  self : Decoder,
  number : Int64,
) -> (Double, Double, Double) {
  let out = FixedArray::make(3, 0.0)
  compare_with(self, number.to_int(), out)
  (out[0], out[1], out[2])
}

///|
#borrow(self, out)
extern "c" fn mean_of(
  self : Decoder,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
  out : FixedArray[Double],
) = "desk_media_mean"

///|
/// The mean Y, U and V of a part of its picture, or -1 if it is not all inside.
pub fn Decoder::mean(
  self : Decoder,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> (Double, Double, Double) {
  let out = FixedArray::make(3, 0.0)
  mean_of(self, x, y, width, height, out)
  (out[0], out[1], out[2])
}

///|
/// Of this process.
pub extern "c" fn threads() -> Int32 = "desk_media_threads"

///|
/// Those of them that a capture has started, once they run.
pub extern "c" fn own_threads() -> Int32 = "desk_media_own_threads"

///|
/// Open file descriptors.
pub extern "c" fn files() -> Int32 = "desk_media_files"

///|
/// In bytes.
pub extern "c" fn memory() -> Int64 = "desk_media_memory"
