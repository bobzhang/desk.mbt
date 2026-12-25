///|
test "what people type" {
  assert_eq(Command::parse("yes 3"), Accept(3))
  assert_eq(Command::parse("  no   12 "), Disconnect(12))
  assert_eq(Command::parse("quit"), Quit)
  for line in ["", "yes", "yes x", "no 1 2", "maybe 1"] {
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
