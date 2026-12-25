///|
/// What is kept between runs. Never a password.
#derive(Eq, Debug, ToJson, FromJson)
struct Settings {
  server : String
  key : String
  peer_id : String
  /// For connections without a server.
  address : String
  /// Whether the last connection was one of those.
  direct : Bool
  /// How we name ourselves to other machines. RustDesk IDs are numbers, so this
  /// cannot be mistaken for one.
  my_id : String
}

///|
/// Reads the settings, or starts anew if there are none or they are broken.
async fn Settings::load(path : String) -> Settings {
  let saved : Settings? = Some(Settings::parse(@fs.read_text(path))) catch {
    error if @async.is_being_cancelled() => raise error
    _ => None
  }
  match saved {
    Some(saved) if is_own_name(saved.my_id) => saved
    _ =>
      {
        server: saved.map_or("", saved => saved.server),
        key: saved.map_or("", saved => saved.key),
        peer_id: saved.map_or("", saved => saved.peer_id),
        address: saved.map_or("", saved => saved.address),
        direct: saved.map_or(false, saved => saved.direct),
        my_id: "desk-\{@hex.encode(random(4))}",
      }
  }
}

///|
/// Files from before connections by address lack those fields.
fn Settings::parse(text : String) -> Settings raise {
  let json = @json.parse(text)
  if json is Object(fields) {
    if !fields.contains("address") {
      fields["address"] = ""
    }
    if !fields.contains("direct") {
      fields["direct"] = false
    }
  }
  @json.from_json(json)
}

///|
fn is_own_name(name : String) -> Bool {
  name.has_prefix("desk-") && name.length() == 13
}

///|
async fn Settings::save(self : Settings, path : String) -> Unit {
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
fn random(n : Int32) -> Bytes raise {
  guard @env.rand(n) is Some(bytes) else {
    fail("the system gave no randomness")
  }
  bytes
}

///|
/// The name other machines show for us.
fn my_name() -> String {
  for variable in ["USER", "LOGNAME", "USERNAME", "HOSTNAME", "COMPUTERNAME"] {
    if @env.get_env_var(variable) is Some(name) && name.trim() != "" {
      return name.trim().to_owned()
    }
  }
  "desk"
}

///|
fn random_id() -> UInt64 raise {
  let bytes = random(8)
  let mut id = 0UL
  for byte in bytes {
    id = (id << 8) | byte.to_int().to_uint64()
  }
  id
}
