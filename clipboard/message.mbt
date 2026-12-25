///|
/// Whether the machine takes several formats at once, by RustDesk's rule.
fn takes_many(version : String, platform : String) -> Bool {
  let version = @session.version_number(version)
  match platform {
    "" | "iOS" => false
    "Android" => version >= 1003030
    _ => version >= 1003000
  }
}

///|
/// The message that puts these on the machine's clipboard. An older machine gets
/// the text alone, and `None` if there is none.
pub fn message(
  items : Array[Item],
  version~ : String,
  platform~ : String,
) -> @proto.Message? {
  if takes_many(version, platform) {
    let all = packed(items)
    guard all.length() > 0 else { return None }
    Some(@proto.Message(union=MultiClipboards(@proto.MultiClipboards(all))))
  } else {
    guard items.iter().find_first(item => item.format is Text) is Some(text) &&
      pack(text) is Some(text) else {
      return None
    }
    Some(@proto.Message(union=Clipboard(text)))
  }
}

///|
/// As RustDesk sends them.
pub fn packed(items : Array[Item]) -> Array[@proto.Clipboard] {
  items.filter_map(pack)
}

///|
fn pack(item : Item) -> @proto.Clipboard? {
  let clipboard : @proto.Clipboard = Default::default()
  clipboard.format = match item.format {
    Text => Text
    Html => Html
    Rtf => Rtf
    Png => ImagePng
    Tiff => return None
  }
  clipboard.content = item.data
  if !(item.format is Png) {
    let packed = @zstd.compress(item.data)
    if packed.length() < item.data.length() {
      clipboard.content = packed
      clipboard.compress = true
    }
  }
  Some(clipboard)
}

///|
/// What to put on our clipboard when the machine copied something, which can be
/// nothing. The machine may be hostile: formats we do not know, broken content
/// and more than `MAX_CONTENT` are left out.
pub fn received(all : Array[@proto.Clipboard]) -> Array[Item] {
  let items = []
  let mut room = MAX_CONTENT
  for take in [text, html, rtf, image] {
    if take(all, room) is Some(item) {
      room -= item.data.length()
      items.push(item)
    }
  }
  items
}

///|
/// Only the first of each format counts, or thousands could each take long to
/// unpack.
fn first(
  all : Array[@proto.Clipboard],
  format : @proto.ClipboardFormat,
) -> @proto.Clipboard? {
  all.iter().find_first(clipboard => clipboard.format == format)
}

///|
/// The content, if it is not empty and fits.
fn unpack(clipboard : @proto.Clipboard, limit : Int32) -> Bytes? {
  let data = if clipboard.compress {
    @zstd.decompress(clipboard.content, limit~) catch {
      _ => return None
    }
  } else {
    clipboard.content
  }
  if data.length() > 0 && data.length() <= limit {
    Some(data)
  } else {
    None
  }
}

///|
/// The same, if it is UTF-8 as well.
fn unpack_text(
  all : Array[@proto.Clipboard],
  format : @proto.ClipboardFormat,
  limit : Int32,
) -> Bytes? {
  guard first(all, format) is Some(clipboard) &&
    unpack(clipboard, limit) is Some(data) else {
    return None
  }
  try {
    @utf8.decode(data) |> ignore
    Some(data)
  } catch {
    _ => None
  }
}

///|
fn text(all : Array[@proto.Clipboard], limit : Int32) -> Item? {
  unpack_text(all, Text, limit).map(data => { format: Text, data, })
}

///|
/// Programs on macOS take HTML for Latin-1 unless it says otherwise.
const HTML_HEAD : Bytes = b"<meta charset=\"utf-8\">"

///|
fn html(all : Array[@proto.Clipboard], limit : Int32) -> Item? {
  unpack_text(all, Html, limit - HTML_HEAD.length()).map(data => {
    format: Html,
    data: HTML_HEAD + data,
  })
}

///|
fn rtf(all : Array[@proto.Clipboard], limit : Int32) -> Item? {
  guard unpack_text(all, Rtf, limit) is Some(data) &&
    data[:].has_prefix(b"{\\rtf") else {
    return None
  }
  Some({ format: Rtf, data, })
}

///|
/// RustDesk sends an image as PNG, as RGBA pixels or as both.
fn image(all : Array[@proto.Clipboard], limit : Int32) -> Item? {
  if first(all, ImagePng) is Some(clipboard) &&
    unpack(clipboard, limit) is Some(data) &&
    is_png(data) {
    return Some({ format: Png, data, })
  }
  guard first(all, ImageRgba) is Some(clipboard) else { return None }
  let { width, height, .. } = clipboard
  guard is_size(width, height) &&
    unpack(clipboard, limit - TIFF_HEAD_LENGTH) is Some(rgba) &&
    rgba.length() == width * height * 4 else {
    return None
  }
  Some({ format: Tiff, data: tiff_head(width, height) + rgba, })
}
