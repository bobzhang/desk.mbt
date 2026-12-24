///|
using @link {type FromPage, type ToPage, type VideoHead}

///|
using @logic {
  type Cursors,
  type Gate,
  type Keys,
  type Model,
  type Msg,
  type Moves,
  type Pace,
  type Rect,
  type Speed,
  type WheelGuess,
}

///|
/// Decodes the video and shows it. Frames go from the socket to the canvas
/// without passing through the model.
struct Player {
  send : (FromPage) -> Unit
  /// Gets the CSS pixels for one pixel of the machine's screen when they change.
  resized : (Double) -> Unit
  stage : Element
  canvas : Element
  /// The display being watched.
  mut display : Int32?
  mut gate : Gate
  mut speed : Speed
  mut decoder : Decoder?
  mut codec : String
  mut codec_number : Int32
  /// Grows with every decoder, to ignore what older ones still say.
  mut generation : Int32
  mut width : Int32
  mut height : Int32
  mut received : Int32
  mut decoded : Int32
  mut drawn : Int32
  mut dropped : Int32
  mut errors : Int32
  mut last_pts : Double
}

///|
fn Player::Player(
  send~ : (FromPage) -> Unit,
  resized~ : (Double) -> Unit,
) -> Player {
  let player = {
    send,
    resized,
    stage: element("stage"),
    canvas: element("picture"),
    display: None,
    gate: Gate(now()),
    speed: Speed(),
    decoder: None,
    codec: "",
    codec_number: -1,
    generation: 0,
    width: 0,
    height: 0,
    received: 0,
    decoded: 0,
    drawn: 0,
    dropped: 0,
    errors: 0,
    last_pts: 0,
  }
  player.stage.on_resize(() => player.lay_out())
  // Moving to a display of another density resizes nothing in CSS pixels.
  window_target().listen("resize", _ => player.lay_out())
  every(1000, () => player.tick())
  publish_stats(
    "deskStats",
    ["received", "decoded", "drawn", "dropped", "errors", "lastPts"],
    i => {
      match i {
        0 => player.received.to_double()
        1 => player.decoded.to_double()
        2 => player.drawn.to_double()
        3 => player.dropped.to_double()
        4 => player.errors.to_double()
        _ => player.last_pts
      }
    },
  )
  player
}

///|
fn Player::watch(self : Player, display : Int32) -> Unit {
  guard self.display != Some(display) else { return }
  self.display = Some(display)
  self.restart()
  self.stage.class("watching", true)
  self.stage.class("away", false)
  self.lay_out()
}

///|
/// The connection is lost. The last picture stays, if there is one, until the
/// next `watch` brings another.
fn Player::pause(self : Player) -> Unit {
  self.display = None
  self.restart()
  self.stage.class("watching", true)
  self.stage.class("away", true)
}

///|
fn Player::stop(self : Player) -> Unit {
  self.display = None
  self.restart()
  self.stage.class("watching", false)
  self.stage.class("away", false)
  self.stage.class("playing", false)
  self.canvas.wipe()
  self.width = 0
  self.height = 0
}

///|
/// Starts over with the next key frame. The last picture stays until then.
fn Player::restart(self : Player) -> Unit {
  self.close_decoder()
  self.gate = Gate(now())
}

///|
fn Player::close_decoder(self : Player) -> Unit {
  self.generation += 1
  if self.decoder is Some(decoder) {
    decoder.close()
  }
  self.decoder = None
  self.codec = ""
  self.codec_number = -1
  self.speed = Speed()
}

///|
fn Player::receive(self : Player, bytes : Bytes) -> Unit {
  self.received += 1
  guard VideoHead::read(bytes[:]) is Some(head) &&
    self.display == Some(head.display) else {
    self.dropped += 1
    return
  }
  if !head.key && self.decoder is Some(_) && head.codec != self.codec_number {
    // Another codec has to begin with a key frame.
    self.close_decoder()
    self.gate.lose()
  }
  guard self.gate.admit(key=head.key) else {
    self.dropped += 1
    self.ask_if_due()
    return
  }
  if head.key {
    guard @logic.codec_name(head.codec, bytes[@link.VIDEO_HEAD_LENGTH:])
      is Some(codec) else {
      self.dropped += 1
      self.gate.lose()
      return
    }
    if codec != self.codec {
      self.close_decoder()
      self.open_decoder(codec, head.codec)
    }
  }
  guard self.decoder is Some(decoder) else {
    self.dropped += 1
    return
  }
  let pts = head.pts.to_double()
  self.speed.enter(pts~, now=now())
  if !decoder.decode(bytes, @link.VIDEO_HEAD_LENGTH, head.key, pts) {
    self.dropped += 1
    self.fail()
  }
}

///|
fn Player::open_decoder(self : Player, codec : String, number : Int32) -> Unit {
  let generation = self.generation
  self.codec = codec
  self.codec_number = number
  self.decoder = Some(
    new_decoder(
      codec,
      frame => {
        if generation == self.generation {
          self.show(frame)
        }
        frame.close()
      },
      () => if generation == self.generation { self.fail() },
    ),
  )
}

///|
/// The next key frame gets a new decoder.
fn Player::fail(self : Player) -> Unit {
  self.errors += 1
  self.close_decoder()
  self.gate.lose()
  self.ask_if_due()
}

///|
fn Player::ask_if_due(self : Player) -> Unit {
  if self.display is Some(display) && self.gate.ask(now()) {
    (self.send)(NeedKeyFrame(display~))
  }
}

///|
fn Player::show(self : Player, frame : Frame) -> Unit {
  self.decoded += 1
  self.last_pts = frame.pts()
  self.speed.leave(pts=self.last_pts, now=now())
  self.gate.succeed()
  self.canvas.draw(frame)
  self.drawn += 1
  let (width, height) = (frame.width(), frame.height())
  if width != self.width || height != self.height {
    self.width = width
    self.height = height
    self.lay_out()
    self.stage.class("playing", true)
  }
}

///|
/// Once a second.
fn Player::tick(self : Player) -> Unit {
  guard self.display is Some(display) else { return }
  self.ask_if_due()
  if self.speed.fps() is Some(fps) {
    (self.send)(Decoding(display~, fps=Some(fps), queued=self.speed.queued()))
  } else if self.speed.queued() > 0 {
    (self.send)(Decoding(display~, fps=None, queued=self.speed.queued()))
  }
}

///|
fn Player::lay_out(self : Player) -> Unit {
  guard self.width > 0 else { return }
  let rect = @logic.fit(
    area_width=self.stage.width(),
    area_height=self.stage.height(),
    width=self.width,
    height=self.height,
    density=density(),
  )
  self.canvas.style("left", "\{rect.left}px")
  self.canvas.style("top", "\{rect.top}px")
  self.canvas.style("width", "\{rect.width}px")
  self.canvas.style("height", "\{rect.height}px")
  (self.resized)(rect.width / self.width.to_double())
}
