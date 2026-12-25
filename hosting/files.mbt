///|
/// A viewer can log in to copy files instead of watching. It has a connection of
/// its own for that, often beside one that watches, with the same session number.
/// Such a session has no displays, no input and no streams, and does not count
/// for the quality. It ends when the permission for files is taken away.
#derive(Debug, Eq)
pub(all) struct FileLogin {
  /// The folder to show first, in the viewer's words. It may be empty or not
  /// exist.
  folder : String
  /// Show hidden files in it.
  hidden : Bool
}

///|
const NO_FILES : String = "No permission of file transfer"

///|
/// The first version from which viewers continue an interrupted download. What
/// `Machine` avoids by naming an older one, viewers do not offer in a session for
/// files.
const RESUMES_FROM : String = "1.4.2"

///|
/// What this viewer logged in for, or asks to, if that is files. Without it
/// this is an ordinary session, in which nothing about files is accepted.
pub fn Host::file_login(self : Host) -> FileLogin? {
  self.files
}

///|
/// The viewer's messages about files since the last call, unchecked. Take them
/// after each `receive`: only the caller knows when there are too many to go on
/// receiving.
pub fn Host::take_files(self : Host) -> Array[@proto.Message] {
  let messages = self.file_messages
  self.file_messages = []
  messages
}

///|
/// A message about files. It is dropped if the viewer did not log in for them,
/// and once the session is over.
pub fn Host::send_file(
  self : Host,
  message : @proto.Message,
  now~ : Int64,
) -> Unit {
  guard self.state is LoggedIn &&
    self.files is Some(_) &&
    message.union is (FileAction(_) | FileResponse(_)) else {
    return
  }
  // A long download is not idle, though the viewer says nothing.
  self.active_at = now
  self.queue(message.union)
}

///|
/// The session of this login. One for files leaves it to the connection that
/// watches, if there is one: when the files are done, that one must still be able
/// to come back without a new password.
fn Host::open_session(self : Host, now : Int64) -> Session {
  let owner = match self.access.session(self.key, now) {
    Some(known) if self.files is Some(_) => known.owner
    _ => self.id
  }
  self.access.open_session(self.key, owner, now)
}
