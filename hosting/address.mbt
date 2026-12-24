///|
/// An IP address, with IPv4 inside IPv6 read as IPv4.
priv enum Address {
  V4(UInt32)
  V6(UInt64, UInt64)
}

///|
/// Without a port, and with or without the zone of a link-local address.
fn parse_address(text : StringView) -> Address? {
  if parse_v4(text) is Some(address) {
    return Some(V4(address))
  }
  let text = match text.find("%") {
    Some(at) => text[:at]
    None => text
  }
  match parse_v6(text) {
    Some((0, low)) if low >> 32 == 0xFFFF => Some(V4(low.to_uint()))
    Some((high, low)) => Some(V6(high, low))
    None => None
  }
}

///|
fn parse_v4(text : StringView) -> UInt32? {
  let parts = text.split(".").to_array()
  guard parts.length() == 4 else { return None }
  let mut address = 0U
  for part in parts {
    guard part.length() <= 3 && parse_decimal(part) is Some(n) && n <= 255 else {
      return None
    }
    address = (address << 8) | n.reinterpret_as_uint()
  }
  Some(address)
}

///|
fn parse_v6(text : StringView) -> (UInt64, UInt64)? {
  // The longest is eight groups, the last two written as IPv4.
  guard text.length() <= 45 else { return None }
  let (front, back) = match text.find("::") {
    Some(at) => (text[:at], Some(text[at + 2:]))
    None => (text, None)
  }
  guard parse_groups(front, last=back is None) is Some(groups) else {
    return None
  }
  match back {
    None => if groups.length() != 8 { return None }
    Some(back) => {
      guard parse_groups(back, last=true) is Some(rest) &&
        groups.length() + rest.length() < 8 else {
        return None
      }
      for _ in 0..<(8 - groups.length() - rest.length()) {
        groups.push(0)
      }
      groups.append(rest)
    }
  }
  let mut high = 0UL
  let mut low = 0UL
  for i in 0..<4 {
    high = (high << 16) | groups[i]
    low = (low << 16) | groups[i + 4]
  }
  Some((high, low))
}

///|
/// Groups between colons. An IPv4 address may be the `last` of them all.
fn parse_groups(text : StringView, last~ : Bool) -> Array[UInt64]? {
  let groups = []
  if text.length() == 0 {
    return Some(groups)
  }
  let parts = text.split(":").to_array()
  for i, part in parts {
    if last && i == parts.length() - 1 && parse_v4(part) is Some(v4) {
      groups.push((v4 >> 16).to_uint64())
      groups.push((v4 & 0xFFFF).to_uint64())
      break
    }
    guard part.length() >= 1 && part.length() <= 4 else { return None }
    let mut group = 0UL
    for c in part {
      let digit = match c {
        '0'..<='9' => c.to_int() - '0'
        'a'..<='f' => c.to_int() - 'a' + 10
        'A'..<='F' => c.to_int() - 'A' + 10
        _ => return None
      }
      group = (group << 4) | digit.to_uint64()
    }
    groups.push(group)
  }
  Some(groups)
}

///|
/// Up to 5 digits, enough for a port.
fn parse_decimal(text : StringView) -> Int32? {
  guard text.length() >= 1 && text.length() <= 5 else { return None }
  let mut n = 0
  for c in text {
    guard c is ('0'..<='9') else { return None }
    n = n * 10 + (c.to_int() - '0')
  }
  Some(n)
}

///|
/// Whether a viewer that logs in to `text` was given an address and not an ID:
/// an IP address with or without a port, or a domain name with one.
fn is_direct_address(text : StringView) -> Bool {
  if parse_address(text) is Some(_) {
    return true
  }
  guard text.rev_find(":") is Some(at) &&
    parse_decimal(text[at + 1:]) is Some(_) else {
    return false
  }
  match text[:at] {
    ['[', .. inner, ']'] => parse_v6(inner) is Some(_)
    host => parse_v4(host) is Some(_) || is_domain(host)
  }
}

///|
fn is_domain(text : StringView) -> Bool {
  let labels = text.split(".").to_array()
  guard text.length() <= 253 && labels.length() >= 2 else { return false }
  for i, label in labels {
    guard label.length() >= 1 && label.length() <= 63 else { return false }
    let top = i == labels.length() - 1
    guard !top || label.length() >= 2 else { return false }
    let mut at = 0
    for c in label {
      let edge = at == 0 || at == label.length() - 1
      let good = match c {
        'a'..<='z' | 'A'..<='Z' => true
        '0'..<='9' => !top
        '-' => !edge
        _ => false
      }
      guard good else { return false }
      at += 1
    }
  }
  true
}

///|
/// What failed attempts are counted under: the address and, as IPv6 addresses
/// cost nothing, its networks with the attempts each may have.
fn attempt_keys(text : String) -> (String, Array[(String, Int32, Int32)]) {
  match parse_address(text) {
    Some(V4(address)) => ("4:\{address}", [])
    Some(V6(high, low)) =>
      (
        "6:\{high}:\{low}",
        [
          ("6:\{high}/64", 64, 60),
          ("6:\{high >> 8}/56", 56, 80),
          ("6:\{high >> 16}/48", 48, 100),
        ],
      )
    None => (text, [])
  }
}
