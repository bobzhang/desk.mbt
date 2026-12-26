///|
/// A password that stays good, in a file of its own next to the `Settings`.
/// Whoever reads the hash can log in with it.
#derive(ToJson, FromJson)
priv struct FixedPassword {
  /// The one it was hashed with. With another one it is of no use.
  salt : String
  /// In hexadecimal.
  hash : String
}

///|
/// The hash, for `@hosting.Access`. `None` if there is no file, or one for
/// another salt.
pub async fn load_password(path : String, salt~ : String) -> Bytes? {
  guard @fs.exists(path) else { return None }
  let saved : FixedPassword = @json.from_json(@json.parse(@fs.read_text(path)))
  let hash = @hex.decode(saved.hash)
  if saved.salt == salt && hash.length() == 32 {
    Some(hash)
  } else {
    None
  }
}

///|
/// Keeps only the hash, and returns it.
pub async fn save_password(
  path : String,
  password : String,
  salt~ : String,
) -> Bytes {
  let hash = @hosting.hash_password(password, salt~)
  let saved : FixedPassword = { salt, hash: @hex.encode(hash), }
  write_private(path, ToJson::to_json(saved).stringify(indent=2))
  hash
}

///|
pub async fn remove_password(path : String) -> Unit {
  if @fs.exists(path) {
    @fs.remove(path)
  }
}
