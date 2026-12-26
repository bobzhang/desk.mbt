///|
/// The two sides of the panel for files: this computer and the machine.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum Side {
  Here
  There
}

///|
/// Which folder a side should show.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum Where {
  Home
  Up
  /// The same one, read anew.
  Again
  /// The folder in this row of a listing.
  Into(list~ : Int32, row~ : Int32)
  /// What the user typed.
  Path(String)
}

///|
/// What the page wants done about files.
///
/// Rows are named by their number in a listing, never by a name: names come from
/// the machine, and there can be more than fit in one message.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FilesFromPage {
  /// Connects a second time, for files, to the machine being watched.
  Open
  /// Ends that connection. Unfinished files stay, to be continued.
  Close
  /// Like the messages of the same names in `FromPage`, for this connection.
  Login(password~ : String)
  Code(code~ : String)
  Show(Side, Where)
  /// Whether both sides show hidden files.
  Hidden(Bool)
  /// Asks for `Rows` from this one on.
  Look(Side, list~ : Int32, first~ : Int32)
  /// Copies rows of a listing to the folder on the other side, whose listing is
  /// `into`. The pairs are first and last rows.
  Copy(
    from~ : Side,
    list~ : Int32,
    rows~ : Array[(Int32, Int32)],
    into~ : Int32,
  )
  CreateFolder(Side, name~ : String)
  Rename(Side, list~ : Int32, row~ : Int32, name~ : String)
  /// Asks to remove rows of a listing. Nothing happens to them before the answer
  /// to the question, which comes as a `Removal`.
  Remove(Side, list~ : Int32, rows~ : Array[(Int32, Int32)])
  /// Yes to the question of this removal.
  ConfirmRemoval(Int32)
  /// No to the question, or stops a removal, or takes one that is over from view.
  EndRemoval(Int32)
  /// Answers a `Question`. With `all`, the rest of the transfer is treated alike.
  Answer(
    transfer~ : Int32,
    job~ : Int32,
    file~ : Int32,
    overwrite~ : Bool,
    all~ : Bool,
  )
  Cancel(transfer~ : Int32)
  /// Goes on with a transfer that was interrupted, or tries again what failed.
  Continue(transfer~ : Int32)
  /// Takes a transfer that is over from the list.
  Forget(transfer~ : Int32)
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FilesState {
  /// `error` says why it ended, or is empty.
  Closed(error~ : String)
  Connecting
  /// The next four are as in `Status`.
  NeedPassword(wrong~ : Bool)
  NeedCode(wrong~ : Bool)
  WaitingForApproval
  LoggingIn
  Ready
}

///|
/// How many rows one message has at most.
pub const ROWS : Int32 = 200

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Row {
  /// To be shown only: characters that could mislead are replaced.
  name : String
  /// Whether it can be shown with `Into`.
  folder : Bool
  /// Unknown for folders and links.
  size : Double?
  /// Seconds since 1970, or 0 if unknown.
  modified : Double
}

///|
/// A file that is already there. The sizes are in bytes and the times in seconds
/// since 1970.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Question {
  job : Int32
  file : Int32
  name : String
  size : Double
  modified : Double
  existing_size : Double
  existing_modified : Double
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum Stage {
  /// Its turn has not come.
  Waiting
  Running
  /// The connection was lost.
  Interrupted
  Cancelled
  /// Nothing is left to do, though something may have failed.
  Over
}

///|
/// What one press of "Send" or "Receive" copies.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Transfer {
  id : Int32
  upload : Bool
  /// Of the first item.
  name : String
  items : Int32
  items_done : Int32
  /// The folder it goes to.
  into : String
  stage : Stage
  /// Files by how they ended.
  done : Int32
  skipped : Int32
  failed : Int32
  bytes : Double
  /// Unknown while a folder has not been looked through.
  total : Double?
  /// Bytes per second.
  speed : Double
  /// The file under way, or empty.
  current : String
  question : Question?
  /// The first things that went wrong, and how many more there are.
  problems : Array[String]
  more_problems : Int32
  /// Whether `Continue` would do something.
  can_continue : Bool
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum ItemKind {
  File
  Folder
  /// Only the link itself is removed.
  Link
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct RemovalItem {
  /// To be shown only, as in `Row`.
  name : String
  kind : ItemKind
  /// In the folder and those below it.
  files : Int32
}

///|
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum RemovalStage {
  /// Counts what is in the folders.
  Counting
  /// Waits for the user's answer.
  Asking
  Running
  /// It was stopped, or something stays.
  Over
}

///|
/// How many things a question names at most.
pub const NAMED : Int32 = 10

///|
/// Things that the user wants to remove from one folder.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) struct Removal {
  id : Int32
  side : Side
  folder : String
  /// What the machine calls itself. Empty for this computer.
  computer : String
  /// The first things, how many there are, and the files in all folders.
  items : Array[RemovalItem]
  count : Int32
  files : Int32
  /// They go to the Trash. Without this they are gone for good.
  trash : Bool
  stage : RemovalStage
  /// Files and folders dealt with, and all of them.
  done : Int32
  total : Int32
  problems : Array[String]
  more_problems : Int32
}

///|
/// What the page shows about files.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FilesToPage {
  State(FilesState)
  /// A side shows a new listing, sorted, folders first. The rows come when asked
  /// for.
  Folder(
    Side,
    list~ : Int32,
    path~ : String,
    rows~ : Int32,
    has_up~ : Bool,
    hidden~ : Bool,
  )
  Rows(Side, list~ : Int32, first~ : Int32, rows~ : Array[Row])
  /// Something asked of this side failed. It shows what it showed before.
  Trouble(Side, String)
  /// What is being removed, if anything.
  Removing(Removal?)
  /// All transfers, oldest first. It comes at most four times a second.
  Transfers(Array[Transfer])
}
