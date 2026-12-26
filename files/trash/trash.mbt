///|
extern "c" fn is_ready() -> Bool = "desk_trash_ready"

///|
#borrow(path)
extern "c" fn takes(path : Bytes) -> Bool = "desk_trash_takes"

///|
#borrow(path)
extern "c" fn put(path : Bytes) -> Bytes = "desk_trash_put"

///|
priv suberror TrashError {
  TrashError(String)
}

///|
impl Show for TrashError with fn output(self, logger) {
  let TrashError(reason) = self
  logger.write_string(reason)
}

///|
/// The user's own Trash, or `None` on a system where we do not know it yet: all
/// but macOS. Tests use `@files.Trash::folder` instead.
pub fn system() -> @files.Trash? {
  guard is_ready() else { return None }
  Some({
    takes: folder => takes(@utf8.encode("\{folder}\u{0}")),
    put: path => {
      let reason = put(@utf8.encode("\{path}\u{0}"))
      if reason.length() > 0 {
        raise TrashError(@utf8.decode_lossy(reason))
      }
    },
  })
}
