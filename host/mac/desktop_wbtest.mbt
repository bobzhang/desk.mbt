///|
test "what viewers do to a pattern reaches nothing" {
  let mac = Mac(pattern=true, allowed=() => true)
  assert_true(mac.control is None)
  assert_true(@host.Desktop::displays(mac) is ([{ width: 1280, .. }], 0))
  assert_true(@host.Desktop::cursor_position(mac) is None)
}
