///|
/// Splits `host`, `host:port`, `[v6]:port` or a bare IPv6 address.
fn parse_address(
  text : StringView,
  default_port : UInt16,
) -> (String, UInt16) raise NetError {
  let text = text.trim()
  let (host, port) = if text is ['[', .. rest] {
    match rest.find("]") {
      Some(end) =>
        match rest[end + 1:] {
          "" => (rest[:end], None)
          [':', .. port] => (rest[:end], Some(port))
          _ => raise BadAddress(text.to_owned())
        }
      None => raise BadAddress(text.to_owned())
    }
  } else {
    match text.find(":") {
      // More than one colon is an IPv6 address without a port.
      Some(at) if text[at + 1:].find(":") is None =>
        (text[:at], Some(text[at + 1:]))
      _ => (text, None)
    }
  }
  guard host != "" else { raise BadAddress(text.to_owned()) }
  let port = match port {
    None => default_port
    Some(digits) => {
      let port = @string.parse_int(digits, radix=10) catch { _ => 0 }
      guard port is (1..<=65535) else { raise BadAddress(text.to_owned()) }
      port.to_uint16()
    }
  }
  (host.to_owned(), port)
}
