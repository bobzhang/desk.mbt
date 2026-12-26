///|
/// Files that may be in the folders that are removed from this computer.
const MAX_REMOVED : Int32 = 100_000

///|
const CHANGED : String = "it has changed since the question"

///|
/// Both ends of a session with ourselves, so that this computer removes files by
/// the same rules as the machine.
priv struct Inner {
  viewer : @transfer.Viewer
  host : @transfer.Host
}

///|
fn new_viewer(version~ : String, platform~ : String) -> @transfer.Viewer {
  @transfer.Viewer(
    peer_version=version,
    peer_platform=platform,
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
  )
}

///|
/// Nothing outside of `folder` can be reached.
fn Inner::Inner(folder : String) -> Inner raise {
  let version = "1.5.6"
  let host = @transfer.Host(
    viewer_version=version,
    viewer_platform="Mac OS",
    here=Unix,
    compress=@zstd.compress,
    decompress=(data, limit) => @zstd.decompress(data, limit~),
    root=folder,
    limits=@transfer.Limits(files=MAX_REMOVED),
  )
  // A viewer gets one listing without asking.
  host.open_folder("", hidden=false)
  { viewer: new_viewer(version~, platform="Mac OS"), host, }
}

///|
/// Things that the user wants to remove from one folder, from the question to the
/// end. It is over with its connection and never goes on over another one.
priv struct Removal {
  id : Int32
  side : @link.Side
  folder : String
  computer : String
  items : Array[@transfer.Doomed]
  trash : Bool
  mut stage : @link.RemovalStage
  /// The items whose files are counted, or that are in the Trash.
  mut next : Int32
  /// Number of the count or removal in `inner`, or else at the machine.
  mut job : Int32?
  mut inner : Inner?
  /// What was in the folder when the Trash got the first item.
  mut kinds : Map[String, @transfer.Kind]?
  mut done : Int32
  mut total : Int32
  problems : Array[String]
  mut more_problems : Int32
}

///|
fn Removal::problem(self : Removal, text : String) -> Unit {
  if self.problems.length() < MAX_PROBLEMS {
    self.problems.push(text)
  } else {
    self.more_problems += 1
  }
}

///|
fn Removal::is_over(self : Removal) -> Bool {
  self.stage is Over
}

///|
/// The connection is gone. A question without an answer goes with it.
fn Files::drop_removal(self : Files) -> Unit {
  guard self.removal is Some(removal) else { return }
  match removal.stage {
    Counting | Asking => self.removal = None
    Running => {
      removal.stage = Over
      removal.job = None
      removal.inner = None
      removal.problem(
        "The connection ended before everything was removed. Open the files again to see what is left.",
      )
    }
    Over => ()
  }
}

///|
fn quoted(name : String) -> String {
  "“\{shown(name)}”"
}

///|
/// Starts with counting what is in the folders. Nothing is removed yet.
async fn Control::ask_to_remove(
  self : Control,
  line : Line,
  side : @link.Side,
  list : Int32,
  rows : Array[(Int32, Int32)],
) -> Unit {
  let files = self.files
  let pane = files.pane(side)
  if list != pane.list {
    return self.trouble(side, READ_AGAIN)
  }
  if files.removal is Some(old) && !old.is_over() {
    return self.trouble(side, "Something else is still being removed.")
  }
  let entries = pane.picked(rows)
  if entries.iter().any(entry => entry.kind is Drive) {
    return self.trouble(side, "A drive cannot be removed.")
  }
  guard entries.length() > 0 else { return }
  files.last_removal += 1
  files.removal = Some({
    id: files.last_removal,
    side,
    folder: pane.path,
    computer: if side is There {
      line.hostname
    } else {
      ""
    },
    items: entries.map(entry => @transfer.Doomed::{ entry, files: [], }),
    trash: side is Here && line.disk.has_trash(pane.path),
    stage: Counting,
    next: 0,
    job: None,
    inner: None,
    kinds: None,
    done: 0,
    total: 0,
    problems: [],
    more_problems: 0,
  })
}

///|
/// The removal with this number, unless the page speaks of an earlier one.
fn Files::removal(self : Files, id : Int32) -> Removal? {
  match self.removal {
    Some(removal) if removal.id == id => Some(removal)
    _ => None
  }
}

///|
/// The user said yes.
async fn Control::confirm_removal(
  self : Control,
  viewer : @transfer.Viewer,
  id : Int32,
) -> Unit {
  guard self.files.removal(id) is Some({ stage: Asking, .. } as removal) else {
    return
  }
  removal.stage = Running
  removal.next = 0
  removal.total = removal.items
    .iter()
    .fold(init=0, (total, item) => total + 1 + item.files.length())
  if !removal.trash {
    try {
      let viewer = if removal.side is Here {
        let inner = Inner(removal.folder)
        removal.inner = Some(inner)
        inner.viewer
      } else {
        viewer
      }
      removal.job = Some(viewer.remove(removal.folder, removal.items))
    } catch {
      error => {
        removal.stage = Over
        removal.problem("Nothing was removed: \{transfer_reason(error)}.")
      }
    }
  }
  self.report_transfers()
}

///|
/// The user said no, stops it, or has seen how it ended.
async fn Control::end_removal(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  id : Int32,
) -> Unit {
  guard self.files.removal(id) is Some(removal) else { return }
  if removal.inner is None && removal.job is Some(job) {
    viewer.cancel(job)
  }
  if removal.stage is Running {
    removal.problem("You stopped it. The list shows what is left.")
    self.finish_removal(line, viewer, removal)
  } else {
    self.files.removal = None
    self.report_transfers()
  }
}

///|
/// A side shows this folder now. A question about another one is withdrawn: the
/// user no longer sees what it is about.
async fn Control::forget_question(
  self : Control,
  side : @link.Side,
  path : String,
) -> Unit {
  if self.files.removal is Some(removal) &&
    removal.stage is (Counting | Asking) &&
    removal.side == side &&
    removal.folder != path {
    if removal.job is Some(job) &&
      self.files.line is Some({ viewer: Some(viewer), .. }) {
      viewer.cancel(job)
    }
    self.files.removal = None
    self.report_transfers()
  }
}

///|
/// Leaves everything as it is, since the question could not be asked in full.
async fn Control::give_up_removal(
  self : Control,
  removal : Removal,
  reason : String,
) -> Unit {
  let name = quoted(removal.items[removal.next].entry.name)
  self.files.removal = None
  self.trouble(removal.side, "Nothing was removed. \{name}: \{reason}.")
  self.report_transfers()
}

///|
/// Shows what is left, and says what went wrong until the user has seen it.
async fn Control::finish_removal(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  removal : Removal,
) -> Unit {
  let files = self.files
  removal.stage = Over
  removal.job = None
  removal.inner = None
  if removal.problems.is_empty() {
    files.removal = None
  }
  if files.pane(removal.side).path == removal.folder {
    self.list(line, viewer, removal.side, removal.folder)
  }
  self.report_transfers()
}

///|
/// Does the next thing for the removal, or returns false if there is none to do
/// now.
async fn Control::remove_step(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
) -> Bool {
  guard self.has_line(line) && self.files.removal is Some(removal) else {
    return false
  }
  match removal.stage {
    Counting => self.count_step(line, viewer, removal)
    Running if removal.trash => self.trash_step(line, viewer, removal)
    Running if removal.inner is Some(inner) =>
      self.inner_step(line, viewer, removal, inner)
    _ => false
  }
}

///|
async fn Control::count_step(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  removal : Removal,
) -> Bool {
  if removal.job is Some(_) {
    return false
  }
  guard removal.items.get(removal.next) is Some(item) else {
    removal.stage = Asking
    self.report_transfers()
    return true
  }
  if !(item.entry.kind is Folder) {
    removal.next += 1
  } else if removal.side is There {
    let path = @transfer.join_path(
      removal.folder,
      item.entry.name,
      system=line.peer,
    )
    try {
      removal.job = Some(viewer.list_files(path))
    } catch {
      error => self.give_up_removal(removal, transfer_reason(error))
    }
  } else {
    match line.files_in(removal, item) {
      Ok(files) => {
        removal.items[removal.next] = { ..item, files, }
        removal.next += 1
      }
      Err(reason) => self.give_up_removal(removal, reason)
    }
  }
  true
}

///|
/// All files in a folder of this computer that is to be removed.
async fn Line::files_in(
  self : Line,
  removal : Removal,
  item : @transfer.Doomed,
) -> Result[Array[@transfer.Entry], String] {
  let place : @transfer.Place = {
    folder: removal.folder,
    parts: [item.entry.name],
  }
  match
    self.disk.run(
      ListTree(
        place,
        hidden=true,
        special=true,
        follow=false,
        limit=MAX_REMOVED,
      ),
    ) {
    Tree(files~, unreadable=[], ..) => Ok(files)
    Tree(unreadable=[(name, reason), ..], ..) =>
      Err("\{quoted(name)} in it cannot be read: \{file_reason(reason)}")
    Failed(reason) => Err(file_reason(reason))
    _ => Err("it cannot be read")
  }
}

///|
/// Moves the next thing to the Trash, if it is still what the user was asked
/// about.
async fn Control::trash_step(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  removal : Removal,
) -> Bool {
  guard removal.kinds is Some(kinds) else {
    let folder : @transfer.Place = { folder: removal.folder, parts: [], }
    match line.disk.run(ListFolder(folder, hidden=true)) {
      Folder(entries~, ..) =>
        removal.kinds = Some(
          Map([ for entry in entries => (entry.name, entry.kind) ]),
        )
      Failed(reason) => {
        removal.problem("Nothing was removed: \{file_reason(reason)}.")
        self.finish_removal(line, viewer, removal)
      }
      _ => ()
    }
    return true
  }
  guard removal.items.get(removal.next) is Some(item) else {
    self.finish_removal(line, viewer, removal)
    return true
  }
  removal.next += 1
  removal.done += 1 + item.files.length()
  let reason = line.throw_away(removal, item, kinds)
  if reason is Some(reason) {
    removal.problem("\{quoted(item.entry.name)}: \{reason}")
  }
  true
}

///|
/// Says why not, if it stays.
async fn Line::throw_away(
  self : Line,
  removal : Removal,
  item : @transfer.Doomed,
  kinds : Map[String, @transfer.Kind],
) -> String? {
  let name = item.entry.name
  guard kinds.get(name) is Some(kind) else {
    return Some("it is not there any more")
  }
  if kind != item.entry.kind {
    return Some(CHANGED)
  }
  if kind is Folder {
    let files = match self.files_in(removal, item) {
      Ok(files) => files
      Err(reason) => return Some(reason)
    }
    let known = Map([ for file in item.files => (file.name, ()) ])
    if files.iter().any(file => !known.contains(file.name)) {
      return Some(CHANGED)
    }
  }
  match self.disk.throw_away({ folder: removal.folder, parts: [name], }) {
    Failed(reason) => Some(file_reason(reason))
    _ => None
  }
}

///|
/// Lets both ends of the session with ourselves go on by one message or one
/// operation.
async fn Control::inner_step(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  removal : Removal,
  inner : Inner,
) -> Bool {
  let mut moved = false
  for message in inner.viewer.take_outgoing() {
    inner.host.receive(message) |> ignore
    moved = true
  }
  if inner.host.next_operation() is Some((number, operation)) {
    inner.host.complete(number, line.disk.run(operation)) |> ignore
    moved = true
  }
  for message in inner.host.take_outgoing() {
    moved = true
    for event in inner.viewer.receive(message) {
      if self.has_removal(removal) {
        self.on_removal_event(line, viewer, removal, event)
      }
    }
  }
  moved
}

///|
fn Control::has_removal(self : Control, removal : Removal) -> Bool {
  self.files.removal is Some(current) && physical_equal(current, removal)
}

///|
/// Takes an event of the count or removal under way.
async fn Control::on_removal_event(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  removal : Removal,
  event : @transfer.Event,
) -> Unit {
  match event {
    Counted(files~, ..) => {
      let item = removal.items[removal.next]
      removal.items[removal.next] = { ..item, files, }
      removal.next += 1
      removal.job = None
    }
    Failed(reason~, ..) if removal.stage is Counting => {
      removal.job = None
      self.give_up_removal(removal, file_reason(reason))
    }
    Failed(reason~, ..) => {
      removal.problem("Not everything was removed: \{file_reason(reason)}.")
      self.finish_removal(line, viewer, removal)
    }
    Started(files~, ..) => removal.total = files
    FileDone(..) | FileSkipped(..) => removal.done += 1
    FileFailed(name~, reason~, ..) => {
      removal.done += 1
      removal.problem("\{quoted(name)}: \{file_reason(reason)}")
    }
    Finished(_, ..) => self.finish_removal(line, viewer, removal)
    _ => ()
  }
}

///|
/// Gives something another name.
async fn Control::rename(
  self : Control,
  line : Line,
  viewer : @transfer.Viewer,
  side : @link.Side,
  list : Int32,
  row : Int32,
  name : String,
) -> Unit {
  let pane = self.files.pane(side)
  if list != pane.list {
    return self.trouble(side, READ_AGAIN)
  }
  guard pane.entries.get(row) is Some(entry) && entry.name != name else {
    return
  }
  if entry.kind is Drive {
    return self.trouble(side, "A drive cannot be renamed.")
  }
  if !is_name(name, side, line.peer) {
    return self.trouble(side, "\{quoted(name)} cannot be a name.")
  }
  if side is There {
    (viewer.rename(pane.path, entry, name) |> ignore) catch {
      error => self.trouble(side, "\{transfer_reason(error)}.")
    }
    return
  }
  let place : @transfer.Place = { folder: pane.path, parts: [entry.name], }
  if line.disk.run(Rename(place, name~)) is Failed(reason) {
    self.trouble(side, not_renamed(reason))
  }
  self.list_here(line, Some(pane.path))
}

///|
fn not_renamed(reason : String) -> String {
  "Not renamed: \{file_reason(reason)}."
}

///|
/// Whether something new on this side can have this name.
fn is_name(name : String, side : @link.Side, peer : @transfer.System) -> Bool {
  let peer : @transfer.System = if side is Here { Unix } else { peer }
  let parts = @transfer.split_name(name, peer~, here=Unix) catch { _ => [] }
  parts == [name]
}

///|
/// What the page shows of a removal.
fn Removal::to_link(self : Removal) -> @link.Removal {
  let mut files = 0
  for item in self.items {
    files += item.files.length()
  }
  {
    id: self.id,
    side: self.side,
    folder: shown(self.folder),
    computer: shown(self.computer),
    items: self.items
    .iter()
    .take(@link.NAMED)
    .map(item => {
      let item : @link.RemovalItem = {
        name: shown(item.entry.name),
        kind: match item.entry.kind {
          Folder => Folder
          FolderLink | FileLink => Link
          File | Drive => File
        },
        files: item.files.length(),
      }
      item
    })
    .to_array(),
    count: self.items.length(),
    files,
    trash: self.trash,
    stage: self.stage,
    done: self.done,
    total: self.total,
    problems: self.problems.copy(),
    more_problems: self.more_problems,
  }
}
