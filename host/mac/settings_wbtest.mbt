///|
async test "settings survive, privately" {
  let folder = @fs.tmpdir(prefix="desk-host")
  defer @fs.remove(folder, recursive=true)
  let path = "\{folder}/new/settings.json"
  assert_true(Settings::load(path) is None)
  let settings = { ..Settings::fresh(), server: "example.org", key: "key", }
  settings.save(path)
  assert_true(Settings::load(path) == Some(settings))
  settings.save(path)
  // Its owner only.
  assert_eq(output_of("/usr/bin/stat", ["-f", "%Lp", path]), "600")
}

///|
async test "damaged settings are not replaced" {
  let folder = @fs.tmpdir(prefix="desk-host")
  defer @fs.remove(folder, recursive=true)
  let path = "\{folder}/settings.json"
  let damaged = { ..Settings::fresh(), seed: "00", }
  for text in ["", "{}", "{\"id\":", ToJson::to_json(damaged).stringify()] {
    @fs.write_text(path, text, create_mode=CreateOrTruncate)
    let refused = try {
      Settings::load(path) |> ignore
      false
    } catch {
      _ => true
    }
    assert_true(refused)
  }
}

///|
test "passwords are long enough and differ" {
  let one = random_text(8)
  assert_eq(one.length(), 8)
  assert_true(one != random_text(8))
}
