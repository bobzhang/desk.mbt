///|
priv suberror Refused {
  Refused(String)
}

///|
/// The files of this machine, for `@transfer.Viewer` or `@transfer.Host`.
///
/// It needs a system with POSIX paths. Give it the operations in the order in
/// which you get them, and use one `Disk` for each session.
struct Disk {
  home : String
  trash : Trash?
  open : Map[Int32, OpenFile]
}

///|
priv struct OpenFile {
  mut file : @fs.File?
  /// Empty for a source.
  partial : String
  place : @transfer.Place
}

///|
/// `home` is listed when the peer names no folder. `trash` is only for
/// `throw_away`: what `run` removes is gone for good.
pub fn Disk::Disk(home? : String, trash? : Trash) -> Disk {
  let home = match home {
    Some(home) => home
    None => @env.get_env_var("HOME").unwrap_or("/")
  }
  { home, trash, open: Map([]), }
}

///|
/// Carries out one operation. It raises only if the task is cancelled.
pub async fn Disk::run(
  self : Disk,
  operation : @transfer.Operation,
) -> @transfer.Reply {
  answer(() => self.perform(operation))
}

///|
async fn answer(work : async () -> @transfer.Reply) -> @transfer.Reply {
  work() catch {
    error if @async.is_being_cancelled() => raise error
    Refused(reason) => Failed(reason)
    @os_error.OsError(kind, ..) as error => Failed(explain(kind, error))
    error => Failed("\{error}")
  }
}

///|
fn explain(kind : @os_error.Kind, error : @os_error.OsError) -> String {
  match kind {
    NotFound => "no such file or folder"
    AlreadyExists => "the name is taken"
    AccessDenied => "permission denied"
    NotDirectory => "not a folder"
    NotEmpty => "the folder is not empty"
    _ => error.to_string()
  }
}

///|
/// Closes all files and keeps unfinished ones, if `Viewer::stop` or
/// `Host::stop` cannot be used.
pub fn Disk::close(self : Disk) -> Unit {
  for _, open in self.open {
    if open.file is Some(file) {
      file.close()
    }
  }
  self.open.clear()
}

///|
async fn Disk::perform(
  self : Disk,
  operation : @transfer.Operation,
) -> @transfer.Reply {
  match operation {
    ListFolder(place, hidden~) => {
      let place = if place.folder == "" {
        { ..place, folder: self.home, }
      } else {
        place
      }
      let path = check(place)
      Folder(path~, entries=list_folder(path, hidden))
    }
    ListTree(place, hidden~, special~, follow~, limit~) => {
      let whole = follow || place.parts.length() == 0
      let path = if whole { check(place) } else { check_above(place) }
      if !follow && @fs.kind(path, follow_symlink=false) is SymLink {
        Tree(files=[], folders=[], unreadable=[])
      } else {
        list_tree(path, hidden, special, limit)
      }
    }
    CreateFolder(place) => {
      make_folders(place, place.parts.length())
      Finished
    }
    RemoveFile(place) => {
      let path = check_above(place)
      if @fs.kind(path, follow_symlink=false) is Directory {
        raise Refused("this is a folder")
      }
      @fs.remove(path)
      Finished
    }
    RemoveFolder(place, recursive~) => {
      let path = check_above(place)
      match @fs.kind(path, follow_symlink=false) {
        // Only the link, as in a file manager.
        SymLink => ()
        Directory => if recursive { remove_empty_folders(path) }
        _ => raise Refused("not a folder")
      }
      @fs.remove(path)
      Finished
    }
    Rename(place, name~) => {
      check_name(name)
      let path = check_above(place)
      let above = path[:path.length() - place.parts.last().unwrap().length()]
      @fs.rename(path, "\{above}\{name}", replace=false)
      Finished
    }
    OpenSource(slot~, place) => {
      let path = check(place)
      // Opening a pipe would wait for its other end.
      if !(@fs.kind(path) is Regular) {
        raise Refused("not a regular file")
      }
      let file = @fs.open(path, mode=ReadOnly)
      errdefer file.close()
      let stat = stat_of(file)
      self.open[slot] = { file: Some(file), partial: "", place, }
      Opened(stat)
    }
    ReadSource(slot~, offset~, length~) => {
      let buffer = FixedArray::make(length, b'\x00')
      let count = self
        .file(slot)
        .at(offset.reinterpret_as_int64())
        .read_into(buffer.mut_view())
      Data(Bytes::from_array(buffer[:count]))
    }
    Inspect(place, partial~) => {
      check_name(partial)
      let path = check(place)
      Found(
        existing=stat_of_path(path),
        partial=stat_of_path(beside(path, partial)).map(stat => stat.size),
      )
    }
    OpenTarget(slot~, place, partial~, offset~) => {
      self.open_target(slot, place, partial, offset)
      Finished
    }
    WriteTarget(slot~, offset~, data~) => {
      self.file(slot).at(offset.reinterpret_as_int64()).write(data)
      Finished
    }
    Commit(slot~, modified~, replace~) => {
      self.commit(slot, modified, replace)
      Finished
    }
    Close(slot~, discard~) => {
      guard self.open.get(slot) is Some(open) else { raise Refused("not open") }
      self.open.remove(slot)
      if open.file is Some(file) {
        file.close()
      }
      if discard && open.partial != "" {
        // Not through a link that came up since.
        let path = check(open.place)
        @fs.remove(beside(path, open.partial), allow_missing=true)
      }
      Finished
    }
  }
}

///|
fn Disk::file(self : Disk, slot : Int32) -> @fs.File raise Refused {
  guard self.open.get(slot) is Some({ file: Some(file), .. }) else {
    raise Refused("not open")
  }
  file
}

///|
fn path_of(place : @transfer.Place, parts : ArrayView[String]) -> String {
  let path = StringBuilder()
  path.write_string(place.folder)
  for part in parts {
    if !path.to_string().has_suffix("/") {
      path.write_char('/')
    }
    path.write_string(part)
  }
  path.to_string()
}

///|
fn beside(path : String, name : String) -> String {
  match path.rev_before("/") {
    Some(above) => "\{above}/\{name}"
    None => name
  }
}

///|
/// The kind of what is at `path` itself, or `None`.
async fn kind_of(path : String) -> @fs.FileKind? {
  Some(@fs.kind(path, follow_symlink=false)) catch {
    @os_error.OsError(NotFound, ..) => None
    error => raise error
  }
}

///|
/// The logic has checked names already, but a mistake there would be costly.
fn check_name(name : String) -> Unit raise Refused {
  if name is ("" | "." | "..") || name.contains_any(chars="/\u{0}") {
    raise Refused("not a file name")
  }
}

///|
/// Refuses `parts` with a symbolic link. Something else on this machine could
/// still put one there before the path is used.
async fn check_parts(
  place : @transfer.Place,
  parts : ArrayView[String],
) -> Unit {
  for part in place.parts {
    check_name(part)
  }
  for end in 1..<=parts.length() {
    match kind_of(path_of(place, parts[:end])) {
      None => break
      Some(SymLink) =>
        raise Refused("\{parts[end - 1]} is a symbolic link here")
      Some(_) => ()
    }
  }
}

///|
/// The path of a place that no link leads away from.
async fn check(place : @transfer.Place) -> String {
  check_parts(place, place.parts)
  path_of(place, place.parts)
}

///|
/// Like `check`, for operations on the link itself.
async fn check_above(place : @transfer.Place) -> String {
  if place.parts.length() == 0 {
    raise Refused("not below a folder")
  }
  check_parts(place, place.parts[:place.parts.length() - 1])
  path_of(place, place.parts)
}

///|
/// Creates `folder` and the first `count` parts.
async fn make_folders(place : @transfer.Place, count : Int32) -> Unit {
  check_parts(place, place.parts[:count])
  @fs.mkdir(place.folder, recursive=true, allow_existing=true)
  for end in 1..<=count {
    let path = path_of(place, place.parts[:end])
    @fs.mkdir(path, allow_existing=true)
    if !(kind_of(path) is Some(Directory)) {
      raise Refused("\{place.parts[end - 1]} is not a folder")
    }
  }
}

///|
/// Seconds since 1970, or 0 for earlier times.
fn seconds(time : @fs.Timestamp) -> UInt64 {
  time.sec().max(0).reinterpret_as_uint64()
}

///|
async fn stat_of(file : @fs.File) -> @transfer.Stat {
  {
    size: file.size().reinterpret_as_uint64(),
    modified: seconds(file.mtime()),
  }
}

///|
async fn stat_of_path(path : String) -> @transfer.Stat? {
  match kind_of(path) {
    None => None
    Some(Regular) =>
      Some({
        size: @fs.file_size(path).reinterpret_as_uint64(),
        modified: seconds(@fs.mtime(path, follow_symlink=false)),
      })
    Some(Directory) => raise Refused("a folder has this name")
    Some(SymLink) => raise Refused("a symbolic link has this name")
    Some(_) => raise Refused("something else has this name")
  }
}

///|
async fn entry_of(path : String, name : String) -> @transfer.Entry {
  let link = @fs.kind(path, follow_symlink=false)
  let kind : @transfer.Kind = match link {
    Directory => Folder
    SymLink => {
      // A link to nothing counts as a file.
      let target = @fs.kind(path) catch {
        error if @async.is_being_cancelled() => raise error
        _ => Unknown
      }
      if target is Directory {
        FolderLink
      } else {
        FileLink
      }
    }
    _ => File
  }
  {
    kind,
    name,
    hidden: name.has_prefix("."),
    size: if link is Regular {
      @fs.file_size(path).reinterpret_as_uint64()
    } else {
      0
    },
    modified: seconds(@fs.mtime(path, follow_symlink=false)),
  }
}

///|
/// Names in a folder, sorted.
async fn names_in(path : String) -> Array[String] {
  let folder = @fs.opendir(path)
  defer folder.close()
  let names = folder.read_all(include_hidden=true, include_special=false)
  names.sort_by(String::lexical_compare)
  names
}

///|
async fn list_folder(path : String, hidden : Bool) -> Array[@transfer.Entry] {
  let entries = []
  for name in names_in(path) {
    if !hidden && name.has_prefix(".") {
      continue
    }
    // It may be gone by now.
    let entry = entry_of("\{path}/\{name}", name) catch {
      @os_error.OsError(NotFound, ..) => continue
      error => raise error
    }
    entries.push(entry)
  }
  entries
}

///|
const MAX_DEPTH : Int32 = 250

///|
async fn list_tree(
  root : String,
  hidden : Bool,
  special : Bool,
  limit : Int32,
) -> @transfer.Reply {
  let files = []
  let folders = []
  let unreadable = []
  async fn visit(relative : String, depth : Int32) -> Unit {
    let path = if relative == "" { root } else { "\{root}/\{relative}" }
    let entries = list_folder(path, hidden) catch {
      @os_error.OsError(kind, ..) as error if relative != "" => {
        unreadable.push((relative, explain(kind, error)))
        return
      }
      error => raise error
    }
    let mut empty = true
    for entry in entries {
      let name = if relative == "" {
        entry.name
      } else {
        "\{relative}/\{entry.name}"
      }
      match entry.kind {
        Folder => {
          empty = false
          if depth == MAX_DEPTH {
            unreadable.push((name, "too many folders"))
          } else {
            visit(name, depth + 1)
          }
        }
        File =>
          if special ||
            @fs.kind("\{root}/\{name}", follow_symlink=false) is Regular {
            empty = false
            files.push({ ..entry, name, })
          }
        // Links are left out: they may lead anywhere.
        FileLink | FolderLink | Drive => ()
      }
    }
    if empty {
      folders.push(relative)
    }
    if files.length() > limit || folders.length() > limit {
      raise Refused("more than \{limit} files")
    }
  }

  match @fs.kind(root) {
    Directory => visit("", 0)
    Regular => {
      let size = @fs.file_size(root).reinterpret_as_uint64()
      let modified = seconds(@fs.mtime(root))
      files.push({ kind: File, name: "", hidden: false, size, modified, })
    }
    _ => raise Refused("not a file or folder")
  }
  Tree(files~, folders~, unreadable~)
}

///|
/// Removes links and empty folders in a folder. What cannot be removed shows
/// when the folder itself is.
async fn remove_empty_folders(path : String) -> Unit {
  for name in names_in(path) {
    let path = "\{path}/\{name}"
    match kind_of(path) {
      Some(SymLink) => @fs.remove(path)
      Some(Directory) => {
        remove_empty_folders(path)
        @fs.remove(path)
      }
      _ => ()
    }
  }
}

///|
async fn Disk::open_target(
  self : Disk,
  slot : Int32,
  place : @transfer.Place,
  partial : String,
  offset : UInt64,
) -> Unit {
  check_name(partial)
  if offset == 0 {
    make_folders(place, place.parts.length() - 1)
  }
  let path = check(place)
  let partial_path = beside(path, partial)
  let known = stat_of_path(partial_path)
  let file = if offset == 0 {
    @fs.remove(partial_path, allow_missing=true)
    // It does not follow a link that comes up in the meantime.
    @fs.open(partial_path, mode=WriteOnly, create_mode=CreateNew)
  } else {
    guard known is Some(stat) && stat.size >= offset else {
      raise Refused("the unfinished file is gone")
    }
    @fs.open(partial_path, mode=WriteOnly)
  }
  errdefer file.close()
  let _ = check(place)
  self.open[slot] = { file: Some(file), partial, place, }
}

///|
/// Later than any useful time, and still a time everywhere.
const MAX_SECONDS : UInt64 = 253_402_300_799

///|
async fn Disk::commit(
  self : Disk,
  slot : Int32,
  modified : UInt64,
  replace : Bool,
) -> Unit {
  let file = self.file(slot)
  let open = self.open[slot]
  let path = check(open.place)
  if modified > 0 && modified <= MAX_SECONDS {
    let seconds = modified.reinterpret_as_int64()
    // A file with the wrong time is better than none.
    let _ = futimes(file.fd(), [seconds, 0, seconds, 0])
  }
  file.close()
  open.file = None
  @fs.rename(beside(path, open.partial), path, replace~)
  self.open.remove(slot)
}

///|
/// Sets the times of access and change. Both are seconds and microseconds,
/// each in 64 bits.
#borrow(fd, times)
extern "C" fn futimes(fd : @types.Fd, times : FixedArray[Int64]) -> Int32 = "futimes"
