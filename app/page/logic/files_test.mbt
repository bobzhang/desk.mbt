///|
fn files_said(message : @link.FilesToPage) -> @logic.Msg {
  Received(Files(message))
}

///|
fn asked(message : @link.FilesFromPage) -> @logic.Action {
  Send(Files(message))
}

///|
fn rows(count : Int32, folders~ : Int32 = 0) -> Array[@link.Row] {
  Array::makei(count, i => {
    let row : @link.Row = {
      name: "\{i}",
      folder: i < folders,
      size: Some(1),
      modified: 0,
    }
    row
  })
}

///|
fn listing(
  side : @link.Side,
  list : Int32,
  rows : Int32,
  path~ : String = "/x",
) -> @logic.Msg {
  files_said(Folder(side, list~, path~, rows~, has_up=true, hidden=false))
}

///|
/// The panel is open, with two folders and eight files on both sides.
fn browsing() -> @logic.Model {
  play(session(), [
    Files(Pressed),
    files_said(State(Ready)),
    listing(Here, 1, 10, path="/here"),
    listing(There, 1, 10, path="/there"),
    files_said(Rows(Here, list=1, first=0, rows=rows(10, folders=2))),
    files_said(Rows(There, list=1, first=0, rows=rows(10, folders=2))),
  ]).0
}

///|
let transfer : @link.Transfer = {
  id: 1,
  upload: false,
  name: "photos",
  items: 1,
  items_done: 0,
  into: "/here",
  stage: Running,
  done: 0,
  skipped: 0,
  failed: 0,
  bytes: 0,
  total: None,
  speed: 0,
  current: "",
  question: None,
  problems: [],
  more_problems: 0,
  can_continue: false,
}

///|
test "the panel opens a connection and hiding it ends that" {
  let (model, actions) = play(session(), [Files(Pressed)])
  assert_eq(actions, [asked(Open), Focus("files")])
  assert_true(model.files.state is Connecting)
  let (model, actions) = play(model, [files_said(State(Ready))])
  assert_eq(actions, [Focus("files-there")])
  let (model, actions) = play(model, [Files(Pressed)])
  assert_eq(actions, [Focus("picture"), asked(Close)])
  assert_false(model.files.shown)
}

///|
test "copying goes on without the panel, which then closes the connection" {
  let (model, actions) = play(browsing(), [
    files_said(Transfers([{ ..transfer, bytes: 50, total: Some(200), }])),
    Files(Pressed),
  ])
  assert_eq(actions, [Focus("picture")])
  assert_eq(model.files.label(), "Files: 25%")
  let question : @link.Question = {
    job: 1,
    file: 0,
    name: "a",
    size: 1,
    modified: 0,
    existing_size: 1,
    existing_modified: 0,
  }
  let (asking, _) = play(model, [
    files_said(Transfers([{ ..transfer, question: Some(question), }])),
  ])
  assert_eq(asking.files.label(), "Files: question")
  let (model, actions) = play(model, [
    files_said(Transfers([{ ..transfer, stage: Over, failed: 1, }])),
  ])
  assert_eq(actions, [asked(Show(Here, Again)), asked(Close)])
  assert_eq(model.files.label(), "Files: unfinished")
}

///|
test "logging in for files" {
  let (model, actions) = play(session(), [
    Files(Pressed),
    files_said(State(NeedPassword(wrong=false))),
    Files(Login(password="")),
    Files(Login(password="p")),
  ])
  assert_eq(actions[2:], [
    AskAgain("files-password"),
    Focus("files-password"),
    asked(Login(password="p")),
    Focus("files"),
  ])
  assert_true(model.files.state is LoggingIn)
  let (_, actions) = play(model, [
    files_said(State(NeedCode(wrong=false))),
    Files(Code(code=" ")),
    Files(Code(code="123 456")),
  ])
  assert_eq(actions, [
    AskAgain("files-code"),
    Focus("files-code"),
    asked(Code(code="123456")),
    Focus("files"),
  ])
  let (model, actions) = play(model, [Files(Ask)])
  assert_eq(actions, [asked(Login(password="")), Focus("files")])
  assert_true(model.files.state is WaitingForApproval)
  // The session itself is not affected.
  assert_true(model.is_watching())
}

///|
test "a long list is asked for and kept in pieces" {
  let (model, actions) = play(browsing(), [
    listing(There, 2, 50_000, path="/long"),
  ])
  assert_eq(actions, [Reveal(There, 0), asked(Look(There, list=2, first=0))])
  // Not twice.
  let (model, actions) = play(model, [Files(Scrolled(There, top=5))])
  assert_eq(actions, [])
  let (model, actions) = play(model, [Files(Scrolled(There, top=390))])
  assert_eq(actions, [
    asked(Look(There, list=2, first=200)),
    asked(Look(There, list=2, first=400)),
  ])
  assert_eq(model.files.there.drawn(), (384, 444))
  let mut model = model
  for piece in 0..<20 {
    model = play(model, [
        Files(Scrolled(There, top=piece * 200)),
        files_said(Rows(There, list=2, first=piece * 200, rows=rows(200))),
        // Late, about another list.
        files_said(Rows(There, list=1, first=piece * 200, rows=[])),
      ]).0
  }
  let there = model.files.there
  assert_eq(there.pieces.length(), 6)
  assert_true(there.row(19 * 200) is Some(_))
  assert_true(there.row(0) is None)
  let (model, _) = play(model, [Files(Scrolled(There, top=49_999))])
  assert_eq(model.files.there.drawn(), (49_993, 50_000))
}

///|
test "selecting and copying" {
  let (model, actions) = play(browsing(), [
    Files(RowPressed(There, 2, Only)),
    Files(RowPressed(There, 5, Toggle)),
    Files(RowPressed(There, 3, Toggle)),
    Files(RowPressed(There, 99, Only)),
    Files(CopyPressed(Here)),
    Files(CopyPressed(There)),
    Files(CopyPressed(There)),
  ])
  assert_eq(actions.filter(action => action is Send(_)), [
    asked(Copy(from=There, list=1, rows=[(2, 3), (5, 5)], into=1)),
  ])
  assert_eq(model.files.there.picked(), 0)
  let picks = (presses : Array[(Int32, @logic.Pick)]) => {
    play(
      browsing(),
      presses.map(press => @logic.Msg::Files(RowPressed(Here, press.0, press.1))),
    ).0.files.here.picks
  }
  assert_eq(picks([(4, @logic.Pick::Only), (1, Extend)]), [(1, 4)])
  assert_eq(picks([(4, @logic.Pick::Only), (1, Extend), (6, Extend)]), [(4, 6)])
  // Out of the middle, and in again.
  assert_eq(picks([(1, @logic.Pick::Only), (5, Extend), (3, Toggle)]), [
    (1, 2),
    (4, 5),
  ])
  assert_eq(
    picks([(1, @logic.Pick::Only), (5, Extend), (3, Toggle), (3, Toggle)]),
    [(1, 5)],
  )
  assert_eq(picks([(1, @logic.Pick::Only), (1, Toggle)]), [])
}

///|
test "the keyboard in a list" {
  let key = (key, shift, command) => {
    guard @logic.list_key(key, shift~, command~, page=5) is Some(key) else {
      abort("no key")
    }
    @logic.Msg::Files(Moved(Here, key))
  }
  let down = key("ArrowDown", false, false)
  // The first one stays where the cursor is.
  let (model, actions) = play(browsing(), [down])
  assert_eq(model.files.here.picks, [(0, 0)])
  assert_eq(actions, [Reveal(Here, 0)])
  let (model, _) = play(model, [
    down,
    key("ArrowDown", true, false),
    key("PageDown", true, false),
  ])
  assert_eq(model.files.here.picks, [(1, 6)])
  let (model, _) = play(model, [key("End", false, false)])
  assert_eq(model.files.here.picks, [(9, 9)])
  let (_, actions) = play(model, [key("Enter", false, false)])
  assert_eq(actions, [])
  let (model, actions) = play(model, [
    key("Home", false, false),
    key("Enter", false, false),
    key("Backspace", false, false),
  ])
  assert_eq(actions[1:], [
    asked(Show(Here, Into(list=1, row=0))),
    asked(Show(Here, Up)),
  ])
  let (model, _) = play(model, [key("a", false, true)])
  assert_eq(model.files.here.picked(), 10)
  let (model, _) = play(model, [key(" ", false, false)])
  assert_eq(model.files.here.picks, [(1, 9)])
  assert_true(@logic.list_key("c", shift=false, command=true, page=5) is None)
  assert_true(
    @logic.list_key("Tab", shift=false, command=false, page=5) is None,
  )
  // Nothing to stand on.
  let (_, actions) = play(model, [
    listing(Here, 2, 0),
    down,
    key("a", false, true),
  ])
  assert_eq(actions, [Reveal(Here, 0)])
}

///|
test "reading a folder again keeps the place but no selection" {
  let (model, _) = play(browsing(), [
    Files(RowPressed(Here, 9, Only)),
    listing(Here, 2, 5, path="/here"),
  ])
  let here = model.files.here
  assert_eq((here.cursor, here.picks, here.pieces.length()), (4, [], 0))
  // A selection keeps a finished transfer from doing that by itself.
  let ends = [
    files_said(Transfers([transfer])),
    files_said(Transfers([{ ..transfer, stage: Over, }])),
  ]
  let (_, actions) = play(model, ends)
  assert_eq(actions, [asked(Show(Here, Again))])
  let (_, actions) = play(model, [Files(RowPressed(Here, 0, Only)), ..ends])
  assert_eq(actions, [Focus("files-here")])
}

///|
test "a question is answered once" {
  let question : @link.Question = {
    job: 3,
    file: 7,
    name: "a",
    size: 1,
    modified: 0,
    existing_size: 1,
    existing_modified: 0,
  }
  let asking = { ..transfer, question: Some(question), }
  let (model, actions) = play(browsing(), [
    files_said(Transfers([asking])),
    Files(Answered(asking, question, overwrite=true, all=false)),
  ])
  assert_eq(actions, [
    asked(Answer(transfer=1, job=3, file=7, overwrite=true, all=false)),
    Focus("files-transfers"),
  ])
  assert_false(model.files.asks())
}

///|
test "a new folder needs a name" {
  let (model, actions) = play(browsing(), [
    Files(NewFolderPressed(There)),
    Files(Named(" ")),
  ])
  assert_eq(actions, [AskAgain("files-name"), Focus("files-name")])
  let (left, actions) = play(model, [Files(NamingCancelled)])
  assert_eq(actions, [Focus("files-there")])
  assert_true(left.files.naming is None)
  let (model, actions) = play(model, [Files(Named("new"))])
  assert_eq(actions, [
    asked(CreateFolder(There, name="new")),
    Focus("files-there"),
  ])
  let (model, _) = play(model, [files_said(Trouble(There, "no permission"))])
  assert_eq(model.files.there.trouble, "no permission")
}

///|
let removal : @link.Removal = {
  id: 5,
  side: There,
  folder: "/there",
  computer: "far",
  items: [{ name: "photos", kind: Folder, files: 12, }],
  count: 1,
  files: 12,
  trash: false,
  stage: Asking,
  done: 0,
  total: 0,
  problems: [],
  more_problems: 0,
}

///|
test "one thing gets another name" {
  let (_, actions) = play(browsing(), [
    Files(RenamePressed(There)),
    Files(RowPressed(There, 2, Only)),
    Files(RowPressed(There, 3, Toggle)),
    Files(RenamePressed(There)),
  ])
  assert_false(actions.contains(Focus("files-name")))
  let (model, actions) = play(browsing(), [
    Files(RowPressed(There, 3, Only)),
    Files(Moved(There, Rename)),
  ])
  assert_eq(actions.last(), Some(Focus("files-name")))
  assert_true(model.files.naming is Some(Rename(There, row=3, name="3", ..)))
  let (_, actions) = play(model, [Files(Named("x"))])
  assert_eq(actions, [
    asked(Rename(There, list=1, row=3, name="x")),
    Focus("files-there"),
  ])
  let (_, actions) = play(model, [Files(Named("3"))])
  assert_eq(actions, [Focus("files-there")])
  // What is in this row now may be something else.
  let (model, _) = play(model, [listing(There, 2, 10, path="/there")])
  assert_true(model.files.naming is None)
}

///|
test "removing needs an answer, and the easy one is no" {
  let (model, actions) = play(browsing(), [
    Files(RemovePressed(There)),
    Files(RowPressed(There, 1, Only)),
    Files(Moved(There, Remove)),
  ])
  assert_eq(actions, [
    Focus("files-there"),
    asked(Remove(There, list=1, rows=[(1, 1)])),
    Focus("files-there"),
  ])
  // Not without a question.
  let (_, actions) = play(model, [Files(RemovalConfirmed(5))])
  assert_eq(actions, [])
  let (model, actions) = play(model, [
    files_said(Removing(Some({ ..removal, stage: Counting, }))),
    Files(RemovalConfirmed(5)),
    files_said(Removing(Some(removal))),
    files_said(Removing(Some(removal))),
    Files(RemovalConfirmed(4)),
  ])
  assert_eq(actions, [Focus("files-keep")])
  let (kept, actions) = play(model, [Files(RemovalEnded(5))])
  assert_eq(actions, [asked(EndRemoval(5)), Focus("files-there")])
  assert_eq(kept.files.removal, None)
  let (model, actions) = play(model, [
    Files(RemovalConfirmed(5)),
    Files(RemovalConfirmed(5)),
  ])
  assert_eq(actions, [asked(ConfirmRemoval(5)), Focus("files-there")])
  assert_true(model.files.is_busy())
  // It goes on without the panel, which then closes the connection.
  let (model, actions) = play(model, [Files(Pressed)])
  assert_eq(actions, [Focus("picture")])
  assert_eq(model.files.label(), "Files: removing")
  let (_, actions) = play(model, [files_said(Removing(None))])
  assert_eq(actions, [asked(Close)])
}

///|
test "hiding the panel is no" {
  let (model, actions) = play(browsing(), [
    files_said(Removing(Some(removal))),
    Files(Pressed),
  ])
  assert_eq(actions, [
    Focus("files-keep"),
    Focus("picture"),
    asked(EndRemoval(5)),
    asked(Close),
  ])
  assert_eq(model.files.removal, None)
}

///|
test "what went wrong is still there after reading again" {
  let (model, _) = play(browsing(), [
    files_said(Trouble(There, "no permission")),
    listing(There, 2, 10, path="/there"),
  ])
  assert_eq(model.files.there.trouble, "no permission")
  let (model, _) = play(model, [listing(There, 3, 10, path="/else")])
  assert_eq(model.files.there.trouble, "")
}

///|
test "how removing is asked about" {
  let texts = removal => {
    "\{@logic.removal_question(removal)} \{@logic.removal_warning(removal)}"
  }
  assert_eq(
    texts(removal),
    "Delete for good on the other machine, “far”: the folder “photos” with 12 files in it? This cannot be undone.",
  )
  let here = { ..removal, side: Here, computer: "", trash: true, }
  assert_eq(
    texts({ ..here, items: [{ name: "a", kind: Link, files: 0, }], files: 0, }),
    "Move to the Trash on this computer: the link “a”, not what it leads to? You can put it back from there.",
  )
  assert_eq(
    texts({ ..here, trash: false, count: 3, files: 1, }),
    "Delete for good on this computer: these 3 items, with 1 file in folders? There is no Trash for this folder. This cannot be undone.",
  )
  assert_eq(
    @logic.removal_item({ name: "b", kind: Folder, files: 0, }),
    "the folder “b”, which holds no files",
  )
  let key = (name, command) => {
    @logic.list_key(name, shift=false, command~, page=10)
  }
  assert_eq(key("Backspace", true), Some(Remove))
  assert_eq(key("Backspace", false), Some(Up))
  assert_eq(key("Delete", false), Some(Remove))
  assert_eq(key("F2", false), Some(Rename))
}

///|
test "the next session starts without the panel" {
  let (model, _) = play(browsing(), [
    Received(Status(Idle(error="gone"))),
    watching(),
  ])
  assert_eq(model.files, @logic.Files())
  let (model, _) = play(model, [
    Received(Allowed(sound=true, clipboard=true, files=false)),
  ])
  assert_false(model.files.allowed)
}

///|
test "sizes and transfers in words" {
  let sizes = [0.0, 1, 999, 1000, 1240, 9960, 999_499, 999_500, 5.0e9, 3.0e18]
  assert_eq(sizes.map(@logic.size_text), [
    "0 bytes", "1 byte", "999 bytes", "1 KB", "1.2 KB", "10 KB", "999 KB", "1 MB",
    "5 GB", "3000 PB",
  ])
  assert_eq(@logic.percent(0, 0), 100)
  assert_eq(@logic.percent(999, 1000), 99)
  assert_eq(
    @logic.transfer_text({
      ..transfer,
      bytes: 1500,
      total: Some(3000),
      speed: 1000,
      skipped: 2,
    }),
    "1.5 KB of 3 KB, 1 KB/s, 2 skipped",
  )
  assert_eq(
    @logic.transfer_text({ ..transfer, stage: Over, done: 1, failed: 3, }),
    "Done: 1 file, 3 failed",
  )
  assert_eq(
    @logic.transfer_name({ ..transfer, items: 3, }),
    "photos and 2 more",
  )
}
