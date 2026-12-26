///|
#derive(Eq, Debug)
pub(all) enum Kind {
  File
  Folder
  FileLink
  FolderLink
  Drive
}

///|
#derive(Eq, Debug)
pub(all) struct Entry {
  kind : Kind
  /// Relative to the listed folder and with `/` between components. It is
  /// empty if the listed path is itself a file.
  name : String
  hidden : Bool
  size : UInt64
  /// Seconds since 1970.
  modified : UInt64
}

///|
#derive(Eq, Debug)
pub(all) struct Stat {
  size : UInt64
  modified : UInt64
}

///|
/// A file or folder here. `folder` was chosen on this side or allowed by it.
/// `parts` may come from the peer: they are checked names, and none of them may
/// be a symbolic link.
#derive(Eq, Debug)
pub(all) struct Place {
  folder : String
  parts : Array[String]
}

///|
fn Place::under(self : Place, parts : ArrayView[String]) -> Place {
  { folder: self.folder, parts: [..self.parts, ..parts], }
}

///|
/// What to do with files. A `slot` names an open file until `Close` or a
/// successful `Commit`; if opening fails there is nothing to close.
#derive(Eq, Debug)
pub(all) enum Operation {
  /// List one folder. An empty `folder` means the user's home folder. Answer
  /// with `Folder`.
  ListFolder(Place, hidden~ : Bool)
  /// List all regular files below a folder, or the one file, without following
  /// links. If the place itself is a link, list what is behind it with `follow`,
  /// and else nothing. With `special`, include sockets, pipes and devices. Fail
  /// with more than `limit` files or empty folders. Answer with `Tree`.
  ListTree(
    Place,
    hidden~ : Bool,
    special~ : Bool,
    follow~ : Bool,
    limit~ : Int32,
  )
  /// Create a folder and those above it, or accept that it exists.
  CreateFolder(Place)
  /// Remove a file or a link.
  RemoveFile(Place)
  /// Remove a folder without files in it. If `recursive`, also remove empty
  /// folders and links inside.
  RemoveFolder(Place, recursive~ : Bool)
  /// Give a file or folder another name, unless that is taken.
  Rename(Place, name~ : String)
  /// Answer with `Opened`.
  OpenSource(slot~ : Int32, Place)
  /// Answer with `Data`: at most `length` bytes, and none only at the end.
  ReadSource(slot~ : Int32, offset~ : UInt64, length~ : Int32)
  /// See whether a file is there, and how long the unfinished one called
  /// `partial` next to it is. Fail if either is not a regular file. Answer with
  /// `Found`.
  Inspect(Place, partial~ : String)
  /// Open the unfinished file to write from `offset`, which is at most its
  /// length. With offset 0, start a new one and create missing folders.
  OpenTarget(slot~ : Int32, Place, partial~ : String, offset~ : UInt64)
  WriteTarget(slot~ : Int32, offset~ : UInt64, data~ : BytesView)
  /// Set the time, close the file and give it its name. Unless `replace`, fail
  /// if the name is taken.
  Commit(slot~ : Int32, modified~ : UInt64, replace~ : Bool)
  /// Close a file. If `discard`, also remove the unfinished file.
  Close(slot~ : Int32, discard~ : Bool)
}

///|
/// The result of an operation: `Finished`, unless its description says
/// otherwise, or `Failed`.
#derive(Eq, Debug)
pub(all) enum Reply {
  Finished
  Failed(String)
  Folder(path~ : String, entries~ : Array[Entry])
  /// `folders` are the empty ones, relative like the names of files. The listed
  /// folder itself is "". `unreadable` are folders that could not be listed,
  /// and why.
  Tree(
    files~ : Array[Entry],
    folders~ : Array[String],
    unreadable~ : Array[(String, String)],
  )
  Opened(Stat)
  Data(Bytes)
  Found(existing~ : Stat?, partial~ : UInt64?)
}

///|
fn Kind::from_proto(kind : @proto.FileType) -> Kind {
  match kind {
    Dir => Folder
    DirLink => FolderLink
    DirDrive => Drive
    FileLink => FileLink
    File | Unknown(_) => File
  }
}

///|
fn Kind::to_proto(self : Kind) -> @proto.FileType {
  match self {
    Folder => Dir
    FolderLink => DirLink
    Drive => DirDrive
    FileLink => FileLink
    File => File
  }
}

///|
fn Entry::from_proto(entry : @proto.FileEntry) -> Entry {
  {
    kind: Kind::from_proto(entry.entry_type),
    name: entry.name,
    hidden: entry.is_hidden,
    size: entry.size,
    modified: entry.modified_time,
  }
}

///|
fn Entry::to_proto(self : Entry) -> @proto.FileEntry {
  @proto.FileEntry(
    self.kind.to_proto(),
    self.name,
    self.hidden,
    self.size,
    self.modified,
  )
}
