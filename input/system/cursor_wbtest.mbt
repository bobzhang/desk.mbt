///|
/// A picture as `desk_cursor_picture` gives it, in one colour.
fn plain(
  width : Int32,
  height : Int32,
  hot : (Int32, Int32),
  pixel : Bytes,
) -> Bytes {
  let header = [width, height, hot.0, hot.1]
  Bytes::makei(16 + width * height * 4, i => {
    if i < 16 {
      (header[i / 4] >> (i % 4 * 8)).to_byte()
    } else {
      pixel[i % 4]
    }
  })
}

///|
test "a cursor comes once for each change" {
  let mut seed = 1L
  let mut picture = plain(2, 3, (1, 2), b"\x40\x20\x00\x80")
  let mut drawn = 0
  let watch = CursorWatch::on(() => seed, (_, _) => {
    drawn += 1
    picture
  })
  assert_true(watch.shown() is None)
  guard watch.poll() is Some(first) else { fail("no cursor") }
  assert_eq((first.width, first.height), (2, 3))
  assert_eq((first.hot_x, first.hot_y), (1, 2))
  // Not multiplied by alpha any more.
  assert_eq(
    @zstd.decompress(first.compressed_rgba, limit=24),
    b"\x80\x40\x00\x80".repeat(6),
  )
  for _ in 0..<30 {
    assert_true(watch.poll() is None)
  }
  assert_eq(drawn, 1)
  // The system says it changed, but it looks the same.
  seed = 2
  assert_true(watch.poll() is None)
  assert_eq(drawn, 2)
  seed = 3
  picture = plain(2, 3, (0, 2), b"\x40\x20\x00\x80")
  guard watch.poll() is Some(second) else { fail("no cursor") }
  assert_true(second.id != first.id)
  // Back again: the same number, now and in another run.
  seed = 4
  picture = plain(2, 3, (1, 2), b"\x40\x20\x00\x80")
  guard watch.poll() is Some(third) else { fail("no cursor") }
  assert_eq(third.id, first.id)
  inspect(first.id, content="7427870260206188")
  assert_true(watch.shown() is Some(shown) && shown.id == first.id)
  assert_true(watch.find(second.id) is Some(found) && found.hot_x == 0)
  assert_true(watch.find(1) is None)
}

///|
test "no cursor is asked for again" {
  let mut picture = b""
  let watch = CursorWatch::on(() => 1, (_, _) => picture)
  assert_true(watch.poll() is None)
  picture = plain(1, 1, (0, 0), b"\xff\xff\xff\xff")
  assert_true(watch.poll() is Some(_))
}

///|
test "without a seed every poll looks at the picture" {
  let mut picture = plain(1, 1, (0, 0), b"\x00\x00\x00\xff")
  let watch = CursorWatch::on(() => -1, (_, _) => picture)
  assert_true(watch.poll() is Some(_))
  assert_true(watch.poll() is None)
  picture = plain(1, 1, (0, 0), b"\x01\x00\x00\xff")
  assert_true(watch.poll() is Some(_))
}

///|
test "another scale is another picture" {
  let scales = []
  let watch = CursorWatch::on(() => 1, (scale, limit) => {
    scales.push(scale)
    let side = scale.to_int().min(limit)
    plain(side, side, (0, 0), b"\x00\x00\x00\xff")
  })
  assert_true(watch.poll() is Some({ width: 1, .. }))
  assert_true(watch.poll(scale=2) is Some({ width: 2, .. }))
  assert_true(watch.poll(scale=2) is None)
  for scale in [0.0, -1, 0.0 / 0.0, 1.0 / 0.0] {
    watch.poll(scale~) |> ignore
  }
  assert_eq(scales, [1, 2, 1, 8])
}

///|
test "animated cursors do not fill the memory" {
  let mut seed = 0L
  let watch = CursorWatch::on(() => seed, (_, _) => {
    let byte = seed.to_byte()
    plain(1, 1, (0, 0), [byte, (seed >> 8).to_byte(), b'\x00', b'\xff'])
  })
  for _ in 0..<1000 {
    seed += 1
    guard watch.poll() is Some(cursor) else { fail("no cursor") }
    assert_true(watch.find(cursor.id) is Some(_))
  }
  assert_true(watch.shapes.length() <= MAX_SHAPES)
}

///|
test "transparency" {
  assert_eq(
    straight(
      b"\x00\x00\x00\x00\x01\x01\x01\x01\x05\x03\x01\xff\x09\x02\x04\x03",
    ),
    b"\x00\x00\x00\x00\xff\xff\xff\x01\x05\x03\x01\xff\xff\xaa\xff\x03",
  )
}

///|
/// This Mac's own cursor, if someone is logged in.
test "the cursor of this Mac" {
  let watch = CursorWatch()
  guard watch.poll() is Some(cursor) else { return }
  guard watch.poll(scale=2) is Some(large) else { return }
  for each in [cursor, large] {
    assert_true(each.width >= 1 && each.width <= MAX_SIDE)
    assert_true(each.height >= 1 && each.height <= MAX_SIDE)
    assert_true(each.hot_x >= 0 && each.hot_x < each.width)
    assert_true(each.hot_y >= 0 && each.hot_y < each.height)
    let size = each.width * each.height * 4
    let pixels = @zstd.decompress(each.compressed_rgba, limit=size)
    assert_eq(pixels.length(), size)
  }
  if large.width < MAX_SIDE && large.height < MAX_SIDE {
    assert_eq((large.width + 1) / 2, cursor.width)
    assert_eq((large.height + 1) / 2, cursor.height)
  }
}
