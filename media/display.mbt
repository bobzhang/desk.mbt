///|
/// One of this Mac's displays.
#derive(Debug, Eq)
pub(all) struct ScreenDisplay {
  /// The system's number, for `Source::Screen`.
  id : UInt32
  /// The one with the menu bar.
  primary : Bool
  /// As viewers want to know it: the origin in points but the size in pixels,
  /// with the scale between them, because they compute mouse positions so.
  display : @hosting.Display
}

///|
/// The displays that show something, in the order of their ids, which does not
/// change when another one becomes the primary.
///
/// Without `retina` the sizes are in points and the scale is 1. RustDesk reports
/// that while it sends two displays or more, since viewers place them side by
/// side and origins in points do not match sizes in pixels.
pub fn displays(retina~ : Bool = true) -> Array[ScreenDisplay] {
  let numbers = FixedArray::make(MAX_DISPLAYS * 7, 0.0)
  let found = []
  for i in 0..<list_displays(numbers) {
    let at = i * 7
    let scale = if retina && numbers[at + 6] > 1 { numbers[at + 6] } else { 1 }
    let (across, down) = (numbers[at + 4], numbers[at + 5])
    let id = numbers[at].to_uint()
    let display = @hosting.Display(
      x=numbers[at + 2].to_int(),
      y=numbers[at + 3].to_int(),
      width=(across * scale).round().to_int(),
      height=(down * scale).round().to_int(),
      name="\{id}",
      scale~,
      original=(across.to_int(), down.to_int()),
    )
    found.push({ id, primary: numbers[at + 1] != 0, display, })
  }
  found.sort_by((a, b) => a.id.compare(b.id))
  found
}

///|
/// Whether macOS lets this program record the screen. It never asks the user. A
/// program may have to be started again before a new permission shows here.
pub extern "c" fn may_record() -> Bool = "desk_media_may_record"

///|
/// Shows the system's dialog about recording the screen, unless the user has
/// answered it before, and says whether recording is allowed now.
pub extern "c" fn ask_to_record() -> Bool = "desk_media_ask_to_record"
