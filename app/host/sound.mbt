///|
/// The most bytes in an Opus packet, as libopus advises. RustDesk's hold 10 or
/// 20 ms and stay far below.
const MAX_PACKET : Int32 = 4000

///|
/// Packets that wait for the page: 200 ms of them. More would only play late.
const MAX_SOUND : Int32 = 20

///|
let sound_head : Bytes = Bytes::makei(@link.SOUND_HEAD_LENGTH, i => {
  if i == @link.KIND_AT {
    @link.SOUND
  } else {
    b'\x00'
  }
})

///|
/// Hands one Opus packet to the page, or drops it.
fn Control::on_sound(
  self : Control,
  desktop : Desktop,
  event : @session.Event,
) -> Unit {
  match event {
    // It comes before the first packet and each time the sound is turned on.
    AudioFormat(sample_rate~, channels~) =>
      desktop.plays = sample_rate is (8000 | 12000 | 16000 | 24000 | 48000) &&
        channels is (1 | 2)
    Audio(packet) => {
      guard self.sound &&
        desktop.may_hear &&
        desktop.plays &&
        packet.length() > 0 &&
        packet.length() <= MAX_PACKET else {
        return
      }
      if self.page is Some(page) {
        page.put_sound(packet)
      }
    }
    _ => ()
  }
}

///|
/// Turned off, the machine sends no more, and what waits is not played.
fn Control::set_sound(self : Control, on : Bool) -> Unit {
  self.sound = on
  if !on && self.page is Some(page) {
    page.sound.clear()
  }
  if self.session is Some(session) {
    session.act(viewer => viewer.set_toggle(DisableAudio, !on))
  }
}

///|
/// Never waits. When the page falls behind, the oldest sound goes.
fn Page::put_sound(self : Page, packet : Bytes) -> Unit {
  guard self.ready && !self.closed else { return }
  if self.sound.is_empty() {
    // If there is no room, the writer is awake and looks for sound by itself.
    (self.outgoing.try_put(Sound) |> ignore) catch {
      _ => return
    }
  } else if self.sound.length() >= MAX_SOUND {
    self.sound.pop_front() |> ignore
  }
  self.sound.push_back(packet)
}

///|
/// Sends the sound that waits now, but no more, or a flood of it would hold up
/// everything else.
async fn Page::write_sound(self : Page, ws : @websocket.Conn) -> Unit {
  let packets = self.sound.to_array()
  self.sound.clear()
  for packet in packets {
    ws.start_message(Binary)
    ws.write(sound_head)
    ws.write(packet)
    ws.end_message()
  }
}
