///|
/// Appendix B of RFC 6238, for SHA-1.
test "codes of RFC 6238" {
  let secret = b"12345678901234567890"
  for
    one in [
      (59L, "94287082"),
      (1111111109, "07081804"),
      (1111111111, "14050471"),
      (1234567890, "89005924"),
      (2000000000, "69279037"),
      (20000000000, "65353130"),
    ] {
    assert_eq(totp(secret, one.0 / 30, digits=8), one.1)
    // Six digits are the last six of these.
    assert_eq(totp(secret, one.0 / 30), one.1[2:].to_owned())
  }
}

///|
test "a code counts one step early or late, and once" {
  let secret = b"12345678901234567890"
  let code = totp(secret, 100)
  let at = (step : Int64) => step * 30_000 + 12_345
  let check = (step : Int64, used : Int64) => {
    check_totp(secret, code, used~, now=at(step))
  }
  assert_eq(check(98, 0), None)
  assert_eq(check(99, 0), Some(100))
  assert_eq(check(100, 0), Some(100))
  assert_eq(check(101, 0), Some(100))
  assert_eq(check(102, 0), None)
  assert_eq(check(100, 99), Some(100))
  assert_eq(check(100, 100), None)
  assert_eq(check(100, 101), None)
  for wrong in ["", "0", code + " ", code[1:].to_owned(), "é\{code[2:]}"] {
    assert_eq(check_totp(secret, wrong, used=0, now=at(100)), None)
  }
}

///|
const MINUTE : Int64 = 60_000

///|
test "one address may fail 7 times a minute and 31 times in all" {
  let attempts = Attempts()
  let mut now = MINUTE * 100
  for i in 0..<31 {
    if i > 0 && i % 7 == 0 {
      assert_eq(
        attempts.refusal("10.0.0.1", now),
        Some("Please try 1 minute later"),
      )
      now += MINUTE
    }
    assert_eq(attempts.refusal("10.0.0.1", now), None)
    attempts.failed("10.0.0.1", now)
  }
  let much_later = now + MINUTE * 60
  assert_eq(
    attempts.refusal("10.0.0.1", much_later),
    Some("Too many wrong attempts"),
  )
  // The same address, written in IPv6.
  assert_eq(
    attempts.refusal("::ffff:10.0.0.1", much_later),
    Some("Too many wrong attempts"),
  )
  assert_eq(attempts.refusal("10.0.0.2", much_later), None)
  assert_eq(attempts.refusal("10.0.0.1", now + FORGET_ADDRESS), None)
  attempts.failed("10.0.0.1", now + FORGET_ADDRESS)
  assert_eq(attempts.refusal("10.0.0.1", now + FORGET_ADDRESS), None)
}

///|
test "a success clears the count of its address" {
  let attempts = Attempts()
  for address in ["10.0.0.1", "2001:db8::1"] {
    for _ in 0..<7 {
      attempts.failed(address, MINUTE)
    }
    assert_true(attempts.refusal(address, MINUTE) is Some(_))
    attempts.succeeded(address)
    assert_eq(attempts.refusal(address, MINUTE), None)
  }
  assert_true(attempts.failures.is_empty())
}

///|
test "IPv6 addresses count for their networks" {
  let attempts = Attempts()
  // Idle hours in between keep the overall limit out of this.
  let mut now = 0L
  let fail = (address : String) => {
    now += FORGET_OVERALL / 20
    if attempts.overall >= OVERALL {
      attempts.overall = 0
    }
    assert_eq(attempts.refusal(address, now), None)
    attempts.failed(address, now)
  }
  let refused = (address : String) => attempts.refusal(address, now)
  for i in 0..<61 {
    fail("2001:db8:1:1::\{i + 1}")
  }
  assert_eq(
    refused("2001:db8:1:1:ffff::"),
    Some("Too many wrong attempts for IPv6 prefix /64"),
  )
  for i in 0..<20 {
    fail("2001:db8:1:2::\{i + 1}")
  }
  assert_eq(
    refused("2001:db8:1:3::1"),
    Some("Too many wrong attempts for IPv6 prefix /56"),
  )
  for i in 0..<20 {
    fail("2001:db8:1:100::\{i + 1}")
  }
  assert_eq(
    refused("2001:db8:1:200::1"),
    Some("Too many wrong attempts for IPv6 prefix /48"),
  )
  assert_eq(refused("2001:db8:2::1"), None)
}

///|
test "failures from everywhere make strangers wait longer and longer" {
  let attempts = Attempts()
  attempts.prove("192.168.1.5")
  attempts.prove("2001:db8::5")
  let mut now = MINUTE
  let mut stranger = 0
  let fail = () => {
    stranger += 1
    attempts.failed("10.1.\{stranger / 256}.\{stranger % 256}", now)
  }
  for _ in 0..<50 {
    fail()
  }
  assert_eq(attempts.refusal("10.2.0.1", now), None)
  let waits = [15L, 30, 60, 120, 240, 480, 960, 1800, 1800]
  for wait in waits {
    fail()
    let text = Some("Please try again in \{wait} seconds.")
    assert_eq(attempts.refusal("10.2.0.1", now), text)
    // Those who got in before are not kept out by it.
    assert_eq(attempts.refusal("192.168.1.5", now), None)
    assert_eq(attempts.refusal("2001:db8::abcd", now), None)
    now += wait * 1000 - 1
    assert_eq(
      attempts.refusal("10.2.0.1", now),
      Some("Please try again in 1 second."),
    )
    now += 1
    assert_eq(attempts.refusal("10.2.0.1", now), None)
  }
  // After two quiet hours it starts anew.
  now += FORGET_OVERALL
  fail()
  assert_eq(attempts.refusal("10.2.0.1", now), None)
}

///|
test "a clock that is set back does not keep everyone out" {
  let attempts = Attempts()
  let now = 1_000_000_000_000L
  for i in 0..<60 {
    attempts.failed("10.1.0.\{i}", now)
  }
  assert_true(attempts.refusal("10.2.0.1", now) is Some(_))
  assert_eq(attempts.refusal("10.2.0.1", now - FORGET_ADDRESS), None)
}

///|
test "the count of addresses is limited and drops the oldest" {
  let attempts = Attempts()
  for i in 0..<(MAX_ADDRESSES + 5) {
    attempts.failed("10.\{i / 65536}.\{i / 256 % 256}.\{i % 256}", i.to_int64())
    if i == 100 {
      // Failing again makes it recent.
      attempts.failed("10.0.0.0", 100)
    }
  }
  assert_eq(attempts.failures.length(), MAX_ADDRESSES)
  assert_true(attempts.get("4:167772160", 20_000) is Some({ total: 2, .. }))
  assert_true(attempts.get("4:167772161", 20_000) is None)
}

///|
test "addresses" {
  let text = (text : String) => {
    match parse_address(text) {
      Some(V4(a)) => "4 " + a.to_string(radix=16)
      Some(V6(a, b)) =>
        "6 " + a.to_string(radix=16) + " " + b.to_string(radix=16)
      None => "none"
    }
  }
  assert_eq(text("192.168.1.20"), "4 c0a80114")
  assert_eq(text("::ffff:192.168.1.20"), "4 c0a80114")
  assert_eq(text("::ffff:c0a8:0114"), "4 c0a80114")
  assert_eq(text("::"), "6 0 0")
  assert_eq(text("::1"), "6 0 1")
  assert_eq(text("1::"), "6 1000000000000 0")
  assert_eq(text("2001:DB8::a:b"), "6 20010db800000000 a000b")
  assert_eq(text("1:2:3:4:5:6:7:8"), "6 1000200030004 5000600070008")
  assert_eq(text("64:ff9b::1.2.3.4"), "6 64ff9b00000000 1020304")
  assert_eq(text("fe80::1%en0"), "6 fe80000000000000 1")
  for
    bad in [
      "", "1.2.3", "1.2.3.4.5", "1.2.3.256", "1.2.3.", "1.2.3.-4", "1.2.3.0004",
      ":", ":::", "1:2:3", "1:2:3:4:5:6:7:8:9", "1::2::3", "12345::", "g::", "1:2:3:4:5:6:7::8",
      "1.2.3.4::", "::1.2.3.4:5",
    ] {
    assert_eq(text(bad), "none")
  }
}

///|
test "logins to an address instead of an ID" {
  for
    good in [
      "192.168.1.20", "192.168.1.20:21118", "2001:db8::1", "[2001:db8::1]:21118",
      "fe80::1%en0", "desk.example.com:21118", "a-b.example:1",
    ] {
    assert_true(is_direct_address(good))
  }
  for
    bad in [
      "", "123456789", "desk", "desk:21118", "desk.example.com", "desk.example.com:",
      "desk.example.com:123456", "-a.example:1", "a-.example:1", "a..example:1",
      "desk.example.c0m:1", "desk.x:1", "[2001:db8::1]", "[]:1", ":1", "123456789:1",
    ] {
    assert_false(is_direct_address(bad))
  }
}

///|
test "names of strangers are made fit for showing" {
  assert_eq(clean("Ann's Mac 🖥"), "Ann's Mac 🖥")
  assert_eq(clean("a\u{0}b\nc\u{202E}d\u{200B}e\u{9B}"), "abcde")
  assert_eq(clean("🖥".repeat(1000)).to_array().length(), 64)
}

///|
test "what a fixed password needs" {
  assert_eq(password_lacks("Abcdefg1"), "")
  assert_eq(password_lacks("Abcdefgh"), "a digit")
  assert_eq(password_lacks("abcdefg1"), "a capital letter")
  assert_eq(
    password_lacks("abc"),
    "at least 8 characters, a digit and a capital letter",
  )
  assert_eq(
    password_lacks(""),
    "at least 8 characters, a digit, a capital letter and a small letter",
  )
}
