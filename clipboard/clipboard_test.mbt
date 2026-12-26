///|
fn entry(
  format : @proto.ClipboardFormat,
  content : Bytes,
  compress~ : Bool = false,
  width~ : Int32 = 0,
  height~ : Int32 = 0,
) -> @proto.Clipboard {
  @proto.Clipboard(compress, content, width, height, format, "")
}

///|
fn item(format : @clipboard.Format, data : Bytes) -> @clipboard.Item {
  { format, data, }
}

///|
/// One transparent pixel.
let png : Bytes = b"\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\x0bIDAT\x78\x9c\x63\x60\x00\x02\x00\x00\x05\x00\x01\x7a\x5e\xab\x3f\x00\x00\x00\x00IEND\xae\x42\x60\x82"

///|
fn put(data : Bytes, at : Int32, new : Bytes) -> Bytes {
  data[:at].to_owned() + new + data[at + new.length():].to_owned()
}

///|
test "every format arrives, packed or not" {
  let long = b"héllo 桌面 ".repeat(100)
  let got = @clipboard.received([
    entry(Text, @zstd.compress(long), compress=true),
    entry(Rtf, b"{\\rtf1 hello}"),
    entry(Html, b"<b>h\xc3\xa9llo</b>"),
    entry(ImagePng, png),
  ])
  debug_inspect(got.map(item => item.format), content="[Text, Html, Rtf, Png]")
  assert_true(got[0].data == long)
  assert_true(got[1].data == b"<meta charset=\"utf-8\"><b>h\xc3\xa9llo</b>")
  assert_true(got[2].data == b"{\\rtf1 hello}")
  assert_true(got[3].data == png)
}

///|
test "what is broken, unknown or empty is left out" {
  for
    bad in [
      entry(Text, b""),
      entry(Text, b"\xff\xfe"),
      entry(Text, b"cut \xc3"),
      entry(Text, b"not zstandard", compress=true),
      entry(Html, b"\xc3("),
      entry(Rtf, b"no rtf"),
      entry(ImageSvg, b"<svg/>"),
      entry(Special, b"x"),
      entry(ImagePng, b"GIF89a"),
    ] {
    assert_eq(@clipboard.received([bad]).length(), 0)
    // The rest still counts.
    let good = entry(if bad.format == Text { Html } else { Text }, b"good")
    assert_eq(@clipboard.received([bad, good]).length(), 1)
  }
  let unknown = entry(Text, b"x")
  unknown.format = Unknown(77)
  assert_eq(@clipboard.received([unknown]).length(), 0)
  assert_eq(@clipboard.received([]).length(), 0)
}

///|
test "only the first of each format counts" {
  let got = @clipboard.received([
    entry(Text, b"one"),
    entry(Text, b"two"),
    entry(Html, b"\xff"),
    entry(Html, b"fine"),
  ])
  assert_true(got == [item(Text, b"one")])
}

///|
test "content that grows too large is refused" {
  let limit = @clipboard.MAX_CONTENT
  let bomb = @zstd.compress(Bytes::make(limit + 1, b'x'))
  assert_true(bomb.length() < limit / 100)
  assert_eq(@clipboard.received([entry(Text, bomb, compress=true)]).length(), 0)
  // The formats share the room.
  let half = @zstd.compress(Bytes::make(limit / 2, b'x'))
  let got = @clipboard.received([
    entry(Text, half, compress=true),
    entry(Html, half, compress=true),
  ])
  debug_inspect(got.map(item => item.format), content="[Text]")
}

///|
test "PNG files are looked at" {
  let ok = data => @clipboard.received([entry(ImagePng, data)]).length() == 1
  assert_true(ok(png))
  for length in 0..<png.length() {
    assert_false(ok(png[:length].to_owned()))
  }
  assert_false(ok(png + b"x"))
  // A size of zero, below zero, and one that would need too much memory.
  assert_false(ok(put(png, 16, b"\x00\x00\x00\x00")))
  assert_false(ok(put(png, 16, b"\xff\xff\xff\xff")))
  assert_false(ok(put(png, 16, b"\x00\x00\x80\x00\x00\x00\x80\x00")))
  // Chunks whose lengths lead out of the file or backwards.
  assert_false(ok(put(png, 33, b"\x7f\xff\xff\xff")))
  assert_false(ok(put(png, 33, b"\xff\xff\xff\xf4")))
}

///|
test "RGBA becomes a TIFF, unless there is a PNG" {
  let pixels = Bytes::makei(2 * 3 * 4, i => i.to_byte())
  let rgba = (width, height) => {
    @clipboard.received([entry(ImageRgba, pixels, width~, height~)])
  }
  guard rgba(2, 3) is [{ format: Tiff, data, }] else { fail("no image") }
  assert_eq(data.length(), 144 + pixels.length())
  assert_true(data[:4] == b"II*\x00")
  assert_true(data[144:] == pixels)
  for size in [(3, 3), (0, 0), (-2, -3), (-1, 6), (65536, 65536), (0, 3)] {
    assert_eq(rgba(size.0, size.1).length(), 0)
  }
  let both = entry(ImageRgba, pixels, width=2, height=3)
  let got = @clipboard.received([both, entry(ImagePng, png)])
  assert_true(got == [item(Png, png)])
  // A broken PNG does not spoil the other.
  let got = @clipboard.received([both, entry(ImagePng, b"broken")])
  debug_inspect(got.map(item => item.format), content="[Tiff]")
}

///|
test "sent as RustDesk does" {
  let long = b"0123456789".repeat(100)
  let items = [
    item(Text, long),
    item(Html, b"<b>x</b>"),
    item(Rtf, b"{\\rtf1 x}"),
    item(Png, png),
  ]
  guard @clipboard.message(items, version="1.5.5", platform="Linux")
    is Some({ union: MultiClipboards({ clipboards: all, }), }) else {
    fail("not several")
  }
  assert_true(all.map(one => one.format) == [Text, Html, Rtf, ImagePng])
  // Packing makes the short ones longer, and a PNG is packed already.
  assert_true(all.map(one => one.compress) == [true, false, false, false])
  assert_true(@zstd.decompress(all[0].content, limit=2000) == long)
  assert_true(all[3].content == png)
}

///|
test "an older machine gets the text alone" {
  let items = [item(Png, png), item(Text, b"hello")]
  let single = (version, platform) => {
    match @clipboard.message(items, version~, platform~) {
      Some({ union: Clipboard({ content: b"hello", format: Text, .. }), }) =>
        true
      Some({ union: MultiClipboards(_), }) => false
      _ => fail("nothing useful")
    }
  }
  assert_true(single("1.2.9", "Linux"))
  assert_false(single("1.3.0", "Linux"))
  assert_true(single("1.3.2", "Android"))
  assert_false(single("1.3.3", "Android"))
  assert_true(single("1.5.5", "iOS"))
  assert_true(single("1.5.5", ""))
  let image = [item(Png, png)]
  assert_true(
    @clipboard.message(image, version="1.2.9", platform="Linux") is None,
  )
  assert_true(@clipboard.message([], version="1.5.5", platform="Linux") is None)
}

///|
/// A clipboard with these types on it, which counts how often content is read.
fn board(
  types : Array[String],
  reads : Ref[Int32],
  meanwhile~ : () -> Unit = () => (),
  count~ : Ref[Int64] = { val: 1, },
) -> @clipboard.Clipboard {
  {
    count: () => count.val,
    types: () => types.copy(),
    get: format => {
      reads.val += 1
      meanwhile()
      if format is Text {
        Some(b"secret?")
      } else {
        None
      }
    },
    put: _ => 0,
    pixels: _ => None,
  }
}

///|
test "Windows gets the pixels of an image as well" {
  let items = [item(Text, b"a"), item(Png, png)]
  let pixels = (_ : Bytes) => {
    Some(@clipboard.Pixels::{
      width: 40,
      height: 1,
      data: Bytes::make(160, b'\x07'),
    })
  }
  let formats = (platform, pixels) => {
    guard @clipboard.message(items, version="1.5.5", platform~, pixels~)
      is Some({ union: MultiClipboards({ clipboards, }), }) else {
      return []
    }
    clipboards.map(entry => entry.format)
  }
  // In RustDesk's order.
  assert_eq(formats("Windows", pixels), [Text, ImageRgba, ImagePng])
  assert_eq(formats("Mac OS", pixels), [Text, ImagePng])
  // Too large or broken.
  assert_eq(formats("Windows", _ => None), [Text, ImagePng])
  let sent = @clipboard.packed([item(Png, png)], pixels~)
  assert_true(sent[0].compress && sent[0].content.length() < 160)
  assert_eq((sent[0].width, sent[0].height), (40, 1))
  // We would take it ourselves.
  assert_eq(@clipboard.received([sent[0]]).length(), 1)
}

///|
test "what is marked as private is not even read" {
  for
    mark in [
      "org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType", "org.nspasteboard.AutoGeneratedType",
      "com.agilebits.onepassword", "public.file-url",
    ] {
    let reads : Ref[Int32] = { val: 0, }
    let board = board(["public.utf8-plain-text", mark], reads)
    for relayed in [true, false] {
      assert_true(board.read(relayed~) is Some([]))
    }
    assert_eq(reads.val, 0)
  }
  let reads : Ref[Int32] = { val: 0, }
  let board = board(["public.utf8-plain-text"], reads)
  assert_true(board.read(relayed=false) is Some([{ data: b"secret?", .. }]))
}

///|
test "what a viewer put there is only passed on if wanted" {
  let board = board([@clipboard.OWNER_TYPE], { val: 0, })
  assert_true(board.read(relayed=false) is Some([]))
  assert_true(board.read(relayed=true) is Some([_]))
}

///|
test "a clipboard that changes while it is read" {
  let types = ["public.utf8-plain-text"]
  let count : Ref[Int64] = { val: 1L, }
  let changing = board(types, { val: 0, }, count~, meanwhile=() => {
    count.val += 1
  })
  assert_true(changing.read(relayed=false) is None)
  // Some programs add the mark last.
  let marking = board(types, { val: 0, }, meanwhile=() => {
    types.push("org.nspasteboard.ConcealedType")
  })
  assert_true(marking.read(relayed=false) is Some([]))
}
