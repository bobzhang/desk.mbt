///|
/// What is kept between runs. No password, but whoever has `seed` can pose as
/// this machine.
#derive(Eq, ToJson, FromJson)
pub(all) struct Settings {
  server : String
  key : String
  id : String
  /// In hexadecimal, as is `seed`.
  uuid : String
  seed : String
  salt : String
}

///|
/// `None` if there is no such file. One that cannot be read is an error: with
/// new settings this machine would lose its ID.
pub async fn Settings::load(path : String) -> Settings? {
  guard @fs.exists(path) else { return None }
  let settings : Settings = @json.from_json(@json.parse(@fs.read_text(path)))
  settings.identity() |> ignore
  Some(settings)
}

///|
pub fn Settings::fresh() -> Settings raise {
  let identity = @net.Identity::random()
  {
    server: "",
    key: "",
    id: identity.id,
    uuid: @hex.encode(identity.uuid),
    seed: @hex.encode(identity.seed),
    salt: random_text(16),
  }
}

///|
pub fn Settings::identity(self : Settings) -> @net.Identity raise {
  let seed = @hex.decode(self.seed)
  guard seed.length() == 32 && self.id != "" else {
    fail("the settings are damaged")
  }
  { id: self.id, uuid: @hex.decode(self.uuid), seed, }
}

///|
pub async fn Settings::save(self : Settings, path : String) -> Unit {
  write_private(path, ToJson::to_json(self).stringify(indent=2))
}

///|
/// Writes next to the file and then renames, so that a crash leaves either the
/// old text or the new one. Nobody else on this computer may read it.
async fn write_private(path : String, text : String) -> Unit {
  let parent = @path.Path(path).dirname().to_string()
  if parent != "" {
    @fs.mkdir(parent, permission=0o700, recursive=true, allow_existing=true)
  }
  let part = "\{path}.part"
  @fs.write_text(part, text, create_mode=CreateOrTruncate, permission=0o600)
  @fs.rename(part, path, replace=true)
}

///|
/// Letters and digits that do not look alike, for people to read out: five bits
/// each.
pub fn random_text(length : Int32) -> String raise {
  let letters = "23456789abcdefghijkmnpqrstuvwxyz"
  let text = StringBuilder()
  for byte in @handshake.system_random(length) {
    text.write_char(letters[byte.to_int() & 31].to_int().unsafe_to_char())
  }
  text.to_string()
}
