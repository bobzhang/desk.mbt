///|
/// 10 ms, as RustDesk sends it.
const PIECE : Int32 = 480

///|
/// Plays pieces that arrive at these times, in milliseconds.
fn arrive(pace : @logic.Pace, times : Array[Double]) -> Array[@logic.Turn] {
  [
    for time in times => pace.place(now=time * 48, length=PIECE)
  ]
}

///|
/// How long sound waits after `seconds` of a machine whose clock runs at `rate`
/// of ours, in milliseconds. Every piece is late by up to `late`.
fn drift(
  pace : @logic.Pace,
  rate~ : Double,
  seconds~ : Int32,
  late~ : Double = 0,
) -> Double raise {
  let mut wait = 0.0
  for i in 0..<(seconds * 100) {
    // A pattern that repeats every 130 ms.
    let delay = late * (i * 5 % 13).to_double() / 12
    let now = i.to_double() * 10 / rate + delay
    let turn = pace.place(now=now * 48, length=PIECE)
    assert_false(turn.clear)
    wait = turn.at / 48 - now
  }
  wait
}

///|
test "steady sound plays without a seam, 60 ms late" {
  let turns = arrive(@logic.Pace(), [100, 110, 119, 133, 140])
  debug_inspect(
    turns.map(turn => (turn.at / 48, turn.length)),
    content="[(160, 480), (170, 480), (180, 480), (190, 480), (200, 480)]",
  )
}

///|
test "sound starts on a whole sample" {
  let pace = @logic.Pace()
  let turn = pace.place(now=1000.25, length=PIECE)
  assert_eq(turn.at, 3881)
}

///|
test "running out leaves a gap and a new cushion" {
  let pace = @logic.Pace()
  // The second is so late that the first has played.
  let turns = arrive(pace, [0, 80, 90])
  assert_eq(turns.map(turn => turn.at / 48), [60, 140, 150])
  assert_eq(pace.gaps(), 1)
  // One that would come in the middle of the current block is too late, too.
  let pace = @logic.Pace()
  assert_eq(arrive(pace, [0, 68]).map(turn => turn.at / 48), [60, 128])
  assert_eq(pace.gaps(), 1)
}

///|
test "a machine that was silent for a while is no gap" {
  let pace = @logic.Pace()
  let turns = arrive(pace, [0, 9000, 9010])
  assert_eq(turns.map(turn => turn.at / 48), [60, 9060, 9070])
  assert_eq(pace.gaps(), 0)
}

///|
test "after standing still, only the newest sound plays" {
  let pace = @logic.Pace()
  arrive(pace, [0, 10]) |> ignore
  // Two seconds of it at once.
  let turns = arrive(pace, Array::make(200, 2000))
  let last = turns.last().unwrap()
  assert_true(last.at / 48 - 2000 <= 160)
  assert_true(turns.iter().any(turn => turn.clear))
  // What was forgotten makes room for what follows.
  for turn in turns {
    if turn.clear {
      assert_eq(turn.at / 48, 2060)
    }
  }
}

///|
test "clocks that differ do not add up" {
  // Far more than real clocks differ, to need less time.
  for rate in [1.001, 0.999, 1.0] {
    let pace = @logic.Pace()
    let wait = drift(pace, rate~, seconds=600)
    if wait < 10 || wait > 100 {
      fail("\{wait} ms wait at \{rate}")
    }
    assert_eq(pace.gaps(), 0)
  }
}

///|
test "a network that delays unevenly gets a longer wait" {
  let pace = @logic.Pace()
  drift(pace, rate=1, seconds=60, late=90) |> ignore
  let before = pace.gaps()
  assert_true(before > 0)
  // It has learnt.
  for i in 6000..<9000 {
    let delay = 90.0 * (i * 5 % 13).to_double() / 12
    pace.place(now=(i.to_double() * 10 + delay) * 48, length=PIECE) |> ignore
  }
  assert_eq(pace.gaps(), before)
}

///|
test "pieces of any length" {
  let pace = @logic.Pace()
  for i in 0..<2000 {
    let length = [1, 120, 960, 5760][i % 4]
    let turn = pace.place(now=i.to_double() * 200, length~)
    assert_true(turn.length >= 1 && (turn.length - length).abs() <= 58)
    assert_true(turn.at >= i.to_double() * 200)
  }
}

///|
fn allowed(sound : Bool) -> @logic.Msg {
  Received(Allowed(sound~, clipboard=true, files=true))
}

///|
test "sound is turned off and on" {
  let (model, actions) = play(session(), [SoundPressed])
  assert_false(model.hears())
  assert_eq(actions, [Send(Sound(false)), Hear(false), Focus("picture")])
  let (model, actions) = play(model, [SoundPressed])
  assert_true(model.hears())
  assert_eq(actions, [Send(Sound(true)), Hear(true), Focus("picture")])
  // Watching without control changes nothing about it.
  let (model, actions) = play(model, [ViewOnlyPressed])
  assert_true(model.hears())
  assert_false(actions.iter().any(action => action is Hear(_)))
}

///|
test "no sound from a machine that does not share it" {
  let (model, actions) = play(session(), [allowed(false)])
  assert_eq(actions, [Hear(false)])
  // It comes back by itself, unless it was off.
  assert_eq(play(model, [allowed(true)]).1, [Hear(true)])
  let (model, _) = play(session(), [SoundPressed, allowed(false)])
  assert_eq(play(model, [allowed(true)]).1, [])
}

///|
test "the native side knows whether sound is on" {
  let (model, actions) = play(session(), [Received(Sound(false))])
  assert_false(model.sound)
  assert_eq(actions, [Hear(false)])
  let (model, actions) = play(model, [Received(Sound(true))])
  assert_true(model.sound)
  assert_eq(actions, [Hear(true)])
  assert_eq(play(model, [Received(Sound(true))]).1, [])
}
