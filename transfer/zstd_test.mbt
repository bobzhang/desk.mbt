///|
fn unpack(data : BytesView, limit : Int32) -> Bytes raise {
  @zstd.decompress(data, limit~)
}

///|
test "files travel compressed with Zstandard" {
  let text = @samples.text(300_000)
  let picture = @samples.picture(200_000)
  let pair = pair(
    here=[("/up/text", text, 1)],
    there=[("/down/picture", picture, 1), ("/down/empty", b"", 1)],
    viewer=@transfer.Viewer(
      peer_version="1.5.6",
      peer_platform="Linux",
      here=Unix,
      compress=@zstd.compress,
      decompress=unpack,
    ),
    host=@transfer.Host(
      viewer_version="1.5.6",
      viewer_platform="Linux",
      here=Unix,
      compress=@zstd.compress,
      decompress=unpack,
    ),
  )
  let _ = pair.viewer.upload("/up/text", target="/got/text")
  let _ = pair.viewer.download("/down", into="/home")
  // The largest compressed block each way.
  let mut up = 0
  let mut down = 0
  while !pair.viewer.is_idle() {
    pair.budget = 1
    pair.run()
    for message in pair.to_host {
      if message.union
        is FileResponse({ union: Block({ data, compressed: true, .. }), }) {
        up = up.max(data.length())
      }
    }
    for message in pair.to_viewer {
      if message.union
        is FileResponse({ union: Block({ data, compressed: true, .. }), }) {
        down = down.max(data.length())
      }
    }
  }
  pair.budget = @int.MAX_VALUE
  pair.run()
  assert_eq(pair.there.get("/got/text"), Some(text))
  assert_eq(pair.here.get("/home/down/picture"), Some(picture))
  assert_eq(pair.here.get("/home/down/empty"), Some(b""))
  // Blocks are 128 KiB before compression.
  assert_true(up is (1..<100_000))
  assert_true(down is (1..<100_000))
}
