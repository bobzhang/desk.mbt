///|
/// A machine with one display, which shows the clip of the oracle's machine over
/// and over, and notes what viewers do.
priv struct Display {
  clip : Bytes
  done : Array[String]
}

///|
priv struct Film {
  clip : Bytes
  mut at : Int32
  mut frames : Int32
  mut closed : Bool
}

///|
#warnings("-unused_async")
impl @host.Desktop for Display with fn show(self, _, fps~, ratio~) {
  assert_true(fps > 0 && ratio > 0)
  { clip: self.clip, at: 0, frames: 0, closed: false, }
}

///|
impl @host.Desktop for Display with fn displays(_) {
  ([@hosting.Display(width=1920, height=1080)], 0)
}

///|
impl @host.Desktop for Display with fn input(self) {
  self
}

///|
impl @host.Desktop for Display with fn cursor(_) {
  None
}

///|
impl @host.Desktop for Display with fn cursor_position(_) {
  None
}

///|
impl @host.Desktop for Display with fn lock(_) {

}

///|
impl @host.Input for Display with fn mouse(self, event) {
  self.done.push("mouse \{event.x} \{event.y}")
}

///|
impl @host.Input for Display with fn pointer(_, _) {

}

///|
impl @host.Input for Display with fn key(self, event) {
  if event.union is Unicode(code) {
    self.done.push("key \{code}")
  }
}

///|
impl @host.Input for Display with fn release_all(self) {
  self.done.push("release")
}

///|
impl @host.Video for Film with fn next(self) {
  @async.sleep(10)
  if self.closed {
    return None
  }
  let b = (i : Int32) => self.clip[self.at + i].to_int()
  let length = b(0) | (b(1) << 8) | (b(2) << 16) | (b(3) << 24)
  let start = self.at + 5
  let key = b(4) == 1
  self.at = (start + length) % self.clip.length()
  self.frames += 1
  let data = self.clip[start:start + length].to_owned()
  Some({ data, key, repeated: false, pts: self.frames.to_int64() * 33, })
}

///|
/// From the start, which is the only key frame.
impl @host.Video for Film with fn request_key_frame(self) {
  self.at = 0
}

///|
impl @host.Video for Film with fn set_rate(_, fps~, ratio~) {
  ignore((fps, ratio))
}

///|
impl @host.Video for Film with fn close(self) {
  self.closed = true
}

///|
/// What the visitor says next.
async fn Reports::visit(self : Reports) -> String {
  guard self.output.text.read_line() is Some(line) else {
    fail("the oracle stopped")
  }
  guard line.strip_prefix("visit ") is Some(rest) else {
    fail("unexpected line: \{line}")
  }
  rest.to_owned()
}

///|
/// We are the machine: RustDesk's code finds us, checks who we are, logs in,
/// watches and controls.
async fn visited(world : World) -> String {
  let password = "machine-password"
  let access = @hosting.Access(
    id="333333333",
    salt="pepper",
    permanent=@hosting.hash_password(password, salt="pepper"),
    approval=Password,
  )
  let display = {
    clip: @fs.read_binary("oracle/testdata/screen0.vp9"),
    done: [],
  }
  let states = []
  let mut visits = 0
  @async.with_task_group(group => {
    let service = @host.Service(
      group,
      display,
      machine=@hosting.Machine(
        username="interop",
        hostname="here",
        platform="Mac OS",
      ),
      access~,
    )
    group.spawn_bg(no_wait=true, () => {
      @net.serve(
        server=world.server("registry"),
        server_key=server_key(),
        identity={
          id: "333333333",
          uuid: b"interop-machine",
          seed: signing_key(5).seed(),
        },
        on_status=status => states.push(status),
        (connection, address) => {
          // Without a relay we see for ourselves where the viewer is.
          assert_eq(
            address,
            if connection.is_direct() {
              "127.0.0.1"
            } else {
              "203.0.113.9"
            },
          )
          visits += 1
          service.serve(connection, address)
        },
      )
    })
    for how in ["punch", "relay", "local", "through"] {
      display.done.clear()
      world.input.write(@utf8.encode("visit \{how} \{password} 60\n"))
      assert_eq(
        world.reports.visit(),
        "login Mac_OS \{@session.REPORTED_VERSION} 1920x1080",
      )
      let end = world.reports.visit()
      guard end.split(" ").to_array() is ["done", frames, bytes] else {
        fail(end)
      }
      assert_true(@string.parse_int(frames) >= 60)
      assert_true(@string.parse_int(bytes) > 1000)
      // Keys are let go at the goodbye, and to be sure once more when all of the
      // session is gone, which is a little later.
      while service.viewers() > 0 || display.done.length() < 4 {
        @async.sleep(5)
      }
      assert_eq(display.done, ["mouse 11 22", "key 246", "release", "release"])
    }
    world.input.write(@utf8.encode("visit punch wrong 1\n"))
    assert_eq(world.reports.visit(), "refused Wrong Password")
    group.return_immediately()
  })
  assert_eq(states, [@net.Registration::Online])
  "registered, \{visits} visits by every way in, video, mouse and keyboard; a wrong password refused"
}
