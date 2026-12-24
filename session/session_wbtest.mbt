///|
/// RustDesk's own values, from hbb_common/src/lib.rs, then odd input.
test "version numbers" {
  let numbers = [
    "1.1.10", "1.1.10-1", "1.1.11-1", "1.2.3", "", "x.y", "1.2.3-x", "1.2.99999999999999999999",
  ].map(version_number)
  debug_inspect(
    numbers,
    content="[1001100, 1001101, 1001111, 1002030, 0, 0, 1002030, 1002000]",
  )
  assert_eq(version_number("1.2.4"), MANY_DISPLAYS)
}
