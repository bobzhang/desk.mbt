///|
/// What macOS has to allow before others can see and control this Mac.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum Permission {
  ScreenRecording
  Accessibility
}

///|
/// What the page wants done about sharing this Mac. Viewers are named by their
/// `Viewer::number`.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum ShareFromPage {
  /// Shares until `Stop`, through this server. With `direct` viewers can also
  /// connect to an address of this Mac, not encrypted; then both others may be
  /// empty, which means no server.
  Start(server~ : String, key~ : String, direct~ : Bool)
  /// Ends every session, too.
  Stop
  /// Replaces the one-time password.
  NewPassword
  /// Lets in a viewer that asks.
  Accept(viewer~ : Int32)
  /// Turns away a viewer that asks, or ends its session.
  Disconnect(viewer~ : Int32)
  /// Sets the fixed password. Only its hash is kept.
  SetPassword(password~ : String)
  RemovePassword
  /// Has macOS ask the user about this. Nothing else may do that.
  AskSystem(Permission)
  /// Looks again at what macOS allows.
  Check
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum ShareState {
  /// `error` says why it ended by itself or could not start, or is empty.
  Off(error~ : String)
  /// The server has not answered yet.
  Starting
  /// Viewers can connect.
  Online
  /// The server does not answer any more, or never did. It is tried again.
  Offline
  /// The server does not take this Mac. It is tried again, too.
  Refused(why~ : String)
}

///|
/// Someone who asks to be let in or is connected. Only the address is not the
/// viewer's own claim: it comes from the server, or from the connection itself.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Viewer {
  number : Int32
  name : String
  id : String
  address : String
  /// It copies files instead of watching.
  files : Bool
  /// It tried a password first, and that was wrong.
  wrong_password : Bool
}

///|
/// All there is to show about sharing. It comes whenever something in it changes.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Sharing {
  state : ShareState
  /// Those used last, or empty.
  server : String
  key : String
  /// This Mac's. Empty while off, as is `password`, and without a server.
  id : String
  /// Where viewers can connect without a server, not encrypted, or empty.
  address : String
  /// Good for one login.
  password : String
  /// Whether there is a fixed password, too.
  fixed_password : Bool
  /// What macOS does not allow.
  missing : Array[Permission]
  /// Whether viewers may use mouse and keyboard, decided when sharing began.
  control : Bool
  /// Both in the order of arrival.
  asking : Array[Viewer]
  connected : Array[Viewer]
}

///|
pub fn Sharing::Sharing() -> Sharing {
  {
    state: Off(error=""),
    server: "",
    key: "",
    id: "",
    address: "",
    password: "",
    fixed_password: false,
    missing: [],
    control: true,
    asking: [],
    connected: [],
  }
}
