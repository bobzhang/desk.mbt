///|
/// How viewers get in.
#derive(Debug, Eq)
pub(all) enum Approval {
  /// Only with a password.
  Password
  /// Only when someone at the machine accepts.
  Click
  /// Either.
  Both
}

///|
/// Who may log in to this machine: its passwords, second factor and count of
/// failed attempts. Make one and share it among all connections, or limits and
/// used codes would not hold between them.
///
/// Every `now` in this package that belongs to a login is Unix time in
/// milliseconds, because the codes of the second factor depend on it.
struct Access {
  id : String
  salt : String
  random : @handshake.Random
  mut approval : Approval
  /// SHA-256 of password and salt, as are all passwords here.
  mut permanent : Bytes?
  mut temporary : Bytes?
  /// Wrong passwords in a row while there is a temporary one.
  mut temporary_failures : Int32
  mut second_factor : Bytes?
  /// The step of the last code that was accepted.
  mut used_code : Int64
  passwords : Attempts
  codes : Attempts
  sessions : Map[SessionKey, Session]
  mut connections : Int32
}

///|
#derive(Eq, Hash)
priv struct SessionKey {
  viewer : String
  name : String
  session_id : UInt64
}

///|
/// Lets a viewer whose connection just dropped return without a new code, and
/// with the temporary password it used.
priv struct Session {
  mut seen : Int64
  mut password : Bytes?
  mut second_factor : Bool
  /// The connection that has it now.
  mut owner : Int32
}

///|
const SESSION_TIMEOUT : Int64 = 30_000

///|
/// RustDesk replaces a temporary password after this many wrong ones in a row.
const TEMPORARY_FAILURES : Int32 = 10

///|
/// Shorter secrets for the second factor are not safe: RFC 4226 asks for this.
const MIN_SECRET : Int32 = 16

///|
/// What to store in place of a password. RustDesk viewers send proof of exactly
/// this, so whoever reads it can log in: keep it where only the host can.
pub fn hash_password(password : String, salt~ : String) -> Bytes {
  @sha256.sum256(@utf8.encode(password + salt))
}

///|
/// What a fixed password still needs, or nothing: "a digit and a capital letter", by RustDesk's rules. Only letters from A to
/// Z count as such here.
pub fn password_lacks(password : String) -> String {
  let has = (kind : (Char) -> Bool) => password.iter().any(kind)
  let lacks = [
      (password.length() >= 8, "at least 8 characters"),
      (has(c => c.is_ascii_digit()), "a digit"),
      (has(c => c.is_ascii_uppercase()), "a capital letter"),
      (has(c => c.is_ascii_lowercase()), "a small letter"),
    ]
    .filter(rule => !rule.0)
    .map(rule => rule.1)
  match lacks {
    [] => ""
    [only] => only
    [.. first, last] => "\{first.to_owned().join(", ")} and \{last}"
  }
}

///|
/// `id` is this machine's, `salt` any random text that stays the same as long as
/// the permanent password does. `permanent` comes from `hash_password`.
pub fn Access::Access(
  id~ : String,
  salt~ : String,
  permanent? : Bytes,
  approval~ : Approval = Both,
  random~ : @handshake.Random = @handshake.system_random,
) -> Access raise HostError {
  check_hash(permanent)
  {
    id,
    salt,
    random,
    approval,
    permanent,
    temporary: None,
    temporary_failures: 0,
    second_factor: None,
    used_code: 0,
    passwords: Attempts(),
    codes: Attempts(),
    sessions: Map([]),
    connections: 0,
  }
}

///|
/// Changes nothing for viewers that are in.
pub fn Access::set_approval(self : Access, approval : Approval) -> Unit {
  self.approval = approval
}

///|
/// The result of `hash_password`, or `None` to have no permanent password.
pub fn Access::set_permanent_password(
  self : Access,
  hash : Bytes?,
) -> Unit raise HostError {
  check_hash(hash)
  self.permanent = hash
}

///|
/// A password to show at the machine, good for one login: see
/// `Event::TemporaryPasswordSpent`. It is kept only as a hash. Empty for none.
pub fn Access::set_temporary_password(self : Access, password : String) -> Unit {
  self.temporary = if password == "" {
    None
  } else {
    Some(hash_password(password, salt=self.salt))
  }
  self.temporary_failures = 0
}

///|
/// Whether a temporary password is set that nobody has used up.
pub fn Access::has_temporary_password(self : Access) -> Bool {
  self.temporary is Some(_)
}

///|
/// The secret shared with an authenticator app, of 16 bytes or more, or `None`
/// to ask for no codes. Whoever is accepted at the machine needs none either.
pub fn Access::set_second_factor(
  self : Access,
  secret : Bytes?,
) -> Unit raise HostError {
  if secret is Some(secret) && secret.length() < MIN_SECRET {
    raise BadOption("second factor of \{secret.length()} bytes")
  }
  self.second_factor = secret
}

///|
fn check_hash(hash : Bytes?) -> Unit raise HostError {
  if hash is Some(hash) && hash.length() != 32 {
    raise BadOption("password hash of \{hash.length()} bytes")
  }
}

///|
/// Letters and digits that do not look alike, as RustDesk's challenges have. This
/// one is longer: 80 bits instead of 30.
fn Access::challenge(self : Access) -> String raise @handshake.HandshakeError {
  let letters = "23456789abcdefghijkmnpqrstuvwxyz"
  let text = StringBuilder()
  for byte in (self.random)(16) {
    text.write_char(letters[byte.to_int() & 31].to_int().unsafe_to_char())
  }
  text.to_string()
}

///|
fn Access::connect(self : Access) -> Int32 {
  self.connections += 1
  self.connections
}

///|
fn Access::has_password(self : Access) -> Bool {
  self.temporary is Some(_) || self.permanent is Some(_)
}

///|
priv enum Proof {
  Wrong
  Right
  /// Remember it for this session: the machine will soon have another.
  Temporary(Bytes)
}

///|
/// Compares with every password there is, so that time tells nothing about which
/// was close.
fn Access::check_password(
  self : Access,
  sent : BytesView,
  challenge : String,
  session : Session?,
) -> Proof {
  let mut proof = Wrong
  let matches = (hash : Bytes?) => {
    guard hash is Some(hash) else { return false }
    let sha = @sha256.Sha256()
    sha.update(hash)
    sha.update(@utf8.encode(challenge))
    @subtle.constant_time_compare(sha.finish(), sent) == 1
  }
  if matches(self.permanent) {
    proof = Right
  }
  if matches(session.bind(session => session.password)) {
    proof = Right
  }
  if matches(self.temporary) && self.temporary is Some(hash) {
    proof = Temporary(hash)
  }
  proof
}

///|
/// Returns whether the temporary password is spent with this.
fn Access::wrong_password(self : Access) -> Bool {
  guard self.temporary is Some(_) else { return false }
  self.temporary_failures += 1
  self.temporary_failures >= TEMPORARY_FAILURES && self.spend_temporary()
}

///|
fn Access::spend_temporary(self : Access) -> Bool {
  let had = self.temporary is Some(_)
  self.temporary = None
  self.temporary_failures = 0
  had
}

///|
fn Access::session(self : Access, key : SessionKey, now : Int64) -> Session? {
  self.sessions.retain((_, session) => now - session.seen < SESSION_TIMEOUT)
  // Old viewers may send no number, and then others could guess the key.
  if key.session_id == 0 {
    None
  } else {
    self.sessions.get(key)
  }
}

///|
fn Access::open_session(
  self : Access,
  key : SessionKey,
  owner : Int32,
  now : Int64,
) -> Session {
  match self.session(key, now) {
    Some(session) => {
      session.owner = owner
      session.seen = now
      session
    }
    None => {
      let session = { seen: now, password: None, second_factor: false, owner, }
      if key.session_id != 0 {
        self.sessions[key] = session
      }
      session
    }
  }
}
