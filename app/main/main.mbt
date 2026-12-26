///|
const USAGE = "usage: desk [--dist <built page>] [--settings <file>] [--clipboard <name>] [--files <folder>] [--trash <folder>] [--pattern] [--trace-mouse] [--serve]"

///|
const IDENTIFIER = "dev.desk.viewer"

///|
priv struct Options {
  mut dist : String?
  mut settings : String?
  /// Of another clipboard to use instead of the user's own.
  mut clipboard : String?
  /// To show for files instead of the user's own folders.
  mut files : String?
  /// Where files of this Mac go when they are removed, instead of the Trash.
  mut trash : String?
  /// To share instead of this Mac's screen, mouse and keyboard.
  mut pattern : Bool
  /// To print the mouse events that go out.
  mut trace_mouse : Bool
  mut serve : Bool
}

///|
/// `None` for arguments that make no sense. The system may add its own, such as
/// `-psn_…` on macOS.
fn Options::parse(args : ArrayView[String]) -> Options? {
  let options = {
    dist: None,
    settings: None,
    clipboard: None,
    files: None,
    trash: None,
    pattern: false,
    trace_mouse: false,
    serve: false,
  }
  for rest = args {
    match rest {
      [] => break Some(options)
      ["--dist", dir, .. rest] => {
        options.dist = Some(dir)
        continue rest
      }
      ["--settings", file, .. rest] => {
        options.settings = Some(file)
        continue rest
      }
      ["--clipboard", name, .. rest] => {
        options.clipboard = Some(name)
        continue rest
      }
      ["--files", folder, .. rest] => {
        options.files = Some(folder)
        continue rest
      }
      ["--trash", folder, .. rest] => {
        options.trash = Some(folder)
        continue rest
      }
      ["--pattern", .. rest] => {
        options.pattern = true
        continue rest
      }
      ["--trace-mouse", .. rest] => {
        options.trace_mouse = true
        continue rest
      }
      ["--serve", .. rest] => {
        options.serve = true
        continue rest
      }
      [other, .. rest] if other.has_prefix("-psn_") => continue rest
      _ => break None
    }
  }
}

///|
/// The page next to the app's resources, or in this folder while developing.
async fn find_dist() -> String {
  let packaged = @path.Path(@proton.app_path()).join("dist").to_string()
  if @fs.exists(packaged) {
    packaged
  } else {
    "dist"
  }
}

///|
/// The window, which goes nowhere but to the page. Closing it says goodbye to the
/// other machine first, and to those that this Mac is shared with.
fn window(host : @host.Host) -> @proton.WindowConfig {
  @proton.WindowConfig(
    "desk",
    Url(host.url()),
    width=1280,
    height=800,
    close_handler=_ => {
      say_goodbye(host)
      Allow
    },
    web_contents_policy=@proton.WebContentsPolicy(
      navigation_handler=(_, request) => {
        if host.owns(request.url) {
          Allow
        } else {
          Deny
        }
      },
      new_window_handler=(_, _) => Deny,
    ),
  )
}

///|
async fn say_goodbye(host : @host.Host) -> Unit noraise {
  host.shut_down() catch {
    _ => ()
  }
}

///|
/// The window's full screen.
priv struct FullScreen {
  mut window : @proton.WindowHandle?
  mut wanted : Bool
}

///|
/// Brings the window to what the page asked for last. macOS ignores requests
/// while it still animates the previous change, which takes about a second.
async fn FullScreen::follow(self : FullScreen, on : Bool) -> Unit {
  for _ in 0..<12 {
    guard self.wanted == on && self.window is Some(window) else { return }
    // Fails when the window is closing.
    let done = (() => {
      let done = window.is_fullscreen() == on
      if !done {
        window.set_fullscreen(on)
      }
      done
    })() catch {
      _ => return
    }
    if done {
      return
    }
    @async.sleep(250)
  }
}

///|
/// Keeps the window in front of all others while someone waits to be let in.
/// macOS may not let the app become active while another one is, but the window
/// can still lie on top, and Chromium draws nothing in one that is covered.
fn come_forward(
  window : @proton.WindowHandle?,
  app : @proton.ApplicationContext?,
  asking : Bool,
) -> Unit {
  guard window is Some(window) else { return }
  // Fails when the window is closing.
  (() => {
    if asking {
      if window.is_minimized() {
        window.restore()
      }
      // A window that fills the screen has a space of its own.
      if !window.is_fullscreen() {
        window.set_always_on_top(true)
      }
      window.show()
      window.focus()
      if app is Some(app) {
        app.dock_bounce(kind=Critical) |> ignore
      }
    } else if window.is_always_on_top() {
      window.set_always_on_top(false)
    }
  })() catch {
    _ => ()
  }
}

///|
/// Shows how many viewers are connected where it can be seen while other windows
/// cover this one: in the title and on the icon in the Dock.
fn show_viewers(
  window : @proton.WindowHandle?,
  app : @proton.ApplicationContext?,
  count : Int32,
) -> Unit {
  let title = match count {
    0 => "desk"
    1 => "desk – 1 viewer connected"
    _ => "desk – \{count} viewers connected"
  }
  let badge = if count == 0 { "" } else { count.to_string() }
  // Either fails when the app is closing.
  (() => if window is Some(window) { window.set_title(title) })() catch {
    _ => ()
  }
  (() => if app is Some(app) { app.dock_set_badge(badge) })() catch {
    _ => ()
  }
}

///|
/// What can be shared. With a pattern, `DESK_DENY` names permissions of macOS to
/// do without until someone asks for them, and `DESK_NEARBY` where to look for
/// other machines, for tests.
fn station(pattern~ : Bool) -> @host.Station {
  guard pattern else { return @host.Station::mac() }
  let denied = @env.get_env_var("DESK_DENY").unwrap_or("")
  @host.Station::pattern(
    look_at=match @env.get_env_var("DESK_NEARBY") {
      Some(address) => [address]
      None => []
    },
    denied=[
      ..if denied.contains("recording") {
        [@link.Permission::ScreenRecording]
      } else {
        []
      },
      ..if denied.contains("control") {
        [@link.Permission::Accessibility]
      } else {
        []
      },
    ],
  )
}

///|
/// Where the settings are unless told otherwise. The folder may not exist yet.
fn default_settings() -> String raise {
  let app = @proton.url("desk", "about:blank")
  app.identifier(IDENTIFIER)
  @path.Path(app.data_dir()).join("settings.json").to_string()
}

///|
/// A viewer for RustDesk machines.
async fn main {
  guard Options::parse(@env.args()[1:]) is Some(options) else {
    println(USAGE)
    @env.exit(2)
  }
  if options.trace_mouse {
    @host.trace_mouse()
  }
  let dist = match options.dist {
    Some(dist) => dist
    None => find_dist()
  }
  let settings = match options.settings {
    Some(settings) => settings
    None => default_settings()
  }
  @async.with_task_group(group => {
    let screen = { window: None, wanted: false, }
    let running : Ref[@proton.ApplicationContext?] = { val: None, }
    let host = @host.Host::start(
      dist~,
      settings~,
      group~,
      station=station(pattern=options.pattern),
      come_forward=asking => come_forward(screen.window, running.val, asking),
      count_viewers=count => show_viewers(screen.window, running.val, count),
      ask_full_screen=on => {
        screen.wanted = on
        group.spawn_bg(no_wait=true, () => screen.follow(on))
      },
      clipboard?=@system.clipboard(name?=options.clipboard),
      files?=options.files,
      trash?=match options.trash {
        Some(folder) => Some(@files.Trash::folder(folder))
        None => @trash.system()
      },
    )
    if options.serve {
      // `println` keeps it back when nobody watches.
      @stdio.stdout.write(@utf8.encode("\{host.url()}\n"))
      host.run()
      return
    }
    group.spawn_bg(no_wait=true, () => host.run())
    let app = @proton.App(window(host))
    app.identifier(IDENTIFIER)
    if @env.get_env_var("DESK_DEBUG") is Some("1") {
      // Lets PROTON_REMOTE_DEBUGGING_PORT open the window to other programs.
      app.debug()
    }
    app.on_window_created(window => screen.window = Some(window))
    app.setup(context => running.val = Some(context))
    if @env.get_env_var("DESK_MUTE") is Some("1") {
      // For tests, which must not make a noise. The page notices nothing.
      app.on_web_contents_event((contents, event) => {
        if event is DidStartLoading {
          contents.set_audio_muted(true) catch {
            _ => abort("cannot mute the window")
          }
        }
      })
    }
    app.on_window_event((_, event) => {
      let on = match event {
        EnterFullScreen => true
        LeaveFullScreen => false
        Focus => return host.look_again()
        _ => return
      }
      host.full_screen_changed(on) catch {
        _ => ()
      }
    })
    // Quitting from the menu does not ask the window.
    app.set_will_quit_handler(_ => {
      say_goodbye(host)
      Allow
    })
    app.run_or_abort()
    group.return_immediately()
  })
}
