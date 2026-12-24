///|
const USAGE = "usage: desk [--dist <built page>] [--settings <file>] [--serve]"

///|
const IDENTIFIER = "dev.desk.viewer"

///|
priv struct Options {
  mut dist : String?
  mut settings : String?
  mut serve : Bool
}

///|
/// `None` for arguments that make no sense. The system may add its own, such as
/// `-psn_…` on macOS.
fn Options::parse(args : ArrayView[String]) -> Options? {
  let options = { dist: None, settings: None, serve: false, }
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
    let host = @host.Host::start(dist~, settings~, group~)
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
    // Quitting from the menu does not ask the window.
    app.set_will_quit_handler(_ => {
      say_goodbye(host)
      Allow
    })
    app.run_or_abort()
    group.return_immediately()
  })
}
