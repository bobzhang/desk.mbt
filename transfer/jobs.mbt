///|
priv enum Job {
  Sending(SendJob)
  Receiving(ReceiveJob)
  Removing(RemoveJob)
}

///|
/// The jobs of one side and the operations they wait for.
priv struct Jobs {
  ctx : Context
  all : Array[Job]
  mut last_slot : Int32
  /// The job that gets the next operation, so that all go on.
  mut turn : Int32
  /// Operations that belong to no transfer. They run in order, one at a time.
  tasks : @deque.Deque[(Operation, (Reply) -> Unit)]
  mut task_busy : Bool
}

///|
fn Jobs::Jobs(ctx : Context) -> Jobs {
  {
    ctx,
    all: [],
    last_slot: 0,
    turn: 0,
    tasks: @deque.Deque([]),
    task_busy: false,
  }
}

///|
fn Jobs::new_slot(self : Jobs) -> Int32 {
  self.last_slot += 1
  self.last_slot
}

///|
fn Jobs::add_task(
  self : Jobs,
  operation : Operation,
  done : (Reply) -> Unit,
) -> Unit {
  self.tasks.push_back((operation, done))
}

///|
fn Jobs::is_full(self : Jobs) -> Bool {
  self.all.length() + self.tasks.length() >= self.ctx.limits.jobs
}

///|
fn Jobs::is_idle(self : Jobs) -> Bool {
  self.all.length() == 0 && self.tasks.length() == 0
}

///|
fn Job::id(self : Job) -> Int32 {
  match self {
    Sending(job) => job.tally.id
    Receiving(job) => job.tally.id
    Removing(job) => job.tally.id
  }
}

///|
/// Over for the peer and the user. A file may still have to be closed.
fn Job::is_over(self : Job) -> Bool {
  match self {
    Sending(job) => job.over
    Receiving(job) => job.over
    Removing(job) => job.over
  }
}

///|
fn Job::slot(self : Job) -> Int32? {
  match self {
    Sending(job) => Some(job.slot)
    Receiving(job) => Some(job.slot)
    Removing(_) => None
  }
}

///|
fn Jobs::find(self : Jobs, id : Int32) -> Job? {
  for job in self.all {
    if job.id() == id && !job.is_over() {
      return Some(job)
    }
  }
  None
}

///|
fn Jobs::sending(self : Jobs, id : Int32) -> SendJob? {
  match self.find(id) {
    Some(Sending(job)) => Some(job)
    _ => None
  }
}

///|
fn Jobs::receiving(self : Jobs, id : Int32) -> ReceiveJob? {
  match self.find(id) {
    Some(Receiving(job)) => Some(job)
    _ => None
  }
}

///|
fn Jobs::forget_finished(self : Jobs) -> Unit {
  let before = self.all.length()
  self.all.retain(job => {
    match job {
      Sending(job) => !(job.state is Gone)
      Receiving(job) => !(job.state is Gone)
      Removing(job) => !job.over
    }
  })
  if self.all.length() != before {
    self.turn = 0
  }
}

///|
fn Jobs::next(self : Jobs, read : Bool) -> (Int32, Operation)? {
  if !self.task_busy && self.tasks.front() is Some((operation, _)) {
    self.task_busy = true
    return Some((0, operation))
  }
  let count = self.all.length()
  for i in 0..<count {
    let index = (self.turn + i) % count
    // By age: a peer that carries out one after the other waits for its first.
    if index >= self.ctx.limits.active {
      continue
    }
    let (slot, wish) = match self.all[index] {
      Sending(job) => (job.slot, job.wish(self.ctx.limits))
      Receiving(job) => (job.slot, job.wish())
      Removing(_) => continue
    }
    guard wish is Some(operation) else { continue }
    if operation is ReadSource(..) && !read {
      continue
    }
    match self.all[index] {
      Sending(job) => job.busy = true
      Receiving(job) => {
        job.busy = true
        if operation is OpenTarget(_, ..) && self.is_written(job) {
          job.reply(Failed("another transfer writes this file"), self.ctx)
          self.forget_finished()
          return self.next(read)
        }
      }
      Removing(_) => ()
    }
    self.turn = (index + 1) % count
    return Some((slot, operation))
  }
  None
}

///|
/// Whether another job has the target of `this` open. The disk may ignore case.
fn Jobs::is_written(self : Jobs, this : ReceiveJob) -> Bool {
  let path = this.place()
  let path = "\{path.folder}/\{path.parts.join("/")}".to_lower()
  self.all
  .iter()
  .any(job => {
    guard job is Receiving(other) && other.slot != this.slot else {
      return false
    }
    guard other.open || (other.busy && other.state is Opening) else {
      return false
    }
    let place = other.place()
    "\{place.folder}/\{place.parts.join("/")}".to_lower() == path
  })
}

///|
fn Jobs::complete(self : Jobs, slot : Int32, reply : Reply) -> Unit {
  if slot == 0 {
    if self.task_busy && self.tasks.pop_front() is Some((_, done)) {
      self.task_busy = false
      done(reply)
    }
    return
  }
  for job in self.all {
    guard job.slot() == Some(slot) else { continue }
    match job {
      Sending(job) if job.busy => job.reply(reply, self.ctx)
      Receiving(job) if job.busy => job.reply(reply, self.ctx)
      _ => ()
    }
    break
  }
  self.forget_finished()
}

///|
/// Ends a transfer without telling the peer.
fn Job::stop(self : Job, discard~ : Bool) -> Unit {
  match self {
    Sending(job) => job.stop()
    Receiving(job) => job.stop(discard~)
    Removing(job) => job.over = true
  }
}

///|
/// The connection is gone. Unfinished files are kept, to be continued.
fn Jobs::stop(self : Jobs) -> Unit {
  for job in self.all {
    job.stop(discard=false)
  }
  let running = if self.task_busy { self.tasks.pop_front() } else { None }
  self.tasks.clear()
  if running is Some((operation, _)) {
    self.tasks.push_back((operation, _ => ()))
  }
  self.forget_finished()
}

///|
fn Jobs::progress(self : Jobs, now : Int64) -> Array[Progress] {
  let all = []
  for job in self.all {
    if job.is_over() {
      continue
    }
    all.push(
      match job {
        Sending(job) => {
          let offset = if job.open && !(job.state is ClosingFile) {
            job.offset
          } else {
            0
          }
          job.tally.progress(job.file, offset, now)
        }
        Receiving(job) => {
          let offset = if job.open && !(job.state is Dropping(_)) {
            job.offset
          } else {
            0
          }
          job.tally.progress(job.file, offset, now)
        }
        Removing(job) =>
          job.tally.progress(job.sent.front().unwrap_or(0), 0, now)
      },
    )
  }
  all
}
