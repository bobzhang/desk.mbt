///|
const PROGRAM : String = "_build/native/release/build/desk/host/main/main.exe"

///|
/// The host program, as someone at a terminal sees it.
priv struct Terminal {
  screen : @process.ReadFromProcess
  keyboard : @process.WriteToProcess
  /// Every line so far, for when a case fails.
  seen : Array[String]
}

///|
/// Reads on until a line that `pick` takes.
async fn[X] Terminal::find(
  self : Terminal,
  what : String,
  pick : (String) -> X?,
) -> X {
  while self.screen.text.read_line() is Some(line) {
    self.seen.push(line)
    if pick(line) is Some(found) {
      return found
    }
  }
  fail("the program ended without \{what}")
}

///|
async fn Terminal::says(self : Terminal, text : String) -> Unit {
  self.find(text, line => if line.contains(text) { Some(()) } else { None })
}

///|
async fn Terminal::enter(self : Terminal, line : String) -> Unit {
  self.keyboard.write(@utf8.encode("\{line}\n"))
}

///|
/// Its ID and the password it shows.
async fn Terminal::credentials(self : Terminal) -> (String, String) {
  self.find("a password", line => {
    guard line.strip_prefix("ID ") is Some(rest) &&
      rest.split(", one-time password ").to_array() is [id, password] else {
      return None
    }
    Some((id.to_owned(), password.to_owned()))
  })
}

///|
/// Runs the program with a pattern for a screen until `use_it` returns, which
/// must have made it quit.
async fn with_program(
  options : Array[String],
  settings : String,
  use_it : async (Terminal) -> Unit,
) -> Unit {
  guard @fs.exists(PROGRAM) else {
    fail("run `moon build --release --target native host/main` first")
  }
  @async.with_task_group(group => {
    let (screen, stdout) = @process.read_from_process()
    let (stdin, keyboard) = @process.write_to_process()
    defer keyboard.close()
    let program = group.spawn(() => {
      @process.run(
        PROGRAM,
        ["--pattern", "--settings", settings, ..options],
        stdin=Shared(stdin),
        stdout=Shared(stdout),
      )
    })
    let terminal = { screen, keyboard, seen: [], }
    errdefer println("The program said:\n\{terminal.seen.join("\n")}")
    use_it(terminal)
    assert_eq(program.wait().exit_code, 0)
  })
}

///|
/// Our viewer watches the pattern until it can tell which picture it sees. Who
/// joins while everything moves sees a soft one for a second or so.
async fn watch_pattern(remote : @viewer.Remote) -> Unit {
  let decoder = @oracle.Decoder()
  let mut seen = ""
  for n in 1..<=90 {
    let video = wait_for(remote, event => {
      if event is Video(video) {
        Some(video)
      } else {
        None
      }
    })
    guard video.codec == VP9 && video.frames is [frame] else {
      fail("not one VP9 frame")
    }
    assert_true(decoder.decode(frame.data))
    assert_eq((decoder.width(), decoder.height()), (1280, 720))
    // Comparing is slow.
    guard n % 15 == 0 else { continue }
    // Which picture this is depends on when we came. Only one can be right.
    let likeness = Array::makei(600, i => decoder.compare(i.to_int64()).0)
    likeness.sort()
    let (next, best) = (likeness[598], likeness[599])
    if best > next + 5 {
      return
    }
    seen = "\{best} dB, another \{next} dB"
  }
  fail("the picture is not the pattern: \{seen}")
}

///|
/// The program itself: RustDesk's code and our own viewer log in with the
/// passwords it shows, someone lets a third in, and it quits.
async fn whole_program(world : World) -> String {
  let mut first = ""
  let mut spent = ""
  let start = async fn(use_it : async (Terminal) -> Unit) {
    with_program(
      ["--server", world.server("registry"), "--key", server_key()],
      "\{world.here}/host.json",
      use_it,
    )
  }
  start(terminal => {
    let (id, password) = terminal.credentials()
    first = id
    spent = password
    terminal.says("Viewers can connect.")
    world.input.write(@utf8.encode("visit punch \{password} 10\n"))
    assert_true(world.reports.visit().has_suffix(" 1280x720"))
    let end = world.reports.visit()
    guard end.has_prefix("done ") else { fail(end) }
    // The password was good for one login.
    let (_, next) = terminal.credentials()
    assert_true(next != password)
    terminal.says("mouse 0 11 22")
    terminal.says("key down")
    terminal.says("left")

    let connect = password => {
      @viewer.Remote::connect(
        server=world.server("registry"),
        server_key=server_key(),
        config=viewer_config(peer_id=id, password~),
      )
    }
    let asked = event => {
      if event is @session.Event::PasswordNeeded(wrong~) {
        Some(wrong)
      } else {
        None
      }
    }
    let refused = connect(password)
    assert_true(wait_for(refused, asked))
    // Someone may still let it in, so the program asks.
    terminal.says("was refused: Wrong Password")
    terminal.says("without the password")
    refused.disconnect()
    terminal.says("left")
    let remote = connect(next)
    defer remote.abort()
    watch_pattern(remote)
    let guest = connect("")
    defer guest.abort()
    assert_false(wait_for(guest, asked))
    let number = terminal.find("a question", line => {
      guard line.contains("without the password") &&
        line.strip_prefix("Viewer ") is Some(rest) &&
        rest.split(",").next() is Some(number) else {
        return None
      }
      Some(number.to_owned())
    })
    terminal.enter("yes \{number}")
    watch_pattern(guest)
    terminal.enter("quit")
    let reason = wait_for(guest, event => {
      if event is Closed(reason) {
        Some(reason)
      } else {
        None
      }
    })
    assert_true(reason.contains("manually"))
  })
  start(terminal => {
    let (id, password) = terminal.credentials()
    assert_eq(id, first)
    assert_true(password != spent)
    terminal.enter("quit")
  })
  "RustDesk's code and our viewer logged in, the pattern was decoded, a guest was let in, the ID was kept"
}

///|
/// The program with a pattern, and our viewer, through the server in the host's
/// settings that DESK_SETTINGS names, or else the one on this machine. It runs only
/// when named: it registers with that server. The server is not printed.
async fn real_server(world : World) -> String {
  let (server, key, path) = match @env.get_env_var("DESK_SETTINGS") {
    None =>
      (world.server("registry"), server_key(), "\{world.here}/server.json")
    Some(path) =>
      match @json.parse(@fs.read_text(path)) {
        { "server": String(server), "key": String(key), .. } =>
          (server, key, path)
        _ => fail("no server in the settings")
      }
  }
  let mut took = 0L
  let mut online = 0L
  let start = @async.now()
  with_program(["--server", server, "--key", key], path, terminal => {
    let (id, password) = terminal.credentials()
    terminal.says("Viewers can connect.")
    online = @async.now() - start
    let begin = @async.now()
    let remote = @viewer.Remote::connect(
      server~,
      server_key=key,
      config=viewer_config(peer_id=id, password~),
    )
    defer remote.abort()
    watch_pattern(remote)
    took = @async.now() - begin
    terminal.says("now sees and controls this computer")
    terminal.enter("quit")
  })
  "online after \{online} ms, five pictures after \{took} ms"
}

///|
/// The program without any server: RustDesk's code and our own viewer come by
/// its address. Only this machine can connect.
async fn program_by_address(world : World) -> String {
  with_program(
    ["--direct", "--only-here", "--port", "0"],
    "\{world.here}/direct.json",
    terminal => {
      let (_, password) = terminal.credentials()
      let address = terminal.find("an address", line => {
        line
        .strip_prefix("Viewers can connect by address, NOT ENCRYPTED: ")
        .map(address => address.to_owned())
      })
      world.input.write(@utf8.encode("visit \{address} \{password} 10\n"))
      let login = world.reports.visit()
      guard login.has_suffix(" 1280x720") else { fail(login) }
      let end = world.reports.visit()
      guard end.has_prefix("done ") else { fail(end) }
      let (_, next) = terminal.credentials()
      terminal.says("mouse 0 11 22")
      terminal.says("left")
      world.input.write(@utf8.encode("visit \{address} \{password} 1\n"))
      assert_eq(world.reports.visit(), "refused Wrong Password")
      let remote = @viewer.Remote::connect_direct(
        address,
        config=viewer_config(peer_id="", password=next),
        allow_unencrypted=true,
      )
      defer remote.abort()
      watch_pattern(remote)
      remote.disconnect()
      terminal.enter("quit")
    },
  )
  "RustDesk's code and our viewer watch by address, without a server; a spent password refused"
}
