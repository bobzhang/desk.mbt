///|
/// Runs with a clipboard of its own, never with the user's.
fn with_private(
  run : (@clipboard.Clipboard, String) -> Unit raise,
) -> Unit raise {
  let name = "dev.desk.test.\{@hex.encode(@env.rand(16).unwrap())}"
  // Other systems have none.
  guard @system.clipboard(name~) is Some(clipboard) else { return }
  defer @system.remove_clipboard(name)
  run(clipboard, name)
}

///|
test "an empty name is not the user's clipboard" {
  assert_true(@system.clipboard(name="") is None)
}

///|
test "several formats at once, and the count" {
  with_private((clipboard, name) => {
    assert_eq((clipboard.types)(), [])
    assert_true((clipboard.get)(Text) is None)
    let before = (clipboard.count)()
    assert_eq((clipboard.count)(), before)
    let items : Array[@clipboard.Item] = [
      { format: Text, data: b"h\xc3\xa9llo \xe6\xa1\x8c", },
      { format: Html, data: b"<b>x</b>", },
      { format: Rtf, data: b"{\\rtf1 x}", },
    ]
    let count = (clipboard.put)(items)
    assert_true(count != before)
    assert_eq((clipboard.count)(), count)
    // Another program sees the same.
    guard @system.clipboard(name~) is Some(other) else { fail("gone") }
    assert_eq((other.count)(), count)
    assert_true(other.read(relayed=true) == Some(items))
    // Our own mark keeps it from going back.
    assert_true((other.types)().contains(@clipboard.OWNER_TYPE))
    assert_true(other.read(relayed=false) is Some([]))
    guard @system.clipboard(name~, marked=false) is Some(program) else {
      fail("gone")
    }
    (program.put)(items) |> ignore
    assert_true(other.read(relayed=false) == Some(items))
    // Nothing of the old content stays.
    (clipboard.put)([{ format: Text, data: b"new", }]) |> ignore
    assert_true((clipboard.get)(Html) is None)
    assert_true((clipboard.get)(Text) == Some(b"new"))
  })
}

///|
test "RGBA from a machine is an image here, and can leave as PNG" {
  with_private((clipboard, _) => {
    let pixels = Bytes::makei(4 * 2 * 4, i => {
      if i % 4 == 3 {
        b'\xff'
      } else {
        b'\x80'
      }
    })
    let sent = @proto.Clipboard::Clipboard(false, pixels, 4, 2, ImageRgba, "")
    let items = @clipboard.received([sent])
    assert_eq(items.length(), 1)
    (clipboard.put)(items) |> ignore
    guard (clipboard.get)(Png) is Some(png) else { fail("not an image") }
    // Its size is right, and we would take it ourselves.
    assert_true(png[16:24] == b"\x00\x00\x00\x04\x00\x00\x00\x02")
    let back = @proto.Clipboard::Clipboard(false, png, 0, 0, ImagePng, "")
    assert_eq(@clipboard.received([back]).length(), 1)
  })
}

///|
test "the pixels of a PNG come back as they were" {
  with_private((clipboard, _) => {
    // Rows differ, and so do the channels. The second pixel is half transparent.
    let pixels = b"\xff\x00\x00\xff\x40\x80\xc0\x80\x00\x00\x00\x00" +
      b"\x01\x02\x03\xff\x00\xff\x00\xff\x00\x00\xff\xff"
    let sent = @proto.Clipboard::Clipboard(false, pixels, 3, 2, ImageRgba, "")
    (clipboard.put)(@clipboard.received([sent])) |> ignore
    guard (clipboard.get)(Png) is Some(png) &&
      (clipboard.pixels)(png) is Some({ width, height, data, }) else {
      fail("not an image")
    }
    assert_eq((width, height, data.length()), (3, 2, 24))
    for i in 0..<24 {
      // Rounding, where it is transparent.
      let off = (data[i].to_int() - pixels[i].to_int()).abs()
      assert_true(off <= (if i / 4 == 1 { 2 } else { 0 }))
    }
    for broken in [b"", b"no image", png[:png.length() / 2].to_owned()] {
      (clipboard.pixels)(broken) |> ignore
    }
    assert_true((clipboard.pixels)(b"no image") is None)
  })
}

///|
test "broken images do no harm" {
  with_private((clipboard, _) => {
    (clipboard.put)([{ format: Tiff, data: b"II*\x00broken", }]) |> ignore
    assert_true((clipboard.get)(Png) is None)
    (clipboard.put)([]) |> ignore
    assert_true(clipboard.read(relayed=true) == Some([]))
  })
}
