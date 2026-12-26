///|
test "what people type" {
  assert_eq(Command::parse("yes 3"), Accept(3))
  assert_eq(Command::parse("  no   12 "), Disconnect(12))
  assert_eq(Command::parse("quit"), Quit)
  assert_eq(
    Command::parse("password  My pass 12 "),
    Password(Some("My pass 12")),
  )
  assert_eq(Command::parse("password off"), Password(None))
  for line in ["password", "", "yes", "yes x", "no 1 2", "maybe 1"] {
    assert_eq(Command::parse(line), Unknown)
  }
}

///|
test "options" {
  guard Options::parse(["--server", "a", "--pattern", "--key", "b"])
    is Some(
      { server: Some("a"), key: Some("b"), pattern: true, ask: false, .. },
    ) else {
    fail("not understood")
  }
  assert_true(Options::parse(["--server"]) is None)
  assert_true(Options::parse(["a"]) is None)
}

///|
test "connections by address are off unless asked for" {
  guard Options::parse([]) is Some(options) else { fail("not understood") }
  assert_false(options.direct)
  guard Options::parse(["--direct", "--port", "5000", "--only-here"])
    is Some({ direct: true, port: 5000, only_here: true, .. }) else {
    fail("not understood")
  }
  for port in ["-1", "65536", "x", ""] {
    assert_true(Options::parse(["--port", port]) is None)
  }
}
