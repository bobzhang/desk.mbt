///|
/// The machine copied something.
async fn Control::on_clipboard(
  self : Control,
  session : Session,
  all : Array[@proto.Clipboard],
) -> Unit {
  ignore((self, session, all))
}

///|
async fn Control::set_share_clipboard(self : Control, on : Bool) -> Unit {
  self.share_clipboard = on
}

///|
/// The picture has the keyboard: what was copied here may be wanted there.
async fn Control::on_focus(self : Control, session : Session) -> Unit {
  ignore((self, session))
}
