// Compares with the reference implementation, by way of the `zstd` command.

///|
/// What `zstd` with the given arguments makes of `input`.
async fn zstd(input : Bytes, args : Array[String]) -> Bytes {
  let mut output = b""
  @async.with_task_group(group => {
    let process = @process.spawn(
      group,
      "zstd",
      ["-q", "-c", ..args],
      stdin=FeedFromParent,
      stdout=Collect,
    )
    // Both ends at once, or full pipes would block each other.
    group.spawn_bg(() => {
      process.stdin.write(input)
      process.stdin.close()
    })
    output = process.stdout.read_all()
  })
  output
}

///|
fn join(parts : Array[Bytes]) -> Bytes {
  let size = parts.iter().fold(init=0, (n, part) => n + part.length())
  let out = FixedArray::make(size, b'\x00')
  let mut at = 0
  for part in parts {
    out.blit_from_bytesview(at, part)
    at += part.length()
  }
  Bytes::from_array(out)
}

///|
/// `zstd` takes frames in a row for one long content.
async test "zstd reads what compress writes" {
  let rand = @samples.generator(b"oracle")
  for round in 0..<20 {
    let frames = []
    let contents = []
    for _ in 0..<100 {
      let most = if round < 15 { 3000 } else { 300_000 }
      let content = @samples.mixed(rand, most)
      contents.push(content)
      frames.push(@zstd.compress(content))
    }
    let read = zstd(join(frames), ["-d"])
    assert_true(read == join(contents))
  }
}

///|
async test "zstd reads long contents" {
  for content in [@samples.text(9 << 20), @samples.picture(9 << 20)] {
    let frame = @zstd.compress(content)
    assert_true(zstd(frame, ["-d"]) == content)
  }
}

///|
async test "decompress reads what zstd writes" {
  let rand = @samples.generator(b"levels")
  let levels = [
    ["--fast=4"],
    ["-1"],
    ["-3"],
    ["-7"],
    ["-13"],
    ["-19"],
    ["--ultra", "-22"],
    ["-19", "--zstd=wlog=10"],
    ["-5", "--zstd=wlog=12", "--no-check"],
  ]
  for _ in 0..<12 {
    for level in levels {
      let content = @samples.mixed(rand, 400_000)
      let frame = zstd(content, level)
      assert_true(@zstd.decompress(frame, limit=content.length()) == content)
    }
  }
}
