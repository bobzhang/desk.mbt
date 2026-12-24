///|
/// How many messages wait for the page before the session stops reading from the
/// other machine. That machine then notices the delay and sends less.
const MAX_WAITING : Int32 = 16

///|
/// The longest message accepted from the page.
const MAX_FROM_PAGE : Int32 = 1 << 16

///|
priv enum Outgoing {
  Text(String)
  Video(@link.VideoHead, Bytes)
  /// Some sound waits in `Page::sound`.
  Sound
}

///|
/// One open socket to the page.
priv struct Page {
  outgoing : @async.Queue[Outgoing]
  /// Opus packets. They overtake the rest, and nobody waits for room.
  sound : @deque.Deque[Bytes]
  closing : @async.Cond
  mut closed : Bool
  /// The page has said what it can decode and wants to hear from us.
  mut ready : Bool
  /// The cursors this page has.
  cursors : Map[UInt64, Unit]
}

///|
fn Page::Page() -> Page {
  {
    outgoing: @async.Queue(kind=Blocking(MAX_WAITING)),
    sound: Deque([]),
    closing: @async.Cond(),
    closed: false,
    ready: false,
    cursors: Map([]),
  }
}

///|
/// Ends the socket's tasks and wakes whoever waits to send.
fn Page::close(self : Page) -> Unit {
  guard !self.closed else { return }
  self.closed = true
  self.outgoing.close(clear=true)
  self.closing.broadcast()
}

///|
/// Waits while the page is slow. Does nothing if the page is gone.
async fn Page::put(self : Page, message : Outgoing) -> Unit {
  guard self.ready && !self.closed else { return }
  self.outgoing.put(message) catch {
    error if @async.is_being_cancelled() => raise error
    _ => ()
  }
}

///|
async fn Page::send(self : Page, message : @link.ToPage) -> Unit {
  self.put(Text(message.encode()))
}

///|
/// Serves the socket until either side closes it or `close` is called.
async fn Page::serve(
  self : Page,
  ws : @websocket.Conn,
  receive : async (@link.FromPage) -> Unit,
) -> Unit {
  defer self.close()
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      if !self.closed {
        self.closing.wait()
      }
      group.return_immediately()
    })
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        let message = self.outgoing.get()
        self.write_sound(ws)
        match message {
          Text(text) => ws.send_text(text)
          Video(head, data) => {
            ws.start_message(Binary)
            ws.write(head.write())
            ws.write(data)
            ws.end_message()
          }
          Sound => ()
        }
      }
    })
    for ;; {
      let message = ws.recv()
      guard read_limited(message) is Some(text) else {
        fail("a message from the page is too long")
      }
      let message = @link.FromPage::decode(text) catch {
        // From another version of the page, perhaps. The rest may still work.
        _ => continue
      }
      receive(message)
    }
  })
}

///|
async fn read_limited(message : @websocket.Message) -> String? {
  let all = @buffer.Buffer()
  while message.read() is Some(part) {
    if all.length() + part.length() > MAX_FROM_PAGE {
      return None
    }
    all.write_bytesview(part)
  }
  Some(@utf8.decode_lossy(all.to_bytes()))
}
