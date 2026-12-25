///|
/// Where RustDesk's machines listen for others that look for them, by UDP.
pub const NEARBY_PORT : UInt16 = 21119

///|
/// The longest message either side has reason to send.
const MAX_NEARBY_LENGTH : Int32 = 2048

///|
/// Machines shown from one search. Anyone in the network can send any number.
const MAX_NEARBY : Int32 = 64

///|
/// Machines behind one address, which may be several users of one computer.
const MAX_PER_ADDRESS : Int32 = 4

///|
/// Answers in one second. They are longer than what asks for them, so someone
/// could otherwise have us send much to a third.
const MAX_ANSWERS : Int32 = 20

///|
/// A machine that answered. All of it but the IP address is only what it says.
#derive(Eq, Debug)
pub(all) struct Nearby {
  id : String
  /// Any of these can be empty.
  hostname : String
  username : String
  platform : String
  /// For `connect_direct`, with the port if it is not the usual one.
  address : String
  /// It said that viewers can connect by address. RustDesk's machines never say
  /// so, whether they allow it or not.
  is_direct : Bool
}

///|
/// What a machine tells about itself to whoever asks in the network.
pub(all) struct Announcement {
  /// Empty without a server. The address takes its place then: RustDesk connects
  /// without a server to an ID that is an address.
  id : String
  hostname : String
  platform : String
  /// Where to listen; `NEARBY_PORT` unless for a test.
  port : UInt16
}

///|
pub fn Announcement::Announcement(
  id~ : String = "",
  hostname~ : String,
  platform~ : String,
  port~ : UInt16 = NEARBY_PORT,
) -> Announcement {
  { id, hostname, platform, port, }
}

///|
#borrow(socket)
extern "c" fn allow_broadcast(socket : @types.Fd) -> Int32 = "desk_net_allow_broadcast"

///|
extern "c" fn interfaces() -> Bytes = "desk_net_interfaces"

///|
/// An IPv4 address of this machine and its network. All are 0 to 2^32 - 1.
priv struct Interface {
  ip : UInt32
  mask : UInt32
  /// 0 if there is none.
  broadcast : UInt32
}

///|
fn Interface::all() -> Array[Interface] {
  let bytes = interfaces()
  let word = (at : Int32) => {
    (bytes[at].to_uint() << 24) |
    (bytes[at + 1].to_uint() << 16) |
    (bytes[at + 2].to_uint() << 8) |
    bytes[at + 3].to_uint()
  }
  Array::makei(bytes.length() / 12, i => {
    ip: word(12 * i),
    mask: word(12 * i + 4),
    broadcast: word(12 * i + 8),
  })
}

///|
/// `None` if this is no IPv4 address.
fn v4_number(text : String) -> UInt32? {
  let mut number = 0U
  let mut parts = 0
  for part in text.split(".") {
    let byte = @string.parse_int(part, radix=10) catch { _ => return None }
    guard byte is (0..<256) else { return None }
    number = (number << 8) | byte.reinterpret_as_uint()
    parts += 1
  }
  if parts == 4 {
    Some(number)
  } else {
    None
  }
}

///|
/// Whether this address belongs to a network we are in, by RustDesk's rules: one
/// set aside for private networks, or the same network as one of ours.
fn is_nearby(ip : UInt32, ours : Array[Interface]) -> Bool {
  let within = (net : UInt32, bits : Int32) => (ip ^ net) >> (32 - bits) == 0
  // 10.0.0.0, 172.16.0.0, 192.168.0.0, 169.254.0.0, 127.0.0.0, 100.64.0.0
  within(0x0A000000, 8) ||
  within(0xAC100000, 12) ||
  within(0xC0A80000, 16) ||
  within(0xA9FE0000, 16) ||
  within(0x7F000000, 8) ||
  within(0x64400000, 10) ||
  ours.iter().any(one => one.mask != 0 && ((ip ^ one.ip) & one.mask) == 0)
}

///|
/// Where someone in one of our networks reaches us.
fn our_address(theirs : UInt32, ours : Array[Interface]) -> String {
  for one in ours {
    if one.mask != 0 && ((theirs ^ one.ip) & one.mask) == 0 {
      return v4_text(one.ip)
    }
  }
  match ours {
    // On this machine itself.
    [one, ..] if theirs >> 24 != 127 => v4_text(one.ip)
    _ => "127.0.0.1"
  }
}

///|
fn v4_text(ip : UInt32) -> String {
  "\{ip >> 24}.\{(ip >> 16) & 255}.\{(ip >> 8) & 255}.\{ip & 255}"
}

///|
fn packed(message : @proto.PeerDiscovery) -> Bytes raise {
  @proto.encode(@proto.RendezvousMessage(union=PeerDiscovery(message)))
}

///|
fn unpacked(packet : Bytes) -> @proto.PeerDiscovery? {
  let message : @proto.RendezvousMessage = @proto.decode(packet) catch {
    _ => return None
  }
  match message.union {
    PeerDiscovery(message) => Some(message)
    _ => None
  }
}

///|
/// Looks for machines in the networks this one is in, for as many milliseconds
/// as `lasting` says, and tells each once. Only finds those that are willing:
/// ours while they take viewers by address, and RustDesk's unless told
/// otherwise.
///
/// The first time, macOS may ask the user whether this app may look for devices
/// in the local network. Until that is allowed nothing is found.
///
/// `at` names addresses to ask instead of everybody, for tests.
pub async fn find_nearby(
  lasting~ : Int32 = 3000,
  at? : Array[String],
  on_found : (Nearby) -> Unit,
) -> Unit {
  let udp = @socket.UdpServer(@socket.Addr::parse("0.0.0.0:0"))
  defer udp.close()
  let ours = Interface::all()
  let places = match at {
    Some(places) => places.map(place => @socket.Addr::parse(place))
    None => {
      allow_broadcast(udp.fd()) |> ignore
      // The first reaches only one network on macOS.
      let all = [0xFFFFFFFFU]
      for one in ours {
        if one.broadcast != 0 && !all.contains(one.broadcast) {
          all.push(one.broadcast)
        }
      }
      all.map(ip => @socket.Addr(@socket.IpAddr::v4(ip), NEARBY_PORT))
    }
  }
  let question = @proto.PeerDiscovery::default()
  question.cmd = "ping"
  let question = packed(question)
  let found : Array[Nearby] = []
  @async.with_timeout_opt(lasting, () => {
    @async.with_task_group(group => {
      group.spawn_bg(no_wait=true, () => {
        // Packets get lost.
        for _ in 0..<2 {
          for place in places {
            // Some interfaces may not let us.
            udp.send(question, place) catch {
              error if @async.is_being_cancelled() => raise error
              _ => ()
            }
          }
          @async.sleep(700)
        }
      })
      while found.length() < MAX_NEARBY {
        let (packet, from) = udp.recv(max_len=MAX_NEARBY_LENGTH) catch {
          error if @async.is_being_cancelled() => raise error
          _ => {
            @async.sleep(20)
            continue
          }
        }
        let ip = ip_text(from.ip)
        guard v4_number(ip) is Some(number) &&
          is_nearby(number, ours) &&
          // Not this machine itself, unless asked.
          (at is Some(_) || !ours.iter().any(one => one.ip == number)) &&
          unpacked(packet) is Some(answer) &&
          read_answer(answer, ip) is Some(machine) else {
          continue
        }
        let same = found.filter(other => without_port(other.address) == ip)
        if same.length() < MAX_PER_ADDRESS &&
          !same.iter().any(other => other.id == machine.id) {
          found.push(machine)
          on_found(machine)
        }
      }
      group.return_immediately()
    })
  })
  |> ignore
}

///|
fn without_port(address : String) -> String {
  match address.find(":") {
    Some(at) => address[:at].to_owned()
    None => address
  }
}

///|
/// `None` for what no machine would say.
fn read_answer(answer : @proto.PeerDiscovery, ip : String) -> Nearby? {
  guard answer.cmd == "pong" &&
    answer.id.length() is (1..<=64) &&
    answer.id
    .iter()
    .all(c => {
      c.is_ascii_alphabetic() ||
      c.is_ascii_digit() ||
      c is ('-' | '_' | '.' | ':')
    }) else {
    return None
  }
  let port = direct_port(answer.misc)
  Some({
    id: answer.id,
    hostname: plain(answer.hostname),
    username: plain(answer.username),
    platform: plain(answer.platform),
    address: match port {
      Some(port) if port != DIRECT_PORT => "\{ip}:\{port}"
      _ => ip
    },
    is_direct: port is Some(_),
  })
}

///|
/// Names are shown, so nothing in them may break a line or turn the direction of
/// writing around.
fn plain(name : String) -> String {
  let text = StringBuilder()
  let mut length = 0
  for c in name {
    if length == 64 {
      break
    }
    if c >= ' ' &&
      !(c is ('\u{7f}'..<='\u{9f}')) &&
      !(c is ('\u{200b}'..<='\u{200f}')) &&
      !(c is ('\u{2028}'..<='\u{202e}')) &&
      !(c is ('\u{2066}'..<='\u{2069}')) {
      text.write_char(c)
      length += 1
    }
  }
  text.to_string().trim().to_owned()
}

///|
/// RustDesk leaves `misc` empty and does not read it. Ours say there where they
/// take viewers.
fn direct_port(misc : String) -> UInt16? {
  let json = @json.parse(misc) catch { _ => return None }
  match json {
    { "direct_port": Number(port, ..), .. } if port >= 1 &&
      port <= 65535 &&
      port.floor() == port => Some(port.to_int().to_uint16())
    _ => None
  }
}

///|
/// Answers those who look for machines in the network, until cancelled. Raises
/// `Failed` if the port is taken, for example by RustDesk's own app.
async fn answer_nearby(
  announcement : Announcement,
  direct~ : UInt16,
  only_here~ : Bool,
  on_ready~ : (UInt16) -> Unit,
) -> Unit {
  let place = if only_here { "127.0.0.1" } else { "0.0.0.0" }
  let udp = @socket.UdpServer(
    @socket.Addr::parse("\{place}:\{announcement.port}"),
  ) catch {
    error if @async.is_being_cancelled() => raise error
    error => raise Failed(Peer, "port \{announcement.port}: \{error}")
  }
  defer udp.close()
  on_ready(udp.local_addr().port)
  let answer = @proto.PeerDiscovery::default()
  answer.cmd = "pong"
  answer.id = announcement.id
  answer.hostname = announcement.hostname
  answer.platform = announcement.platform
  // The user's name is nobody's business before a login.
  answer.misc = "{\"direct_port\":\{direct}}"
  let mut second = 0L
  let mut answers = 0
  for ;; {
    let (packet, from) = udp.recv(max_len=MAX_NEARBY_LENGTH) catch {
      error if @async.is_being_cancelled() => raise error
      _ => {
        @async.sleep(100)
        continue
      }
    }
    guard unpacked(packet) is Some({ cmd: "ping", .. }) &&
      v4_number(ip_text(from.ip)) is Some(ip) else {
      continue
    }
    let ours = Interface::all()
    guard is_nearby(ip, ours) else { continue }
    let now = @async.now() / 1000
    if now != second {
      second = now
      answers = 0
    }
    guard answers < MAX_ANSWERS else { continue }
    answers += 1
    if announcement.id == "" {
      let here = our_address(ip, ours)
      answer.id = if direct == DIRECT_PORT { here } else { "\{here}:\{direct}" }
    }
    udp.send(packed(answer), from) catch {
      error if @async.is_being_cancelled() => raise error
      _ => ()
    }
  }
}
