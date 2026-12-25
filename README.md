# desk

A remote desktop client in [MoonBit](https://www.moonbitlang.com) that speaks RustDesk's protocol. It is not affiliated with RustDesk.

The viewer works: its window finds a machine through a rendezvous server, connects to it straight in the same network and otherwise through the relay, logs in, shows the screen, plays the sound, sends mouse and keyboard input, shares the clipboard and copies files both ways. When the connection is lost, it comes back by itself. It can also connect straight to a machine's address, unencrypted, where RustDesk allows that, and find machines in the local network. It has been tested on macOS against a small Rust program built from RustDesk's source. With a real RustDesk server and a Mac running RustDesk behind it, login, video, mouse and typing work; the finer points of control, sound, the clipboard, files and reconnecting are still to be tried there. [app/README.md](app/README.md) says how to run it, and [PLAN.md](PLAN.md) has the design and the next phases.

The other side, sharing a Mac, works with our own viewer: from the app's window or a command-line program, with the screen, mouse, keyboard, sound, clipboard and files. Only the screen, mouse and keyboard have been tried on a real Mac so far, the rest in tests, and the RustDesk app has not connected to it yet; see [host/README.md](host/README.md).

| Directory | Contents |
|---|---|
| `proto/` | RustDesk's protobuf messages, generated |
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
| `vendor/` | The protobuf generator and runtime, with fixes |
| `experiments/` | Throwaway code that settled questions in the plan |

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

AGPL-3.0-only, like RustDesk, whose message definitions this uses. See [LICENSE](LICENSE). `vendor/protoc-gen-mbt` is Apache-2.0; see [its licence](vendor/protoc-gen-mbt/LICENSE).
