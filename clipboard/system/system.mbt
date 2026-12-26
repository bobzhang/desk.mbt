///|
#external
priv type PasteboardItem

///|
extern "c" fn is_ready() -> Bool = "desk_pasteboard_ready"

///|
#borrow(name)
extern "c" fn count(name : Bytes) -> Int64 = "desk_pasteboard_count"

///|
#borrow(name)
extern "c" fn types(name : Bytes) -> Bytes = "desk_pasteboard_types"

///|
#borrow(name, kind)
extern "c" fn get(name : Bytes, kind : Bytes, limit : Int32) -> Bytes = "desk_pasteboard_get"

///|
#borrow(name)
extern "c" fn tiff_as_png(name : Bytes, limit : Int32) -> Bytes = "desk_pasteboard_tiff_as_png"

///|
#borrow(png)
extern "c" fn pixels(png : Bytes, limit : Int32) -> Bytes = "desk_pasteboard_pixels"

///|
extern "c" fn new_item() -> PasteboardItem = "desk_pasteboard_item"

///|
#borrow(kind, content)
extern "c" fn PasteboardItem::add(
  self : PasteboardItem,
  kind : Bytes,
  content : Bytes,
) = "desk_pasteboard_add"

///|
#borrow(name)
extern "c" fn put(name : Bytes, item : PasteboardItem) -> Int64 = "desk_pasteboard_put"

///|
#borrow(name)
extern "c" fn remove(name : Bytes) = "desk_pasteboard_remove"

///|
/// The user's own clipboard, or `None` on a system where we have no access yet:
/// all but macOS.
///
/// With a name it is another one, only for those who know the name. Tests need
/// that, since they must not touch what the user copied. An empty name gives
/// `None`. Without `marked`, what is put there looks like any program's copy.
pub fn clipboard(
  name? : String,
  marked~ : Bool = true,
) -> @clipboard.Clipboard? {
  let name = match name {
    Some("") => return None
    Some(name) => @utf8.encode(name)
    None => b""
  }
  guard is_ready() else { return None }
  Some({
    count: () => count(name),
    types: () => {
      let lines = @utf8.decode_lossy(types(name))
      [
        for line in lines.split("\n") if line != "" => line.to_owned()
      ]
    },
    get: format => {
      let limit = @clipboard.MAX_CONTENT
      let data = get(name, type_of(format), limit)
      if data.length() > 0 {
        Some(data)
      } else if format is Png {
        let png = tiff_as_png(name, limit)
        if png.length() > 0 {
          Some(png)
        } else {
          None
        }
      } else {
        None
      }
    },
    put: items => {
      let item = new_item()
      for each in items {
        item.add(type_of(each.format), each.data)
      }
      if marked {
        item.add(@utf8.encode(@clipboard.OWNER_TYPE), OWNER)
      }
      put(name, item)
    },
    pixels: png => {
      let data = pixels(png, @clipboard.MAX_CONTENT)
      guard data.length() > 8 else { return None }
      let number = at => {
        data[at].to_int() |
        (data[at + 1].to_int() << 8) |
        (data[at + 2].to_int() << 16) |
        (data[at + 3].to_int() << 24)
      }
      Some({ width: number(0), height: number(4), data: data[8:].to_owned(), })
    },
  })
}

///|
/// Which end put the content there: 1 is RustDesk's host and 2 its client.
const OWNER : Bytes = b"\x02"

///|
fn type_of(format : @clipboard.Format) -> Bytes {
  match format {
    Text => b"public.utf8-plain-text"
    Html => b"public.html"
    Rtf => b"public.rtf"
    Png => b"public.png"
    Tiff => b"public.tiff"
  }
}

///|
/// Removes a clipboard made with a name.
pub fn remove_clipboard(name : String) -> Unit {
  if name != "" && is_ready() {
    remove(@utf8.encode(name))
  }
}
