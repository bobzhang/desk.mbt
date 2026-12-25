///|
extern "c" fn now() -> Int64 = "desk_sound_now"

///|
/// As if the system had failed.
#borrow(handle)
extern "c" fn break_it(handle : Handle, kind : Int32) -> Unit = "desk_sound_break"

///|
/// As if the system had given these samples, with all of a channel together or
/// the channels in turns.
#borrow(handle, samples)
extern "c" fn feed(
  handle : Handle,
  samples : FixedArray[Float],
  frames : Int32,
  channels : Int32,
  apart : Bool,
) -> Unit = "desk_sound_feed"

///|
/// How many samples of each channel a packet has.
const FRAMES : Int32 = 480

///|
/// Gives only what a test feeds, so nothing depends on how fast the machine is.
async fn fed() -> Sound {
  Sound::open(2, 0, 0)
}

///|
fn about() -> FixedArray[Int64] {
  FixedArray::make(2, 0)
}

///|
/// Fails instead of waiting for ever.
async fn Sound::soon(self : Sound, about : FixedArray[Int64]) -> Bytes {
  guard @async.with_timeout(5000, () => self.next_about(about)) is Some(packet) else {
    fail("ended")
  }
  packet
}

///|
/// Samples from number `from` on of a tone in each ear.
fn tone(
  left : Double,
  right : Double,
  from~ : Int32 = 0,
  frames~ : Int32 = FRAMES,
  level~ : Double = 0.5,
) -> FixedArray[Float] {
  FixedArray::makei(frames * 2, i => {
    let hertz = if i % 2 == 0 { left } else { right }
    let time = (from + i / 2).to_double() / 48000
    Float::from_double(level * @math.sin(2.0 * @math.PI * hertz * time))
  })
}

///|
/// Feeds packets number `from` to `to` of a tone and takes each at once.
async fn Sound::pass(
  self : Sound,
  left : Double,
  right : Double,
  from~ : Int32 = 0,
  to~ : Int32,
  level~ : Double = 0.5,
) -> Array[Bytes] {
  let packets = []
  for i in from..<to {
    feed(
      self.handle,
      tone(left, right, from=i * FRAMES, level~),
      FRAMES,
      2,
      true,
    )
    packets.push(self.soon(about()))
  }
  packets
}

///|
fn decode(packets : Array[Bytes]) -> Array[Float] raise {
  let decoder = @oracle.Decoder()
  let samples = []
  for i, packet in packets {
    let count = decoder.decode(packet, samples)
    assert_true(count == FRAMES || (i == 0 && count > 0), msg="\{count}")
  }
  samples
}

///|
/// How loud this frequency is in one ear at the end of the sound, and how loud
/// everything else, as amplitudes. It listens for 100 ms, so frequencies should
/// be multiples of 10 Hz.
fn listen(
  samples : Array[Float],
  ear : Int32,
  hertz : Double,
) -> (Double, Double) {
  let frames = 4800
  let start = samples.length() - frames * 2
  let mut re = 0.0
  let mut im = 0.0
  let mut power = 0.0
  for i in 0..<frames {
    let sample = samples[start + i * 2 + ear].to_double()
    let turn = 2.0 * @math.PI * hertz * i.to_double() / 48000
    re += sample * @math.cos(turn)
    im += sample * @math.sin(turn)
    power += sample * sample
  }
  let half = frames.to_double() / 2
  let level = (re * re + im * im).sqrt() / half
  (level, (power / half - level * level).max(0).sqrt())
}

///|
/// Left and right each have their own tone and little else. Opus adds some noise.
/// `rough` is for tones made in real time: a slow machine may leave out some.
fn assert_tones(
  samples : Array[Float],
  left : Double,
  right : Double,
  level~ : Double = 0.5,
  rough~ : Bool = false,
) -> Unit raise {
  let (off, noise) = if rough { (0.3, 0.6) } else { (0.05, 0.15) }
  for one in [(0, left), (1, right)] {
    let (ear, hertz) = one
    let (found, rest) = listen(samples, ear, hertz)
    assert_true(
      (found - level).abs() < level * off && rest < level * noise,
      msg="ear \{ear}: \{hertz} Hz at \{found}, the rest at \{rest}",
    )
  }
}

///|
async test "packets are like RustDesk's and sound like what went in" {
  let sound = fed()
  defer sound.close()
  assert_eq((sound.sample_rate(), sound.channels()), (48000, 2))
  let packets = sound.pass(440, 1000, to=100)
  let mut kilobits = 0.0
  for packet in packets {
    // One frame of 10 ms, stereo, with all frequencies, by the low-delay half of
    // Opus. See RFC 6716, section 3.1.
    assert_eq(packet[0], b'\xf4')
    kilobits += packet.length().to_double() * 8 / 1000
  }
  // They are for one second. The rate asked for is 102.
  assert_true(kilobits > 80 && kilobits < 125, msg="\{kilobits}")
  let samples = decode(packets)
  assert_tones(samples, 440, 1000)
  // Not just any frequency would do.
  assert_true(listen(samples, 0, 1000).0 < 0.02)
  assert_true(listen(samples, 1, 440).0 < 0.02)
}

///|
async test "levels" {
  for level in ([0.01, 0.1, 0.9] : Array[Double]) {
    let sound = fed()
    defer sound.close()
    assert_tones(
      decode(sound.pass(500, 3000, to=30, level~)),
      500,
      3000,
      level~,
    )
  }
  // One ear only.
  let sound = fed()
  defer sound.close()
  let samples = decode(sound.pass(0, 440, to=30))
  assert_true(listen(samples, 0, 440).0 < 0.01)
  assert_true((listen(samples, 1, 440).0 - 0.5).abs() < 0.02)
}

///|
async test "samples may come in any pieces and either layout" {
  let whole = {
    let sound = fed()
    defer sound.close()
    sound.pass(440, 1000, to=20)
  }
  for apart in [true, false] {
    for piece in [1, 7, 441, 480, 1024, 4800] {
      let sound = fed()
      defer sound.close()
      let packets = []
      let about = about()
      let mut at = 0
      while at < 20 * FRAMES {
        let frames = piece.min(20 * FRAMES - at)
        feed(sound.handle, tone(440, 1000, from=at, frames~), frames, 2, apart)
        at += frames
        while packets.length() < at / FRAMES {
          packets.push(sound.soon(about))
          assert_eq(about[0], packets.length().to_int64() - 1)
        }
      }
      assert_true(packets == whole, msg="pieces of \{piece}, apart: \{apart}")
    }
  }
}

///|
async test "another format is an error" {
  let sound = fed()
  defer sound.close()
  feed(sound.handle, FixedArray::make(480, (0 : Float)), 480, 1, true)
  try sound.next() catch {
    error => assert_eq(error, Failed("the sound came in another format"))
  } noraise {
    _ => fail("it was taken")
  }
}

///|
async test "after 8 s of silence nothing is sent until there is sound" {
  let sound = fed()
  defer sound.close()
  let silence = FixedArray::make(FRAMES * 2, (0 : Float))
  let about = about()
  let packets = sound.pass(440, 1000, to=10)
  let quiet = async fn(count : Int32) {
    for _ in 0..<count {
      feed(sound.handle, silence, FRAMES, 2, true)
      packets.push(sound.soon(about))
    }
  }
  // Any sound starts the count again, however faint.
  quiet(700)
  let faint = FixedArray::make(FRAMES * 2, (0 : Float))
  faint[FRAMES * 2 - 1] = 1.0e-9
  feed(sound.handle, faint, FRAMES, 2, true)
  packets.push(sound.soon(about))
  // RustDesk sends 801.
  quiet(801)
  let last = about[0]
  for _ in 0..<500 {
    feed(sound.handle, silence, FRAMES, 2, true)
  }
  assert_true(@async.with_timeout_opt(20, () => sound.next()) is None)
  // Silence costs next to nothing.
  for packet in packets[20:] {
    assert_true(packet.length() <= 10, msg="\{packet.length()}")
  }
  let samples = decode(packets)
  for ear in 0..<2 {
    let (level, rest) = listen(samples, ear, 440)
    assert_true(level < 1.0e-4 && rest < 1.0e-4)
  }
  // The decoder goes on as if nothing had been left out.
  feed(sound.handle, tone(440, 1000), FRAMES, 2, true)
  packets.push(sound.soon(about))
  assert_eq(about[0], last + 1)
  packets.append(sound.pass(440, 1000, from=1, to=30))
  assert_tones(decode(packets), 440, 1000)
}

///|
async test "a slow reader misses the oldest and hears no click" {
  let sound = fed()
  defer sound.close()
  let about = about()
  // These leave the reader at the top of the wave and go on at the bottom.
  let packets = sound.pass(425, 425, to=5)
  for i in 5..<105 {
    feed(sound.handle, tone(425, 425, from=i * FRAMES), FRAMES, 2, true)
  }
  for i in 95L..<105L {
    packets.push(sound.soon(about))
    assert_eq(about[0], i)
  }
  assert_true(@async.with_timeout_opt(20, () => sound.next()) is None)
  let samples = decode(packets)
  let mut step : Float = 0
  for i in 2..<samples.length() {
    step = step.max((samples[i] - samples[i - 2]).abs())
  }
  // The wave alone has 0.028.
  assert_true(step < 0.05, msg="\{step}")
  packets.append(sound.pass(425, 425, from=105, to=125))
  let (level, _) = listen(decode(packets), 0, 425)
  assert_true((level - 0.5).abs() < 0.03, msg="\{level}")
}

///|
/// Whole waves fit into a packet, so these tones go on unshifted when a slow
/// machine leaves out some.
async test "a tone comes as fast as it plays" {
  let begin = now()
  let sound = Sound::start(Tone(left=400, right=1000))
  defer sound.close()
  let about = about()
  let packets = []
  while now() - begin < 1_000_000_000 {
    packets.push(sound.soon(about))
  }
  let took = (now() - begin).to_double() / 1.0e6
  let played = (about[0] + 1).to_double() * 10
  // It may be late, never early. A busy machine hears of it later still.
  assert_true(
    played <= took && played > took - 500,
    msg="\{played} ms in \{took} ms",
  )
  assert_tones(decode(packets), 400, 1000, rough=true)
}

///|
async test "a slow reader builds up no delay" {
  let sound = Sound::start(Tone(left=400, right=1000))
  defer sound.close()
  let about = about()
  let mut late = 0L
  for _ in 0..<6 {
    @async.sleep(250)
    sound.soon(about) |> ignore
    late = (now() - about[1]) / 1_000_000
  }
  // 1500 ms have passed, or 150 packets.
  assert_true(about[0] > 60, msg="packet \{about[0]}")
  assert_true(late < 500, msg="\{late} ms")
}

///|
async test "two at once" {
  let one = Sound::start(Tone(left=400, right=1000))
  defer one.close()
  let two = Sound::start(Tone(left=2000, right=300))
  defer two.close()
  let watch = async fn(sound : Sound, left : Double, right : Double) {
    let packets = []
    for _ in 0..<30 {
      packets.push(sound.soon(about()))
    }
    assert_tones(decode(packets), left, right, rough=true)
  }
  @async.with_task_group(group => {
    group.spawn_bg(() => watch(one, 400, 1000))
    group.spawn_bg(() => watch(two, 2000, 300))
  })
  // One goes on without the other.
  one.close()
  watch(two, 2000, 300)
}

///|
async test "closing ends a waiting next" {
  let sound = fed()
  let files = @machine.files()
  @async.with_task_group(group => {
    let next = () => @async.with_timeout(2000, () => sound.next())
    let waiting = group.spawn(next)
    // It waits its turn behind the first.
    let second = group.spawn(next)
    @async.sleep(30)
    sound.close()
    sound.close()
    assert_true(waiting.wait() is None)
    assert_true(second.wait() is None)
  })
  assert_eq(@machine.files(), files - 2)
  assert_true(sound.next() is None)
}

///|
async test "closing with packets waiting" {
  let sound = fed()
  feed(sound.handle, tone(440, 1000, frames=4800), 4800, 2, true)
  sound.soon(about()) |> ignore
  sound.close()
  assert_true(sound.next() is None)
}

///|
async test "giving up on next does no harm" {
  let sound = fed()
  for _ in 0..<3 {
    assert_true(@async.with_timeout_opt(10, () => sound.next()) is None)
  }
  sound.pass(440, 1000, to=3) |> ignore
  let files = @machine.files()
  sound.close()
  assert_eq(@machine.files(), files - 2)
}

///|
async test "a failure is told apart from closing" {
  let kinds = [NotAllowed, NoDisplay, StoppedByUser, Failed("for a test")]
  for i, expected in kinds {
    let sound = fed()
    let files = @machine.files()
    @async.with_task_group(group => {
      group.spawn_bg(() => {
        for _ in 0..<2 {
          try sound.next() catch {
            error => assert_eq(error, expected)
          } noraise {
            _ => fail("no error")
          }
        }
      })
      @async.sleep(10)
      break_it(sound.handle, i + 1)
    })
    // It holds nothing even before it is closed.
    assert_eq(@machine.files(), files - 2)
    sound.close()
    assert_true(sound.next() is None)
  }
}

///|
async test "nothing is left of closed sounds" {
  let round = async fn(i : Int32) {
    let sound = Sound::start(Tone(left=440, right=1000))
    // At every stage: just started, with packets waiting, some taken.
    for _ in 0..<(i % 3) {
      sound.soon(about()) |> ignore
    }
    if i % 4 == 3 {
      @async.sleep(30)
    }
    sound.close()
  }
  for i in 0..<20 {
    round(i)
  }
  let threads = @machine.threads()
  let files = @machine.files()
  let memory = @machine.memory()
  for i in 0..<100 {
    round(i)
  }
  assert_eq(@machine.files(), files)
  assert_eq(@oracle.tone_threads(), 0)
  // The system keeps a few threads of its own, which come and go.
  assert_true(@machine.threads() <= threads + 2)
  let grown = @machine.memory() - memory
  assert_true(grown < 4_000_000, msg="\{grown} bytes")
}

///|
async test "a long recording does not grow" {
  let sound = fed()
  defer sound.close()
  sound.pass(440, 1000, to=500) |> ignore
  let memory = @machine.memory()
  for _ in 0..<5 {
    sound.pass(440, 1000, to=500) |> ignore
  }
  let grown = @machine.memory() - memory
  assert_true(grown < 4_000_000, msg="\{grown} bytes")
}

///|
async test "a dropped sound ends its thread" {
  let start = async fn() {
    let sound = Sound::start(Tone(left=440, right=1000))
    sound.soon(about()) |> ignore
    let running = @oracle.tone_threads()
    // It is dropped after its last use, which must not come before.
    sound.soon(about()) |> ignore
    running
  }
  assert_eq(start(), 1)
  assert_eq(@oracle.tone_threads(), 0)
}

///|
/// The rest needs the permission, and tests must not record what this Mac plays.
async test "without permission it fails at once" {
  guard !may_record() else { return }
  let begin = now()
  try Sound::start(System) catch {
    error => assert_eq(error, NotAllowed)
  } noraise {
    _ => fail("started")
  }
  assert_true(now() - begin < 50_000_000)
}

///|
/// Prints how five seconds go, but nothing of what is heard except how loud it
/// is.
async fn measure(source : Source) -> Unit {
  let begin = now()
  let sound = Sound::start(source)
  defer sound.close()
  println("\{Repr(source)}: started in \{(now() - begin) / 1_000_000} ms")
  let about = about()
  let waited = []
  let taking = []
  let packets = []
  let begin = now()
  while now() - begin < 5_000_000_000 {
    guard @async.with_timeout_opt(1000, () => sound.next_about(about))
      is Some(Some(packet)) else {
      continue
    }
    waited.push(now() - about[1])
    packets.push(packet)
  }
  let mut bytes = 0
  for packet in packets {
    bytes += packet.length()
  }
  println(
    "  \{packets.length()} packets of \{about[0] + 1}, \{bytes / 625} kbit/s",
  )
  let mut loudest : Float = 0
  for sample in decode(packets) {
    loudest = loudest.max(sample.abs())
  }
  println("  loudest sample: \{loudest}")
  // How long one packet takes when many wait.
  for _ in 0..<10 {
    @async.sleep(150)
    for _ in 0..<5 {
      let begin = now()
      sound.handle.take(about) |> ignore
      taking.push(now() - begin)
    }
  }
  for one in [("arrival to MoonBit", waited), ("taking one", taking)] {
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
  measure(Tone(left=440, right=1000))
}

///|
#skip("records what this Mac plays; run it by hand")
async test "the real sound" {
  measure(System)
}
