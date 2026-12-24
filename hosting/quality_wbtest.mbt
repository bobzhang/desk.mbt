///|
/// A viewer that joined long ago with this limit, alone.
fn session(fps : Int32, adaptive~ : Bool = false) -> QualityControl {
  let control = QualityControl(now=0, adaptive~)
  control.users[1] = User(None)
  control.set_fps(1, fps)
  control.fps = INIT_FPS.min(fps)
  control
}

///|
fn QualityControl::reply(
  self : QualityControl,
  delay : Int64,
  id~ : Int32 = 1,
  now~ : Int64 = 6000,
) -> Unit {
  self.on_reply(id, delay~, now~)
}

///|
fn stable() -> QualityControl raise {
  let control = session(30)
  for _ in 0..<12 {
    control.reply(10)
  }
  assert_eq(control.fps(), 30)
  control
}

///|
fn stable_adaptive() -> QualityControl raise {
  let control = stable()
  control.set_adaptive(true)
  control.add_display(0, adjustable=true)
  control.set_bitrate(4000)
  control
}

///|
test "occasional spikes do not accumulate" {
  let control = stable()
  for _ in 0..<20 {
    for delay in [800L, 10, 10] {
      control.reply(delay)
      assert_eq(control.fps(), 30)
    }
  }
}

///|
test "a stall recovers in two good replies" {
  let control = stable()
  control.on_waiting(1, elapsed=3000, now=6000)
  assert_eq(control.fps(), 7)
  // The late reply belongs to the same stall.
  control.reply(3200)
  assert_eq(control.fps(), 7)
  control.on_waiting(1, elapsed=0, now=6000)
  control.reply(10)
  assert_eq(control.fps(), 8)
  control.reply(10)
  assert_eq(control.fps(), 30)
  control.reply(10)
  assert_eq(control.fps(), 30)
}

///|
test "a restore that congested aims lower the next time" {
  let control = stable()
  control.reply(1200)
  control.reply(1200)
  assert_eq(control.fps(), 8)
  control.reply(10)
  control.reply(10)
  assert_eq(control.fps(), 30)
  for _ in 0..<3 {
    control.reply(400)
  }
  assert_true(control.fps() < 30)
  control.reply(10)
  control.reply(10)
  assert_true(control.fps() < 30)
  control.reply(10)
  assert_eq(control.fps(), 30)
}

///|
test "ordinary congestion waits between limited cuts" {
  for delay in [400L, 800] {
    let control = stable()
    for _ in 0..<2 {
      control.reply(delay)
      assert_eq(control.fps(), 30)
    }
    control.reply(delay)
    let first = control.fps()
    assert_true(first >= 24 && first < 30)
    for _ in 0..<2 {
      control.reply(delay)
      assert_eq(control.fps(), first)
    }
    control.reply(delay)
    assert_true(control.fps() < first && control.fps() >= first - first / 5)
  }
}

///|
test "jitter while recovering keeps the level to return to" {
  let control = stable()
  for delay in [1200L, 1200, 1200, 10, 350, 10] {
    control.reply(delay)
  }
  assert_eq(control.fps(), 30)
}

///|
test "the floor respects lower limits of the viewer" {
  for limit in [1, 3, 5, 30, 60, 120] {
    for adaptive in [false, true] {
      for stalls in [false, true] {
        let control = session(limit, adaptive~)
        control.adjusted_at = 6000
        control.add_display(0, adjustable=true)
        for _ in 0..<90 {
          control.reply(10)
        }
        assert_eq(control.fps(), limit)
        control.ratio = MIN_RATIO_LARGE
        control.set_bitrate(600)
        let floor = limit.min(5)
        let check = () => {
          assert_true(control.fps() >= floor && control.fps() <= limit)
        }
        if stalls {
          for elapsed in [2001L, 3001, 4001, 5001, 10_000, 30_000] {
            control.on_waiting(1, elapsed~, now=6000)
            check()
          }
        } else {
          for _ in 0..<8 {
            control.reply(1500)
            check()
          }
        }
        assert_eq(control.fps(), floor)
        if stalls {
          control.reply(30_100)
          assert_eq(control.fps(), floor)
        }
        control.reply(10)
        control.reply(10)
        assert_eq(control.fps(), limit)
      }
    }
  }
}

///|
test "the bitrate comes down before the frame rate" {
  let control = stable_adaptive()
  let ratio = control.ratio()
  control.reply(400)
  assert_eq(control.fps(), 30)
  assert_eq(control.ratio(), ratio)
  control.reply(400)
  assert_eq(control.fps(), 30)
  assert_true(control.ratio() < ratio)
  control.reply(400)
  assert_eq(control.fps(), 30)
  control.reply(400)
  assert_true(control.fps() < 30)
}

///|
test "without a bitrate to lower the frame rate comes down" {
  let off = stable_adaptive()
  off.set_adaptive(false)
  let fixed = stable_adaptive()
  fixed.add_display(0, adjustable=false)
  let least = stable_adaptive()
  least.ratio = MIN_RATIO_LARGE
  for control in [off, fixed, least] {
    for _ in 0..<3 {
      control.reply(400)
    }
    assert_true(control.fps() < 30)
  }
}

///|
test "a whole second does not wait for the bitrate" {
  let control = stable_adaptive()
  control.adjusted_at = 6000
  control.reply(1200)
  assert_eq(control.fps(), 15)
  control.on_waiting(1, elapsed=2500, now=6000)
  assert_eq(control.fps(), 7)
}

///|
test "one stall does not lower the bitrate" {
  let control = stable_adaptive()
  let ratio = control.ratio()
  control.on_waiting(1, elapsed=2500, now=6000)
  control.count_frames(0, 30, now=7000)
  assert_eq(control.ratio(), ratio)
  control.reply(2600, now=7000)
  assert_eq(control.ratio(), ratio)
  control.reply(400, now=7000)
  assert_true(control.ratio() < ratio)
}

///|
test "a stall over three seconds lowers the bitrate" {
  let control = stable_adaptive()
  let ratio = control.ratio()
  control.on_waiting(1, elapsed=2001, now=6000)
  control.count_frames(0, 30, now=6000)
  assert_eq(control.ratio(), ratio)
  control.on_waiting(1, elapsed=3001, now=7000)
  control.count_frames(0, 30, now=7000)
  assert_true(control.ratio() < ratio)
}

///|
test "viewers confirm congestion each on their own" {
  let control = stable()
  control.users[2] = User(None)
  for _ in 0..<30 {
    control.reply(10, id=2)
    control.reply(10)
  }
  for id in [1, 2, 1, 2] {
    control.reply(400, id~)
    assert_eq(control.fps(), 30)
  }
  control.reply(10, id=2)
  control.reply(400)
  assert_true(control.fps() < 30)
  control.set_fps(2, 12)
  control.reply(10)
  assert_eq(control.fps(), 12)
}

///|
test "a slow viewer does not lower the target of another" {
  let control = stable()
  control.users[2] = User(None)
  for _ in 0..<30 {
    control.reply(10, id=2)
    control.reply(10)
  }
  control.reply(1200)
  control.reply(1200)
  assert_eq(control.fps(), 8)
  control.reply(10, id=2)
  assert_eq(control.users[2].delay.fps, Some(30))
  for _ in 0..<3 {
    control.reply(10)
  }
  assert_eq(control.fps(), 30)
  // When the slow one goes, the rest get their frames back at once.
  control.reply(1200)
  assert_eq(control.fps(), 15)
  control.leave(1, now=6000)
  assert_eq(control.fps(), 30)
}

///|
test "a rising delay is not a new baseline" {
  for step in [2, 10, 50] {
    let baseline = Baseline()
    for _ in 0..<90 {
      baseline.update(10)
    }
    for i in 0..<120 {
      baseline.update(200 + i * step)
      assert_eq(baseline.value, Some(10))
    }
  }
}

///|
/// One second of a session whose encoder makes 6000 kbit/s at ratio 1.
fn QualityControl::second(
  self : QualityControl,
  now : Int64,
  delay : Int64,
  moving~ : Bool = true,
) -> Unit {
  let sync = () => self.set_bitrate((self.ratio() * 6000).to_int())
  let frames = if moving { self.fps() } else { 0 }
  sync()
  self.reply(delay, now~)
  sync()
  self.count_frames(0, frames, now~)
  sync()
}

///|
test "a longer path becomes the baseline without reconnecting" {
  for adaptive in [false, true] {
    for delay in [310L, 410, 500] {
      let control = session(30, adaptive~)
      control.add_display(0, adjustable=true)
      let mut now = 2000L
      for _ in 0..<90 {
        now += 1000
        control.second(now, 10)
      }
      let mut recovered = 0
      for s in 1..<=90 {
        now += 1000
        control.second(now, delay)
        if s >= 10 && control.fps() == 30 && recovered == 0 {
          recovered = s
        }
        if s >= 40 {
          assert_eq(control.fps(), 30)
        }
      }
      assert_true(recovered >= 10 && recovered <= 30)
      let baseline = control.users[1].delay.baseline
      assert_eq(baseline.value, Some(delay.to_int()))
      control.second(now + 1000, 10)
      assert_eq(baseline.value, Some(10))
    }
  }
}

///|
test "the bitrate comes back with movement but not into congestion" {
  for profile in [(10L, 0L), (800, 0), (800, 10)] {
    let control = session(30, adaptive=true)
    control.add_display(0, adjustable=true)
    let mut now = 2000L
    let run = (seconds : Int32, delay : Int64, moving : Bool) => {
      for _ in 0..<seconds {
        now += 1000
        control.second(now, delay, moving~)
      }
    }
    run(90, 10, true)
    assert_eq(control.ratio(), RATIO_BALANCED)
    run(12, 800, true)
    assert_true(control.ratio() < RATIO_BALANCED * 0.5)
    run(60, 10, false)
    let still = control.ratio()
    let mut best = still
    for s in 1L..<=90 {
      run(1, profile.0 + s * profile.1, true)
      best = best.max(control.ratio())
    }
    if profile.1 > 0 {
      assert_true(best <= still * 1.02)
    } else {
      assert_true(best >= RATIO_BALANCED * 0.95)
      assert_eq(control.fps(), 30)
    }
  }
}

///|
test "a clean start reaches the limit fast" {
  for limits in [(3, 1), (15, 1), (30, 2), (60, 4), (120, 6)] {
    let (cap, replies) = limits
    for base in [10L, 150, 300, 600] {
      for adaptive in [false, true] {
        let control = QualityControl(now=0, adaptive~)
        control.join(1, now=2000)
        control.set_fps(1, cap)
        control.add_display(0, adjustable=true)
        for i in 0..<replies {
          let now = 2000L + base + i.to_int64() * 1000
          control.second(now, base)
          assert_true(control.fps() <= cap)
          if i == 0 {
            assert_true(control.fps() <= 15)
          }
        }
        assert_eq(control.fps(), cap)
        assert_eq(control.ratio(), RATIO_BALANCED)
      }
    }
  }
}

///|
test "one slow reply ends the fast start" {
  for excess in [50L, 149, 150, 400] {
    let control = QualityControl(now=0, adaptive=false)
    control.join(1, now=2000)
    control.set_fps(1, 120)
    control.reply(10, now=2000)
    control.reply(10 + excess, now=3000)
    for i in 4L..<19 {
      let before = control.fps()
      control.reply(10, now=i * 1000)
      assert_true(control.fps() <= before + (before / 5).max(6))
    }
  }
}

///|
/// Pauses of 700 ms on a line with twice the room needed. The step of 250 ms is
/// ours: RustDesk tries every 50.
test "short pauses of a healthy line change nothing" {
  for limit in [30, 60] {
    for phase in [0, 250, 500, 750] {
      let control = session(limit)
      for _ in 0..<90 {
        control.reply(10)
      }
      let mut queue = 0.0
      let mut sent = -1
      let mut remaining = 0.0
      for tick in 0..<12_000 {
        let time = tick * 10
        let now = 6000L + time.to_int64()
        let room = if (time + phase) % 6000 < 700 {
          0.0
        } else {
          limit.to_double() * 2
        }
        queue = (queue + (control.fps().to_double() - room) * 0.01).max(0)
        if sent >= 0 {
          remaining -= room * 0.01
          if room > 0 && remaining <= 0 {
            control.reply((time + 10 - sent).to_int64(), now~)
            sent = -1
          }
        }
        if time % 1000 == 0 {
          if sent < 0 {
            sent = time
            remaining = queue
          }
          control.on_waiting(1, elapsed=(time - sent).to_int64(), now~)
        }
        assert_eq(control.fps(), limit)
      }
    }
  }
}

///|
priv struct Rng {
  mut state : UInt32
}

///|
fn Rng::next(self : Rng, n : UInt32) -> Int32 {
  self.state = self.state * 1664525 + 1013904223
  ((self.state >> 16) % n).reinterpret_as_int()
}

///|
/// RustDesk's own `video_qos.rs`, compiled alone with a clock under control, gave
/// these after 4000 random seconds with up to three viewers that come, go, stall
/// and change their minds: a hash over the frame rate, ratio and bitrate of every
/// second, and the last frame rate.
test "does what RustDesk's code does, step by step" {
  let expected : Array[(UInt32, UInt32, Int32)] = [
    (1, 0x04B92E1D, 11),
    (2, 0x92ED67DF, 5),
    (3, 0x1381C27F, 2),
    (4, 0x28EA0C1D, 11),
    (5, 0x62E60414, 5),
    (6, 0x5675C42B, 5),
    (7, 0xA35EA28F, 5),
    (8, 0x709E5422, 2),
    (9, 0x13D9CC51, 6),
    (10, 0x09A55806, 15),
    (11, 0xB67541C3, 5),
    (12, 0x9C59C7C4, 5),
  ]
  for one in expected {
    let (seed, hash, fps) = one
    let got = random_session(seed, 4000)
    assert_eq((seed, got.0, got.1), (seed, hash, fps))
  }
}

///|
fn random_session(seed : UInt32, seconds : Int32) -> (UInt32, Int32) {
  let rng : Rng = { state: seed, }
  let control = QualityControl(now=0, adaptive=seed % 4 != 0)
  let on = [false, false, false]
  let mode = [0, 0, 0]
  let wait = [0, 0, 0]
  let mut hash : UInt32 = 0x811c9dc5
  let mut now = 0L
  for second in 0..<seconds {
    now += 1000
    for i in 0..<3 {
      let id = i + 1
      let roll = rng.next(200)
      if !on[i] {
        if roll < 40 || (second == 0 && i == 0) {
          control.join(id, now~)
          on[i] = true
          wait[i] = 0
          if on.filter(on => on).length() == 1 {
            control.add_display(0, adjustable=seed % 5 != 0)
          }
        }
        continue
      }
      if roll < 1 {
        control.leave(id, now~)
        on[i] = false
        continue
      }
      if roll < 4 {
        let custom = (5 + rng.next(200)) << 8
        control.set_quality(id, [2, 3, 4, custom][rng.next(4)])
      } else if roll < 7 {
        control.set_fps(id, rng.next(130))
      } else if roll < 9 {
        control.set_auto_fps(id, rng.next(130))
      }
      if rng.next(12) == 0 {
        mode[i] = rng.next(4)
      }
      if wait[i] > 0 || (mode[i] == 3 && rng.next(3) == 0) {
        wait[i] += 1000
        if wait[i] > 1000 {
          control.on_waiting(id, elapsed=(wait[i] + 7).to_int64(), now~)
        }
        if rng.next(4) == 0 {
          control.on_reply(id, delay=(wait[i] + 300).to_int64(), now~)
          wait[i] = 0
        }
      } else {
        let delay = match mode[i] {
          0 => 5 + rng.next(50)
          1 => 80 + rng.next(150)
          2 => 300 + rng.next(500)
          _ => 900 + rng.next(3000)
        }
        control.on_reply(id, delay=delay.to_int64(), now~)
      }
    }
    if second % 7 != 0 {
      control.set_bitrate((control.ratio() * 3000).to_int())
    }
    let frames = if rng.next(3) == 0 { 0 } else { control.fps() }
    control.count_frames(0, frames, now~)
    for
      value in [
        control.fps().reinterpret_as_uint(),
        control.ratio().reinterpret_as_uint(),
        control.bitrate().reinterpret_as_uint(),
      ] {
      hash = (hash ^ value) * 0x01000193
    }
  }
  (hash, control.fps())
}

///|
test "bitrates for picture sizes, from RustDesk's code" {
  for
    one in [
      (320, 200, 83),
      (640, 480, 400),
      (1280, 800, 1074),
      (1920, 1080, 2073),
      (2560, 1600, 3333),
      (3024, 1964, 4796),
      (5120, 2880, 8889),
      (32, 32, 1),
    ] {
    assert_eq(base_bitrate(width=one.0, height=one.1), one.2)
  }
}

///|
test "out of range choices and unknown viewers are ignored" {
  let control = QualityControl(now=0)
  control.join(1, now=0)
  control.set_fps(1, 0)
  control.set_fps(1, 121)
  control.set_auto_fps(1, -1)
  assert_eq(control.users[1].cap(), 30)
  control.set_quality(1, 0xFFF << 8)
  assert_eq(control.ratio(), 40)
  control.set_quality(1, 1 << 8)
  assert_eq(control.ratio(), 0.2)
  control.set_quality(1, @int.MIN_VALUE)
  assert_eq(control.ratio(), 0.2)
  control.set_quality(2, 4)
  control.on_reply(2, delay=5000, now=0)
  control.on_waiting(2, elapsed=5000, now=0)
  control.on_reply(1, delay=@int64.MAX_VALUE, now=2000)
  control.on_waiting(1, elapsed=@int64.MAX_VALUE, now=2000)
  assert_eq(control.fps(), 5)
}
