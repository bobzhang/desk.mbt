///|
/// Seconds each code is for.
const TOTP_STEP : Int64 = 30

///|
/// The code an authenticator app shows during step `counter` of 30 seconds since
/// 1970: RFC 6238 with SHA-1, as RustDesk uses it. From 1 to 9 digits.
fn totp(secret : BytesView, counter : Int64, digits~ : Int32 = 6) -> String {
  let message = Bytes::makei(8, i => (counter >> (56 - 8 * i)).to_byte())
  let mac = @hmac.sum(Sha1, key=secret, message)
  let at = (mac[19] & 0xF).to_int()
  let mut number = 0
  for i in 0..<4 {
    number = (number << 8) | mac[at + i].to_int()
  }
  number = number & 0x7FFF_FFFF
  let mut limit = 1
  for _ in 0..<digits {
    limit = limit * 10
  }
  (number % limit).to_string().pad_start(digits, '0')
}

///|
/// The step a code belongs to: this one, or one before or after for clocks that
/// are a little off. Steps up to `used` are over, so that nobody can use a code
/// again who saw it typed. Takes equally long for every wrong code.
fn check_totp(
  secret : BytesView,
  code : String,
  used~ : Int64,
  now~ : Int64,
) -> Int64? {
  let current = now / 1000 / TOTP_STEP
  let code = @utf8.encode(code)
  let mut found : Int64? = None
  for counter in [current - 1, current, current + 1] {
    let right = @utf8.encode(totp(secret, counter))
    if @subtle.constant_time_compare(right, code) == 1 &&
      counter > used &&
      found is None {
      found = Some(counter)
    }
  }
  found
}
