///|
/// This Mac: its screens, or a pattern, and its mouse and keyboard.
priv struct Mac {
  pattern : Bool
  allowed : () -> Bool
  /// Shared by all viewers. `None` with a pattern: nothing is carried out then.
  control : @input.Machine?
  cursor : @input.CursorWatch
  /// As last reported, for `show`.
  mut displays : Array[@media.ScreenDisplay]
}

///|
/// The size of the pattern.
let pattern_size : (Int32, Int32) = (1280, 720)

///|
fn Mac::Mac(pattern~ : Bool, allowed~ : () -> Bool) -> Mac {
  {
    pattern,
    allowed,
    control: if pattern {
      None
    } else {
      Some(@input.Machine())
    },
    cursor: @input.CursorWatch(),
    displays: [],
  }
}

///|
/// How many pixels are sent for a point where the pointer is. Only a single
/// display is sent in all its pixels: viewers place several side by side, and
/// origins in points would not match sizes in pixels.
fn Mac::scale(self : Mac) -> Double {
  if self.displays is [only] {
    only.display.scale
  } else {
    1
  }
}

///|
impl @host.Desktop for Mac with fn displays(self) {
  if self.pattern {
    let (width, height) = pattern_size
    return ([@hosting.Display(width~, height~, name="pattern")], 0)
  }
  let mut displays = @media.displays(retina=true)
  if displays.length() > 1 {
    displays = @media.displays(retina=false)
  }
  self.displays = displays
  (
    displays.map(display => display.display),
    displays.search_by(display => display.primary).unwrap_or(0),
  )
}

///|
impl @host.Desktop for Mac with fn show(self, index, fps~, ratio~) {
  let (source, (width, height)) = if self.pattern {
    (@media.Source::Pattern(frames=None), pattern_size)
  } else {
    guard self.displays.get(index) is Some({ id, display, .. }) else {
      raise Trouble("this display is gone")
    }
    (@media.Source::Screen(id), (display.width, display.height))
  }
  let capture = @media.Capture::start(source, width~, height~, fps~, ratio~) catch {
    error => raise explain(error)
  }
  Film(capture)
}

///|
impl @host.Desktop for Mac with fn input(self) -> &@host.Input {
  guard self.control is Some(machine) else { return Notes(()) }
  Hands(@input.Injector(machine))
}

///|
impl @host.Desktop for Mac with fn cursor(self) {
  guard !self.pattern else { return None }
  self.cursor.poll(scale=self.scale()) |> ignore
  self.cursor.shown()
}

///|
impl @host.Desktop for Mac with fn cursor_position(self) {
  guard !self.pattern else { return None }
  Some(@input.cursor_position())
}

///|
impl @host.Desktop for Mac with fn lock(self) {
  if self.pattern {
    println("A viewer locks the screen.")
  } else {
    @input.lock_screen()
  }
}

///|
impl @host.Desktop for Mac with fn may_control(self) {
  (self.allowed)()
}

///|
/// Not with a pattern, which must not touch what someone here copied.
impl @host.Desktop for Mac with fn clipboard(self) {
  guard !self.pattern else { return None }
  @system.clipboard()
}

///|
/// Not with a pattern, which records nothing of this Mac.
impl @host.Desktop for Mac with fn has_sound(self) {
  !self.pattern
}

///|
impl @host.Desktop for Mac with fn listen(_) {
  let sound = @sound.Sound::start(System) catch { error => raise mute(error) }
  Record(sound)
}

///|
fn mute(error : @sound.SoundError) -> Error {
  match error {
    NotAllowed => Trouble("macOS does not let this program record the sound")
    NoDisplay =>
      Trouble("macOS gives sound only with a display, and there is none")
    StoppedByUser => @host.SharingEnded
    Failed(reason) => Trouble(reason)
  }
}

///|
priv struct Record(@sound.Sound)

///|
impl @host.Sound for Record with fn sample_rate(self) {
  self.0.sample_rate()
}

///|
impl @host.Sound for Record with fn channels(self) {
  self.0.channels()
}

///|
impl @host.Sound for Record with fn next(self) {
  self.0.next() catch {
    error => raise mute(error)
  }
}

///|
impl @host.Sound for Record with fn close(self) {
  self.0.close()
}

///|
/// Told to the people at this Mac.
priv suberror Trouble {
  Trouble(String)
}

///|
impl Show for Trouble with fn output(self, logger) {
  let Trouble(text) = self
  logger.write_string(text)
}

///|
fn explain(error : @media.MediaError) -> Error {
  match error {
    NotAllowed => Trouble("macOS does not let this program record the screen")
    NoDisplay => Trouble("this display is gone")
    // Someone here has had enough, so nobody may go on watching.
    StoppedByUser => @host.SharingEnded
    BadSize(width, height) =>
      Trouble("a display of \{width} x \{height} cannot be sent")
    Failed(reason) => Trouble(reason)
  }
}

///|
priv struct Film(@media.Capture)

///|
impl @host.Video for Film with fn next(self) {
  let frame = self.0.next() catch { error => raise explain(error) }
  guard frame is Some({ data, key, repeated, pts, }) else { return None }
  Some({ data, key, repeated, pts, })
}

///|
impl @host.Video for Film with fn request_key_frame(self) {
  self.0.request_key_frame()
}

///|
impl @host.Video for Film with fn set_rate(self, fps~, ratio~) {
  self.0.set_fps(fps)
  self.0.set_quality(ratio)
}

///|
impl @host.Video for Film with fn close(self) {
  self.0.close()
}

///|
/// One viewer's hold on the mouse and keyboard.
priv struct Hands(@input.Injector)

///|
impl @host.Input for Hands with fn mouse(self, event) {
  self.0.mouse(event)
}

///|
impl @host.Input for Hands with fn pointer(self, event) {
  self.0.pointer(event)
}

///|
impl @host.Input for Hands with fn key(self, event) {
  self.0.key(event)
}

///|
impl @host.Input for Hands with fn release_all(self) {
  self.0.release_all()
}

///|
/// Only says what a viewer does.
priv struct Notes(Unit)

///|
impl @host.Input for Notes with fn mouse(_, event) {
  println("mouse \{event.mask} \{event.x} \{event.y}")
}

///|
impl @host.Input for Notes with fn pointer(_, _) {
  println("touch")
}

///|
/// Which key stays out of it: this may be a password.
impl @host.Input for Notes with fn key(_, event) {
  println(if event.down || event.press { "key down" } else { "key up" })
}

///|
impl @host.Input for Notes with fn release_all(_) {
  println("release")
}

///|
/// This Mac and what viewers may do with it, after asking the user for what macOS
/// does not allow yet if `ask`. `None` if there is nothing to share. With a
/// pattern `may_control` answers in place of macOS.
pub fn open_desktop(
  pattern~ : Bool,
  ask~ : Bool,
  may_control~ : () -> Bool = () => true,
) -> (&@host.Desktop, @hosting.Permissions)? {
  // Those that are off are still to be written.
  let permissions = @hosting.Permissions(
    // A pattern is for trying things out, and comes without this Mac's files.
    file=!pattern,
    restart=false,
    block_input=false,
  )
  guard !pattern else {
    return Some((Mac(pattern~, allowed=may_control), permissions))
  }
  let record = @media.may_record() || (ask && @media.ask_to_record())
  let control = @input.may_control() || (ask && @input.ask_to_control())
  if !record {
    println(
      "macOS does not let this program record the screen, so there is nothing to share.",
    )
  }
  if !control {
    println(
      "macOS does not let this program use the mouse and keyboard, so viewers can only watch until it does.",
    )
  }
  if !record || !control {
    println(
      if ask {
        "Allow both in System Settings, Privacy & Security, under Screen Recording and Accessibility. After allowing Screen Recording, start this again."
      } else {
        "Start this with --ask to have macOS ask you about it."
      },
    )
  }
  guard record else { return None }
  Some((Mac(pattern~, allowed=@input.may_control), permissions))
}

///|
/// How viewers see this Mac.
pub async fn describe() -> @hosting.Machine {
  let name = output_of("/bin/hostname", ["-s"])
  @hosting.Machine(
    username=@env.get_env_var("USER").unwrap_or("user"),
    hostname=if name == "" { "Mac" } else { name },
    platform="Mac OS",
  )
}

///|
/// Without the space around it.
async fn output_of(program : String, args : Array[String]) -> String {
  @process.run(program, args, stdout=Collect).stdout_text().trim().to_owned()
}
