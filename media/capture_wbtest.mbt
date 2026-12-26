///|
extern "c" fn now() -> Int64 = "desk_media_now"

///|
/// As if the screen had failed.
#borrow(handle)
extern "c" fn break_it(handle : Handle, kind : Int32) -> Unit = "desk_media_break"

///|
/// Fails instead of waiting for ever.
async fn Capture::soon(self : Capture, about : FixedArray[Int64]) -> Frame? {
  @async.with_timeout(2000, () => self.next_about(about))
}

///|
fn about() -> FixedArray[Int64] {
  FixedArray::make(6, 0)
}

///|
/// The rates RustDesk's own code gives, from running it.
test "quality is mapped as RustDesk does" {
  let cases : Array[(Float, Int32, Int32)] = [
    (0.1, 34, 207),
    (0.2, 32, 414),
    (0.25, 32, 518),
    (0.5, 27, 1036),
    (0.67, 24, 1388),
    (1, 18, 2073),
    (1.25, 14, 2591),
    (1.5, 9, 3109),
    (2, 0, 4146),
    (40, 0, 82920),
  ]
  for one in cases {
    let quality = Quality(one.0, width=1920, height=1080)
    assert_eq((quality.q_min, quality.bitrate), (one.1, one.2))
  }
  // Every thousandth up to 2.1, folded into one number.
  let mut all = 0UL
  for i in 0..<=2100 {
    let quality = Quality(Float::from_int(i) / 1000, width=1, height=1)
    all = all * 1000003 + quality.q_min.to_uint64()
  }
  assert_eq(all, 715241991836920850)
}

///|
/// The encoder alone, which takes the pattern's pictures by their number at the
/// times it is told.
priv type Trial

///|
extern "c" fn Trial::Trial(
  width : Int32,
  height : Int32,
  bitrate : Int32,
  q_min : Int32,
) -> Trial = "desk_media_trial"

///|
/// Nothing if the encoder left the picture out. A `number` below 0 is the last
/// picture again.
#borrow(self)
extern "c" fn Trial::encode(self : Trial, number : Int32, pts : Int64) -> Bytes = "desk_media_trial_encode"

///|
/// Everything moves: 44 rows further with each picture, 30 a second. The result
/// does not depend on how fast the machine is.
test "a screen where everything moves keeps moving" {
  for size in [(1280, 720), (1920, 1080)] {
    let (width, height) = size
    let quality = Quality(0.67, width~, height~)
    let trial = Trial(width, height, quality.bitrate, quality.q_min)
    let decoder = @oracle.Decoder()
    let mut pts = 0L
    let show = (number : Int32) => {
      let data = trial.encode(number, pts)
      if data.length() > 0 {
        assert_true(decoder.decode(data))
        assert_eq((decoder.width(), decoder.height()), size)
        // Two bits that start every frame, and two for profile 0.
        assert_eq(data[0] >> 4, b'\x08')
      }
      data.length()
    }
    // As sharp as a still screen gets.
    show(0) |> ignore
    for _ in 0..<20 {
      pts += 100
      show(-1) |> ignore
    }
    let still = decoder.compare(0).0
    assert_true(still > 41, msg="\{still}")

    let begin = pts
    let mut frames = 0
    let mut gap = 0L
    let mut last = pts
    let mut bytes = 0
    for i in 1..<=150 {
      pts = begin + i.to_int64() * 1000 / 30
      let length = show(i * 11)
      if length > 0 {
        frames += 1
        bytes += length
        gap = gap.max(pts - last)
        last = pts
      }
    }
    let rate = bytes * 8 / 5000
    assert_true(frames >= 100, msg="\{frames} frames in 5 seconds")
    assert_true(gap <= 200, msg="\{gap} ms without a frame")
    assert_true(
      rate <= quality.bitrate * 5 / 4,
      msg="\{rate} kbit/s of \{quality.bitrate}",
    )
    // Coarse, but this picture and not another.
    let (moving, _, _) = decoder.compare(1650)
    assert_true(moving > decoder.compare(1639).0 + 1.5, msg="\{moving}")

    // The text is the same every 256 pictures, so now only the block moves, and
    // what is still is sharp again before the rest.
    let mut number = 1650
    for _ in 0..<4 {
      number += 256
      pts += 33
      show(number) |> ignore
    }
    let beside = decoder.compare(number.to_int64()).0
    assert_true(beside > moving + 3, msg="\{moving} to \{beside}")

    // Then all stops.
    for _ in 0..<20 {
      pts += 100
      show(-1) |> ignore
    }
    let again = decoder.compare(number.to_int64()).0
    assert_true(again > 30, msg="\{moving} to \{again}")
  }
}

///|
async test "frames come at the asked rate and look like what was drawn" {
  let capture = Capture::start(
    Pattern(frames=None),
    width=1280,
    height=720,
    fps=60,
    ratio=2,
  )
  defer capture.close()
  let decoder = @oracle.Decoder()
  let about = about()
  let begin = now()
  let mut count = 0
  let mut last = -1L
  while now() - begin < 500_000_000 {
    guard capture.soon(about) is Some(frame) else { fail("ended") }
    assert_eq(frame.key, count == 0)
    assert_true(frame.pts > last)
    last = frame.pts
    assert_true(decoder.decode(frame.data))
    count += 1
  }
  let rate = count.to_double() * 1.0e9 / (now() - begin).to_double()
  // Never more than asked for. A busy machine draws fewer: CI's about 14 to 31.
  assert_true(rate > 5 && rate < 66, msg="\{rate} frames a second")
  assert_eq((decoder.width(), decoder.height()), (1280, 720))
  assert_eq(decoder.colours(), 1)
  let (y, u, v) = decoder.compare(about[3])
  assert_true(y > 28 && u > 35 && v > 35, msg="\{y} \{u} \{v}")
  // Not just any picture would do.
  assert_true(decoder.compare(about[3] + 5).0 < y - 10)

  // A lower rate counts from the next picture on.
  capture.set_fps(10)
  for _ in 0..<3 {
    capture.soon(about) |> ignore
  }
  let begin = now()
  for _ in 0..<3 {
    capture.soon(about) |> ignore
  }
  let took = (now() - begin) / 1_000_000
  assert_true(took is (200..<=1000), msg="\{took} ms")
}

///|
async test "a still picture gets sharper, then rests, and can be asked for" {
  let capture = Capture::start(
    Pattern(frames=Some(10)),
    width=640,
    height=360,
    fps=60,
    ratio=1,
  )
  defer capture.close()
  let decoder = @oracle.Decoder()
  let about = about()
  let mut moved = 0.0
  let mut repeats = 0
  while @async.with_timeout_opt(300, () => capture.next_about(about))
        is Some(Some(frame)) {
    assert_true(decoder.decode(frame.data))
    if about[3] < 9 {
      assert_false(frame.repeated)
      continue
    }
    if moved == 0 {
      moved = decoder.compare(9).0
    } else {
      repeats += 1
    }
  }
  let still = decoder.compare(9)
  // The last picture itself may have been left out by the encoder.
  assert_true(repeats is (19..<=20), msg="\{repeats}")
  assert_true(still.0 > moved, msg="\{moved} to \{still.0}")

  let asked = now()
  capture.request_key_frame()
  guard capture.soon(about) is Some(frame) else { fail("ended") }
  let took = (now() - asked) / 1_000_000
  assert_true(frame.key && frame.repeated)
  assert_true(took < 500, msg="\{took} ms")
  // A key frame needs nothing before it.
  let decoder = @oracle.Decoder()
  assert_true(decoder.decode(frame.data))
  let first = decoder.compare(9)
  assert_true(
    first.0 > 20 && first.1 > 30 && first.2 > 30,
    msg="\{first.0} \{first.1} \{first.2}",
  )
  // It is sharpened again.
  guard capture.soon(about) is Some(frame) else { fail("ended") }
  assert_true(!frame.key && frame.repeated)
  assert_true(decoder.decode(frame.data))
}

///|
async test "a key frame while moving" {
  let capture = Capture::start(
    Pattern(frames=None),
    width=640,
    height=360,
    fps=60,
    ratio=4,
  )
  defer capture.close()
  let about = about()
  for _ in 0..<5 {
    capture.soon(about) |> ignore
  }
  capture.request_key_frame()
  // One may have been on its way.
  let decoder = @oracle.Decoder()
  let mut keys = 0
  for i in 0..<10 {
    guard capture.soon(about) is Some(frame) else { fail("ended") }
    if frame.key {
      assert_true(i < 3)
      keys += 1
    }
    if keys > 0 {
      assert_true(decoder.decode(frame.data))
    }
  }
  assert_eq(keys, 1)
}

///|
async test "a slow reader misses pictures, not frames of the stream" {
  let capture = Capture::start(
    Pattern(frames=None),
    width=640,
    height=360,
    fps=60,
    ratio=2,
  )
  defer capture.close()
  let decoder = @oracle.Decoder()
  let about = about()
  let mut late = 0L
  for _ in 0..<8 {
    guard capture.soon(about) is Some(frame) else { fail("ended") }
    assert_true(decoder.decode(frame.data))
    let (y, u, v) = decoder.compare(about[3])
    assert_true(y > 22 && u > 30 && v > 30, msg="\{y} \{u} \{v}")
    late = (now() - about[4]) / 1_000_000
    @async.sleep(250)
  }
  // The eighth frame would show picture 7 if none were left out. A pause is worth
  // 15 pictures here, and still several on a machine that draws 14 a second, as
  // CI's once did.
  assert_true(about[3] >= 14, msg="picture \{about[3]}")
  // The frame that waits may be as old as the pause, but behind it is no queue.
  assert_true(late < 450, msg="\{late} ms")
}

///|
async test "any size" {
  for
    size in [
      (1366, 768),
      (1367, 769),
      (641, 2),
      (17, 35),
      (3, 5),
      (2, 2),
      (1, 1),
    ] {
    let (width, height) = size
    let capture = Capture::start(
      Pattern(frames=Some(2)),
      width~,
      height~,
      fps=60,
      ratio=2,
    )
    defer capture.close()
    let decoder = @oracle.Decoder()
    let about = about()
    // The encoder finds one pixel not worth a second frame.
    for _ in 0..<(if width == 1 { 1 } else { 3 }) {
      guard capture.soon(about) is Some(frame) else { fail("ended") }
      assert_true(decoder.decode(frame.data))
    }
    assert_eq((decoder.width(), decoder.height()), size)
    let (y, u, v) = decoder.compare(about[3])
    assert_true(
      y > 24 && u > 28 && v > 28,
      msg="\{width}x\{height}: \{y} \{u} \{v}",
    )
  }
  for size in [(0, 10), (10, 0), (-1, 5), (16385, 10)] {
    let (width, height) = size
    try
      Capture::start(Pattern(frames=None), width~, height~, fps=30, ratio=1)
    catch {
      error => assert_eq(error, BadSize(width, height))
    } noraise {
      _ => fail("\{width}x\{height} was taken")
    }
  }
}

///|
async test "the quality can change while it runs" {
  let capture = Capture::start(
    Pattern(frames=None),
    width=640,
    height=360,
    fps=60,
    ratio=4,
  )
  defer capture.close()
  let decoder = @oracle.Decoder()
  let about = about()
  let likeness = async fn() {
    for _ in 0..<15 {
      guard capture.soon(about) is Some(frame) else { fail("ended") }
      assert_true(decoder.decode(frame.data))
    }
    decoder.compare(about[3]).0
  }
  let good = likeness()
  let bitrate = capture.bitrate()
  capture.set_quality(0.5)
  assert_eq(capture.bitrate(), bitrate / 8)
  let poor = likeness()
  assert_true(poor + 3 < good, msg="\{good} then \{poor}")
  capture.set_quality(4)
  let again = likeness()
  assert_true(poor + 3 < again, msg="\{poor} then \{again}")
}

///|
async test "two at once" {
  let small = Capture::start(
    Pattern(frames=None),
    width=640,
    height=360,
    fps=30,
    ratio=2,
  )
  defer small.close()
  let large = Capture::start(
    Pattern(frames=None),
    width=1280,
    height=720,
    fps=60,
    ratio=2,
  )
  defer large.close()
  let watch = async fn(
    capture : Capture,
    count : Int32,
    size : (Int32, Int32),
  ) {
    let decoder = @oracle.Decoder()
    let about = about()
    for _ in 0..<count {
      guard capture.soon(about) is Some(frame) else { fail("ended") }
      assert_true(decoder.decode(frame.data))
      assert_eq((decoder.width(), decoder.height()), size)
    }
    let (y, u, v) = decoder.compare(about[3])
    assert_true(y > 22 && u > 30 && v > 30, msg="\{y} \{u} \{v}")
  }
  @async.with_task_group(group => {
    group.spawn_bg(() => watch(small, 10, (640, 360)))
    group.spawn_bg(() => watch(large, 20, (1280, 720)))
  })
  // One goes on without the other.
  small.close()
  watch_on(large)
}

///|
async fn watch_on(capture : Capture) -> Unit {
  let about = about()
  for _ in 0..<5 {
    guard capture.soon(about) is Some(_) else { fail("ended") }
  }
}

///|
async test "closing ends a waiting next" {
  let capture = Capture::start(
    Pattern(frames=Some(0)),
    width=64,
    height=64,
    fps=30,
    ratio=1,
  )
  let files = @oracle.files()
  @async.with_task_group(group => {
    let waiting = group.spawn(() => capture.soon(about()))
    // It waits its turn behind the first.
    let second = group.spawn(() => capture.soon(about()))
    @async.sleep(30)
    capture.close()
    capture.close()
    assert_true(waiting.wait() is None)
    assert_true(second.wait() is None)
  })
  assert_eq(@oracle.files(), files - 2)
  assert_true(capture.next() is None)
  // Nothing of this matters any more.
  capture.request_key_frame()
  capture.set_fps(5)
  capture.set_quality(1)
}

///|
async test "giving up on next does no harm" {
  let capture = Capture::start(
    Pattern(frames=Some(0)),
    width=64,
    height=64,
    fps=30,
    ratio=1,
  )
  for _ in 0..<3 {
    assert_true(@async.with_timeout_opt(10, () => capture.next()) is None)
  }
  let files = @oracle.files()
  capture.close()
  assert_eq(@oracle.files(), files - 2)
}

///|
async test "a failure is told apart from closing" {
  let kinds = [NotAllowed, NoDisplay, StoppedByUser, Failed("for a test")]
  for i, expected in kinds {
    let capture = Capture::start(
      Pattern(frames=Some(0)),
      width=64,
      height=64,
      fps=30,
      ratio=1,
    )
    let files = @oracle.files()
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        for _ in 0..<2 {
          try capture.next() catch {
            error => assert_eq(error, expected)
          } noraise {
            _ => fail("no error")
          }
        }
      })
      @async.sleep(10)
      break_it(capture.handle, i + 1)
    })
    // It holds nothing even before it is closed.
    assert_eq(own_threads_left(), 0)
    assert_eq(@oracle.files(), files - 2)
    capture.close()
    assert_true(capture.next() is None)
  }
}

///|
async test "nothing is left of closed captures" {
  let round = async fn(i : Int32) {
    let capture = Capture::start(
      Pattern(frames=None),
      width=640,
      height=360,
      fps=120,
      ratio=1,
    )
    // At every stage: just started, with a frame waiting, being encoded.
    for _ in 0..<(i % 3) {
      capture.soon(about()) |> ignore
    }
    if i % 4 == 3 {
      @async.sleep(5)
    }
    capture.close()
  }
  for i in 0..<20 {
    round(i)
  }
  let threads = @oracle.threads()
  let files = @oracle.files()
  let memory = @oracle.memory()
  for i in 0..<60 {
    round(i)
  }
  assert_eq(@oracle.files(), files)
  // The system's threads come and go, more of them on a busy machine. One that
  // each round left behind would make 60.
  let now = @oracle.threads()
  assert_true(now < threads + 30, msg="\{threads} before, \{now} now")
  assert_eq(own_threads_left(), 0)
  assert_true(@oracle.memory() - memory < 8_000_000)
}

///|
/// How many threads of captures stay. They end soon, and on a busy machine
/// later; those of a leak never do.
async fn own_threads_left() -> Int32 {
  for _ in 0..<300 {
    if @oracle.own_threads() == 0 {
      break
    }
    @async.sleep(10)
  }
  @oracle.own_threads()
}

///|
async test "a dropped capture ends its threads" {
  assert_eq(own_threads_left(), 0)
  let start = async fn() {
    let capture = Capture::start(
      Pattern(frames=None),
      width=640,
      height=360,
      fps=60,
      ratio=1,
    )
    capture.soon(about()) |> ignore
    let running = @oracle.own_threads()
    // It is dropped after its last use, which must not be before we count.
    capture.soon(about()) |> ignore
    running
  }
  assert_eq(start(), 2)
  assert_eq(own_threads_left(), 0)
}

///|
test "displays" {
  let all = displays()
  // A machine without a display has none.
  guard !all.is_empty() else { return }
  assert_eq(all.filter(one => one.primary).length(), 1)
  assert_eq(displays(), all)
  for i, one in all {
    let display = one.display
    assert_true(display.width > 0 && display.height > 0 && display.scale >= 1)
    assert_eq(display.name, one.id.to_string())
    if one.primary {
      assert_eq((display.x, display.y), (0, 0))
    }
    let points = displays(retina=false)[i].display
    assert_eq(points.scale, 1)
    assert_eq((points.x, points.y), (display.x, display.y))
    assert_eq(display.original, Some((points.width, points.height)))
    assert_eq(
      display.width,
      (points.width.to_double() * display.scale).round().to_int(),
    )
  }
}

///|
/// The rest needs the permission, and tests must not record the screen.
async test "without permission it fails at once" {
  guard !may_record() else { return }
  let begin = now()
  try
    Capture::start(Screen(1), width=1920, height=1080, fps=30, ratio=1)
  catch {
    error => assert_eq(error, NotAllowed)
  } noraise {
    _ => fail("started")
  }
  assert_true(now() - begin < 50_000_000)
}

///|
/// Prints how a second goes, but nothing of the picture.
async fn measure(
  source : Source,
  width : Int32,
  height : Int32,
  fps : Int32,
  ratio : Float,
) -> Unit {
  let begin = now()
  let capture = Capture::start(source, width~, height~, fps~, ratio~)
  defer capture.close()
  println(
    "\{width}x\{height} at \{fps}, ratio \{ratio}: started in \{(now() - begin) / 1_000_000} ms",
  )
  let about = about()
  let encoding = []
  let latency = []
  let mut bytes = 0
  let begin = now()
  while now() - begin < 5_000_000_000 {
    guard @async.with_timeout_opt(1000, () => capture.next_about(about))
      is Some(Some(frame)) else {
      continue
    }
    latency.push(now() - about[4])
    encoding.push(about[5])
    bytes += frame.data.length()
  }
  println(
    "  \{encoding.length()} frames of \{about[3] + 1} pictures, \{bytes / 625} kbit/s",
  )
  for one in [("encoding", encoding), ("picture to MoonBit", latency)] {
    let (name, times) = one
    guard !times.is_empty() else { continue }
    times.sort()
    let at = (share : Double) => {
      times[((times.length() - 1).to_double() * share).to_int()].to_double() /
      1.0e6
    }
    println("  \{name}: median \{at(0.5)}, p99 \{at(0.99)}, max \{at(1)} ms")
  }
}

///|
#skip("takes long, prints times")
async test "speed" {
  for ratio in ([0.67, 1.5, 4] : Array[Float]) {
    measure(Pattern(frames=None), 1920, 1080, 60, ratio)
    measure(Pattern(frames=None), 5120, 2880, 60, ratio)
    measure(Pattern(frames=None), 5120, 2880, 30, ratio)
  }
}

///|
#skip("records the real screen; run it by hand")
async test "the real screen" {
  for one in displays() {
    println(
      "display \{one.id} at \{one.display.x}, \{one.display.y}, scale \{one.display.scale}",
    )
    measure(Screen(one.id), one.display.width, one.display.height, 60, 1)
  }
}
