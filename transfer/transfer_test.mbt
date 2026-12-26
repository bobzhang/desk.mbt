///|
/// Files in memory, by path. Folders end with `/`.
priv struct Disk {
  files : Map[String, (Bytes, UInt64)]
  folders : Map[String, Unit]
  links : Map[String, Unit]
  open : Map[Int32, (String, String)]
  /// Operations on paths with this text fail.
  mut broken : String
  /// Bytes to read in at most one operation.
  mut chunk : Int32
}

///|
fn Disk::Disk(files : ArrayView[(String, Bytes, UInt64)]) -> Disk {
  let disk = {
    files: Map([]),
    folders: Map([]),
    links: Map([]),
    open: Map([]),
    broken: "\u{0}",
    chunk: @int.MAX_VALUE,
  }
  disk.folders["/"] = ()
  for file in files {
    disk.put(file.0, file.1, file.2)
  }
  disk
}

///|
fn Disk::put(
  self : Disk,
  path : String,
  data : Bytes,
  modified : UInt64,
) -> Unit {
  self.make_parents(path)
  self.files[path] = (data, modified)
}

///|
fn Disk::make_parents(self : Disk, path : String) -> Unit {
  for i, c in path {
    if c == '/' {
      self.folders[path[:i + 1].to_owned()] = ()
    }
  }
}

///|
fn Disk::get(self : Disk, path : String) -> Bytes? {
  self.files.get(path).map(file => file.0)
}

///|
fn Disk::unfinished(self : Disk) -> Array[String] {
  self.files.keys().filter(path => path.has_suffix(".part")).to_array()
}

///|
fn path_of(place : @transfer.Place) -> String {
  let folder = if place.folder == "" { "/home" } else { place.folder }
  if place.parts.length() == 0 {
    folder
  } else {
    "\{folder.trim_end(chars="/")}/\{place.parts.join("/")}"
  }
}

///|
suberror DiskError {
  DiskError(String)
}

///|
fn Disk::check(self : Disk, place : @transfer.Place) -> String raise DiskError {
  let path = path_of(place)
  if path.contains(self.broken) {
    raise DiskError("broken")
  }
  for end = place.parts.length(); end > 0; end = end - 1 {
    let above = { ..place, parts: place.parts[:end].to_owned(), }
    if self.links.contains(path_of(above)) {
      raise DiskError("symbolic link")
    }
  }
  path
}

///|
fn entry(
  name : String,
  kind : @transfer.Kind,
  size : Int32,
  modified : UInt64,
) -> @transfer.Entry {
  {
    kind,
    name,
    hidden: name.has_prefix("."),
    size: size.to_uint64(),
    modified,
  }
}

///|
fn Disk::run(self : Disk, operation : @transfer.Operation) -> @transfer.Reply {
  self.try_run(operation) catch {
    DiskError(reason) => Failed(reason)
  }
}

///|
fn Disk::try_run(
  self : Disk,
  operation : @transfer.Operation,
) -> @transfer.Reply raise DiskError {
  match operation {
    ListFolder(place, hidden~) => {
      let path = self.check(place)
      guard !self.files.contains(path) else { raise DiskError("not a folder") }
      guard self.folders.contains(path + "/") else {
        raise DiskError("no such file or folder")
      }
      let entries = []
      for name, _ in self.folders {
        if name.strip_prefix(path + "/") is Some(rest) &&
          rest.find("/") == Some(rest.length() - 1) {
          entries.push(entry(rest[:rest.length() - 1].to_owned(), Folder, 0, 0))
        }
      }
      for name, file in self.files {
        if name.strip_prefix(path + "/") is Some(rest) &&
          !rest.contains_char('/') {
          entries.push(entry(rest.to_owned(), File, file.0.length(), file.1))
        }
      }
      entries.retain(entry => hidden || !entry.hidden)
      Folder(path~, entries~)
    }
    ListTree(place, hidden~, limit~, ..) => {
      let path = self.check(place)
      if self.files.get(path) is Some((data, modified)) {
        return Tree(
          files=[entry("", File, data.length(), modified)],
          folders=[],
          unreadable=[],
        )
      }
      guard self.folders.contains(path + "/") else {
        raise DiskError("no such file")
      }
      let files = []
      for name, file in self.files {
        if name.strip_prefix(path + "/") is Some(rest) &&
          (hidden || !rest.has_prefix(".")) {
          files.push(entry(rest.to_owned(), File, file.0.length(), file.1))
        }
      }
      if files.length() > limit {
        raise DiskError("too many files")
      }
      let folders = []
      for name, _ in self.folders {
        if name.strip_prefix(path + "/") is Some(rest) &&
          !self.files.keys().any(file => file.has_prefix(name)) &&
          !self.folders
          .keys()
          .any(other => other != name && other.has_prefix(name)) {
          folders.push(rest.trim_end(chars="/").to_owned())
        }
      }
      Tree(files~, folders~, unreadable=[])
    }
    CreateFolder(place) => {
      let path = self.check(place)
      self.make_parents(path + "/")
      Finished
    }
    RemoveFile(place) => {
      let path = self.check(place)
      guard self.files.contains(path) else { raise DiskError("no such file") }
      self.files.remove(path)
      Finished
    }
    RemoveFolder(place, recursive~) => {
      let path = self.check(place) + "/"
      if self.files.keys().any(file => file.has_prefix(path)) || !recursive {
        raise DiskError("not empty")
      }
      let all = self.folders
        .keys()
        .filter(folder => folder.has_prefix(path))
        .to_array()
      for folder in all {
        self.folders.remove(folder)
      }
      Finished
    }
    Rename(place, name~) => {
      let path = self.check(place)
      let parts = place.parts.copy()
      parts[parts.length() - 1] = name
      let target = path_of({ ..place, parts, })
      guard self.files.get(path) is Some(file) && !self.files.contains(target) else {
        raise DiskError("cannot rename")
      }
      self.files.remove(path)
      self.files[target] = file
      Finished
    }
    OpenSource(slot~, place) => {
      let path = self.check(place)
      guard self.files.get(path) is Some((data, modified)) else {
        raise DiskError("no such file")
      }
      assert_free(self, slot)
      self.open[slot] = (path, path)
      Opened({ size: data.length().to_uint64(), modified, })
    }
    ReadSource(slot~, offset~, length~) => {
      let data = self.files[self.open[slot].0].0
      let start = offset.to_int().min(data.length())
      let end = (start + length.min(self.chunk)).min(data.length())
      Data(data[start:end].to_owned())
    }
    Inspect(place, partial~) => {
      let path = self.check(place)
      if self.folders.contains(path + "/") {
        raise DiskError("a folder has this name")
      }
      let partial = beside(path, partial)
      Found(
        existing=self.files
          .get(path)
          .map(file => @transfer.Stat::{
            size: file.0.length().to_uint64(),
            modified: file.1,
          }),
        partial=self.get(partial).map(data => data.length().to_uint64()),
      )
    }
    OpenTarget(slot~, place, partial~, offset~) => {
      let path = self.check(place)
      let partial = beside(path, partial)
      assert_free(self, slot)
      if offset == 0 {
        self.put(partial, b"", 0)
      } else {
        guard self.get(partial) is Some(data) &&
          data.length().to_uint64() >= offset else {
          raise DiskError("nothing to continue")
        }
      }
      self.open[slot] = (partial, path)
      Finished
    }
    WriteTarget(slot~, offset~, data~) => {
      let partial = self.open[slot].0
      if self.broken == "write" {
        raise DiskError("disk full")
      }
      let old = self.files[partial].0
      let kept = old[:offset.to_int()]
      self.files[partial] = ([..kept, ..data], 0)
      Finished
    }
    Commit(slot~, modified~, replace~) => {
      let (partial, path) = self.open[slot]
      if self.broken == "commit" {
        raise DiskError("broken")
      }
      if self.files.contains(path) && !replace {
        raise DiskError("already exists")
      }
      self.files[path] = (self.files[partial].0, modified)
      self.files.remove(partial)
      self.open.remove(slot)
      Finished
    }
    Close(slot~, discard~) => {
      let (partial, _) = self.open[slot]
      if discard {
        self.files.remove(partial)
      }
      self.open.remove(slot)
      Finished
    }
  }
}

///|
fn assert_free(disk : Disk, slot : Int32) -> Unit {
  guard !disk.open.contains(slot) else { abort("slot \{slot} is open") }
}

///|
fn beside(path : String, name : String) -> String {
  "\{path.rev_before("/").unwrap()}/\{name}"
}

///|
/// Repeated bytes as a count, so that both directions can be checked.
fn squeeze(data : BytesView) -> Bytes {
  let first = data[0]
  if data.iter().all(byte => byte == first) {
    let length = data.length()
    [
      0xA5,
      first,
      (length >> 16).to_byte(),
      (length >> 8).to_byte(),
      length.to_byte(),
    ]
  } else {
    b""
  }
}

///|
suberror BadFrame

///|
fn unsqueeze(data : BytesView, limit : Int32) -> Bytes raise {
  guard data is [0xA5, byte, a, b, c] else { raise BadFrame }
  let length = (a.to_int() << 16) | (b.to_int() << 8) | c.to_int()
  guard length <= limit else { raise BadFrame }
  Bytes::make(length, byte)
}

///|
/// A viewer and a host with a disk each.
priv struct Pair {
  mut viewer : @transfer.Viewer
  mut host : @transfer.Host
  here : Disk
  there : Disk
  events : Array[@transfer.Event]
  host_events : Array[@transfer.Event]
  to_host : Array[@proto.Message]
  to_viewer : Array[@proto.Message]
  /// Messages that may still be delivered.
  mut budget : Int32
  mut sent_blocks : Int32
}

///|
fn new_viewer(
  version~ : String = "1.5.6",
  platform~ : String = "Linux",
  here~ : @transfer.System = Unix,
  limits~ : @transfer.Limits = @transfer.Limits(),
) -> @transfer.Viewer {
  @transfer.Viewer(
    peer_version=version,
    peer_platform=platform,
    here~,
    compress=squeeze,
    decompress=unsqueeze,
    limits~,
  )
}

///|
fn new_host(
  version~ : String = "1.5.6",
  root? : String,
  one_way~ : Bool = false,
  limits~ : @transfer.Limits = @transfer.Limits(files=10_000),
) -> @transfer.Host raise {
  @transfer.Host(
    viewer_version=version,
    viewer_platform="Linux",
    here=Unix,
    compress=squeeze,
    decompress=unsqueeze,
    root?,
    one_way~,
    limits~,
  )
}

///|
fn pair(
  here~ : ArrayView[(String, Bytes, UInt64)] = [],
  there~ : ArrayView[(String, Bytes, UInt64)] = [],
  viewer~ : @transfer.Viewer = new_viewer(),
  host? : @transfer.Host,
) -> Pair raise {
  {
    viewer,
    host: match host {
      Some(host) => host
      None => new_host()
    },
    here: Disk(here),
    there: Disk(there),
    events: [],
    host_events: [],
    to_host: [],
    to_viewer: [],
    budget: @int.MAX_VALUE,
    sent_blocks: 0,
  }
}

///|
/// Goes on until nothing moves or the budget is spent. Every message passes
/// through its encoding.
fn Pair::run(self : Pair) -> Unit raise {
  while true {
    let mut moved = false
    if self.viewer.next_operation(read=self.to_host.length() < 2)
      is Some((id, operation)) {
      moved = true
      self.events.append(self.viewer.complete(id, self.here.run(operation)))
    }
    if self.host.next_operation(read=self.to_viewer.length() < 2)
      is Some((id, operation)) {
      moved = true
      self.host_events.append(self.host.complete(id, self.there.run(operation)))
    }
    self.to_host.append(self.viewer.take_outgoing())
    self.to_viewer.append(self.host.take_outgoing())
    if self.budget > 0 && self.to_host.length() > 0 {
      moved = true
      self.budget -= 1
      let message = self.to_host.remove(0)
      self.count(message)
      self.host_events.append(self.host.receive(recode(message)))
    }
    if self.budget > 0 && self.to_viewer.length() > 0 {
      moved = true
      self.budget -= 1
      let message = self.to_viewer.remove(0)
      self.count(message)
      self.events.append(self.viewer.receive(recode(message)))
    }
    if !moved {
      break
    }
  }
}

///|
fn Pair::count(self : Pair, message : @proto.Message) -> Unit {
  if message.union is FileResponse({ union: Block({ data, .. }), }) &&
    data.length() > 0 {
    self.sent_blocks += 1
  }
}

///|
fn recode(message : @proto.Message) -> @proto.Message raise {
  @proto.decode(@proto.encode(message))
}

///|
/// Breaks the connection and starts a new one with the same disks.
fn Pair::reconnect(self : Pair) -> Unit raise {
  self.viewer.stop()
  self.host.stop()
  self.to_host.clear()
  self.to_viewer.clear()
  while self.viewer.next_operation() is Some((id, operation)) {
    let _ = self.viewer.complete(id, self.here.run(operation))
  }
  while self.host.next_operation() is Some((id, operation)) {
    let _ = self.host.complete(id, self.there.run(operation))
  }
  assert_true(self.viewer.is_idle() && self.host.is_idle())
  assert_true(self.here.open.is_empty() && self.there.open.is_empty())
  self.viewer = new_viewer()
  self.host = new_host()
  self.events.clear()
  self.host_events.clear()
  self.budget = @int.MAX_VALUE
  self.sent_blocks = 0
}

///|
/// Checks that nothing is left open and the transfer ended like this.
fn Pair::check_finished(
  self : Pair,
  id : Int32,
  totals : (Int32, Int32, Int32),
) -> Unit raise {
  let (done, skipped, failed) = totals
  let finished : @transfer.Event = Finished(id~, { done, skipped, failed, })
  assert_eq(self.events.last(), Some(finished))
  self.check_quiet()
}

///|
fn Pair::check_quiet(self : Pair) -> Unit raise {
  assert_true(self.viewer.is_idle())
  assert_true(self.host.is_idle())
  assert_true(self.here.open.is_empty())
  assert_true(self.there.open.is_empty())
}

///|
/// Gets the listing that follows a login.
fn Pair::enter(self : Pair) -> Unit raise {
  self.host.open_folder("", hidden=false)
  self.run()
  self.events.clear()
}

///|
/// What is in a folder of the host.
fn Pair::list(self : Pair, folder : String) -> Array[@transfer.Entry] raise {
  self.viewer.list_folder(folder, hidden=true)
  self.run()
  guard self.events.pop() is Some(Folder(entries~, ..)) else {
    fail("no listing")
  }
  entries
}

///|
fn Pair::entry(
  self : Pair,
  folder : String,
  name : String,
) -> @transfer.Entry raise {
  guard self.list(folder).iter().find_first(entry => entry.name == name)
    is Some(entry) else {
    fail("no \{name}")
  }
  entry
}

///|
/// What the user would be asked about.
fn Pair::doom(
  self : Pair,
  folder : String,
  names : Array[String],
) -> Array[@transfer.Doomed] raise {
  names.map(name => {
    let entry = self.entry(folder, name)
    guard entry.kind is Folder else { return { entry, files: [], } }
    let id = self.viewer.list_files("\{folder}/\{name}")
    self.run()
    guard self.events.pop() is Some(Counted(id=counted, files~)) &&
      counted == id else {
      fail("not counted")
    }
    { entry, files, }
  })
}

///|
/// Content without a pattern that `squeeze` can shorten.
fn noise(length : Int32) -> Bytes {
  Bytes::makei(length, i => (i * 31 + (i >> 8) * 7).to_byte())
}

///|
fn failed_names(events : Array[@transfer.Event]) -> Array[String] {
  events.filter_map(event => {
    match event {
      FileFailed(name~, ..) => Some(name)
      _ => None
    }
  })
}

///|
fn conflicts(events : Array[@transfer.Event]) -> Array[@transfer.Conflict] {
  events.filter_map(event => {
    match event {
      Conflict(conflict) => Some(conflict)
      _ => None
    }
  })
}
