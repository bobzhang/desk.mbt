///|
/// Where things go that the user removes but may want back.
pub(all) struct Trash {
  /// Whether what is in this folder can go there. Some disks have no Trash.
  takes : (String) -> Bool
  /// Moves what is at this path there. Of a link that is the link itself. It
  /// raises an error that says why not.
  put : async (String) -> Unit
}

///|
/// Uses a folder on the same disk as a Trash. For tests, which must not fill the
/// user's own.
pub fn Trash::folder(path : String) -> Trash {
  {
    takes: _ => true,
    put: from => {
      let name = from.rev_after("/").unwrap_or(from)
      for number in 1..<=1000 {
        let to = if number == 1 {
          "\{path}/\{name}"
        } else {
          "\{path}/\{name} \{number}"
        }
        @fs.rename(from, to, replace=false) catch {
          @os_error.OsError(AlreadyExists, ..) => continue
          error => raise error
        }
        return
      }
      raise Refused("the Trash is full")
    },
  }
}

///|
/// Whether `Disk::throw_away` works for what is in this folder.
pub fn Disk::has_trash(self : Disk, folder : String) -> Bool {
  self.trash is Some(trash) && (trash.takes)(folder)
}

///|
/// Moves something to the Trash as it is, a folder with all that is in it. Answers
/// like `run`. Nothing is removed if that fails.
pub async fn Disk::throw_away(
  self : Disk,
  place : @transfer.Place,
) -> @transfer.Reply {
  answer(() => {
    guard self.trash is Some(trash) else { raise Refused("there is no Trash") }
    let path = check_above(place)
    // Some systems say little about what is not there.
    @fs.kind(path, follow_symlink=false) |> ignore
    (trash.put)(path)
    Finished
  })
}
