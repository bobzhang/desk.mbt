///|
/// How many items are copied at once. Small ones then need not wait for each
/// other's answers from the machine.
const MAX_RUNNING : Int32 = 4

///|
/// Transfers kept in the list. The oldest that is over goes for a new one.
const MAX_TRANSFERS : Int32 = 50

///|
/// How many problems of one transfer are shown. A folder can have thousands.
const MAX_PROBLEMS : Int32 = 20

///|
priv enum ItemState {
  Waiting
  Running
  /// Stopped or failed: a new attempt would make sense.
  Unfinished
  Done
}

///|
/// A file or folder the user selected.
priv struct Item {
  path : String
  name : String
  mut state : ItemState
  /// Unknown for a folder until its files are.
  mut size : UInt64?
  mut files : @transfer.Totals
}

///|
let no_files : @transfer.Totals = { done: 0, skipped: 0, failed: 0, }

///|
/// What one press of "Send" or "Receive" copies.
priv struct Batch {
  id : Int32
  upload : Bool
  into : String
  items : Array[Item]
  /// The items under way, by the numbers `@transfer.Viewer` gave them.
  jobs : Map[Int32, Item]
  /// No item before this one waits.
  mut next : Int32
  mut stage : @link.Stage
  /// What to do with files that are already there, once the user said so for all.
  mut overwrite : Bool?
  /// Files the user has to decide about, oldest first.
  questions : Array[@transfer.Conflict]
  problems : Array[String]
  mut more_problems : Int32
  /// This goes on with an earlier attempt.
  mut again : Bool
}

///|
fn Batch::Batch(
  id : Int32,
  upload~ : Bool,
  into~ : String,
  items : Array[Item],
) -> Batch {
  {
    id,
    upload,
    into,
    items,
    jobs: Map([]),
    next: 0,
    stage: Waiting,
    overwrite: None,
    questions: [],
    problems: [],
    more_problems: 0,
    again: false,
  }
}

///|
fn Batch::is_over(self : Batch) -> Bool {
  self.stage is (Over | Cancelled | Interrupted)
}

///|
fn Batch::problem(self : Batch, text : String) -> Unit {
  if self.problems.length() < MAX_PROBLEMS {
    self.problems.push(text)
  } else {
    self.more_problems += 1
  }
}

///|
/// Hands the item to `viewer`.
fn Batch::start(
  self : Batch,
  item : Item,
  viewer : @transfer.Viewer,
  peer : @transfer.System,
) -> Unit {
  item.files = no_files
  let job = try {
    if self.upload {
      viewer.upload(
        item.path,
        target=@transfer.join_path(self.into, item.name, system=peer),
        // Otherwise a file that cannot be read is left out, not the end.
        resuming=self.again,
        overwrite?=self.overwrite,
      )
    } else {
      viewer.download(
        item.path,
        into=self.into,
        // It costs nothing to look for what an earlier attempt left here.
        resuming=true,
        overwrite?=self.overwrite,
      )
    }
  } catch {
    error => {
      item.state = Unfinished
      self.problem("\{shown(item.name)}: \{transfer_reason(error)}")
      return
    }
  }
  item.state = Running
  self.jobs[job] = item
}

///|
/// Notes that an item is over, one way or another.
fn Batch::end_item(
  self : Batch,
  job : Int32,
  item : Item,
  state : ItemState,
) -> Unit {
  item.state = state
  self.jobs.remove(job)
  self.questions.retain(question => question.id != job)
}

///|
/// Ends what is under way, as the connection is gone or the user wants.
fn Batch::stop(self : Batch, stage : @link.Stage) -> Unit {
  guard !self.is_over() else { return }
  for _, item in self.jobs {
    item.state = Unfinished
  }
  self.jobs.clear()
  self.questions.clear()
  self.stage = stage
}

///|
fn Batch::can_continue(self : Batch) -> Bool {
  self.stage is (Interrupted | Over) &&
  self.items.iter().any(item => !(item.state is Done))
}

///|
/// Lines up what is left for another attempt.
fn Batch::retry(self : Batch) -> Unit {
  guard self.can_continue() else { return }
  for item in self.items {
    if !(item.state is Done) {
      item.state = Waiting
      item.files = no_files
    }
  }
  self.next = 0
  self.stage = Waiting
  self.again = true
  self.problems.clear()
  self.more_problems = 0
}

///|
/// Takes an event about one of the batch's items. Conflicts that the user has
/// already decided are answered by the caller.
fn Batch::note(self : Batch, item : Item, event : @transfer.Event) -> Unit {
  match event {
    Started(bytes~, ..) => item.size = Some(bytes)
    Conflict(conflict) => self.questions.push(conflict)
    FileFailed(name~, reason~, ..) => {
      let name = if name == "" { item.name } else { name }
      self.problem("\{shown(name)}: \{file_reason(reason)}")
    }
    Finished(totals, id~) => {
      item.files = totals
      self.end_item(id, item, if totals.failed > 0 { Unfinished } else { Done })
    }
    Failed(id~, reason~) => {
      self.problem("\{shown(item.name)}: \{file_reason(reason)}")
      self.end_item(id, item, Unfinished)
    }
    _ => ()
  }
}

///|
/// Starts waiting items while there is room, in the order in which they were
/// asked for.
///
/// Only one direction at a time: if both sides sent more than the network takes
/// and waited for the other to read, neither would go on.
fn start_waiting(
  batches : Array[Batch],
  viewer : @transfer.Viewer,
  peer : @transfer.System,
) -> Unit {
  let mut running = 0
  let mut upload = None
  for batch in batches {
    if batch.is_over() {
      continue
    }
    if upload is Some(upload) && upload != batch.upload {
      return
    }
    running += batch.jobs.length()
    while running < MAX_RUNNING && batch.next < batch.items.length() {
      let item = batch.items[batch.next]
      batch.next += 1
      if item.state is Waiting {
        batch.stage = Running
        batch.start(item, viewer, peer)
        if item.state is Running {
          running += 1
        }
      }
    }
    if batch.next == batch.items.length() && batch.jobs.length() == 0 {
      batch.stage = Over
    } else {
      upload = Some(batch.upload)
    }
    if running >= MAX_RUNNING {
      return
    }
  }
}

///|
/// What the page shows of a batch. `progress` is that of all jobs.
fn Batch::to_link(
  self : Batch,
  progress : Array[@transfer.Progress],
) -> @link.Transfer {
  let mut items_done = 0
  let mut files = no_files
  let mut bytes = 0UL
  let mut total = Some(0UL)
  let mut speed = 0UL
  let mut current = ""
  for item in self.items {
    if item.state is Done {
      items_done += 1
      bytes += item.size.unwrap_or(0)
    }
    files = {
      done: files.done + item.files.done,
      skipped: files.skipped + item.files.skipped,
      failed: files.failed + item.files.failed,
    }
    total = match (total, item.size) {
      (Some(total), Some(size)) => Some(total + size)
      _ => None
    }
  }
  for job, item in self.jobs {
    guard progress.iter().find_first(progress => progress.id == job)
      is Some(progress) else {
      continue
    }
    bytes += progress.bytes
    speed += progress.speed
    if current == "" {
      current = if progress.name == "" { item.name } else { progress.name }
    }
  }
  {
    id: self.id,
    upload: self.upload,
    name: shown(self.items[0].name),
    items: self.items.length(),
    items_done,
    into: shown(self.into),
    stage: self.stage,
    done: files.done,
    skipped: files.skipped,
    failed: files.failed,
    bytes: bytes.to_double(),
    total: total.map(total => total.to_double()),
    speed: speed.to_double(),
    current: shown(current),
    question: self.questions.get(0).map(question => self.ask(question)),
    problems: self.problems.copy(),
    more_problems: self.more_problems,
    can_continue: self.can_continue(),
  }
}

///|
fn Batch::ask(self : Batch, conflict : @transfer.Conflict) -> @link.Question {
  // A file that was selected itself has no name in its own transfer.
  let name = match self.jobs.get(conflict.id) {
    Some(item) if conflict.name == "" => item.name
    _ => conflict.name
  }
  {
    job: conflict.id,
    file: conflict.file,
    name: shown(name),
    size: conflict.source.size.to_double(),
    modified: conflict.source.modified.to_double(),
    existing_size: conflict.existing.size.to_double(),
    existing_modified: conflict.existing.modified.to_double(),
  }
}
