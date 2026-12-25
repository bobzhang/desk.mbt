///|
/// Everything beside the model.
struct Outside {
  link : Link
  player : Player
  speaker : Speaker
  input : Input
  /// Hands a message to the model.
  tell : (Msg) -> Unit
}

///|
/// The socket to the native side, which comes back by itself.
struct Link {
  mut socket : Socket?
  /// How long to wait before the next try, in milliseconds.
  mut pause : Int32
  text : (String) -> Unit
  binary : (Bytes) -> Unit
  opened : () -> Unit
  closed : () -> Unit
}

///|
const FIRST_PAUSE : Int32 = 500

///|
const LONGEST_PAUSE : Int32 = 5000

///|
fn Link::open(self : Link) -> Unit {
  self.socket = Some(
    open_socket(
      () => {
        self.pause = FIRST_PAUSE
        (self.opened)()
      },
      self.text,
      self.binary,
      () => {
        self.socket = None
        (self.closed)()
        after(self.pause, () => self.open())
        self.pause = (self.pause * 2).min(LONGEST_PAUSE)
      },
    ),
  )
}

///|
fn Link::send(self : Link, message : FromPage) -> Unit {
  if self.socket is Some(socket) {
    socket.send(message.encode())
  }
}

///|
/// Sets everything up. `tell` hands a message to the model.
fn start(tell : (Msg) -> Unit) -> Outside {
  // The link hands frames to the player, which sends over the link.
  let link_ref : Ref[Link?] = { val: None, }
  let send = (message : FromPage) => {
    if link_ref.val is Some(link) {
      link.send(message)
    }
  }
  let input = Input(send~)
  let player = Player(send~, resized=scale => input.rescale(scale))
  let speaker = Speaker()
  let decoders : Ref[(Array[String], Bool)] = { val: ([], false), }
  let link = {
    socket: None,
    pause: FIRST_PAUSE,
    text: text => {
      // A newer native side could say things we do not know.
      let message = ToPage::decode(text) catch { _ => return }
      tell(Received(message))
    },
    binary: bytes => {
      if bytes.length() > @link.KIND_AT && bytes[@link.KIND_AT] == @link.SOUND {
        speaker.receive(bytes)
      } else {
        player.receive(bytes)
      }
    },
    opened: () => {
      let (decoders, full_colour) = decoders.val
      tell(Linked(decoders~, full_colour~))
    },
    closed: () => tell(Unlinked),
  }
  link_ref.val = Some(link)
  let codecs : FixedArray[String] = [
    @logic.VP8,
    @logic.VP9,
    @logic.VP9_FULL_COLOUR,
    @logic.AV1,
    @logic.AV1_FULL_COLOUR,
  ]
  supported_codecs(codecs, supported => {
    decoders.val = @logic.offer(codec => supported.contains(codec))
    link.open()
  })
  { link, player, speaker, input, tell, }
}

///|
/// How long a question is there before "Accept" works, in milliseconds.
const READING_TIME : Int32 = 1000

///|
/// Does what the model asks for.
fn Outside::run(self : Outside, action : @logic.Action) -> Unit {
  match action {
    Send(message) => {
      self.link.send(message)
      if message is (Connect(_) | ConnectDirect(_) | Login(_) | Code(_)) {
        for id in ["password", "login-password", "code"] {
          empty_field(id)
        }
      }
      if message is Files(Login(_) | Code(_)) {
        empty_field("files-password")
        empty_field("files-code")
      }
      if message is Share(SetPassword(_)) {
        empty_field("fixed-password")
        empty_field("fixed-password-again")
      }
    }
    AskAgain(id) => {
      empty_field(id)
      focus(id)
    }
    Focus(id) => focus(id)
    Interrupt(id) => interrupt(id)
    Resume => resume()
    CountDown(viewer) =>
      after(READING_TIME, () => (self.tell)(Share(Seen(viewer))))
    Watch(display~) => {
      self.player.watch(display)
      self.speaker.start()
    }
    StopWatching => {
      self.player.stop()
      self.speaker.stop()
    }
    Pause => {
      self.player.pause()
      self.speaker.stop()
    }
    Hear(on) => self.speaker.enable(on)
    Control(on) => self.input.enable(on)
    Cursor(message) => self.input.change_cursor(message)
    Reveal(side, row) =>
      reveal(@logic.list_id(side), row * ROW_HEIGHT, ROW_HEIGHT)
  }
}

///|
/// Whether this needs what the next drawing brings.
fn is_late(action : @logic.Action) -> Bool {
  action is (AskAgain(_) | Focus(_) | Interrupt(_) | Resume | Reveal(_))
}

///|
fn main {
  let outside : Ref[Outside?] = { val: None, }
  fn perform(actions : Array[@logic.Action]) {
    let (later, soon) = (
      actions.filter(action => is_late(action)),
      actions.filter(action => !is_late(action)),
    )
    let run = (actions : Array[@logic.Action]) => {
      (_ : &@cmd.Scheduler) => {
        if outside.val is Some(outside) {
          actions.each(action => outside.run(action))
        }
      }
    }
    // The field to focus may only appear with the next drawing.
    @rabbita.batch([
      @cmd.custom_cmd(run(soon)),
      @cmd.custom_cmd(run(later), kind=@cmd.after_render),
    ])
  }

  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => {
        let begin = @cmd.custom_cmd(scheduler => {
          outside.val = Some(start(msg => scheduler.add(emit(msg))))
        })
        (Model(), begin)
      },
      update=(model, msg, _) => {
        let (model, actions) = model.update(msg)
        (model, perform(actions))
      },
    )
    model.view(model => view(model, emit))
  }).mount("app")
}
