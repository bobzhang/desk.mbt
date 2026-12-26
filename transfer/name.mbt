///|
/// Raised when the caller asks for something that cannot be done.
#derive(Eq, Debug)
pub(all) suberror TransferError {
  /// Peers before 1.1.10 would replace files without asking.
  PeerTooOld
  BadName(String)
  BadPath(String)
  /// There is no such transfer, or it has no open question about this file.
  NotAsked
}

///|
/// Whose rules for file names apply.
#derive(Eq, Debug)
pub(all) enum System {
  Unix
  Windows
}

///|
/// Reads `PeerInfo.platform` or `LoginRequest.my_platform`.
pub fn System::parse(platform : String) -> System {
  if platform == "Windows" {
    Windows
  } else {
    Unix
  }
}

///|
/// Deeper folders are refused.
const MAX_DEPTH : Int32 = 256

///|
fn bad_name(name : StringView, why : String) -> TransferError {
  BadName("\{name.to_owned().escape()}: \{why}")
}

///|
/// Checks one component of a path. `windows` adds the rules of Windows, where
/// some characters and names reach something other than a file of that name.
fn check_part(part : StringView, windows : Bool) -> Unit raise TransferError {
  check_plain(part, windows)
  if is_partial_name(part) {
    raise bad_name(part, "is reserved for unfinished files")
  }
}

///|
/// Checks one component of the path of something that is there already.
fn check_existing(
  part : StringView,
  windows : Bool,
) -> Unit raise TransferError {
  if windows {
    check_plain(part, true)
  } else if part is ("" | "." | "..") || part.contains_any(chars="/\u{0}") {
    raise bad_name(part, "not a file name")
  }
}

///|
fn check_plain(part : StringView, windows : Bool) -> Unit raise TransferError {
  if part is ("" | "." | "..") {
    raise bad_name(part, "not a file name")
  }
  for c in part {
    match c {
      '\u{0}' => raise bad_name(part, "contains a null character")
      '/' | '\\' => raise bad_name(part, "contains a separator")
      ':' | '<' | '>' | '"' | '|' | '?' | '*' if windows =>
        raise bad_name(part, "contains a character Windows does not allow")
      _ if windows && c < ' ' =>
        raise bad_name(part, "contains a control character")
      _ => ()
    }
  }
  if windows {
    if part.has_suffix(".") || part.has_suffix(" ") {
      raise bad_name(part, "ends with a dot or a space")
    }
    if is_reserved(part) {
      raise bad_name(part, "is the name of a device")
    }
  }
}

///|
/// Windows opens the device for these names, with any extension.
fn is_reserved(part : StringView) -> Bool {
  let stem = part.before(".").unwrap_or(part).trim_end(chars=" ").to_upper()
  match stem {
    "CON" | "PRN" | "AUX" | "NUL" | "CONIN$" | "CONOUT$" => true
    [.. "COM", '1'..<='9' | '¹' | '²' | '³']
    | [.. "LPT", '1'..<='9' | '¹' | '²' | '³'] => true
    _ => false
  }
}

///|
/// Splits a relative name from the peer into components that are safe to append
/// to a folder. If either side runs Windows, its rules apply.
pub fn split_name(
  name : String,
  peer~ : System,
  here~ : System,
) -> Array[String] raise TransferError {
  let windows = peer is Windows || here is Windows
  if name is ['/' | '\\', ..] {
    raise bad_name(name, "absolute")
  }
  let name = if peer is Windows {
    name.replace_all(old="\\", new="/")
  } else {
    name
  }
  let parts = []
  for part in name.split("/") {
    check_part(part, windows)
    parts.push(part.to_owned())
    if parts.length() > MAX_DEPTH {
      raise bad_name(name[:name.length().min(100)], "too many folders")
    }
  }
  parts
}

///|
/// The last component of a path on `peer`, checked for use here.
pub fn last_name(
  path : String,
  peer~ : System,
  here~ : System,
) -> String raise TransferError {
  let path = unify(path, peer).trim_end(chars="/")
  let name = path.rev_after("/").unwrap_or(path)
  check_part(name, peer is Windows || here is Windows)
  name.to_owned()
}

///|
/// Appends a name to a path on `system`.
pub fn join_path(path : String, name : String, system~ : System) -> String {
  if name == "" {
    return path
  }
  match system {
    Unix =>
      if path == "" || path.has_suffix("/") {
        path + name
      } else {
        "\{path}/\{name}"
      }
    Windows => {
      let name = name.replace_all(old="/", new="\\")
      if path == "" || path.has_suffix("\\") || path.has_suffix("/") {
        path + name
      } else {
        "\{path}\\\{name}"
      }
    }
  }
}

///|
/// The folder that `path` is in, or `None` at the top. RustDesk calls the list of
/// drives on Windows "/".
pub fn parent_path(path : String, system~ : System) -> String? {
  let unified = unify(path, system).trim_end(chars="/")
  if unified == "" {
    return None
  }
  let above = match unified.rev_find("/") {
    // As long as the original, whose separators it keeps.
    Some(at) => path[:at].to_owned()
    None => ""
  }
  match system {
    Unix => Some(if above == "" { "/" } else { above })
    Windows =>
      match above {
        "" | "\\" | "/" => Some("/")
        [_, ':'] => Some("\{above}\\")
        above => Some(above)
      }
  }
}

///|
fn unify(path : String, system : System) -> String {
  if system is Windows {
    path.replace_all(old="\\", new="/")
  } else {
    path
  }
}

///|
/// Splits an absolute path on this side into its root and components.
fn split_absolute(
  path : String,
  system : System,
) -> (String, Array[String]) raise TransferError {
  let unified = unify(path, system)
  let (root, rest) = match (system, unified) {
    (Unix, ['/', .. rest]) => ("/", rest)
    (Windows, ['a'..<='z' | 'A'..<='Z', ':', '/', .. rest]) =>
      (unified[:3].to_owned(), rest)
    (Windows, ['a'..<='z' | 'A'..<='Z', ':']) => (unified + "/", "")
    _ => raise BadPath("\{path.escape()}: not an absolute path")
  }
  let parts = []
  for part in rest.split("/") {
    if part == "" {
      continue
    }
    if part is ("." | "..") || part.contains_char('\u{0}') {
      raise BadPath("\{path.escape()}: not a plain path")
    }
    parts.push(part.to_owned())
  }
  if parts.length() > MAX_DEPTH {
    raise BadPath("too many folders")
  }
  (root, parts)
}

///|
const PARTIAL_SUFFIX : String = ".part"

///|
const PARTIAL_TAG : Int32 = 16

///|
/// The name under which a file is kept until it is complete. It depends on the
/// size and time of the source, so a changed source never continues an old
/// file, and it is not longer than most systems allow.
pub fn partial_name(
  name : String,
  size~ : UInt64,
  modified~ : UInt64,
) -> String {
  let hash = @sha256.sum256(@utf8.encode("\{size} \{modified} \{name}"))
  let tag = @hex.encode(hash[:PARTIAL_TAG / 2])
  let short = StringBuilder()
  let mut bytes = 0
  for c in name {
    bytes += match c {
      '\u{0}'..<='\u{7f}' => 1
      '\u{80}'..<='\u{7ff}' => 2
      '\u{800}'..<='\u{ffff}' => 3
      _ => 4
    }
    if bytes > 200 {
      break
    }
    short.write_char(c)
  }
  "\{short}.\{tag}\{PARTIAL_SUFFIX}"
}

///|
/// Compares without case, because the disk may.
fn is_partial_name(name : StringView) -> Bool {
  guard name.to_lower().strip_suffix(PARTIAL_SUFFIX) is Some(rest) &&
    rest.rev_after(".") is Some(tag) &&
    tag.length() == PARTIAL_TAG else {
    return false
  }
  tag.iter().all(c => c is ('0'..<='9' | 'a'..<='f'))
}
