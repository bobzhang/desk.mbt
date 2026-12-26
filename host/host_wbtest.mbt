///|
/// One end of a connection in memory. Little fits into it, as with a slow
/// network.
priv struct Pipe {
  incoming : @async.Queue[Bytes]
  outgoing : @async.Queue[Bytes]
}

///|
fn pipe() -> (Pipe, Pipe) {
  let there = @async.Queue(kind=Blocking(4))
  let back = @async.Queue(kind=Blocking(4))
  ({ incoming: there, outgoing: back, }, { incoming: back, outgoing: there, })
}

///|
impl Link for Pipe with fn receive(self) {
  Some(self.incoming.get()) catch {
    error if @async.is_being_cancelled() => raise error
    _ => None
  }
}

///|
impl Link for Pipe with fn send(self, message) {
  self.outgoing.put(message.to_owned())
}

///|
impl Link for Pipe with fn set_max_length(_, _) {

}

///|
impl Link for Pipe with fn close(self) {
  self.incoming.close()
  self.outgoing.close()
}

///|
/// Two displays whose frames only carry their number, so that a viewer can tell
/// whether it could have decoded them.
priv struct Stage {
  mut displays : Array[@hosting.Display]
  /// Videos opened and not closed.
  mut open : Int32
  mut opened : Int32
  mut encoded : Int32
  mut rate : (Int32, Float)
  mut broken : Bool
  mut ended : Bool
  mut shape : UInt64
  mut position : (Int32, Int32)
  /// What viewers did.
  done : Array[String]
  mut noisy : Bool
  /// macOS lets us use the mouse.
  mut free : Bool
  /// Recordings opened, not closed, and packets asked for.
  mut listened : Int32
  mut listening : Int32
  mut played : Int32
  mut copies : Int64
  mut types : Array[String]
  mut content : Array[@clipboard.Item]
}

///|
fn stage() -> Stage {
  {
    displays: [
      @hosting.Display(width=1920, height=1080),
      @hosting.Display(x=1920, width=1280, height=720),
    ],
    open: 0,
    opened: 0,
    encoded: 0,
    rate: (0, 0),
    broken: false,
    ended: false,
    shape: 1,
    position: (5, 6),
    done: [],
    noisy: false,
    free: true,
    listened: 0,
    listening: 0,
    played: 0,
    copies: 7,
    types: [],
    content: [{ format: Text, data: b"before", }],
  }
}

///|
/// Packets that carry their number.
priv struct Tune {
  stage : Stage
  mut number : Int32
  mut closed : Bool
}

///|
impl Desktop for Stage with fn has_sound(self) {
  self.noisy
}

///|
#warnings("-unused_async")
impl Desktop for Stage with fn listen(self) {
  if self.broken {
    fail("no loudspeaker")
  }
  if self.ended {
    raise SharingEnded
  }
  self.listened += 1
  self.listening += 1
  { stage: self, number: 0, closed: false, }
}

///|
impl Sound for Tune with fn sample_rate(_) {
  48000
}

///|
impl Sound for Tune with fn channels(_) {
  2
}

///|
impl Sound for Tune with fn next(self) {
  @async.sleep(2)
  if self.closed {
    return None
  }
  self.number += 1
  self.stage.played += 1
  Some(Bytes::makei(4, i => (self.number >> (8 * i)).to_byte()))
}

///|
impl Sound for Tune with fn close(self) {
  if !self.closed {
    self.closed = true
    self.stage.listening -= 1
  }
}

///|
/// Someone at the machine copies this.
fn Stage::copy(self : Stage, text : Bytes, types~ : Array[String] = []) -> Unit {
  self.types = types
  self.content = [{ format: Text, data: text, }]
  self.copies += 1
}

///|
impl Desktop for Stage with fn clipboard(self) {
  Some({
    count: () => self.copies,
    types: () => self.types,
    get: format => {
      self.content
      .iter()
      .find_first(item => item.format == format)
      .map(item => item.data)
    },
    put: items => {
      self.types = [@clipboard.OWNER_TYPE]
      self.content = items
      self.copies += 1
      self.done.push("clipboard")
      self.copies
    },
    pixels: _ => None,
  })
}

///|
priv struct Film {
  stage : Stage
  mut key : Bool
  mut number : Int32
  mut closed : Bool
}

///|
#warnings("-unused_async")
impl Desktop for Stage with fn show(self, _, fps~, ratio~) {
  if self.broken {
    fail("no permission")
  }
  if self.ended {
    raise SharingEnded
  }
  self.rate = (fps, ratio)
  self.open += 1
  self.opened += 1
  { stage: self, key: true, number: 0, closed: false, }
}

///|
impl Desktop for Stage with fn displays(self) {
  (self.displays, 0)
}

///|
impl Desktop for Stage with fn input(self) {
  self
}

///|
impl Desktop for Stage with fn cursor(self) {
  Some({
    id: self.shape,
    hot_x: 0,
    hot_y: 0,
    width: 1,
    height: 1,
    compressed_rgba: b"packed",
  })
}

///|
impl Desktop for Stage with fn cursor_position(self) {
  Some(self.position)
}

///|
impl Desktop for Stage with fn lock(self) {
  self.done.push("lock")
}

///|
impl Desktop for Stage with fn may_control(self) {
  self.free
}

///|
impl Input for Stage with fn mouse(self, event) {
  self.done.push("mouse \{event.x},\{event.y}")
}

///|
impl Input for Stage with fn pointer(self, _) {
  self.done.push("pointer")
}

///|
impl Input for Stage with fn key(self, _) {
  self.done.push("key")
}

///|
impl Input for Stage with fn release_all(self) {
  self.done.push("release")
}

///|
impl Video for Film with fn next(self) {
  @async.sleep(1)
  if self.closed {
    return None
  }
  let key = self.key
  self.key = false
  self.number += 1
  self.stage.encoded += 1
  Some({
    data: Bytes::makei(4, i => (self.number >> (8 * i)).to_byte()),
    key,
    repeated: false,
    pts: 0,
  })
}

///|
impl Video for Film with fn request_key_frame(self) {
  self.key = true
}

///|
impl Video for Film with fn set_rate(self, fps~, ratio~) {
  self.stage.rate = (fps, ratio)
}

///|
impl Video for Film with fn close(self) {
  if !self.closed {
    self.closed = true
    self.stage.open -= 1
  }
}

///|
/// Our own viewer at the other end.
priv struct Person {
  link : &Link
  session : @session.Viewer
  /// The last frame of each display.
  seen : Map[Int32, Int32]
  mut frames : Int32
}

///|
async fn Person::flush(self : Person) -> Unit {
  for message in self.session.take_outgoing() {
    self.link.send(message)
  }
}

///|
/// Reads until `pick` takes an event, and checks that each frame builds on the
/// one before.
async fn[X] Person::wait(self : Person, pick : (@session.Event) -> X?) -> X {
  let mut found = None
  while self.link.receive() is Some(message) {
    for event in self.session.receive(message) {
      if event is Video(video) {
        for frame in video.frames {
          let number = frame.data[0].to_int() | (frame.data[1].to_int() << 8)
          if !frame.key && self.seen.get(video.display) != Some(number - 1) {
            fail("frame \{number} of \{video.display} cannot be decoded")
          }
          self.seen[video.display] = number
          self.frames += 1
        }
      }
      if found is None {
        found = pick(event)
      }
    }
    self.flush()
    if found is Some(found) {
      return found
    }
  }
  fail("the connection was closed")
}

///|
fn is_video(event : @session.Event) -> Int32? {
  if event is Video(video) {
    Some(video.display)
  } else {
    None
  }
}

///|
/// A service with a stage, and what it said to the people there.
priv struct House {
  group : @async.TaskGroup
  service : Service
  stage : Stage
  notices : Array[Notice]
  mut visitors : Int32
}

///|
async fn with_house(
  approval~ : @hosting.Approval = Both,
  sound~ : Bool = false,
  files_in? : String,
  test_ : async (House) -> Unit,
) -> Unit {
  let access = @hosting.Access(
    id="123456789",
    salt="salt",
    permanent=@hosting.hash_password("password", salt="salt"),
    approval~,
  )
  let stage = stage()
  stage.noisy = sound
  let notices = []
  @async.with_timeout(9000, () => {
    @async.with_task_group(group => {
      let service = Service(
        group,
        stage,
        machine=@hosting.Machine(
          username="user",
          hostname="here",
          platform="Mac OS",
        ),
        access~,
        on_notice=notice => notices.push(notice),
        files_in?,
      )
      test_({ group, service, stage, notices, visitors: 0, })
      group.return_immediately()
    })
  })
}

///|
fn House::visit(
  self : House,
  password~ : String = "password",
  toggles~ : Array[@session.Toggle] = [],
  acknowledge_video~ : Bool = false,
  purpose~ : @session.Purpose = Desktop,
) -> Person raise {
  let (here, there) = pipe()
  self.visitors += 1
  let person = {
    link: there as &Link,
    session: @session.Viewer(
      @session.Config(
        peer_id="123456789",
        my_id="viewer-\{self.visitors}",
        my_name="viewer",
        platform="Mac OS",
        session_id=self.visitors.to_uint64(),
        password~,
        toggles~,
        acknowledge_video~,
        purpose~,
        decoders=[VP9],
      ),
    ),
    seen: Map([]),
    frames: 0,
  }
  self.group.spawn_bg(no_wait=true, () => {
    self.service.serve(here, "192.0.2.\{self.visitors}")
  })
  person
}

///|
async fn until(condition : () -> Bool) -> Unit {
  while !condition() {
    @async.sleep(2)
  }
}

///|
async test "a viewer logs in, watches, controls and leaves" {
  with_house(house => {
    let person = house.visit()
    let peer = person.wait(event => {
      if event is LoggedIn(peer) {
        Some(peer)
      } else {
        None
      }
    })
    assert_eq((peer.hostname, peer.displays.length()), ("here", 2))
    assert_eq(house.service.viewers(), 1)
    person.wait(event => if event is CursorShape(_) { Some(()) } else { None })
    for _ in 0..<50 {
      assert_eq(person.wait(is_video), 0)
    }
    let mouse = @proto.MouseEvent::default()
    mouse.x = 30
    mouse.y = 40
    person.session.send(@proto.Message(union=MouseEvent(mouse)))
    person.flush()
    until(() => house.stage.done.contains("mouse 30,40"))
    person.session.close()
    person.flush()
    until(() => house.service.clients.is_empty())
    assert_eq(house.stage.open, 0)
    // Nothing the viewer held stays down.
    assert_true(house.stage.done.last() == Some("release"))
    assert_true(house.notices is [LoggedIn(1, _), Left(1, "Peer close")])
  })
}

///|
async test "the system takes control away and gives it" {
  with_house(house => {
    let person = house.visit()
    let told = on => {
      person.wait(event => {
        if event is PermissionChanged(Keyboard, now) && now == on {
          Some(())
        } else {
          None
        }
      })
    }
    // Whether what it does arrives.
    let click = x => {
      let mouse = @proto.MouseEvent::default()
      mouse.x = x
      person.session.send(@proto.Message(union=MouseEvent(mouse)))
      person.flush()
    }
    person.wait(is_video) |> ignore
    click(1)
    until(() => house.stage.done.contains("mouse 1,0"))
    house.stage.free = false
    told(false)
    assert_true(house.stage.done.last() == Some("release"))
    click(2)
    // It goes on watching.
    person.wait(is_video) |> ignore
    house.stage.free = true
    told(true)
    click(3)
    until(() => house.stage.done.contains("mouse 3,0"))
    assert_false(house.stage.done.contains("mouse 2,0"))
    assert_true(
      house.notices
      is [LoggedIn(1, _), ControlChanged(false), ControlChanged(true)],
    )
  })
}

///|
async test "who may only watch gets no files" {
  with_house(house => {
    let reader = house.visit(purpose=Files(folder="", hidden=false))
    reader.wait(event => if event is LoggedIn(_) { Some(()) } else { None })
    house.stage.free = false
    // The session for files ends, and nobody gets another.
    until(() => house.service.clients.is_empty())
    let refused = house.visit(purpose=Files(folder="", hidden=false))
    refused.wait(event => {
      if event is LoginFailed(_, ..) {
        Some(())
      } else {
        None
      }
    })
    assert_eq(house.service.viewers(), 0)
    house.stage.free = true
    until(() => house.notices.last() is Some(ControlChanged(true)))
    let reader = house.visit(purpose=Files(folder="", hidden=false))
    reader.wait(event => if event is LoggedIn(_) { Some(()) } else { None })
  })
}

///|
async test "one capture for two viewers, and the second starts with a key frame" {
  with_house(house => {
    let first = house.visit()
    for _ in 0..<20 {
      first.wait(is_video) |> ignore
    }
    let second = house.visit()
    @async.with_task_group(group => {
      for person in [first, second] {
        group.spawn_bg(() => {
          for _ in 0..<30 {
            person.wait(is_video) |> ignore
          }
        })
      }
    })
    assert_eq(house.stage.opened, 1)
    // The capture goes on for the one who stays.
    house.group.spawn_bg(no_wait=true, () => {
      first.wait(_ => (None : Unit?)) catch {
        _ => ()
      }
    })
    second.link.close()
    until(() => house.service.viewers() == 1)
    let before = first.frames
    until(() => first.frames > before + 20)
    assert_eq((house.stage.opened, house.stage.open), (1, 1))
  })
}

///|
async test "switching displays captures only what is looked at" {
  with_house(house => {
    let person = house.visit()
    person.wait(is_video) |> ignore
    person.session.switch_display(1)
    person.flush()
    person.wait(event => {
      if is_video(event) == Some(1) {
        Some(())
      } else {
        None
      }
    })
    until(() => house.stage.open == 1)
    assert_true(house.service.screens.contains(1))
    assert_eq(house.service.screens.length(), 1)
  })
}

///|
/// Encoding goes no faster than the viewers take it, and one that hangs does not
/// stop the others.
async test "a viewer that takes nothing" {
  with_house(house => {
    let stuck = house.visit()
    stuck.wait(is_video) |> ignore
    @async.sleep(300)
    let encoded = house.stage.encoded
    @async.sleep(300)
    // Not even one more than fits into the connection.
    assert_true(house.stage.encoded <= encoded + 1 && encoded < 20)
    let quick = house.visit()
    house.group.spawn_bg(no_wait=true, () => {
      quick.wait(_ => (None : Unit?)) catch {
        _ => ()
      }
    })
    until(() => quick.frames > 200)
    // It wakes up, and `wait` checks that it can decode what comes.
    let before = stuck.frames
    while stuck.frames < before + 100 {
      stuck.wait(is_video) |> ignore
    }
  })
}

///|
async test "a viewer that acknowledges each frame" {
  with_house(house => {
    let person = house.visit(acknowledge_video=true)
    for _ in 0..<20 {
      person.wait(is_video) |> ignore
      let encoded = house.stage.encoded
      @async.sleep(8)
      // The next one may be in the making.
      assert_true(house.stage.encoded <= encoded + 1)
      person.session.video_received()
      person.flush()
    }
  })
}

///|
async test "someone at the machine decides" {
  with_house(approval=Click, house => {
    let waits = event => {
      if event is @session.Event::WaitingForApproval {
        Some(())
      } else {
        None
      }
    }
    let id = (count : Int32) => {
      assert_eq(house.notices.length(), count)
      guard house.notices[count - 1] is Asking(id, caller) else { fail("") }
      assert_eq(caller.name, "viewer")
      id
    }
    let welcome = house.visit(password="")
    welcome.wait(waits)
    house.service.accept(id(1))
    welcome.wait(is_video) |> ignore
    let stranger = house.visit(password="")
    stranger.wait(waits)
    house.service.disconnect(id(3))
    let reason = stranger.wait(event => {
      if event is Closed(reason) {
        Some(reason)
      } else {
        None
      }
    })
    assert_eq(reason, "Connection not allowed")
    until(() => house.service.clients.length() == 1)
    // Too late to matter.
    house.service.accept(2)
    house.service.disconnect(1)
    assert_eq(house.service.viewers(), 0)
  })
}

///|
async test "closing tells every viewer" {
  with_house(house => {
    let people = [house.visit(), house.visit()]
    for person in people {
      person.wait(is_video) |> ignore
    }
    let reasons = []
    @async.with_task_group(group => {
      for person in people {
        group.spawn_bg(() => {
          reasons.push(
            person.wait(event => {
              if event is Closed(reason) {
                Some(reason)
              } else {
                None
              }
            }),
          )
          person.link.close()
        })
      }
      house.service.close()
    })
    assert_eq(reasons.length(), 2)
    assert_true(reasons.all(reason => reason.contains("manually")))
    assert_eq((house.service.clients.length(), house.stage.open), (0, 0))
  })
}

///|
async test "wrong passwords get nothing" {
  with_house(house => {
    let person = house.visit(password="wrong")
    person.wait(event => {
      if event is PasswordNeeded(wrong=true) {
        Some(())
      } else {
        None
      }
    })
    assert_eq((house.service.viewers(), house.stage.opened), (0, 0))
    assert_true(
      house.notices.iter().any(n => n is Refused(1, "Wrong Password")),
    )
    person.session.login("password")
    person.flush()
    person.wait(is_video) |> ignore
  })
}

///|
async test "strangers take only so many places" {
  with_house(house => {
    let crowd = []
    for _ in 0..<MAX_WAITING {
      crowd.push(house.visit(password=""))
    }
    until(() => house.service.clients.length() == MAX_WAITING)
    let late = house.visit()
    let turned_away = try {
      late.wait(is_video) |> ignore
      false
    } catch {
      _ => true
    }
    assert_true(turned_away)
    crowd[0].link.close()
    until(() => house.service.clients.length() == MAX_WAITING - 1)
    house.visit().wait(is_video) |> ignore
  })
}

///|
async test "displays that change" {
  with_house(house => {
    let person = house.visit()
    person.wait(is_video) |> ignore
    house.stage.displays = [@hosting.Display(width=800, height=600)]
    let width = person.wait(event => {
      if event is DisplaysChanged([display]) {
        Some(display.width)
      } else {
        None
      }
    })
    assert_eq(width, 800)
    until(() => house.stage.opened == 2)
    for _ in 0..<20 {
      person.wait(is_video) |> ignore
    }
    assert_eq(house.stage.open, 1)
  })
}

///|
async test "capture that fails is reported and tried again" {
  with_house(house => {
    house.stage.broken = true
    let person = house.visit()
    house.group.spawn_bg(no_wait=true, () => {
      person.wait(_ => (None : Unit?)) catch {
        _ => ()
      }
    })
    until(() => {
      house.notices
      .iter()
      .any(n => n is CaptureFailed(why) && why.contains("no permission"))
    })
    house.stage.broken = false
    until(() => person.frames > 10)
  })
}

///|
async test "a failure that lasts is reported once" {
  with_house(house => {
    house.stage.broken = true
    let person = house.visit()
    house.group.spawn_bg(no_wait=true, () => {
      person.wait(_ => (None : Unit?)) catch {
        _ => ()
      }
    })
    @async.sleep(2500)
    let told = house.notices.iter().filter(n => n is CaptureFailed(_)).count()
    assert_eq(told, 1)
  })
}

///|
async test "someone at the machine ends the capture" {
  with_house(house => {
    house.stage.ended = true
    let person = house.visit()
    let reason = person.wait(event => {
      if event is Closed(reason) {
        Some(reason)
      } else {
        None
      }
    })
    assert_true(reason.contains("manually"))
    person.link.close()
    until(() => house.service.clients.is_empty())
    assert_eq((house.stage.opened, house.stage.open), (0, 0))
  })
}

///|
async test "the cursor goes out when it changes" {
  with_house(house => {
    let person = house.visit(toggles=[ShowRemoteCursor])
    let shape = event => {
      match event {
        @session.Event::CursorShape(cursor) => Some(cursor.id)
        CursorSelected(id) => Some(id)
        _ => None
      }
    }
    assert_eq(person.wait(shape), 1)
    house.stage.shape = 2
    assert_eq(person.wait(shape), 2)
    house.stage.shape = 1
    assert_eq(person.wait(shape), 1)
    house.stage.position = (70, 80)
    person.wait(event => {
      if event is CursorPosition(70, 80) {
        Some(())
      } else {
        None
      }
    })
  })
}

///|
async test "a viewer's own movements do not come back" {
  with_house(house => {
    let mover = house.visit(toggles=[ShowRemoteCursor])
    let other = house.visit(toggles=[ShowRemoteCursor])
    let at = (x : Int32) => {
      (event : @session.Event) => {
        if event is CursorPosition(to, _) && to >= x {
          Some(to)
        } else {
          None
        }
      }
    }
    mover.wait(at(5)) |> ignore
    other.wait(at(5)) |> ignore
    let start = @async.now()
    let mouse = @proto.MouseEvent::default()
    mouse.x = 50
    mouse.y = 60
    mover.session.send(@proto.Message(union=MouseEvent(mouse)))
    mover.flush()
    until(() => house.stage.done.contains("mouse 50,60"))
    house.stage.position = (50, 60)
    assert_eq(other.wait(at(50)), 50)
    // Once it stops, it learns where the cursor ended up.
    assert_eq(mover.wait(at(50)), 50)
    assert_true(@async.now() - start >= OWN_MOVEMENT)
  })
}

///|
async test "the rate follows what viewers ask for" {
  with_house(house => {
    let person = house.visit()
    person.wait(is_video) |> ignore
    person.session.set_quality(Best)
    person.flush()
    house.group.spawn_bg(no_wait=true, () => {
      person.wait(_ => (None : Unit?)) catch {
        _ => ()
      }
    })
    until(() => house.stage.rate.1 == 1.5)
  })
}

///|
fn copied(event : @session.Event) -> Bytes? {
  if event is Clipboard(all) {
    guard @clipboard.received(all) is [{ format: Text, data, }] else {
      return Some(b"something else")
    }
    Some(data)
  } else {
    None
  }
}

///|
fn put(text : Bytes) -> @proto.Message raise {
  @clipboard.message(
    [{ format: Text, data: text, }],
    version="1.5.5",
    platform="Mac OS",
  ).unwrap()
}

///|
async test "what is copied here goes to the viewers" {
  with_house(house => {
    let one = house.visit()
    let two = house.visit()
    one.wait(is_video) |> ignore
    two.wait(is_video) |> ignore
    @async.sleep(CLIPBOARD_PAUSE * 2)
    house.stage.copy(b"secret", types=["org.nspasteboard.ConcealedType"])
    @async.sleep(CLIPBOARD_PAUSE * 3)
    house.stage.copy(b"shared")
    // Neither what was there before nor the password came first.
    assert_eq(one.wait(copied), b"shared")
    assert_eq(two.wait(copied), b"shared")
  })
}

///|
async test "what a viewer copies arrives before the key that pastes it" {
  with_house(house => {
    let one = house.visit()
    let two = house.visit()
    one.wait(is_video) |> ignore
    two.wait(is_video) |> ignore
    one.session.send(put(b"from one"))
    let key = @proto.KeyEvent::default()
    key.down = true
    key.mode = Map
    key.union = Chr(9)
    one.session.send(@proto.Message(union=KeyEvent(key)))
    one.flush()
    until(() => house.stage.done.contains("key"))
    assert_eq(house.stage.done, ["clipboard", "key"])
    assert_true(house.stage.content is [{ format: Text, data: b"from one", }])
    // It goes to nobody else, and not back.
    @async.sleep(CLIPBOARD_PAUSE * 3)
    house.stage.copy(b"later")
    assert_eq(one.wait(copied), b"later")
    assert_eq(two.wait(copied), b"later")
  })
}

///|
async test "a viewer that wants no clipboard gets none" {
  with_house(house => {
    let person = house.visit(toggles=[DisableClipboard])
    person.wait(is_video) |> ignore
    house.stage.copy(b"not for you")
    person.session.send(put(b"nor for us"))
    person.flush()
    @async.sleep(CLIPBOARD_PAUSE * 3)
    assert_false(house.stage.done.contains("clipboard"))
    // It asks again: what was copied meanwhile stays here.
    person.session.set_toggle(DisableClipboard, false)
    person.flush()
    until(() => {
      house.service.clients
      .values()
      .any(client => client.streams is Some({ clipboard: true, .. }))
    })
    @async.sleep(CLIPBOARD_PAUSE * 2)
    house.stage.copy(b"now")
    assert_eq(person.wait(copied), b"now")
  })
}

///|
/// The number of a packet of sound.
fn heard(event : @session.Event) -> Int32? {
  if event is Audio(packet) {
    Some(packet[0].to_int() | (packet[1].to_int() << 8))
  } else {
    None
  }
}

///|
fn is_format(event : @session.Event) -> Unit? {
  match event {
    AudioFormat(sample_rate=48000, channels=2) => Some(())
    _ => None
  }
}

///|
async test "sound goes to those who listen, and is recorded once" {
  with_house(sound=true, house => {
    let one = house.visit()
    one.wait(is_format)
    assert_eq(one.wait(heard), 1)
    let two = house.visit()
    let mut formats = 0
    let first = two.wait(event => {
      if is_format(event) is Some(_) {
        formats += 1
      }
      heard(event)
    })
    assert_true(first > 1 && formats == 1)
    let deaf = house.visit(toggles=[DisableAudio])
    deaf.wait(is_video) |> ignore
    assert_eq((house.stage.listened, house.stage.listening), (1, 1))
    // Nothing is recorded for nobody.
    one.link.close()
    two.link.close()
    until(() => house.stage.listening == 0)
    // Until someone wants it again.
    deaf.session.set_toggle(DisableAudio, false)
    deaf.flush()
    deaf.wait(is_format)
    deaf.wait(heard) |> ignore
    assert_eq((house.stage.listened, house.stage.listening), (2, 1))
  })
}

///|
async test "sound does not pile up for a slow viewer" {
  with_house(sound=true, house => {
    let stuck = house.visit()
    stuck.wait(heard) |> ignore
    let quick = house.visit()
    let played = house.stage.played
    // The other hears all of it.
    let mut last = quick.wait(heard)
    while house.stage.played < played + 300 {
      let next = quick.wait(heard)
      assert_eq(next, last + 1)
      last = next
    }
    for client in house.service.clients.values() {
      assert_true(client.unheard <= MAX_UNHEARD)
    }
    // It comes back to the present, not to what it missed.
    for _ in 0..<(MAX_UNHEARD + 20) {
      last = stuck.wait(heard)
    }
    assert_true(house.stage.played - last < MAX_UNHEARD + 20)
  })
}

///|
async test "sound that fails is reported once, and the picture goes on" {
  with_house(sound=true, house => {
    let person = house.visit(toggles=[DisableAudio])
    person.wait(is_video) |> ignore
    house.stage.broken = true
    person.session.set_toggle(DisableAudio, false)
    person.flush()
    until(() => {
      house.notices
      .iter()
      .any(n => n is SoundFailed(why) && why.contains("no loudspeaker"))
    })
    let before = person.frames
    while person.frames < before + 20 {
      person.wait(is_video) |> ignore
    }
    house.stage.broken = false
    person.wait(heard) |> ignore
    assert_eq(house.notices.iter().filter(n => n is SoundFailed(_)).count(), 1)
  })
}

///|
async test "a viewer that comes for files" {
  let folder = @fs.realpath(@fs.tmpdir(prefix="desk-host"))
  defer @fs.remove(folder, recursive=true)
  @fs.write_text("\{folder}/note.txt", "hello", create_mode=CreateOrTruncate)
  with_house(files_in=folder, house => {
    let person = house.visit(purpose=Files(folder~, hidden=false))
    let names = person.wait(event => {
      if event is File({ union: FileResponse({ union: Dir(dir), }), }) {
        Some(dir.entries.map(entry => entry.name))
      } else {
        None
      }
    })
    assert_eq(names, ["note.txt"])
    assert_true(house.notices is [LoggedIn(_, { files: true, .. })])
    // Nobody watches.
    assert_eq(house.stage.opened, 0)
    assert_eq(house.stage.done, [])
    person.link.close()
    until(() => house.service.clients.is_empty())
  })
}

///|
/// Its connection breaks just after the viewer left.
priv struct Brittle {
  mut left : Bool
}

///|
impl Link for Brittle with fn receive(self) {
  // By then the greeting is on its way.
  @async.sleep(20)
  self.left = true
  None
}

///|
impl Link for Brittle with fn send(self, _) {
  // The error that comes now is not that of a cancelled task.
  @async.protect_from_cancel(() => {
    while !self.left {
      @async.sleep(5)
    }
    @async.sleep(20)
  })
  fail("broken pipe")
}

///|
impl Link for Brittle with fn set_max_length(_, _) {

}

///|
impl Link for Brittle with fn close(_) {

}

///|
async test "a connection that breaks while the session ends is no failure" {
  with_house(house => {
    house.service.serve({ left: false, }, "192.0.2.1")
    assert_true(house.service.clients.is_empty())
  })
}
