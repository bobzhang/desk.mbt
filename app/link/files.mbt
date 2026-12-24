///|
/// What the page wants done about files.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FilesFromPage {
  /// Connects a second time, for files, to the machine being watched.
  Open
  Close
}

///|
/// What the page shows about files.
#derive(Eq, Debug, ToJson, FromJson)
pub(all) enum FilesToPage {
  Closed(error~ : String)
}
