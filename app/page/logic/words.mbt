///|
/// Shows a machine's ID in groups of three digits, as RustDesk does. Other
/// names stay as they are.
pub fn group_id(id : String) -> String {
  guard id.length() > 3 && id.iter().all(c => c.is_ascii_digit()) else {
    return id
  }
  let text = StringBuilder()
  for i, c in id {
    if i > 0 && (id.length() - i) % 3 == 0 {
      text.write_char(' ')
    }
    text.write_char(c)
  }
  text.to_string()
}

///|
/// "ada on studio, Windows", leaving out what is unknown.
pub fn describe_machine(
  hostname : String,
  username : String,
  platform : String,
) -> String {
  let name = if username != "" && hostname != "" {
    "\{username} on \{hostname}"
  } else {
    "\{username}\{hostname}"
  }
  [name, platform].filter(part => part != "").join(", ")
}

///|
pub fn has_ctrl_alt_del(platform : String) -> Bool {
  platform is ("Windows" | "Linux")
}

///|
pub fn has_lock(platform : String) -> Bool {
  platform is ("Windows" | "Linux" | "Mac OS")
}

///|
/// What happens next while the connection is lost.
pub fn next_try(attempt~ : Int32, seconds~ : Int32) -> String {
  match seconds {
    0 => "Attempt \{attempt} is under way…"
    1 => "Attempt \{attempt} starts in 1 second."
    _ => "Attempt \{attempt} starts in \{seconds} seconds."
  }
}
