# desk

A remote desktop client in [MoonBit](https://www.moonbitlang.com) that speaks RustDesk's protocol. It is not affiliated with RustDesk.

The viewer works: its window finds a machine through a rendezvous server, connects to it straight if it can and otherwise through the relay, logs in, shows the screen, plays the sound, sends mouse and keyboard input, shares the clipboard and copies files both ways. When the connection is lost, it comes back by itself. It can also connect straight to a machine's address, unencrypted, where RustDesk allows that, and find machines in the local network. It has been tested on macOS against a small Rust program built from RustDesk's source. With a real RustDesk server and a Mac running RustDesk behind it, login, video, mouse and typing work; the finer points of control, sound, the clipboard, files and reconnecting are still to be tried there. [app/README.md](app/README.md) says how to run it, and [PLAN.md](PLAN.md) has the design and the next phases.

The other side, sharing a Mac, works with our own viewer: from the app's window or a command-line program, with the screen, mouse, keyboard, sound, clipboard and files. Only the screen, mouse and keyboard have been tried on a real Mac so far, the rest in tests, and the RustDesk app has not connected to it yet; see [host/README.md](host/README.md).

| Directory | Contents |
|---|---|
| `proto/` | RustDesk's protobuf messages, generated |
| `protobuf/` | The runtime they need, with fixes |
| `crypto/` | XSalsa20-Poly1305 and keyed BLAKE2b |
| `zstd/` | Zstandard, both ways |
| `wire/` | Frames and the encrypted stream |
| `handshake/` | Key exchange as viewer, host and server client |
| `session/` | The viewer's login, displays, video and settings, without I/O |
| `hosting/` | The controlled machine's side of a session: login, permissions, quality; without I/O |
| `media/` | Captures a Mac's screen and encodes it as VP9; `sound/` does the same for what it plays, as Opus |
| `host/` | Serves viewers with a machine's screen, input, sound and clipboard; `files/` serves its files, `mac/` is a Mac's, and `main/` the program |
| `transfer/` | File transfer from both sides, without I/O |
| `files/` | Reads and writes files for `transfer/` |
| `clipboard/` | What of a clipboard is shared, and how; `system/` has the one of macOS |
| `input/` | Mouse and keyboard events for each kind of machine; `system/` carries them out on a Mac |
| `net/` | Rendezvous server, relay and encrypted connection, from both sides |
| `viewer/` | Joins a connection and a session |
| `app/` | The app: window, page and settings |
| `oracle/`, `interop/` | Live tests against RustDesk's source |
| `vendor/` | The protobuf generator, with fixes |
| `experiments/` | Throwaway code that settled questions in the plan |

## Use it as a library

```bash
moon add bobzhang/desk
```

This is a viewer that logs in and tells what arrives. `viewer` and `net` need a native build; `proto`, `crypto`, `zstd`, `wire`, `handshake`, `session`, `hosting` and `transfer` do no I/O and run on every backend. The package leaves out the app and the live tests, which are in [the repository](https://github.com/bobzhang/desk.mbt).

```moonbit
async fn main {
  let remote = @viewer.Remote::connect(
    server="rustdesk.example.com",
    server_key="the server's public key",
    config=@session.Config(
      peer_id="123456789",
      my_id="desk-example",
      my_name="Example",
      platform="Mac OS",
      session_id=1,
      password="secret",
    ),
  )
  defer remote.abort()
  while remote.next() is Some(events) {
    for event in events {
      match event {
        LoggedIn(peer) => println("connected to \{peer.hostname}")
        PasswordNeeded(_) => println("the password is wrong or missing")
        Video(video) => println("\{video.frames.length()} frames")
        _ => ()
      }
    }
  }
}
```

It imports `bobzhang/desk/viewer`, `bobzhang/desk/session` and `moonbitlang/core/async`. `media`, `host/mac` and `clipboard/system` do their work on macOS only; `media` links `libvpx` from Homebrew.

## Testing

On an Apple silicon Mac with MoonBit and Homebrew's `libsodium`, `libvpx` and `zstd`:

```bash
moon test --target all
```

For a quick run while editing:

```bash
moon test --target wasm
```

The app has [its own tests](app/README.md). The live tests need Rust as well; see [oracle/README.md](oracle/README.md).

## Licence

AGPL-3.0-only, like RustDesk, whose message definitions this uses. See [LICENSE](LICENSE). `protobuf/` and `vendor/protoc-gen-mbt` are Apache-2.0; see [their licence](protobuf/LICENSE).
