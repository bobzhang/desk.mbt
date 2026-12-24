///|
/// Why a connection or a session failed, in words for the user.
fn reason(error : Error) -> String {
  match error {
    @net.NetError::BadAddress(address) =>
      "“\{address}” is not a valid address."
    @net.NetError::BadServerKey =>
      "The server key is not valid. Copy it from the server again."
    @net.NetError::IdNotFound => "The server does not know this ID."
    @net.NetError::Offline => "The other machine is offline."
    @net.NetError::KeyMismatch =>
      "The server uses a different key than the one entered."
    @net.NetError::LicenceOveruse =>
      "The server has reached the limit of its licence."
    @net.NetError::Refused(why) => "The connection was refused: \{why}"
    @net.NetError::Timeout(stage) =>
      "\{stage_name(stage)} did not answer in time."
    @net.NetError::Closed(stage) =>
      "\{stage_name(stage)} closed the connection."
    @net.NetError::Failed(stage, why) =>
      "The connection to \{stage_name(stage, start=false)} failed: \{why}"
    @net.NetError::NotEncrypted =>
      "The other machine cannot be reached over an encrypted connection."
    @net.NetError::Unverified(_) =>
      "The other side could not prove who it is, so the connection was stopped. Check the server key."
    @net.NetError::OtherIdentity =>
      "Another machine answered under this ID, so the connection was stopped. Connect again if that is expected."
    @net.NetError::Protocol(stage, why) =>
      "\{stage_name(stage)} sent something unexpected: \{why}."
    @session.SessionError::Malformed | @session.SessionError::Unexpected =>
      "The other machine sent something that makes no sense."
    error => "Something went wrong: \{error}"
  }
}

///|
fn stage_name(stage : @net.Stage, start~ : Bool = true) -> String {
  let the = if start { "The" } else { "the" }
  match stage {
    Rendezvous => "\{the} server"
    Relay => "\{the} relay"
    Peer => "\{the} other machine"
  }
}

///|
/// RustDesk hosts send short English texts, some of which only make sense to its
/// own viewer.
fn login_reason(text : String) -> String {
  match text {
    "Offline" => "The machine that answered has a different ID."
    "" => "The other machine refused the login."
    text => text
  }
}

///|
fn close_reason(text : String) -> String {
  if text == "" {
    "The other machine ended the session."
  } else {
    "The other machine ended the session: \{text}"
  }
}

///|
/// The connection ended without a word while we waited for a password, a code or
/// somebody's consent. RustDesk does that after three minutes.
const NO_LOGIN : String = "The other machine closed the connection before anyone logged in. It waits only a few minutes for that. Connect again."
