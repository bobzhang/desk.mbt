///|
/// Rows drawn at once, more than a list is high. The rest of a long list exists
/// only as empty space.
pub const DRAWN : Int32 = 60

///|
/// How many pieces of `@link.ROWS` rows a side keeps.
const MAX_PIECES : Int32 = 6

///|
/// How many separate groups of rows can be selected, so that a message about them
/// fits what the native side takes.
const MAX_GROUPS : Int32 = 1000

///|
/// What the panel for files shows.
#derive(Eq, Debug)
pub(all) struct Files {
  /// Whether the machine lets us.
  allowed : Bool
  shown : Bool
  state : @link.FilesState
  hidden : Bool
  here : Pane
  there : Pane
  /// The side that is asked for the name of a new folder.
  naming : @link.Side?
  transfers : Array[@link.Transfer]
}

///|
/// One side's list.
#derive(Eq, Debug)
pub(all) struct Pane {
  /// 0 before the first listing.
  list : Int32
  path : String
  count : Int32
  has_up : Bool
  /// The rows we have, by the number of their piece.
  pieces : Map[Int32, Array[@link.Row]]
  /// Pieces on their way.
  asked : Array[Int32]
  /// The first row in sight.
  top : Int32
  /// The row that the keyboard is at.
  cursor : Int32
  /// Where a selection with Shift began.
  anchor : Int32
  /// Selected rows as first and last ones, in order and never touching.
  picks : Array[(Int32, Int32)]
  trouble : String
}

///|
pub fn Pane::Pane() -> Pane {
  {
    list: 0,
    path: "",
    count: 0,
    has_up: false,
    pieces: Map([]),
    asked: [],
    top: 0,
    cursor: 0,
    anchor: 0,
    picks: [],
    trouble: "",
  }
}

///|
pub fn Files::Files() -> Files {
  {
    allowed: true,
    shown: false,
    state: Closed(error=""),
    hidden: false,
    here: Pane(),
    there: Pane(),
    naming: None,
    transfers: [],
  }
}

///|
pub(all) enum FilesMsg {
  Pressed
  /// Connects again after an end.
  Again
  Login(password~ : String)
  Ask
  Code(code~ : String)
  Show(@link.Side, @link.Where)
  HiddenPressed
  Scrolled(@link.Side, top~ : Int32)
  RowPressed(@link.Side, Int32, Pick)
  RowOpened(@link.Side, Int32)
  Moved(@link.Side, Move)
  CopyPressed(@link.Side)
  /// Asks for the name of a new folder, or no longer.
  Naming(@link.Side?)
  Named(@link.Side, name~ : String)
  Answered(@link.Transfer, @link.Question, overwrite~ : Bool, all~ : Bool)
  CancelPressed(Int32)
  ContinuePressed(Int32)
  ForgetPressed(Int32)
}

///|
/// What pressing a row does to the selection.
#derive(Eq, Debug)
pub(all) enum Pick {
  Only
  Toggle
  /// From where the selection began to this row.
  Extend
}

///|
/// What a key does in a list.
#derive(Eq, Debug)
pub(all) enum Move {
  By(Int32, shift~ : Bool)
  Open
  Up
  Toggle
  All
}

///|
/// The meaning of a key in a list, if it has one. `page` is how many rows are in
/// sight.
pub fn list_key(
  key : String,
  shift~ : Bool,
  command~ : Bool,
  page~ : Int32,
) -> Move? {
  let far = 1 << 30
  match key {
    "a" | "A" if command => Some(All)
    "ArrowUp" if command => Some(Up)
    "ArrowDown" if command => Some(Open)
    _ if command => None
    "ArrowUp" => Some(By(-1, shift~))
    "ArrowDown" => Some(By(1, shift~))
    "PageUp" => Some(By(-(page - 1).max(1), shift~))
    "PageDown" => Some(By((page - 1).max(1), shift~))
    "Home" => Some(By(-far, shift~))
    "End" => Some(By(far, shift~))
    "Enter" => Some(Open)
    "Backspace" => Some(Up)
    " " => Some(Toggle)
    _ => None
  }
}

///|
pub fn Files::pane(self : Files, side : @link.Side) -> Pane {
  match side {
    Here => self.here
    There => self.there
  }
}

///|
fn Files::with_pane(self : Files, side : @link.Side, pane : Pane) -> Files {
  match side {
    Here => { ..self, here: pane, }
    There => { ..self, there: pane, }
  }
}

///|
/// The id of a side's list in the page.
pub fn list_id(side : @link.Side) -> String {
  match side {
    Here => "files-here"
    There => "files-there"
  }
}

///|
pub fn Files::is_ready(self : Files) -> Bool {
  self.state is Ready
}

///|
/// Whether something is copied or waits for its turn.
pub fn Files::is_busy(self : Files) -> Bool {
  self.transfers.iter().any(transfer => transfer.stage is (Waiting | Running))
}

///|
/// The first question that waits for an answer.
pub fn Files::asks(self : Files) -> Bool {
  self.transfers.iter().any(transfer => transfer.question is Some(_))
}

///|
/// The label of the button in the toolbar, which also tells how it goes while the
/// panel is hidden.
pub fn Files::label(self : Files) -> String {
  if self.shown {
    "Files"
  } else if self.asks() {
    "Files: question"
  } else if self.is_busy() {
    let mut bytes = 0.0
    let mut total = 0.0
    for transfer in self.transfers {
      if transfer.stage is (Waiting | Running) {
        guard transfer.total is Some(all) else { return "Files: copying" }
        bytes += transfer.bytes
        total += all
      }
    }
    "Files: \{percent(bytes, total)}%"
  } else if self.transfers
    .iter()
    .any(transfer => transfer.stage is Interrupted || transfer.failed > 0) {
    "Files: unfinished"
  } else {
    "Files"
  }
}

///|
/// Whole percent. 100 only when nothing is missing.
pub fn percent(bytes : Double, total : Double) -> Int32 {
  if bytes >= total {
    100
  } else {
    (bytes * 100 / total).to_int().clamp(min=0, max=99)
  }
}

///|
pub fn Files::update(self : Files, msg : FilesMsg) -> (Files, Array[Action]) {
  match msg {
    Pressed => if self.shown { self.hide() } else { self.show() }
    Again => self.connect()
    Login(password="") => (self, [Focus("files-password")])
    Login(password~) =>
      ({ ..self, state: LoggingIn, }, [send(Login(password~)), Focus("files")])
    Ask =>
      (
        { ..self, state: WaitingForApproval, },
        [send(Login(password="")), Focus("files")],
      )
    Code(code~) => {
      let code = without_spaces(code)
      if code == "" {
        (self, [Focus("files-code")])
      } else {
        ({ ..self, state: LoggingIn, }, [send(Code(code~)), Focus("files")])
      }
    }
    Show(side, place) => {
      // Asking again is a way to get rid of an old trouble.
      let pane = { ..self.pane(side), trouble: "", }
      (self.with_pane(side, pane), [send(Show(side, place))])
    }
    HiddenPressed => {
      let hidden = !self.hidden
      ({ ..self, hidden, }, [send(Hidden(hidden))])
    }
    Scrolled(side, top~) => self.look(side, { ..self.pane(side), top, })
    RowPressed(side, row, pick) => {
      let pane = self.pane(side)
      guard row < pane.count else { return (self, []) }
      (self.with_pane(side, pane.press(row, pick)), [Focus(list_id(side))])
    }
    RowOpened(side, row) => (self, self.open_row(side, row))
    Moved(side, key) => self.move_cursor(side, key)
    CopyPressed(side) => self.copy(side)
    Naming(Some(_) as side) =>
      ({ ..self, naming: side, }, [AskAgain("files-name")])
    Naming(None) => {
      let id = match self.naming {
        Some(side) => list_id(side)
        None => "files"
      }
      ({ ..self, naming: None, }, [Focus(id)])
    }
    Named(side, name~) =>
      if name.trim() == "" {
        (self, [Focus("files-name")])
      } else {
        let pane = { ..self.pane(side), trouble: "", }
        (
          { ..self.with_pane(side, pane), naming: None, },
          [send(CreateFolder(side, name~)), Focus(list_id(side))],
        )
      }
    Answered(transfer, question, overwrite~, all~) => {
      // The next question must not come under the same press.
      let transfers = self.transfers.map(other => {
        if other.id == transfer.id {
          { ..other, question: None, }
        } else {
          other
        }
      })
      (
        { ..self, transfers, },
        [
          send(
            Answer(
              transfer=transfer.id,
              job=question.job,
              file=question.file,
              overwrite~,
              all~,
            ),
          ),
          Focus("files-transfers"),
        ],
      )
    }
    CancelPressed(transfer) =>
      (self, [send(Cancel(transfer~)), Focus("files-transfers")])
    ContinuePressed(transfer) =>
      (self, [send(Continue(transfer~)), Focus("files-transfers")])
    ForgetPressed(transfer) =>
      (self, [send(Forget(transfer~)), Focus("files-transfers")])
  }
}

///|
fn send(message : @link.FilesFromPage) -> Action {
  Send(Files(message))
}

///|
fn Files::show(self : Files) -> (Files, Array[Action]) {
  let files = { ..self, shown: true, }
  match self.state {
    Closed(_) => files.connect()
    NeedPassword(_) => (files, [Focus("files-password")])
    NeedCode(_) => (files, [Focus("files-code")])
    Ready => (files, [Focus(list_id(There))])
    _ => (files, [Focus("files")])
  }
}

///|
fn Files::connect(self : Files) -> (Files, Array[Action]) {
  // The native side answers with the state.
  ({ ..self, state: Connecting, }, [send(Open), Focus("files")])
}

///|
/// Copying goes on without the panel. Without that there is no use for a
/// connection.
fn Files::hide(self : Files) -> (Files, Array[Action]) {
  let actions = [Focus("picture")]
  if !(self.is_ready() && self.is_busy()) {
    actions.push(send(Close))
  }
  ({ ..self, shown: false, naming: None, }, actions)
}

///|
/// Selects by mouse.
fn Pane::press(self : Pane, row : Int32, pick : Pick) -> Pane {
  match pick {
    Only => { ..self, cursor: row, anchor: row, picks: [(row, row)], }
    Toggle => {
      let picks = toggle(self.picks, row)
      let picks = if picks.length() > MAX_GROUPS { self.picks } else { picks }
      { ..self, cursor: row, anchor: row, picks, }
    }
    Extend => {
      let picks = [(self.anchor.min(row), self.anchor.max(row))]
      { ..self, cursor: row, picks, }
    }
  }
}

///|
/// The rows with this one selected, or not any more.
fn toggle(picks : Array[(Int32, Int32)], row : Int32) -> Array[(Int32, Int32)] {
  let all = []
  let mut first = row
  let mut last = row
  let mut was_in = false
  for pick in picks {
    let (from, to) = pick
    if from <= row && row <= to {
      was_in = true
      if from < row {
        all.push((from, row - 1))
      }
      if row < to {
        all.push((row + 1, to))
      }
    } else if to == row - 1 {
      first = from
    } else if from == row + 1 {
      last = to
    } else {
      all.push(pick)
    }
  }
  if !was_in {
    all.push((first, last))
    all.sort_by((a, b) => a.0.compare(b.0))
  }
  all
}

///|
pub fn Pane::is_picked(self : Pane, row : Int32) -> Bool {
  self.picks.iter().any(pick => pick.0 <= row && row <= pick.1)
}

///|
pub fn Pane::picked(self : Pane) -> Int32 {
  let mut count = 0
  for pick in self.picks {
    count += pick.1 - pick.0 + 1
  }
  count
}

///|
/// The row, if it is here already.
pub fn Pane::row(self : Pane, row : Int32) -> @link.Row? {
  guard self.pieces.get(row / @link.ROWS) is Some(rows) else { return None }
  rows.get(row % @link.ROWS)
}

///|
/// The rows to draw, from the first up to the second.
pub fn Pane::drawn(self : Pane) -> (Int32, Int32) {
  // A few above, so that slow scrolling shows no gaps.
  let first = (self.top - 6).max(0)
  (first, (first + DRAWN).min(self.count))
}

///|
/// Asks for what is to be drawn and missing.
fn Files::look(
  self : Files,
  side : @link.Side,
  pane : Pane,
) -> (Files, Array[Action]) {
  let actions = []
  let asked = pane.asked.copy()
  let (first, end) = pane.drawn()
  if first < end {
    for piece in (first / @link.ROWS)..<=((end - 1) / @link.ROWS) {
      if !pane.pieces.contains(piece) && !asked.contains(piece) {
        asked.push(piece)
        actions.push(send(Look(side, list=pane.list, first=piece * @link.ROWS)))
      }
    }
  }
  (self.with_pane(side, { ..pane, asked, }), actions)
}

///|
fn Files::open_row(
  self : Files,
  side : @link.Side,
  row : Int32,
) -> Array[Action] {
  let pane = self.pane(side)
  if pane.row(row) is Some({ folder: true, .. }) {
    [send(Show(side, Into(list=pane.list, row~)))]
  } else {
    []
  }
}

///|
fn Files::move_cursor(
  self : Files,
  side : @link.Side,
  key : Move,
) -> (Files, Array[Action]) {
  let pane = self.pane(side)
  match key {
    Up => if pane.has_up { self.update(Show(side, Up)) } else { (self, []) }
    Open => (self, self.open_row(side, pane.cursor))
    _ if pane.count == 0 => (self, [])
    Toggle => (self.with_pane(side, pane.press(pane.cursor, Toggle)), [])
    All => (self.with_pane(side, { ..pane, picks: [(0, pane.count - 1)], }), [])
    By(rows, shift~) => {
      // The first key only shows where one is.
      let row = if pane.picks is [] && !shift && rows is (-1..<=1) {
        pane.cursor
      } else {
        (pane.cursor + rows).clamp(min=0, max=pane.count - 1)
      }
      let pick = if shift { Pick::Extend } else { Only }
      (self.with_pane(side, pane.press(row, pick)), [Reveal(side, row)])
    }
  }
}

///|
/// Copies what is selected on this side to the folder on the other one.
fn Files::copy(self : Files, side : @link.Side) -> (Files, Array[Action]) {
  let pane = self.pane(side)
  let target = self.pane(
    match side {
      Here => There
      There => Here
    },
  )
  guard self.is_ready() && pane.picks.length() > 0 && target.list > 0 else {
    return (self, [])
  }
  // A second press must not copy it twice.
  (
    self.with_pane(side, { ..pane, picks: [], }),
    [
      send(Copy(from=side, list=pane.list, rows=pane.picks, into=target.list)),
      Focus(list_id(side)),
    ],
  )
}

///|
pub fn Files::receive(
  self : Files,
  message : @link.FilesToPage,
) -> (Files, Array[Action]) {
  match message {
    State(state) => {
      let actions = if !self.shown || state == self.state {
        []
      } else {
        match state {
          NeedPassword(_) => [AskAgain("files-password")]
          NeedCode(_) => [AskAgain("files-code")]
          Ready => [Focus(list_id(There))]
          Closed(_) => [Focus("files")]
          _ => []
        }
      }
      let naming = if state is Ready { self.naming } else { None }
      ({ ..self, state, naming, }, actions)
    }
    Folder(side, list~, path~, rows=count, has_up~, hidden~) => {
      let old = self.pane(side)
      let pane = { ..Pane(), list, path, count, has_up, }
      let (pane, actions) = if path == old.path && old.list > 0 {
        // The same folder, read again.
        let last = (count - 1).max(0)
        let cursor = old.cursor.min(last)
        ({ ..pane, top: old.top.min(last), cursor, anchor: cursor, }, [])
      } else {
        (pane, [Reveal(side, 0)])
      }
      let (files, asked) = { ..self, hidden, }.look(side, pane)
      (files, [..actions, ..asked])
    }
    Rows(side, list~, first~, rows~) => {
      let pane = self.pane(side)
      let piece = first / @link.ROWS
      guard list == pane.list && first % @link.ROWS == 0 else {
        return (self, [])
      }
      // Those farthest away go first.
      let near = pane.top / @link.ROWS
      let kept = [ for number, _ in pane.pieces if number != piece => number ]
      kept.sort_by((a, b) => (a - near).abs().compare((b - near).abs()))
      let pieces = Map([(piece, rows)])
      for number in kept.iter().take(MAX_PIECES - 1) {
        pieces[number] = pane.pieces[number]
      }
      let asked = pane.asked.filter(number => number != piece)
      (self.with_pane(side, { ..pane, pieces, asked, }), [])
    }
    Trouble(side, trouble) =>
      (self.with_pane(side, { ..self.pane(side), trouble, }), [])
    Transfers(transfers) => self.follow({ ..self, transfers, })
  }
}

///|
/// Shows what transfers left behind, and leaves when the last one ends while
/// nobody looks.
fn Files::follow(self : Files, next : Files) -> (Files, Array[Action]) {
  let actions = []
  for side in [@link.Side::Here, There] {
    let pane = next.pane(side)
    let ended = next.transfers
      .iter()
      .any(transfer => {
        transfer.upload == (side is There) &&
        transfer.into == pane.path &&
        !(transfer.stage is (Waiting | Running)) &&
        self.transfers
        .iter()
        .any(old => old.id == transfer.id && old.stage is (Waiting | Running))
      })
    // A new listing would lose the selection.
    if ended && next.is_ready() && pane.picks is [] {
      actions.push(send(Show(side, Again)))
    }
  }
  if !next.shown && self.is_busy() && !next.is_busy() && next.is_ready() {
    actions.push(send(Close))
  }
  (next, actions)
}

///|
/// Sizes like Finder's: "1.2 MB".
pub fn size_text(bytes : Double) -> String {
  if bytes < 1000 {
    return if bytes == 1 { "1 byte" } else { "\{bytes.to_int()} bytes" }
  }
  let mut value = bytes / 1000
  let mut unit = 0
  let units = ["KB", "MB", "GB", "TB", "PB"]
  while value >= 999.5 && unit < units.length() - 1 {
    value = value / 1000
    unit += 1
  }
  let number = if value < 9.95 {
    let tenths = (value * 10).round().to_int()
    if tenths % 10 == 0 {
      "\{tenths / 10}"
    } else {
      "\{tenths / 10}.\{tenths % 10}"
    }
  } else {
    "\{value.round().to_int64()}"
  }
  "\{number} \{units[unit]}"
}

///|
/// One line on how a transfer goes.
pub fn transfer_text(transfer : @link.Transfer) -> String {
  let parts = []
  let files = count => if count == 1 { "1 file" } else { "\{count} files" }
  match transfer.stage {
    Waiting => parts.push("Waiting")
    Running => {
      let copied = size_text(transfer.bytes)
      parts.push(
        match transfer.total {
          Some(total) => "\{copied} of \{size_text(total)}"
          None => copied
        },
      )
      if transfer.question is Some(_) {
        parts.push("waiting for your answer")
      } else if transfer.speed > 0 {
        parts.push("\{size_text(transfer.speed)}/s")
      }
    }
    Interrupted => parts.push("Interrupted")
    Cancelled => parts.push("Cancelled")
    Over => parts.push("Done: \{files(transfer.done)}")
  }
  if transfer.skipped > 0 {
    parts.push("\{transfer.skipped} skipped")
  }
  if transfer.failed > 0 {
    parts.push("\{transfer.failed} failed")
  }
  parts.join(", ")
}

///|
/// "photos and 3 more".
pub fn transfer_name(transfer : @link.Transfer) -> String {
  if transfer.items > 1 {
    "\{transfer.name} and \{transfer.items - 1} more"
  } else {
    transfer.name
  }
}
