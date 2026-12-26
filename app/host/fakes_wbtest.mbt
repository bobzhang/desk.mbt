///|
const PEER : String = "123456789"

///|
/// A machine behind its own server and relay, all on loopback. What it says is
/// up to `script`, which runs once per connection, after the encryption starts.
priv struct Machine {
  rendezvous : @socket.TcpServer
  relay : @socket.TcpServer
  /// For connections by address.
  direct : @socket.TcpServer
  /// How many more times the server says that the machine is offline.
  mut offline : Int32
  /// The seed of its signing key.
  mut seed : Byte
}

///|
/// The machine's end of a connection.
priv struct Peer {
  socket : @socket.Tcp
  channel : @wire.Channel
}

///|
async fn listen() -> @socket.TcpServer {
  @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
}

///|
fn signing_key(seed : Byte) -> @ed25519.PrivateKey raise {
  @ed25519.PrivateKey::from_seed(Bytes::make(32, seed))
}

///|
fn server_key() -> String raise {
  @base64.encode(signing_key(1).public_key().to_bytes())
}

///|
async fn Machine::start(
  group : @async.TaskGroup,
  script : async (Peer) -> Unit,
) -> Machine {
  let machine = {
    rendezvous: listen(),
    relay: listen(),
    direct: listen(),
    offline: 0,
    seed: 2,
  }
  accept_all(group, machine.rendezvous, peer => {
    peer.receive() |> ignore
    if machine.offline > 0 {
      machine.offline -= 1
      let response = @proto.PunchHoleResponse::default()
      response.failure = OFFLINE
      peer.write(
        @proto.encode(
          @proto.RendezvousMessage(union=PunchHoleResponse(response)),
        ),
      )
      return
    }
    let identity = @proto.encode(
      @proto.IdPk(
        PEER,
        signing_key(machine.seed).public_key().to_bytes(),
        "",
        0,
      ),
    )
    let response = @proto.RelayResponse::default()
    response.uuid = "the-uuid"
    response.relay_server = "127.0.0.1:\{machine.relay.local_addr().port}"
    response.union = Pk(signing_key(1).sign(identity) + identity)
    peer.write(
      @proto.encode(@proto.RendezvousMessage(union=RelayResponse(response))),
    )
  })
  accept_all(group, machine.relay, peer => {
    peer.receive() |> ignore
    let (host, first) = @handshake.Host::start(
      id=PEER,
      signing_seed=signing_key(machine.seed).seed(),
    )
    peer.write(first)
    guard peer.receive() is Some(reply) else { return }
    peer.channel.secure(host.finish(reply))
    script(peer)
  })
  accept_all(group, machine.direct, script)
  machine
}

///|
fn accept_all(
  group : @async.TaskGroup,
  server : @socket.TcpServer,
  handle : async (Peer) -> Unit,
) -> Unit {
  group.add_defer(() => server.close())
  group.spawn_bg(no_wait=true, () => {
    for ;; {
      let peer = {
        socket: server.accept(),
        channel: @wire.Channel(max_length=1 << 26),
      }
      group.spawn_bg(no_wait=true, () => {
        defer peer.socket.close()
        handle(peer) catch {
          // The viewer cut the connection, as it does when it leaves early.
          @io.ReaderError::TransportError(_, ..)
          | @io.WriterError::TransportError(_, ..) => ()
          error => raise error
        }
      })
    }
  })
}

///|
fn Machine::address(self : Machine) -> String {
  "127.0.0.1:\{self.rendezvous.local_addr().port}"
}

///|
async fn Peer::receive(self : Peer) -> Bytes? {
  for ;; {
    if self.channel.next() is Some(message) {
      return Some(message)
    }
    guard self.socket.read() is Some(bytes) else { return None }
    self.channel.receive(bytes)
  }
}

///|
async fn Peer::write(self : Peer, message : Bytes) -> Unit {
  self.socket.write(self.channel.send(message))
}

///|
async fn Peer::send(self : Peer, union : @proto.Message_Union) -> Unit {
  self.write(@proto.encode(@proto.Message(union~)))
}

///|
async fn Peer::misc(self : Peer, union : @proto.Misc_Union) -> Unit {
  self.send(Misc(@proto.Misc(union~)))
}

///|
/// The next message, or `None` once the viewer has closed the connection.
async fn Peer::next(self : Peer) -> @proto.Message_Union? {
  guard self.receive() is Some(bytes) else { return None }
  Some((@proto.decode(bytes) : @proto.Message).union)
}

///|
async fn[T] Peer::until(self : Peer, pick : (@proto.Message_Union) -> T?) -> T {
  while self.next() is Some(union) {
    if pick(union) is Some(found) {
      return found
    }
  }
  fail("the viewer left")
}

///|
/// Everything until the viewer closes the connection.
async fn Peer::rest(self : Peer) -> Array[@proto.Message_Union] {
  let all = []
  while self.next() is Some(union) {
    all.push(union)
  }
  all
}

///|
fn login_request(union : @proto.Message_Union) -> @proto.LoginRequest? {
  match union {
    LoginRequest(request) => Some(request)
    _ => None
  }
}

///|
fn refreshed(union : @proto.Message_Union) -> Unit? {
  match union {
    Misc({ union: RefreshVideoDisplay(_) | RefreshVideo(_), }) => Some(())
    _ => None
  }
}

///|
async fn Peer::refuse(self : Peer, reason : String) -> Unit {
  self.send(
    LoginResponse(@proto.LoginResponse(false, false, b"", union=Error(reason))),
  )
}

///|
async fn Peer::ask_login(self : Peer) -> @proto.LoginRequest {
  self.send(Hash(@proto.Hash("salt01", "abc123")))
  self.until(login_request)
}

///|
async fn Peer::accept(self : Peer) -> Unit {
  let info : @proto.PeerInfo = Default::default()
  info.username = "ann"
  info.hostname = "far"
  info.platform = "Linux"
  info.version = "1.5.5"
  info.displays = [
    @proto.DisplayInfo(0, 0, 1920, 1080, "one", true, false, 1),
    @proto.DisplayInfo(1920, 0, 1280, 720, "two", true, false, 1),
  ]
  self.send(
    LoginResponse(@proto.LoginResponse(false, false, b"", union=PeerInfo(info))),
  )
}

///|
async fn Peer::video(
  self : Peer,
  display : Int32,
  key : Bool,
  data : Bytes,
) -> Unit {
  let frames = @proto.EncodedVideoFrames([
    @proto.EncodedVideoFrame(data, key, 7),
  ])
  self.send(VideoFrame(@proto.VideoFrame(display, union=Vp9S(frames))))
}

///|
/// Says how it sends sound, or would.
async fn Peer::sound_format(
  self : Peer,
  rate~ : UInt32 = 48000,
  channels~ : UInt32 = 2,
) -> Unit {
  self.misc(AudioFormat(@proto.AudioFormat(rate, channels)))
}

///|
async fn Peer::sound(self : Peer, packet : Bytes) -> Unit {
  self.send(AudioFrame(@proto.AudioFrame(packet)))
}

///|
/// The viewer under test, with its settings and page in a new folder.
priv struct Bench {
  host : Host
  folder : String
  machine : Machine
  /// What the page asked of the window.
  asked_full_screen : Array[Bool]
  /// When the window was brought to the front and let go again.
  came_forward : Array[Bool]
  /// How many viewers were connected, after each change.
  counts : Array[Int32]
}

///|
async fn with_bench(
  script : async (Peer) -> Unit,
  test_ : async (Bench) -> Unit,
  clipboard? : @clipboard.Clipboard,
  patience~ : Patience = Patience(),
  station~ : Station = Station::pattern(),
  trash~ : Bool = true,
) -> Unit {
  let folder = @fs.tmpdir(prefix="desk-host")
  defer @fs.remove(folder, recursive=true)
  // Only to end a test that hangs. A busy machine takes several seconds.
  @async.with_timeout(30_000, () => {
    @async.with_task_group(group => {
      let machine = Machine::start(group, script)
      @fs.write_text(
        "\{folder}/index.html",
        "<title>desk</title>",
        create_mode=CreateOrTruncate,
      )
      @fs.mkdir("\{folder}/files")
      @fs.mkdir("\{folder}/trash")
      let asked_full_screen = []
      let counts = []
      let came_forward = []
      let host = Host::start(
        dist=folder,
        settings="\{folder}/data/settings.json",
        group~,
        station~,
        ask_full_screen=on => asked_full_screen.push(on),
        come_forward=asking => came_forward.push(asking),
        count_viewers=count => counts.push(count),
        clipboard?,
        patience~,
        files="\{folder}/files",
        trash?=if trash {
          Some(@files.Trash::folder("\{folder}/trash"))
        } else {
          None
        },
      )
      group.spawn_bg(no_wait=true, () => host.run())
      test_({ host, folder, machine, asked_full_screen, came_forward, counts, })
      group.return_immediately()
    })
  })
}

///|
/// The page's end of the socket.
priv struct Client {
  ws : @websocket.Conn
}

///|
priv enum Got {
  Message(@link.ToPage)
  Frame(@link.VideoHead, Bytes)
  Sound(Bytes)
}

///|
async fn Bench::open(self : Bench) -> Client {
  let origin = "http://\{self.host.authority}"
  let ws = @websocket.Conn::connect(
    "ws://\{self.host.authority}/ws?\{self.host.token}",
    headers={ "Origin": origin },
  )
  { ws, }
}

///|
/// A page that has loaded and shown what it was told first.
async fn Bench::page(self : Bench) -> Client {
  let page = self.open()
  page.send(Ready(decoders=["VP9", "AV1"], full_colour=false))
  guard page.next() is Message(Saved(..)) else { fail("no saved settings") }
  guard page.next() is Message(Watch(..)) else { fail("not how to watch") }
  page
}

///|
async fn Bench::connect(
  self : Bench,
  page : Client,
  password~ : String = "secret",
) -> Unit {
  page.send(
    Connect(
      server=self.machine.address(),
      key=server_key(),
      peer_id=PEER,
      password~,
    ),
  )
}

///|
async fn Bench::connect_directly(self : Bench, page : Client) -> Unit {
  let port = self.machine.direct.local_addr().port
  page.send(ConnectDirect(address=" localhost:\{port}", password="secret"))
}

///|
/// A page that is watching the machine.
async fn Bench::watching(self : Bench) -> Client {
  let page = self.page()
  self.connect(page)
  page.status_is(status => status is Watching(..))
  page
}

///|
async fn Client::send(self : Client, message : @link.FromPage) -> Unit {
  self.ws.send_text(message.encode())
}

///|
async fn Client::next(self : Client) -> Got {
  let message = self.ws.recv()
  match message.kind {
    Text => Message(@link.ToPage::decode(message.text.read_all()))
    Binary => {
      let bytes = message.read_all()
      if bytes[@link.KIND_AT] == @link.SOUND {
        return Sound(bytes[@link.SOUND_HEAD_LENGTH:].to_owned())
      }
      guard @link.VideoHead::read(bytes) is Some(head) else {
        fail("a broken video head")
      }
      Frame(head, bytes[@link.VIDEO_HEAD_LENGTH:].to_owned())
    }
  }
}

///|
/// The next one that is not about sharing this Mac, which comes when it likes.
async fn Client::next_other(self : Client) -> Got {
  self.until(got => if got is Message(Share(_)) { None } else { Some(got) })
}

///|
async fn[T] Client::until(self : Client, pick : (Got) -> T?) -> T {
  for ;; {
    if pick(self.next()) is Some(found) {
      return found
    }
  }
}

///|
async fn Client::status(self : Client) -> @link.Status {
  self.until(got => {
    match got {
      Message(Status(status)) => Some(status)
      _ => None
    }
  })
}

///|
/// Waits for a status, whatever comes before.
async fn Client::status_is(
  self : Client,
  wanted : (@link.Status) -> Bool,
) -> Unit {
  while !wanted(self.status()) {

  }
}

///|
/// Waits for the end and returns why.
async fn Client::ended(self : Client) -> String {
  for ;; {
    if self.status() is Idle(error~) && error != "" {
      return error
    }
  }
}

///|
async fn Client::sound(self : Client) -> Bytes {
  self.until(got => if got is Sound(packet) { Some(packet) } else { None })
}

///|
async fn Client::frame(self : Client) -> (@link.VideoHead, Bytes) {
  self.until(got => {
    match got {
      Frame(head, data) => Some((head, data))
      _ => None
    }
  })
}
