///|
/// Callers by address at once, those that have not logged in included.
const MAX_CALLERS : Int32 = 32

///|
/// Waits for viewers that connect to an address of this machine, without a
/// server, as RustDesk does with "direct IP access". `handle` gets each
/// connection and the viewer's IP address; the connection is closed when it
/// returns. Never returns by itself.
///
/// Such connections are **not encrypted**, since RustDesk's viewers expect that:
/// anyone in between can read and change everything, the keystrokes included.
/// And everyone who reaches the port can try to log in. Only do this when
/// someone at this machine has asked for it.
///
/// With `only_here` just this machine can connect. `on_ready` gets the port,
/// which the system picks if `port` is 0. Raises `Failed` if the port is taken.
///
/// With `announce`, this machine also answers those who look for machines in the
/// network, so that nobody has to type its address. `on_announced` gets the port
/// for that, and `on_hidden` why it does not work.
pub async fn serve_direct(
  port~ : UInt16 = DIRECT_PORT,
  only_here~ : Bool = false,
  announce? : Announcement,
  on_ready~ : (UInt16) -> Unit = _ => (),
  on_announced~ : (UInt16) -> Unit = _ => (),
  on_hidden~ : (String) -> Unit = _ => (),
  handle : async (Connection, String) -> Unit,
) -> Unit {
  let server = open_port(port, only_here~)
  defer server.close()
  let port = server.local_addr().port
  on_ready(port)
  let mut callers = 0
  @async.with_task_group(group => {
    if announce is Some(announcement) {
      group.spawn_bg(no_wait=true, () => {
        answer_nearby(
          announcement,
          direct=port,
          only_here~,
          on_ready=on_announced,
        ) catch {
          _ if @async.is_being_cancelled() => return
          NetError::Failed(_, why) => on_hidden(why)
          error => on_hidden(error.to_string())
        }
      })
    }
    for ;; {
      let tcp = server.accept() catch {
        error if @async.is_being_cancelled() => raise error
        // It has gone already, or there are too many open files.
        _ => {
          @async.sleep(100)
          continue
        }
      }
      if callers >= MAX_CALLERS {
        tcp.close()
        continue
      }
      callers += 1
      group.spawn_bg(allow_failure=true, no_wait=true, () => {
        defer {
          callers -= 1
        }
        let connection = Connection(tcp, Peer, max_length=MAX_BEFORE_LOGIN)
        defer connection.close()
        handle(connection, ip_text(tcp.remote_addr().ip))
      })
    }
  })
}

///|
async fn open_port(port : UInt16, only_here~ : Bool) -> @socket.TcpServer {
  // `reuse_addr`, or the sessions that just ended would keep the port for a
  // while.
  let open = place => {
    @socket.TcpServer(@socket.Addr::parse("\{place}:\{port}"), reuse_addr=true)
  }
  (() => {
    if only_here {
      return open("127.0.0.1")
    }
    // macOS would give us a port that another program has for IPv4 only, and
    // viewers would come to that one.
    let v4 = open("0.0.0.0")
    if port == 0 {
      return v4
    }
    v4.close()
    // This one takes IPv4, too, but there may be no IPv6.
    open("[::]") catch {
      error if @async.is_being_cancelled() => raise error
      _ => open("0.0.0.0")
    }
  })() catch {
    error if @async.is_being_cancelled() => raise error
    error => raise Failed(Peer, "port \{port}: \{error}")
  }
}

///|
/// Without brackets, and an IPv4 address as such even if it came by an IPv6
/// socket: failed logins count for this text.
fn ip_text(ip : @socket.IpAddr) -> String {
  let text = ip.to_string()
  let text = match text {
    ['[', .. rest, ']'] => rest.to_owned()
    text => text
  }
  match text.strip_prefix("::ffff:") {
    Some(v4) if v4.contains(".") => v4.to_owned()
    _ => text
  }
}

///|
/// The address by which others on the same network most likely reach this
/// machine, or `None` without a network. It sends nothing.
pub async fn own_address() -> String? {
  // An address set aside for documentation: this only asks the system which way
  // it would go.
  let udp = @socket.UdpClient(@socket.Addr::parse("192.0.2.1:9")) catch {
    error if @async.is_being_cancelled() => raise error
    _ => return None
  }
  defer udp.close()
  Some(ip_text(udp.local_addr().ip))
}
