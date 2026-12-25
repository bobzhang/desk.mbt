///|
const PEER_ID : String = "123456789"

///|
/// One handshake with RustDesk's code over a real connection.
priv struct Link {
  tcp : @socket.Tcp
  channel : @wire.Channel
}

///|
async fn Link::next(self : Link) -> Bytes {
  for ;; {
    if self.channel.next() is Some(message) {
      return message
    }
    guard self.tcp.read() is Some(bytes) else { fail("connection closed") }
    self.channel.receive(bytes)
  }
}

///|
async fn Link::send(self : Link, message : BytesView) -> Unit {
  self.tcp.write(self.channel.send(message))
}

///|
fn signing_key(seed : Byte) -> @ed25519.PrivateKey raise {
  @ed25519.PrivateKey::from_seed(Bytes::make(32, seed))
}

///|
/// We are the viewer: `peer` signed its key, and the server vouched for the peer.
async fn as_viewer(link : Link) -> Unit {
  let (server, peer) = (signing_key(1), signing_key(2))
  let identity = @proto.encode(
    @proto.IdPk(PEER_ID, peer.public_key().to_bytes(), "", 0),
  )
  let peer_key = @handshake.verify_peer(
    server.sign(identity) + identity,
    server_key=server.public_key().to_bytes(),
    peer_id=PEER_ID,
  )
  let (reply, cipher) = @handshake.viewer_reply(
    link.next(),
    peer_id=PEER_ID,
    peer_key~,
  )
  link.send(reply)
  link.channel.secure(cipher)
}

///|
async fn as_host(link : Link) -> Unit {
  let (host, first) = @handshake.Host::start(
    id=PEER_ID,
    signing_seed=signing_key(2).seed(),
  )
  link.send(first)
  link.channel.secure(host.finish(link.next()))
}

///|
async fn as_client(link : Link) -> Unit {
  let (reply, cipher) = @handshake.server_reply(
    link.next(),
    server_key=signing_key(1).public_key().to_bytes(),
  )
  link.send(reply)
  link.channel.secure(cipher)
}

///|
/// Sends messages of every header size; RustDesk's code decrypts each and sends
/// it back encrypted with its own key and counter.
async fn exchange(link : Link) -> Int32 {
  let sizes = [
    0,
    1,
    2,
    47,
    48,
    0x3FFF - 16,
    0x4000 - 16,
    70_000,
    0x3FFFFF - 16,
    0x400000 - 16,
    5,
  ]
  for _ in 0..<500 {
    sizes.push(100)
  }
  for i, size in sizes {
    let message = @env.rand(size).unwrap()
    link.send(message)
    guard link.next() == message else { fail("message \{i} came back changed") }
  }
  sizes.length()
}

///|
/// Each case the oracle serves, our side of it, and the error we must raise.
let cases : Array[(String, async (Link) -> Unit, @handshake.HandshakeError?)] = [
  ("host", as_viewer, None),
  ("host_v0", as_viewer, None),
  ("host_v3", as_viewer, None),
  ("viewer", as_host, None),
  ("viewer_v0", as_host, None),
  ("viewer_v2", as_host, Some(UnofferedVersion(2))),
  ("viewer_without_identity", as_host, Some(PlaintextRequested)),
  ("viewer_expecting_another_key", as_host, Some(PlaintextRequested)),
  ("server_v0", as_client, None),
  ("server_v1", as_client, None),
  ("server_v3", as_client, None),
]

///|
async fn run_case(
  port : UInt16,
  handshake : async (Link) -> Unit,
  expected : @handshake.HandshakeError?,
) -> String {
  let tcp = @socket.Tcp::connect(Addr(@socket.IpAddr("127.0.0.1"), port))
  defer tcp.close()
  let link = { tcp, channel: @wire.Channel(), }
  let refused : @handshake.HandshakeError? = try {
    handshake(link)
    None
  } catch {
    @handshake.HandshakeError::UnofferedVersion(v) => Some(UnofferedVersion(v))
    @handshake.HandshakeError::PlaintextRequested => Some(PlaintextRequested)
    error => raise error
  }
  guard refused == expected else { fail("got \{@debug.to_string(refused)}") }
  match refused {
    None => "\{exchange(link)} messages each way"
    Some(error) => "refused with \{@debug.to_string(error)}"
  }
}

///|
/// Runs every handshake and session against the Rust oracle, or only the cases
/// named as arguments. See oracle/README.md.
async fn main {
  let only = @env.args()[1:]
  let mut run_count = 0
  let mut failed = 0
  let folder = @fs.tmpdir(prefix="desk-interop")
  defer @fs.remove(folder, recursive=true)
  let (here, there) = ("\{folder}/here", "\{folder}/there")
  @fs.mkdir(here)
  @fs.mkdir(there)
  @async.with_task_group(group => {
    let (output, stdout) = @process.read_from_process()
    let (stdin, input) = @process.write_to_process()
    // The oracle stops when `input` closes.
    defer input.close()
    group.spawn_bg(no_wait=true, () => {
      @process.run(
        "oracle/target/debug/oracle",
        ["serve"],
        extra_env={ "ORACLE_FILES": there },
        stdin=Shared(stdin),
        stdout=Shared(stdout),
      )
      |> ignore
    })
    let ports : Map[String, UInt16] = Map([])
    while output.text.read_line() is Some(line) && line != "ready" {
      guard line.split(" ").to_array() is [name, port] else {
        fail("unexpected line from the oracle: \{line}")
      }
      ports[name.to_owned()] = @string.parse_int(port).to_uint16()
    }
    let check : async (String, async () -> String) -> Unit = (name, run) => {
      guard only.is_empty() || only.contains(name) else { return }
      run_count += 1
      let result = @async.with_timeout(20_000, run) catch {
        error => {
          failed += 1
          "FAILED: \{error}"
        }
      }
      println("\{name}: \{result}")
    }
    for case in cases {
      let (name, handshake, expected) = case
      check(name, () => run_case(ports[name], handshake, expected))
    }
    let world = { ports, reports: { output, }, input, here, there, }
    for case in world_cases {
      let (name, run) = case
      check(name, () => run(world))
    }
    if only.contains("server") {
      check("server", () => real_server(world))
    }
    if only.contains("real") {
      check("real", () => real_mac(world))
    }
  })
  println("\{run_count - failed} of \{run_count} cases passed")
  if failed > 0 || run_count == 0 {
    // This runs no `defer`.
    @fs.remove(folder, recursive=true)
    @env.exit(1)
  }
}
