///|
/// The files of the built page, which anybody on this computer may read. Only
/// these names are served, so no request can reach another file.
let files : Map[String, (String, String)] = {
  "/": ("index.html", "text/html; charset=utf-8"),
  "/index.html": ("index.html", "text/html; charset=utf-8"),
  "/page.js": ("page.js", "text/javascript; charset=utf-8"),
  "/page.css": ("page.css", "text/css; charset=utf-8"),
}

///|
/// More than a page with its files, sockets and cursors needs.
const MAX_CONNECTIONS : Int32 = 64

///|
/// Serves the page and carries out what it asks for, to one window on this
/// computer.
struct Host {
  server : @http.Server
  authority : String
  token : String
  dist : String
  control : Control
}

///|
/// Listens on a free port of this computer. The sessions run in `group`. The page
/// asks with `ask_full_screen` that the window fill the screen, or stop. Without a
/// `clipboard` nothing is shared. Tests give a folder in `files`, so that they
/// never see the user's own. What is removed from this computer goes to `trash`;
/// without that it is gone for good, and the question says so.
///
/// `station` is what the page can share. `come_forward` is told `true` each time
/// someone asks to be let in, so that the window comes to the front, and `false`
/// when nobody asks any more. `count_viewers` is told how many are connected.
pub async fn Host::start(
  dist~ : String,
  settings~ : String,
  group~ : @async.TaskGroup,
  station~ : Station,
  ask_full_screen~ : (Bool) -> Unit = _ => (),
  come_forward~ : (Bool) -> Unit = _ => (),
  count_viewers~ : (Int32) -> Unit = _ => (),
  clipboard? : @clipboard.Clipboard,
  patience~ : Patience = Patience(),
  files? : String,
  trash? : @files.Trash,
) -> Host {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  errdefer server.close()
  let share = Share(
    station~,
    folder=@path.Path(settings).dirname().to_string(),
    group~,
    come_forward~,
    count_viewers~,
  )
  let control = Control(
    settings, group, ask_full_screen, clipboard, patience, files, trash, share,
  )
  group.spawn_bg(no_wait=true, () => {
    share.report(message => control.tell(message))
  })
  {
    server,
    authority: server.local_addr().to_string(),
    token: @hex.encode(random(32)),
    dist,
    control,
  }
}

///|
/// The page's address. Whoever has it can use the viewer: tell nobody else.
pub fn Host::url(self : Host) -> String {
  "http://\{self.authority}/?\{self.token}"
}

///|
/// Whether a navigation of the window stays on the page.
pub fn Host::owns(self : Host, url : String) -> Bool {
  url.has_prefix("http://\{self.authority}/")
}

///|
pub async fn Host::run(self : Host) -> Unit {
  self.server.run_forever(
    (request, conn) => self.answer(request, conn),
    allow_failure=true,
    max_connections=MAX_CONNECTIONS,
  )
}

///|
/// Tell this whenever the window begins or stops filling the screen.
pub async fn Host::full_screen_changed(self : Host, on : Bool) -> Unit {
  self.control.full_screen_changed(on)
}

///|
/// Tell this when the window becomes active: the user may come from the System
/// Settings.
pub fn Host::look_again(self : Host) -> Unit {
  self.control.share.changed()
}

///|
/// Ends a running session with a goodbye, and those of others with this Mac.
/// Takes at most about a second.
pub async fn Host::shut_down(self : Host) -> Unit {
  @async.with_task_group(group => {
    group.spawn_bg(() => self.control.share.shut_down())
    self.control.shut_down()
  })
}

///|
async fn Host::answer(
  self : Host,
  request : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  // Another web site can point its own name at this address, but the browser
  // then sends that name.
  guard request.headers.get("host") is Some(host) && host == self.authority else {
    return self.reply(conn, 403, "Forbidden", "text/plain", b"")
  }
  let (path, query) = match request.path.find("?") {
    Some(at) => (request.path[:at].to_owned(), request.path[at + 1:].to_owned())
    None => (request.path, "")
  }
  let trusted = same(query, self.token)
  if path == "/ws" {
    // Web pages cannot fake their origin, and other programs lack the token.
    guard trusted &&
      request.headers.get("origin") is Some(origin) &&
      origin == "http://\{self.authority}" else {
      return self.reply(conn, 403, "Forbidden", "text/plain", b"")
    }
    return self.open_page(request, conn)
  }
  guard request.meth is Get else {
    return self.reply(conn, 405, "Method Not Allowed", "text/plain", b"")
  }
  if path.strip_prefix("/cursor/") is Some(id) {
    guard trusted else {
      return self.reply(conn, 403, "Forbidden", "text/plain", b"")
    }
    guard self.cursor(id) is Some(cursor) else {
      return self.reply(conn, 404, "Not Found", "text/plain", b"")
    }
    // Chromium unpacks it.
    return self.reply(
      conn,
      200,
      "OK",
      "application/octet-stream",
      cursor.compressed_rgba,
      encoding="zstd",
    )
  }
  guard files.get(path) is Some((name, kind)) else {
    return self.reply(conn, 404, "Not Found", "text/plain", b"")
  }
  if path == "/" && !trusted {
    return self.reply(conn, 403, "Forbidden", "text/plain", b"")
  }
  let data = @fs.read_binary(@path.Path(self.dist).join(name).to_string()) catch {
    error if @async.is_being_cancelled() => raise error
    _ =>
      return self.reply(
        conn, 404, "Not Found", "text/plain", b"This file of the page is missing. Build the page first.",
      )
  }
  self.reply(conn, 200, "OK", kind, data)
}

///|
fn Host::cursor(self : Host, id : StringView) -> @session.Cursor? {
  guard self.control.session is Some(session) else { return None }
  let id = @string.parse_uint64(id) catch { _ => return None }
  session.cursors.get(id)
}

///|
async fn Host::reply(
  self : Host,
  conn : @http.ServerConnection,
  code : Int32,
  reason : String,
  kind : String,
  body : Bytes,
  encoding? : String,
) -> Unit {
  let headers : Map[@http.CaseInsensitiveString, String] = {
    "Content-Type": kind,
    "Content-Length": body.length().to_string(),
    "Cache-Control": "no-store",
    "Content-Security-Policy": "default-src 'none'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self' ws://\{self.authority}; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Cross-Origin-Opener-Policy": "same-origin",
    "Cross-Origin-Resource-Policy": "same-origin",
  }
  if encoding is Some(encoding) {
    headers["Content-Encoding"] = encoding
  }
  conn.send_response(code, reason, extra_headers=headers)
  conn.write(body)
  conn.end_response()
}

///|
async fn Host::open_page(
  self : Host,
  request : @http.RequestHeader,
  conn : @http.ServerConnection,
) -> Unit {
  let ws = @websocket.from_http_server(request, conn)
  defer ws.close()
  let page = Page()
  self.control.attach(page)
  defer self.control.detach(page)
  page.serve(ws, message => self.control.receive(page, message))
}

///|
/// Compares without telling by the time taken how much was right.
fn same(a : String, b : String) -> Bool {
  guard a.length() == b.length() else { return false }
  let mut difference = 0
  for i in 0..<a.length() {
    difference = difference | (a[i].to_int() ^ b[i].to_int())
  }
  difference == 0
}
