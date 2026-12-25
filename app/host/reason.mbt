///|
/// Why a connection or a session failed, in words for the user.
fn reason(error : Error) -> String {
  match error {
    @net.NetError::BadAddress(address) =>
      "“\{address}” is not a valid address."
    @net.NetError::BadServerKey =>
      "The server key is not valid. Copy it from the server again."
    @net.NetError::IdNotFound =>
      "The server does not know this ID. Compare it with the ID that RustDesk shows on the other machine, and check that RustDesk there uses this server."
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
    // The system's own words, which do not say what to do.
    @net.NetError::Failed(Peer, why) if why.contains("Connection refused") =>
      "The other machine is there but takes no connections by address. RustDesk needs “direct IP access” for that, in its settings under Security. Or connect by ID."
    @net.NetError::Failed(stage, why) if why.contains("No route to host") =>
      "This Mac cannot reach \{stage_name(stage, start=false)}. Check that it is on and in the same network. \{LOCAL_NETWORK}"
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
/// macOS answers "No route to host" when it keeps a program out of the local
/// network. It asks for the app that started the program, not for the program.
const LOCAL_NETWORK : String = "macOS may be blocking it: in System Settings, Privacy & Security, Local Network, turn on desk, or the app that you started desk from."

///|
/// Why a connection goes through the relay, in words for the user.
fn why_relayed(detour : @net.Detour) -> String {
  match detour {
    PeerWent =>
      "The other machine or the server asked for the relay, so no direct way was offered."
    PeerRouter => "The other machine's router does not let anyone in directly."
    OtherNetwork =>
      "The other machine is in a different part of the network, which this Mac cannot reach."
    NoWay => "The server gave no address that this Mac could go to directly."
    NotReachedNearby(Failed(_, why)) if why.contains("No route to host") =>
      "The other machine is in the same network, but this Mac could not reach it. \{LOCAL_NETWORK}"
    NotReachedNearby(Failed(_, why)) if why.contains("Connection refused") =>
      "The other machine is in the same network but took no connection there."
    NotReachedNearby(Timeout(_)) =>
      "The other machine is in the same network but did not answer there. A firewall on it may be in the way."
    NotReachedNearby(error) =>
      "The other machine is in the same network but was not reached there. \{reason(error)}"
    NotLetThrough =>
      "The routers in between did not let the two machines through to each other."
    NotPeer(_) =>
      "Something else answered at the other machine's address, so it was not used."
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
