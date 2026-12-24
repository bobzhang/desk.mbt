///|
const USAGE = "usage: desk [--dist <built page>] [--settings <file>] [--clipboard <name>] [--files <folder>] [--serve]"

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
/// other machine first.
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
    let host = @host.Host::start(
      dist~,
      settings~,
      group~,
      ask_full_screen=on => {
        screen.wanted = on
        group.spawn_bg(no_wait=true, () => screen.follow(on))
      },
      clipboard?=@system.clipboard(name?=options.clipboard),
      files?=options.files,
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
