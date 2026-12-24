///|
/// The peer's operating system, which decides the key codes it expects.
#derive(Eq, Debug)
pub(all) enum Platform {
  Windows
  Linux
  MacOS
  Android
}

///|
/// Reads `PeerInfo.platform`. Like RustDesk, treats unknown systems as Linux.
pub fn Platform::parse(name : String) -> Platform {
  match name {
    "Windows" => Windows
    "Mac OS" => MacOS
    "Android" => Android
    _ => Linux
  }
}

///|
/// How key presses reach the peer.
#derive(Eq, Debug)
pub(all) enum Mode {
  /// The physical key, so the peer's keyboard layout decides the character.
  Map
  /// The character typed here, whatever layout the peer uses.
  Translate
  /// Named keys and characters, for peers before 1.2.0 and for Android.
  Legacy
}

///|
/// RustDesk's version number: "1.2.3" is 1002030, and "1.2.3-4" is 1002034.
pub fn version_number(version : String) -> Int64 {
  fn number(part : StringView) -> Int64 {
    @string.parse_int64(part) catch {
      _ => 0
    }
  }

  let parts = version.split("-").to_array()
  let mut n = 0L
  let mut last = 0L
  for part in parts[0].split(".") {
    last = number(part)
    n = n * 1000 + last
  }
  n += last * 9
  if parts.length() > 1 {
    n += number(parts[1])
  }
  n
}

///|
pub fn Mode::is_supported(
  self : Mode,
  version : String,
  platform : Platform,
) -> Bool {
  match self {
    Legacy => true
    // RustDesk also offers Translate to Android, but its fallback needs Android
    // key codes, which this package does not have.
    Map | Translate =>
      platform != Android && version_number(version) >= version_number("1.2.0")
  }
}

///|
/// The mode RustDesk starts with when the user has not chosen one.
pub fn Mode::for_peer(version : String, platform : Platform) -> Mode {
  if Mode::Map.is_supported(version, platform) {
    Map
  } else {
    Legacy
  }
}
