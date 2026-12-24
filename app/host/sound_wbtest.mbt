///|
/// Whether the viewer turned the sound off or on.
fn sound_wanted(union : @proto.Message_Union) -> Bool? {
  match union {
    Misc({ union: Option({ disable_audio: Yes, .. }), }) => Some(false)
    Misc({ union: Option({ disable_audio: No, .. }), }) => Some(true)
    _ => None
  }
}

///|
fn told_sound(got : Got) -> Bool? {
  match got {
    Message(Sound(on)) => Some(on)
    _ => None
  }
}

///|
/// Lets the machine start once the page is watching. Sound overtakes the message
/// that says so, and a test that waits for that message would miss it.
fn gate() -> @async.Queue[Unit] {
  @async.Queue(kind=Unbounded)
}

///|
async test "sound that makes sense reaches the page" {
  let watching = gate()
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      watching.get()
      // Nobody said yet what it is.
      peer.sound(b"early")
      for format in [(44100U, 2U), (0, 2), (48000, 0), (48000, 6)] {
        let (rate, channels) = format
        peer.sound_format(rate~, channels~)
        peer.sound(b"strange")
      }
      peer.sound_format()
      peer.sound(b"")
      peer.sound(Bytes::make(MAX_PACKET + 1, 1))
      peer.sound(b"one")
      peer.sound(Bytes::make(MAX_PACKET, 1))
      peer.sound_format(rate=16000, channels=1)
      peer.sound(b"two")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      assert_true(page.until(told_sound))
      watching.put(())
      assert_eq(page.sound(), b"one")
      assert_eq(page.sound().length(), MAX_PACKET)
      assert_eq(page.sound(), b"two")
    },
  )
}

///|
async test "turned off, the machine stops, and nothing more gets through" {
  let watching = gate()
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      watching.get()
      peer.sound_format()
      peer.sound(b"one")
      assert_false(peer.until(sound_wanted))
      // It was on its way.
      peer.sound(b"late")
      peer.video(0, true, b"picture")
      assert_true(peer.until(sound_wanted))
      peer.sound_format()
      peer.sound(b"two")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      watching.put(())
      assert_eq(page.sound(), b"one")
      page.send(Sound(false))
      let next = page.until(got => {
        match got {
          Frame(_, data) | Sound(data) => Some(data)
          _ => None
        }
      })
      assert_eq(next, b"picture")
      // Watching without control does not matter.
      page.send(ViewOnly(true))
      page.send(Sound(true))
      assert_eq(page.sound(), b"two")
    },
  )
}

///|
async test "a page that loads again knows about the sound and gets it" {
  let mut logins = 0
  let watching = gate()
  with_bench(
    peer => {
      let request = peer.ask_login()
      logins += 1
      // A new connection starts with sound, whatever the last one had.
      assert_true(
        request.option is Some(option) && option.disable_audio is NotSet,
      )
      peer.accept()
      watching.get()
      peer.sound_format()
      if peer.until(sound_wanted) {
        // It has the format already.
        peer.sound(b"again")
      }
      peer.until(sound_wanted) |> ignore
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      watching.put(())
      page.send(Sound(true))
      assert_eq(page.sound(), b"again")
      page.send(Sound(false))
      // Its answer shows that the viewer got this far.
      page.send(ShowDisplay(1))
      page.status_is(status => status is Watching(current=1, ..))
      let again = bench.page()
      assert_false(again.until(told_sound))
      bench.connect(again)
      again.status_is(status => status is Connecting)
      again.status_is(status => status is Watching(..))
      watching.put(())
      assert_true(again.until(told_sound))
    },
  )
  assert_eq(logins, 2)
}

///|
async test "a machine that does not share its sound" {
  let watching = gate()
  with_bench(
    peer => {
      peer.misc(PermissionInfo(@proto.PermissionInfo(Audio, false)))
      peer.ask_login() |> ignore
      peer.accept()
      watching.get()
      peer.sound_format()
      peer.sound(b"by mistake")
      peer.misc(PermissionInfo(@proto.PermissionInfo(Audio, true)))
      peer.sound(b"one")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      watching.put(())
      let allowed = got => {
        match got {
          Message(Allowed(sound~, ..)) => Some(sound)
          _ => None
        }
      }
      while page.until(allowed) {

      }
      assert_eq(page.sound(), b"one")
    },
  )
}

///|
async test "sound from our own machine starts off" {
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      peer.sound_format()
      peer.sound(b"echo")
      assert_false(peer.until(sound_wanted))
      assert_true(peer.until(sound_wanted))
      peer.sound(b"asked for")
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.page()
      bench.connect_directly(page)
      page.status_is(status => status is Watching(..))
      assert_false(page.until(told_sound))
      page.send(Sound(true))
      assert_eq(page.sound(), b"asked for")
    },
  )
}

///|
async test "a page that stands still gets the newest sound and all video" {
  let frames = 30
  let mut sent = 0
  let watching = gate()
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      watching.get()
      peer.sound_format()
      for i in 0..<frames {
        peer.video(0, i == 0, Bytes::make(1 << 20, i.to_byte()))
      }
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      watching.put(())
      guard bench.host.control.page is Some(ours) else { fail("no page") }
      // Until everything on the way is full and the writer is stuck.
      while sent != ours.sound.length() || sent == 0 {
        sent = ours.sound.length()
        ours.put_sound(b"old")
        @async.sleep(20)
      }
      for i in 0..<100 {
        ours.put_sound([i.to_byte()])
      }
      assert_eq(ours.sound.length(), MAX_SOUND)
      let mut seen = 0
      let newest = []
      while seen < frames {
        match page.next() {
          Frame(_, data) => {
            assert_eq(data[0], seen.to_byte())
            seen += 1
          }
          Sound(packet) =>
            if packet != b"old" {
              // It overtakes the video that waited longer.
              assert_true(seen < frames - 1)
              newest.push(packet[0].to_int())
            }
          _ => ()
        }
      }
      assert_eq(newest, [ for i in 80..<100 => i ])
    },
  )
}

///|
async test "sound alone wakes the writer" {
  let watching = gate()
  with_bench(
    peer => {
      peer.ask_login() |> ignore
      peer.accept()
      watching.get()
      peer.sound_format()
      for i in 0..<50 {
        peer.sound([i.to_byte()])
        @async.sleep(2)
      }
      peer.rest() |> ignore
    },
    bench => {
      let page = bench.watching()
      watching.put(())
      for i in 0..<50 {
        assert_eq(page.sound(), [i.to_byte()])
      }
    },
  )
}
