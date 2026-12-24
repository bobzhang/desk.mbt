///|
/// Hands one Opus packet to the page.
async fn Control::on_sound(self : Control, event : @session.Event) -> Unit {
  ignore((self, event))
}

///|
async fn Control::set_sound(self : Control, on : Bool) -> Unit {
  self.sound = on
}
