///|
/// Counts failed logins and says when to refuse more, for all connections
/// together. One address may fail 7 times within a minute and 31 times in all,
/// as in RustDesk. All addresses together may fail 50 times. After that every
/// further failure makes everyone wait, 15 seconds at first and then doubling up
/// to 30 minutes, except where a login has succeeded before: guessing from many
/// addresses must not lock the owner out.
priv struct Attempts {
  /// Oldest first.
  failures : Map[String, Failures]
  proven : Map[String, Unit]
  mut overall : Int32
  mut last : Int64
  mut blocked_until : Int64
}

///|
priv struct Failures {
  mut minute : Int64
  mut in_minute : Int32
  mut total : Int32
  mut last : Int64
}

///|
const PER_MINUTE : Int32 = 6

///|
const PER_ADDRESS : Int32 = 30

///|
const OVERALL : Int32 = 50

///|
/// How long a failure counts for its address.
const FORGET_ADDRESS : Int64 = 24L * 60 * 60 * 1000

///|
/// How long without any failure until the overall count starts anew.
const FORGET_OVERALL : Int64 = 120L * 60 * 1000

///|
/// Seconds.
const MAX_WAIT : Int64 = 30 * 60

///|
/// Bounds memory. Whoever has more addresses meets the overall limit.
const MAX_ADDRESSES : Int32 = 10_000

///|
fn Attempts::Attempts() -> Attempts {
  { failures: Map([]), proven: Map([]), overall: 0, last: 0, blocked_until: 0, }
}

///|
/// Why not to look at an attempt from this address now, in RustDesk's words.
fn Attempts::refusal(self : Attempts, address : String, now : Int64) -> String? {
  let (own, networks) = attempt_keys(address)
  for network in networks {
    let (key, bits, limit) = network
    if self.get(key, now) is Some(failures) && failures.total > limit {
      return Some("Too many wrong attempts for IPv6 prefix /\{bits}")
    }
  }
  if self.get(own, now) is Some(failures) {
    if failures.total > PER_ADDRESS {
      return Some("Too many wrong attempts")
    }
    if failures.minute == now / 60_000 && failures.in_minute > PER_MINUTE {
      return Some("Please try 1 minute later")
    }
  }
  let left = self.blocked_until - now
  // More is left only if the clock was set back.
  if left > 0 &&
    left <= MAX_WAIT * 1000 &&
    !self.proven.contains(proven_key(address)) {
    let seconds = (left + 999) / 1000
    let unit = if seconds == 1 { "second" } else { "seconds" }
    return Some("Please try again in \{seconds} \{unit}.")
  }
  None
}

///|
fn Attempts::get(self : Attempts, key : String, now : Int64) -> Failures? {
  match self.failures.get(key) {
    Some(failures) if now - failures.last < FORGET_ADDRESS => Some(failures)
    _ => None
  }
}

///|
fn Attempts::failed(self : Attempts, address : String, now : Int64) -> Unit {
  let (own, networks) = attempt_keys(address)
  let keys = [own, ..networks.map(network => network.0)]
  let minute = now / 60_000
  for key in keys {
    let failures = self
      .get(key, now)
      .unwrap_or({ minute, in_minute: 0, total: 0, last: now, })
    if failures.minute != minute {
      failures.minute = minute
      failures.in_minute = 0
    }
    failures.in_minute += 1
    failures.total += 1
    failures.last = now
    // Moves it to the end.
    self.failures.remove(key)
    self.failures[key] = failures
  }
  while self.failures.length() > MAX_ADDRESSES {
    guard self.failures.keys().next() is Some(oldest) else { break }
    self.failures.remove(oldest)
  }
  if now - self.last >= FORGET_OVERALL {
    self.overall = 0
  }
  self.last = now
  self.overall += 1
  if self.overall > OVERALL {
    let doublings = (self.overall - OVERALL - 1).min(7)
    let seconds = (15L << doublings).min(MAX_WAIT)
    self.blocked_until = now + seconds * 1000
  }
}

///|
fn Attempts::succeeded(self : Attempts, address : String) -> Unit {
  let (own, networks) = attempt_keys(address)
  self.failures.remove(own)
  for network in networks {
    self.failures.remove(network.0)
  }
}

///|
/// The address got all the way in.
fn Attempts::prove(self : Attempts, address : String) -> Unit {
  if self.proven.length() < MAX_ADDRESSES {
    self.proven[proven_key(address)] = ()
  }
}

///|
/// Computers change the last half of their IPv6 address every day.
fn proven_key(address : String) -> String {
  let (own, networks) = attempt_keys(address)
  match networks {
    [network, ..] => network.0
    [] => own
  }
}
