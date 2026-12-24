///|
/// What logs in to a machine again without the password: a hash of it with the
/// machine's salt. It is as good as the password there, so keep it in memory
/// only. It cannot be printed or taken apart.
///
/// It answers no other salt. That does not prove who asks, though: whoever
/// connects to the machine learns its salt, and the answer allows guessing the
/// password. So give it only to a connection whose other end proved to be the
/// same machine.
struct Credential {
  salt : String
  salted : Bytes
}

///|
/// What got this session in, for another one with the same machine. `None`
/// before the login, unless it came with the `Config` and was not refused, and
/// after a login that someone at the host accepted.
pub fn Viewer::credential(self : Viewer) -> Credential? {
  self.credential
}
