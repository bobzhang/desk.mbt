///|
/// How often to look for a new copy while the picture has the keyboard, in
/// milliseconds. RustDesk's interval.
const CLIPBOARD_PAUSE : Int32 = 333

///|
/// Our clipboard, and what a machine put there.
priv struct Shared {
  /// `None` where this system gives us none.
  clipboard : @clipboard.Clipboard?
  /// The count after the last copy from a machine, and the number of the session
  /// with it.
  mut received : (Int64, UInt64)?
}

///|
/// What the machine should send. More than that is not even asked for.
fn Control::clipboard_toggles(self : Control) -> Array[@session.Toggle] {
  if self.shared.clipboard is Some(_) && self.share_clipboard {
    []
  } else {
    [DisableClipboard]
  }
}

///|
/// Whether anything may go either way.
fn Control::shares_clipboard(self : Control, desktop : Desktop) -> Bool {
  self.share_clipboard && !self.view_only && desktop.may_share_clipboard
}

///|
/// The machine copied something.
fn Control::on_clipboard(
  self : Control,
  session : Session,
  all : Array[@proto.Clipboard],
) -> Unit {
  guard self.shared.clipboard is Some(clipboard) &&
    session.desktop is Some(desktop) &&
    self.shares_clipboard(desktop) else {
    return
  }
  let items = @clipboard.received(all)
  guard items.length() > 0 else { return }
  let count = (clipboard.put)(items)
  session.clipboard_count = Some(count)
  if self.last is Some((_, id)) {
    self.shared.received = Some((count, id))
  }
}

///|
fn Control::set_share_clipboard(self : Control, on : Bool) -> Unit {
  self.share_clipboard = on
  if self.shared.clipboard is Some(_) && self.session is Some(session) {
    session.act(viewer => viewer.set_toggle(DisableClipboard, !on))
  }
}

///|
/// The picture has the keyboard: what was copied here may be wanted there.
fn Control::on_focus(self : Control, session : Session) -> Unit {
  session.focused = true
  self.offer_clipboard(session)
}

///|
/// Sends what is on our clipboard if the machine does not have it yet. Only
/// while the picture has the keyboard: what the user copies for another program
/// is none of the machine's business.
///
/// It goes into the same queue as input. So calling this before passing on a key
/// makes sure that the key pastes the right thing.
fn Control::offer_clipboard(self : Control, session : Session) -> Unit {
  guard session.focused &&
    self.shared.clipboard is Some(clipboard) &&
    session.desktop is Some(desktop) &&
    self.shares_clipboard(desktop) &&
    desktop.may_control else {
    return
  }
  let count = (clipboard.count)()
  guard session.clipboard_count != Some(count) else { return }
  // It may be here from the machine itself, before the connection was lost.
  if self.shared.received is Some((received, from)) &&
    received == count &&
    self.last is Some((_, id)) &&
    from == id {
    session.clipboard_count = Some(count)
    return
  }
  // To begin with, a copy that came from another machine is as good as any.
  // After that it could be our own on its way back, if both ends use the same
  // clipboard.
  let relayed = session.clipboard_count is None
  // Else it changes right now, and the next look finds it.
  guard clipboard.read(relayed~) is Some(items) else { return }
  session.clipboard_count = Some(count)
  let { version, platform, .. } = desktop.peer
  if @clipboard.message(items, version~, platform~, pixels=clipboard.pixels)
    is Some(message) {
    session.act(viewer => viewer.send(message))
  }
}

///|
/// Notices what other programs copy while the picture has the keyboard.
async fn Control::watch_clipboard(self : Control, session : Session) -> Unit {
  guard self.shared.clipboard is Some(clipboard) else { return }
  let mut last = None
  for ;; {
    @async.sleep(CLIPBOARD_PAUSE)
    guard self.is_current(session) && session.focused else {
      last = None
      continue
    }
    let count = (clipboard.count)()
    // Not at once, since the program may still be adding to it.
    if last == Some(count) {
      self.offer_clipboard(session)
    }
    last = Some(count)
  }
}
