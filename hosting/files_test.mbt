///|
fn files_config(
  password~ : String = "s3cret",
  folder~ : String = "/shared",
) -> @session.Config {
  { ..viewer_config(password~), purpose: Files(folder~, hidden=true), }
}

///|
fn list_request() -> @proto.Message {
  @proto.Message(
    union=FileAction(
      @proto.FileAction(union=ReadDir(@proto.ReadDir("/x", false))),
    ),
  )
}

///|
fn done_message() -> @proto.Message {
  @proto.Message(
    union=FileResponse(
      @proto.FileResponse(union=Done(@proto.FileTransferDone(1, 0))),
    ),
  )
}

///|
test "a login for files" {
  // It needs no displays.
  let pair = connect(
    access=access(),
    host=host_config(displays=[]),
    files_config(),
  )
  assert_true(pair.host_did() is [LoggedIn({ id: "987654321", .. })])
  assert_eq(pair.host.file_login(), Some({ folder: "/shared", hidden: true, }))
  guard pair.viewer_saw() is [LoggedIn(peer), ..] else { fail("not in") }
  assert_eq((peer.hostname, peer.platform), ("desk", "Linux"))
  assert_eq(peer.displays.length(), 0)
  // Only from this version on do viewers continue a download.
  assert_eq(peer.version, "1.4.2")
  // Messages about files come through, in both directions.
  pair.viewer.send(list_request())
  pair.run()
  assert_true(pair.host_did() is [])
  assert_eq(pair.host.take_files(), [list_request()])
  assert_eq(pair.host.take_files(), [])
  pair.host.send_file(done_message(), now=pair.now)
  // Nothing else gets out this way.
  pair.host.send_file(
    @proto.Message(union=Misc(@proto.Misc(union=CloseReason("")))),
    now=pair.now,
  )
  pair.run()
  assert_true(
    pair.viewer_saw() is [File({ union: FileResponse({ union: Done(_), }), })],
  )
}

///|
test "a session for files is for nothing else" {
  let quality = @hosting.QualityControl(now=START)
  let pair = connect(access=access(), quality~, files_config())
  pair.clear()
  for one in requests() {
    assert_true(pair.force(one.0) is [])
  }
  let options = option(option => {
    option.lock_after_session_end = Yes
    option.show_remote_cursor = Yes
    option.enable_file_transfer = Yes
    option.custom_fps = 5
  })
  assert_true(pair.force_misc(options) is [])
  let fps = quality.fps()
  assert_true(
    pair.force_misc(CaptureDisplays(CaptureDisplays([], [], [1]))) is [],
  )
  assert_eq(quality.fps(), fps)
  assert_true(pair.host.set_displays([display(0, 640, 480)]) is [])
  assert_true(pair.host.update_display(0, display(0, 800, 600)) is [])
  assert_true(pair.host.set_permission(Audio, false) is [])
  assert_eq(pair.host.capturing(), [])
  pair.run()
  assert_true(pair.viewer_saw() is [PermissionChanged(Audio, false)])
  assert_true(pair.host.close() is [Closed(_)])
}

///|
test "an ordinary session does not reach files" {
  let pair = logged_in()
  assert_eq(pair.host.file_login(), None)
  assert_true(pair.force(list_request().union) is [])
  assert_true(pair.force(done_message().union) is [])
  assert_eq(pair.host.take_files(), [])
  pair.host.send_file(done_message(), now=START)
  assert_eq(sent(pair.host), [])
}

///|
test "files without the permission" {
  let denied = host_config(permissions=Permissions(file=false))
  let pair = connect(access=access(), host=denied, files_config())
  let reason = "No permission of file transfer"
  assert_true(
    pair.host_did() is [LoginRefused(told), Closed(why)] &&
    told == reason &&
    why == reason,
  )
  // Before the login nothing counts.
  let pair = connect(access=access(), files_config(password=""))
  pair.clear()
  assert_true(pair.force(list_request().union) is [])
  assert_eq(pair.host.take_files(), [])
  pair.host.send_file(done_message(), now=START)
  assert_eq(sent(pair.host), [])
  // It is taken away while someone decides.
  assert_true(pair.host.set_permission(File, false) is [])
  assert_true(
    pair.host.accept(now=START) is [LoginRefused(told), Closed(_)] &&
    told == reason,
  )
}

///|
test "the permission is taken away" {
  let pair = connect(access=access(), files_config())
  pair.clear()
  pair.force(list_request().union) |> ignore
  pair.host.send_file(done_message(), now=START)
  let events = pair.host.set_permission(File, false)
  let reason = "File transfer is not allowed any more"
  assert_true(events is [Closed(why)] && why == reason)
  assert_eq(pair.host.take_files(), [])
  pair.host.send_file(done_message(), now=START)
  // Neither of the two messages goes out.
  assert_true(
    sent(pair.host) is [Misc({ union: CloseReason(why), })] && why == reason,
  )
}

///|
test "nobody turns a question about files into another" {
  let access = access()
  let pair = connect(access~, files_config(password=""))
  assert_true(pair.host_did() is [ApprovalNeeded(_)])
  assert_true(pair.host.file_login() is Some(_))
  assert_true(
    pair.force(LoginRequest(login_request()))
    is [LoginRefused("Connection not allowed"), Closed(_)],
  )
  let pair = connect(access~, viewer_config(password=""))
  pair.clear()
  let request = login_request()
  request.union = FileTransfer(@proto.FileTransfer("/", false))
  assert_true(
    pair.force(LoginRequest(request))
    is [LoginRefused("Connection not allowed"), Closed(_)],
  )
}

///|
test "files do not end the session beside them" {
  let access = access(permanent="")
  access.set_temporary_password("abc234")
  let watching = connect(access~, viewer_config(password="abc234"))
  assert_true(watching.host.is_logged_in())
  // The machine shows another password by now, but knows the session.
  let open = (now : Int64) => {
    access.set_temporary_password("other2")
    connect(access~, files_config(password="abc234"), now~)
  }
  let files = open(START)
  assert_true(files.host.is_logged_in())
  files.viewer.close()
  files.run()
  assert_true(files.host.is_closed())
  // The other connection still keeps it alive, and may come back.
  watching.wait(100)
  let files = open(watching.now)
  assert_true(files.host.is_logged_in())
  watching.host.lost() |> ignore
  files.wait(100)
  access.set_temporary_password("other3")
  let back = connect(access~, viewer_config(password="abc234"), now=files.now)
  assert_true(back.host.is_logged_in())
  // Once that one ends it, it is over.
  back.host.close() |> ignore
  assert_false(open(files.now).host.is_logged_in())
}

///|
test "a long download is not idle" {
  let pair = connect(
    access=access(),
    host=host_config(idle_minutes=1),
    files_config(),
  )
  pair.wait(50)
  pair.host.send_file(done_message(), now=pair.now)
  pair.wait(50)
  pair.viewer.send(list_request())
  pair.run()
  pair.wait(60)
  assert_true(pair.host.is_logged_in())
  pair.wait(1)
  assert_true(pair.host.is_closed())
}
