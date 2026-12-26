///|
const USAGE : String =
  #|Shares this Mac's screen, mouse and keyboard with people who have its ID and
  #|its password.
  #|
  #|  --server <address>   the RustDesk server, needed the first time
  #|  --key <key>          its public key, needed the first time
  #|  --direct             also lets viewers connect to this Mac's address, which
  #|                       needs no server; such connections are NOT ENCRYPTED, so
  #|                       only use it in a network you trust
  #|  --port <number>      for --direct, instead of 21118
  #|  --only-here          for --direct: only from this Mac itself, such as through
  #|                       an SSH tunnel, which does encrypt
  #|  --settings <file>    instead of the one in Application Support
  #|  --ask                has macOS ask you about the permissions that are missing
  #|  --pattern            shows a moving pattern instead of the screen, and only
  #|                       prints what viewers do; needs no permission of macOS
  #|
  #|While it runs, type:
  #|
  #|  yes <n>   let viewer n in without the password
  #|  no <n>    turn viewer n away, or end its session
  #|  password <text>   also let in whoever knows this one, now and later
  #|  password off      no longer do that
  #|  quit      stop sharing
  #|

///|
priv struct Options {
  mut server : String?
  mut key : String?
  mut settings : String?
  mut pattern : Bool
  mut ask : Bool
  mut direct : Bool
  mut port : UInt16
  mut only_here : Bool
}

///|
/// `None` for something it does not know.
fn Options::parse(args : ArrayView[String]) -> Options? {
  let options = {
    server: None,
    key: None,
    settings: None,
    pattern: false,
    ask: false,
    direct: false,
    port: @net.DIRECT_PORT,
    only_here: false,
  }
  for rest = args {
    match rest {
      [] => return Some(options)
      ["--server", value, .. rest] => {
        options.server = Some(value)
        continue rest
      }
      ["--key", value, .. rest] => {
        options.key = Some(value)
        continue rest
      }
      ["--settings", value, .. rest] => {
        options.settings = Some(value)
        continue rest
      }
      ["--direct", .. rest] => {
        options.direct = true
        continue rest
      }
      ["--port", value, .. rest] => {
        let port = @string.parse_int(value) catch { _ => -1 }
        guard port is (0..<65536) else { return None }
        options.port = port.to_uint16()
        continue rest
      }
      ["--only-here", .. rest] => {
        options.only_here = true
        continue rest
      }
      ["--pattern", .. rest] => {
        options.pattern = true
        continue rest
      }
      ["--ask", .. rest] => {
        options.ask = true
        continue rest
      }
      _ => return None
    }
  }
}

///|
/// What someone typed.
#derive(Eq, Debug)
priv enum Command {
  Accept(Int32)
  Disconnect(Int32)
  /// `None` for having no fixed one.
  Password(String?)
  Quit
  Unknown
}

///|
fn Command::parse(line : StringView) -> Command {
  // Spaces may be part of it, but not around it, as in RustDesk.
  if line.trim().strip_prefix("password ") is Some(rest) {
    let password = rest.trim().to_owned()
    return Password(if password == "off" { None } else { Some(password) })
  }
  let words = line
    .trim()
    .split(" ")
    .filter(word => word != "")
    .map(word => word.to_owned())
    .to_array()
  match words {
    ["yes" | "y", number] => with_number(number, id => Accept(id))
    ["no" | "n", number] => with_number(number, id => Disconnect(id))
    ["quit" | "exit"] => Quit
    _ => Unknown
  }
}

///|
fn with_number(text : String, command : (Int32) -> Command) -> Command {
  command(@string.parse_int(text)) catch {
    _ => Unknown
  }
}

///|
/// What to print for the people at this machine.
fn tell(notice : @host.Notice) -> String {
  let who = (caller : @hosting.Caller) => {
    let name = if caller.name == "" { "someone" } else { caller.name }
    "\{name} (ID \{caller.id}, from \{caller.address})"
  }
  match notice {
    Asking(id, caller) =>
      "Viewer \{id}, \{who(caller)}, asks to \{if caller.files { "read and change the files of" } else { "see and control" }} this computer without the password.\nType \"yes \{id}\" to let it in, or \"no \{id}\"."
    LoggedIn(id, caller) =>
      "Viewer \{id}, \{who(caller)}, now \{if caller.files { "reads and changes the files of" } else { "sees and controls" }} this computer. Type \"no \{id}\" to end that."
    Refused(id, reason) => "Viewer \{id} was refused: \{reason}"
    Left(id, reason) => "Viewer \{id} left: \{reason}"
    TemporaryPasswordSpent => "The password was used, or guessed at too often."
    Chat(id, text) => "Viewer \{id} says: \{text}"
    CaptureFailed(reason) => "The screen cannot be shown: \{reason}"
    SoundFailed(reason) => "The sound cannot be sent: \{reason}"
    ControlChanged(true) => "macOS now lets viewers use the mouse and keyboard."
    ControlChanged(false) =>
      "macOS no longer lets viewers use the mouse and keyboard, so they can only watch. Accessibility in System Settings, Privacy & Security, changes that."
  }
}

///|
extern "c" fn flush_lines() = "desk_host_flush_lines"

///|
async fn main {
  flush_lines()
  guard Options::parse(@env.args()[1:]) is Some(options) else {
    println(USAGE)
    @env.exit(2)
  }
  let path = match options.settings {
    Some(path) => path
    None => {
      guard @env.get_env_var("HOME") is Some(home) else { fail("no HOME") }
      "\{home}/Library/Application Support/desk/host.json"
    }
  }
  let settings = @mac.Settings::load(path) catch {
    error if @async.is_being_cancelled() => raise error
    error => {
      println("\{path} cannot be read: \{error}")
      println("Restore it, or move it away to start with a new ID.")
      @env.exit(1)
    }
  }
  let mut settings = settings.unwrap_or_else(() => @mac.Settings::fresh())
  settings = {
    ..settings,
    server: options.server.unwrap_or(settings.server),
    key: options.key.unwrap_or(settings.key),
  }
  // By address alone it takes no server, but half of one is a mistake.
  let by_server = settings.server != "" || settings.key != ""
  if (by_server || !options.direct) &&
    (settings.server == "" || settings.key == "") {
    println("Name the server and its key the first time.\n\n\{USAGE}")
    @env.exit(2)
  }
  settings.save(path)
  let password_path = "\{path.strip_suffix(".json").unwrap_or(path)}-password.json"
  let password = @mac.load_password(password_path, salt=settings.salt) catch {
    error if @async.is_being_cancelled() => raise error
    error => {
      println("The fixed password in \{password_path} cannot be read: \{error}")
      None
    }
  }
  let password = Ref(password)
  if password.val is Some(_) {
    println(
      "There is a fixed password as well. Type \"password off\" to remove it.",
    )
  }
  guard @mac.open_desktop(pattern=options.pattern, ask=options.ask)
    is Some((desktop, permissions)) else {
    @env.exit(1)
  }
  while share(settings, options, desktop, permissions, password, password_path)
        is IdTaken {
    println("Another machine has the ID \{settings.id}. Taking a new one.")
    settings = { ..settings, id: @net.Identity::random().id, }
    settings.save(path)
  }
}

///|
priv enum End {
  IdTaken
  Stopped
}

///|
/// Until someone types `quit`, or the ID turns out to be another machine's.
async fn share(
  settings : @mac.Settings,
  options : Options,
  desktop : &@host.Desktop,
  permissions : @hosting.Permissions,
  password : Ref[Bytes?],
  password_path : String,
) -> End {
  let machine = @mac.describe()
  let access = @hosting.Access(
    id=settings.id,
    salt=settings.salt,
    permanent?=password.val,
  )
  let set_password = (text : String?) => {
    let lacks = text.map_or("", @hosting.password_lacks)
    if lacks != "" {
      println("This password is too weak. It needs \{lacks}.")
      return
    }
    // A removed one must not let anybody in, even if its file stays.
    if text is None {
      password.val = None
      access.set_permanent_password(None)
    }
    match text {
      Some(text) => {
        password.val = Some(
          @mac.save_password(password_path, text, salt=settings.salt),
        )
        access.set_permanent_password(password.val)
        println("The fixed password works from now on.")
      }
      None => {
        @mac.remove_password(password_path)
        println("There is no fixed password any more.")
      }
    }
  }
  let new_password = () => {
    let password = @mac.random_text(8)
    access.set_temporary_password(password)
    println("ID \{settings.id}, one-time password \{password}")
  }
  let mut end = Stopped
  @async.with_task_group(group => {
    let service = @host.Service(
      group,
      desktop,
      machine~,
      access~,
      permissions~,
      on_notice=notice => {
        println(tell(notice))
        if notice is TemporaryPasswordSpent {
          new_password() catch {
            error => println("There is no new password: \{error}")
          }
        }
      },
    )
    group.spawn_bg(no_wait=true, () => {
      let typed = @io.Utf8Reader(@stdio.stdin)
      while typed.read_line() is Some(line) {
        match Command::parse(line) {
          Accept(id) => service.accept(id)
          Disconnect(id) => service.disconnect(id)
          Password(text) =>
            set_password(text) catch {
              error if @async.is_being_cancelled() => raise error
              error => println("\{password_path} cannot be changed: \{error}")
            }
          Quit => {
            service.close()
            group.return_immediately()
          }
          Unknown =>
            println(
              "Type \"yes <n>\", \"no <n>\", \"password <text>\" or \"quit\".",
            )
        }
      }
    })
    new_password()
    if options.direct {
      let direct = () => {
        serve_direct(service, options, settings, machine) catch {
          @net.NetError::Failed(_, why) =>
            println("Viewers cannot connect by address: \{why}")
          error => raise error
        }
      }
      if settings.server == "" {
        direct()
        return
      }
      group.spawn_bg(no_wait=true, direct)
    }
    @net.serve(
      server=settings.server,
      server_key=settings.key,
      identity=settings.identity(),
      on_status=status => {
        println(
          match status {
            Online => "Viewers can connect."
            Offline => "The server does not answer. Trying again."
            Refused(why) => "The server refuses this machine: \{why}"
          },
        )
      },
      (connection, address) => service.serve(connection, address),
    ) catch {
      @net.NetError::IdTaken => end = IdTaken
      error => raise error
    }
    group.return_immediately()
  })
  end
}

///|
async fn serve_direct(
  service : @host.Service,
  options : Options,
  settings : @mac.Settings,
  machine : @hosting.Machine,
) -> Unit {
  let address = if options.only_here {
    "127.0.0.1"
  } else {
    @net.own_address().unwrap_or("this Mac's address")
  }
  @net.serve_direct(
    port=options.port,
    only_here=options.only_here,
    // Nobody else could connect anyway with `--only-here`.
    announce?=if options.only_here {
      None
    } else {
      Some(
        @net.Announcement(
          // Without a server the ID means nothing to anybody.
          id=if settings.server == "" { "" } else { settings.id },
          hostname=machine.hostname,
          platform=machine.platform,
        ),
      )
    },
    on_announced=_ => println("Viewers in the network can find this Mac."),
    on_hidden=why => {
      println("Viewers have to type the address, not find it: \{why}")
    },
    on_ready=port => {
      let port = if port == @net.DIRECT_PORT { "" } else { ":\{port}" }
      println(
        "Viewers can connect by address, NOT ENCRYPTED: \{address}\{port}",
      )
    },
    (connection, address) => service.serve(connection, address),
  )
}
