# Porting RustDesk to MoonBit

Source: `rustdesk/rustdesk` at `bce0943` (24 Dec 2026, version 1.5.5), with the `hbb_common` submodule at `4aa4ed2`, cloned in `.repos/rustdesk`.
Toolchain checked: `moon 0.1.20261218`, `moonc v1.0.0-rc3`, macOS 27 arm64.

## Recommendation

Build a **wire-compatible client, not a line-by-line translation**. A MoonBit viewer should be able to control a stock RustDesk machine, and a stock RustDesk viewer should be able to control a MoonBit host.

1. Start with the **viewer on macOS arm64**, connecting through a RustDesk relay with VP9 video.
2. Write protocol, crypto and session logic in pure MoonBit with no I/O, so it runs on both native and JS.
3. Keep codecs and OS APIs in C or Objective-C behind small stubs. Do not port libvpx, Opus or libyuv.
4. Build the UI with Rabbita in a Proton window, and decode video in the page with WebCodecs.
5. Add the macOS host next, then direct connections, then Linux and Windows.

## What is in the source

213,075 lines of Rust under `src/` and `libs/` (tests included), plus 80,697 lines of Dart in `flutter/lib`.

| Area | Rust lines | Approach |
|---|---:|---|
| Protocol, transport, rendezvous | 18,377 | Port, except WebRTC |
| Viewer session, keyboard, clipboard, audio | 18,869 | Port the logic, replace audio and video output |
| Host session and services | 41,107 | Port the core; DRM, uinput, RDP and portable service wait |
| Screen capture and codecs (`libs/scrap`) | 16,642 | New C/ObjC stubs over the same native libraries |
| Input, file clipboard, file transfer | 16,349 | Port file transfer; new stubs for input |
| Platform code, IPC, privacy mode, updater | 36,607 | Per platform, mostly late or dropped |
| Flutter and Sciter bridges | 9,604 | Drop |
| Common code, account and address book API | 7,121 | Port what is needed |
| Translations | 45,682 | Convert to data files with a script |

The areas sum to 210,358; the rest is examples, stubs and build scripts. The Flutter UI is redesigned in Rabbita, not translated.

## What MoonBit already has

| Need | Available | Gap |
|---|---|---|
| TCP, UDP, TLS, WebSocket, HTTP, files, processes | `moonbitlang/core/async` (experimental; epoll, kqueue, IOCP) | `Tcp::connect` cannot bind a local port first, which TCP hole punching needs. No SOCKS5. |
| X25519, Ed25519, SHA-256, HMAC | `moonbitlang/core/crypto` | None |
| XSalsa20-Poly1305, HSalsa20, BLAKE2b | Not in core; written in `crypto/` | None |
| Protobuf | `moonbitlang/protoc-gen-mbt` 0.3.0, runtime 0.2.0 | Vendored in `vendor/` with fixes (see Protobuf) |
| Zstandard | Our own, in `zstd/` | Pure MoonBit, checked against the `zstd` command |
| Desktop shell | `moonbit-community/proton` 0.12.0 (Chromium via CEF) | Ships macOS arm64, Windows x64 and Linux x64 only |
| UI | `moonbit-community/rabbita` | None |
| Terminal sessions | `moonbit-community/pty` | Uses the older `moonbitlang/async`; the two can be mixed |
| Text clipboard, hotkeys, tray, keep-awake, display list | `proton_*` packages | Clipboard is text only |
| KCP | `thy1016/moonkcp` 0.2.0 | RustDesk adds its own packet header and connection setup via `kcp-sys` |
| Screen capture, input injection, video encoding | Nothing suitable found | Write stubs |

## Architecture

```
desk.mbt/
  proto/       generated from rendezvous.proto and message.proto   all targets
  crypto/      secretbox, box, BLAKE2b                             all targets
  wire/        frame codec, encrypted stream state                 all targets
  session/     viewer state machine, no I/O                        all targets
  input/       mouse and keyboard events per platform              all targets
  net/         rendezvous, relay and connection over TCP           native
  viewer/      joins connection and session                        native
  media/       capture, encode, audio stubs                        native, C/ObjC
  platform/    input, permissions, clipboard, per OS               native, C/ObjC
  host/        host service                                        native
  ui/          Rabbita UI, WebCodecs decoding, canvas              js
  app/         Proton application                                  native
  handshake/   key exchange for viewer, host and server client     all targets
  oracle/      Rust program built from RustDesk's own source       test only
  interop/     runs our handshakes against the oracle              test only
```

### Session logic without I/O

State machines take decoded messages and return messages to send plus events. This makes them testable from recorded data, and lets the same code later run in a browser over RustDesk's WebSocket ports (21118 and 21119).

### Threads

MoonBit's async runtime runs user code on one thread, and its reference counts are not atomic. MoonBit objects therefore must not be shared between threads.

- Capture, colour conversion and encoding run on a C-owned thread.
- That thread puts encoded frames in a bounded C queue and wakes MoonBit through a pipe, read with `RawFdStream`.
- MoonBit copies out one encoded frame at a time. Raw pixels never enter MoonBit.
- When the queue is full, drop frames before encoding. The stream stays decodable, so no keyframe is needed.
- Objective-C stubs work from a `.c` file when their package sets `stub-cc-flags` to `-ObjC -fobjc-arc`. The flags must be in the stub's own library package, not the executable's.

### Video in the viewer

The native process receives and decrypts frames, then passes the still-encoded VP9 to the page. WebCodecs decodes it and a canvas draws it.

- Advertise only codecs the page reports as supported. Start with VP9, which is RustDesk's baseline.
- The bytes travel over a WebSocket bound to 127.0.0.1, with a random per-session token and an `Origin` check. Phase 0 showed this is fast enough.
- Proton 0.12.0's Chromium decodes VP8, VP9 (including 4:4:4), AV1 and Opus, all in software. It has **no H.264 or H.265 decoder**, so the viewer must never advertise them.

## Wire compatibility details

These are easy to get wrong, and each needs a test.

- **Framing:** the low two bits of the first byte give the header length (1 to 4 bytes); the rest is a little-endian length shifted left by two. Cap the length before login, and do not allocate the full claimed size up front.
- **Encryption:** XSalsa20-Poly1305. The nonce is a 64-bit little-endian counter padded with zeros, incremented **before** use, so the first message uses 1. Each direction has its own counter. Payloads of one byte or less are not decrypted.
- **Key exchange, two versions:** version 0 uses one key both ways. Version 1 derives a key per direction with keyed BLAKE2b over the context `rdkx-spl`, a direction byte, the advertised and picked versions, and both public keys.
- **Public key bytes:** on the rendezvous connection, bit 255 of the server's X25519 key signals that signed parameters are required. Keep the original bytes for the transcript; do not re-encode them.
- **Login:** `SHA256(SHA256(password + salt) + challenge)`.
- **Version checks:** peers enable features by version number, so the version we report decides what they send. Report one whose features we actually handle.

### Security choices that differ from RustDesk

- RustDesk continues **unencrypted** when it cannot verify the peer's identity, and direct-IP connections skip the handshake. The port should refuse by default and require an explicit choice for each connection.
- Validate file paths, sizes and counts from the peer before touching the disk.

### Crypto

XSalsa20-Poly1305 and BLAKE2b are written in MoonBit, so native and the browser share one version. They match libsodium at every length tested. Salsa20 runs four blocks at once with SIMD on native and linear wasm, which raised native speed from 715 to about 1,090 MB/s; libsodium reached 734 in Phase 0. JS and wasm-gc have no SIMD and use the scalar code. The code has no secret-dependent branches or lookups, but the compiled machine code has not been inspected for timing leaks.

### Protobuf

The official generator is vendored in `vendor/`, and its runtime is copied to `protobuf/`, so that the package on mooncakes.io has the fixes too. There are five fixes listed in `vendor/README.md`. They fix wrong lengths for `sint32` fields and make the runtime refuse hostile or cut-off input. `proto/generate.sh` regenerates the messages.

`moonbitstack/moonproto` 0.4.1, the community generator, remains the fallback. It decoded everything correctly in Phase 0, but was 3 to 5 times slower and generates over twice the code.

## Phases

Each phase ends with something you can run.

### Phase 0: settle the risky questions

Run on 24 December 2026. Code and measurements are in `experiments/`, described in `experiments/README.md`.

1. **Video: passed.** 1080p at 60 fps in a Proton page, drawn 2.4 to 3.2 ms (median) after MoonBit sends it. The limit was 30 ms.
2. **Capture: partly done.** Generated 1080p frames ran at 60 fps for 10 minutes, with memory steady at 210 to 211 MB. The ScreenCaptureKit source is written but has not run, because macOS has not granted Screen Recording.
3. **Crypto: passed.** Matches libsodium, at about 700 MB/s native on large messages. The target was 100 MB/s.
4. **Protobuf: passed with a patch.** All 878 test messages match Rust's bytes once the generator's output is patched.

Still to do: the ScreenCaptureKit run. The repository is public at `bobzhang/desk.mbt`, with CI on every push.

### Phase 1: protocol core — done

`proto`, `crypto`, `wire` and `handshake`, finished on 24 December 2026.

- All 878 test messages match rust-protobuf's bytes on native, JS, wasm and wasm-gc.
- Viewer and host handshakes work live against RustDesk's own `identity_handshake` and `secure_connection`, and against older and newer peers. The rendezvous handshake works against a server built from RustDesk's test code, for versions 0, 1 and 3. Run them with `moon run interop`.
- Recorded handshakes match RustDesk byte for byte on every backend.
- Tampered key exchanges, damaged or cut-off messages, oversized frames and replays are refused without crashing.

The oracle compiles RustDesk's framing, stream and handshake source, not the whole of `hbb_common`.

### Phase 2: viewer — built, works with a real machine

Rendezvous lookup, relay connection, login, VP9 display, mouse, keyboard, cursor, multiple displays and quality settings.
**Done when** the app controls an unmodified RustDesk 1.5.5 machine through a self-hosted server for 30 minutes.

The core is in `session/`, `input/`, `net/` and `viewer/`. `moon run interop` runs whole sessions against the oracle: lookup, relay, login with a wrong and a right password, a second factor, a cursor, 30 video frames, display switching, mouse and keyboard. The oracle's machine uses RustDesk's identity handshake and password check; its servers and the messages after login are ours.

- We report version 1.3.8 to the host, because from 1.3.9 Windows hosts may send print jobs.
- Only the first password challenge is answered, so that a hostile host cannot collect more hashes.
- After a lost connection the app logs in again with the salted hash of the password, as RustDesk does, but only over an encrypted connection to a machine with the same key, and only for the same salt. By address it asks for the password.
- Cursor images arrive compressed with Zstandard. Chromium unpacks them, because the app serves them with `Content-Encoding: zstd`.
- The page asks the app for full screen: Chromium's own does not resize Proton's window.

The app is in `app/`. `app/run.sh --test` drives its real window against the oracle's machine: unknown ID, wrong password, second factor, the colours of both displays, where clicks land, scrolling, keys, full screen, reloading, leaving and connecting by address. A 1080p clip at 30 frames a second played without a dropped frame.

On 24 December 2026 the app reached a Mac running RustDesk by ID, through a self-hosted server and its relay, encrypted. It logged in and showed the screen. The person trying it found that the mouse and typing work.

That session then stayed connected overnight for more than seven hours, mostly idle. All 228,264 frames were decoded and none was dropped, and the app used about 100 MB. Afterwards the pointer still landed on the icon it was aimed at, and with "View only" on it did not move there.

Left, against RustDesk itself: the rest of [the list for control](app/README.md#testing-control-on-a-second-machine), such as symbols, Caps Lock, held keys, shortcuts, dragging, trackpad scrolling and 30 minutes of active use, and connecting by address. On this side, real macOS key events posted to the app's window came out right, with Shift and with Command, and none set off the app's own menu.

### Phase 3: everyday viewer features

Text and image clipboard, Opus audio, file transfer with resume, terminal, port forwarding, 2FA, saved peers, reconnect.
File transfer is in `transfer/` and `files/`, for viewer and host. Names from the other side can never leave the chosen folder, and a file appears under its name only when it is complete. Zstandard, which files and the clipboard need, is in `zstd/`; the `zstd` command checks it in both directions. The app's panel copies both ways over a second connection, which logs in with what the first one has, and `interop` runs it against RustDesk's own file code, including a cut in the middle. The panel also deletes, renames and makes folders on both sides. It asks before every deletion, naming what goes, where, and how many files it holds; Return and Escape are no. On this Mac things go to the Trash; on the other machine they are gone for good. Links are removed, never followed. A folder that changed after the question stays, and a lost connection never repeats a deletion. RustDesk's own file code checks it in both roles, and so does the window test. Left: a try with a real RustDesk machine. `files/` has been tested on macOS only.
Reconnecting works in the app against the oracle's machine; how it behaves is in [app/README.md](app/README.md#when-the-connection-is-lost). Not yet tried with RustDesk itself, with a real network failure or with this computer asleep.
Sound works in the app against the oracle's machine: Proton's Chromium decodes the Opus packets, and they play about 80 ms after decoding. Not yet tried with RustDesk itself.
The clipboard is in `clipboard/`. A local copy is sent only while the picture has the keyboard, before any key that could paste it, and never if a password manager marked it. Machines with Windows get an image as plain pixels as well as PNG, as from RustDesk, because most programs there cannot paste a PNG; this has not been tried with a real one.
**Done when** each works against a stock host, including an interrupted and resumed file transfer.

### Phase 4: macOS host

ID registration, incoming connections, approval window, passwords with attempt limits, permissions, capture, input injection, audio, adaptive quality.
Use ScreenCaptureKit; RustDesk's `CGDisplayStream` is deprecated.
The session logic is in `hosting/`, without I/O: passwords, attempt limits, second factor, approval, permissions and adaptive quality. `net/` registers an ID and meets viewers at the relay, `media/` captures and encodes the screen, `media/sound/` what the Mac plays, `host/files/` serves files, `input/system/` moves the mouse, types and reads the cursor, and `host/` joins them, with a command-line program in `host/main`. The app shares this Mac, too, from a window that also asks about viewers without a password and keeps the hash of a fixed one.
`interop` starts that program with a generated picture. RustDesk's own `secure_connection` checks who it is, and our viewer logs in, decodes the picture and is let in without a password.
**On a real Mac** (macOS 27, one 1920 x 1080 display), `moon run --release interop -- real` runs the host as a packed app, with our viewer and a relay on the same Mac. The first picture comes after 110 to 135 ms with colours within 1 of 255, and a click shows in the viewer's picture after 24 to 106 ms. Moving, double clicks, scrolling, the text cursor, typing "héllo 桌面" and Cmd+A work. 450 of 450 quick clicks arrived. Two of the first five runs failed on a missing click and none of the 10 after them; in one of the two another program had just come to the front, so someone may have been using the Mac, but the cause is not proven.
The host has registered with a real, self-hosted RustDesk server and stayed online there. With a pattern for a screen, our own viewer on the same Mac logged in through that server and had five correct pictures 0.8 s after it began to connect. The RustDesk app has not reached the host yet.

The clipboard and sound reach our own viewer code in tests, and RustDesk's `fs.rs` copies files from and to the host, with resuming and conflicts. Sound comes from a generated tone there: the Mac's real sound was never recorded, and its real clipboard never shared.

**Never run yet:** a stock RustDesk viewer, a network, Retina, several displays, locking, a permission withdrawn or a capture stopped while someone watches.
Viewers can also connect by address without a server, as with RustDesk's "direct IP access". RustDesk does not encrypt that, so it is off unless asked for each time. The visitor written from RustDesk's client and our own viewer do so in tests, on one machine.
The command-line program can keep a fixed password. When macOS allows or withdraws Accessibility while someone watches, viewers gain or lose the mouse, keyboard and files within a second; this is tested with a stand-in for macOS's answer, not with the real setting.
Left: copying files through the clipboard. RustDesk's rate settings stall when everything on the screen moves. We keep its bitrates but allow VP9's coarsest quantizer, tell the encoder that it sees a screen, and soften what moves when that is still too much. Fast scrolling text at the default quality went from 2 to 30 frames a second at 1280 x 720 and 1920 x 1080, near the target bitrate, in tests with generated pictures. Text that scrolls slowly stays readable, where it froze before if a viewer had just joined. A still picture is sent again up to 45 times instead of RustDesk's 20, because small text otherwise stayed blurred after fast motion. At a tenth of the normal bitrate it still stalls.
**Done when** a stock RustDesk viewer controls the Mac for an hour, and denying each macOS permission gives a clear message.

### Phase 5: direct connections

**Finding machines in the network** works both ways with RustDesk's `lan.rs`, in tests on one machine. The viewer asks by UDP broadcast when the user wants it, and the host answers while it takes viewers by address. In a real network, the viewer's search found a Mac running RustDesk, and the viewer logged in to it by ID through a real server. By address that Mac refused, most likely because direct access is off there. RustDesk's app searching for our host has not been tried. We do not send or read MAC addresses, which RustDesk uses to wake machines.

**In the same network** both sides connect straight to each other and still encrypted, as in RustDesk: the server notices that they are behind one router and passes on the host's address there. The viewer gives that address a second and accepts only the machine with the right key, and otherwise takes the relay. The host opens a port of its own for this, for one viewer and at most 18 seconds. RustDesk's code does it with ours both ways in tests. In a real network, through a real server, our viewer connected straight to a Mac running RustDesk 1.5.5, with no connection to the relay. RustDesk's app connecting straight to our host has not been tried there.

macOS keeps programs out of the local network until the user allows it, and answers "No route to host", so the viewer took the relay at first. It holds the app responsible that started the program. Programs started from Apple's Terminal need no permission, which is how this was tried.

**Through routers** both sides punch a hole by TCP: each connects to the other from the port that the server has seen, which the router then leaves open. `net/punch.c` opens those sockets, since `core/async` cannot connect from a chosen port. The viewer tries for one to three seconds and then takes the relay. The connection to the server claims a port that can be shared before it connects, as RustDesk's does: on Linux, one that asks later may find the port in use by something else. It only works with routers that keep a port, and we do not test for that first, so a viewer behind another one waits that long. RustDesk's code does it with ours both ways, but only on one machine without a router in between; real routers have not been tried.

This came before KCP because RustDesk's open-source server (1.1.16) does not pass on the UDP port that KCP needs. Only RustDesk's own servers do, so for a self-hosted server TCP is the only way.

Left: UDP hole punching with KCP, for servers that support it, and IPv6. We have read the wire format in `kcp-sys`, at the commit that RustDesk uses, but written nothing.
Everything also works through the relay, so this affects speed, not function. WebRTC stays out unless needed: RustDesk depends on a patched fork.
**Done when** two peers behind ordinary home routers connect directly, and fall back to the relay when they cannot.

### Phase 6: Linux and Windows

All that is not tied to a system runs on Linux, too, and CI tests it there: messages, encryption, sessions, network, files and the host's service. The screen, sound, mouse, keyboard and clipboard are for macOS only so far.

- **Linux:** X11 first, then Wayland through PipeWire and portals.
- **Windows:** DXGI capture, `SendInput`, then the service, UAC and session handling.

**Done when** both roles pass the Phase 2 and 4 tests on real machines.

### Phase 7: choose by demand

Browser viewer, hardware codecs, H.264/H.265, address book and accounts, file copy-paste, recording, privacy mode, updater and installers.

**Not planned:** Android and iOS, virtual display and printer drivers, DRM login-screen capture, the Sciter UI, and the RustDesk server itself.

## Effort

Estimated for me doing the work. Based on your `bench.mbt` results: about 13,000 lines of MoonBit in 1.77 hours of agent time, or roughly 8 minutes per 1,000 lines. I doubled that rate for UI and platform work. The line counts are my guesses.

| Phase | New lines | Agent time |
|---|---:|---:|
| 0. Experiments | 1,500 | 0.5 h |
| 1. Protocol core | 4,000 | 0.5 h |
| 2. Viewer | 8,000 | 2 h |
| 3. Viewer features | 7,000 | 2 h |
| 4. macOS host | 12,000 | 3 h |
| 5. Direct connections | 4,000 | 1 h |
| 6. Linux and Windows | 20,000 | 5 h |

That is about **5 hours to a useful macOS viewer and 14 hours through Phase 6**. The benchmark was a self-contained SQL engine, so treat this as a lower bound. It excludes waiting for you to grant macOS permissions, access to Linux and Windows machines, code signing, and hands-on testing.

## Testing

- **Vectors:** the Rust oracle, built from RustDesk's source, emits handshakes and frames that `moon test` replays; `moon run interop` runs them live.
- **Live:** stock RustDesk 1.5.5 against a self-hosted server, in both roles, plus one older version for key exchange 0.
- **Hostile input:** fuzz the frame decoder, protobuf decoder and file-transfer paths.
- **Existing tests:** RustDesk has about 670 test functions. Port the ones for framing, key exchange, quality control and file transfer.

## Risks

| Risk | Response |
|---|---|
| No H.264 or H.265 decoder in Proton's Chromium | Advertise VP8, VP9 and AV1 only; other codecs need a native decoder and view |
| Protobuf generator bugs | Vendored with fixes; the 878-message comparison runs in `moon test` |
| `core/async` is experimental and may change | Keep it behind `net/`; pin the toolchain |
| Single-threaded runtime stalls on heavy work | Encoding and compression of large data stay in C threads |
| Third-party packages are young | Prefer core; vendor or replace the rest |
| Upstream protocol changes | Pin the commit; regenerate protobuf and rerun the oracle on each update |

## Licence

RustDesk is AGPL-3.0. A port derived from its code must be AGPL-3.0 too, including the source offer for network use. Use a different product name. Check each dependency's licence before adding it; `moonkcp`, for example, is MulanPSL-2.0.

## Not verified yet

- ScreenCaptureKit on Retina or several displays, and what it does when a permission is withdrawn or a display unplugged.
- Time until a frame is visible on the display. Phase 0 measured up to the page's draw call.
- Video over a real network, or against a stock RustDesk peer.
- Constant-time behaviour of the compiled crypto code.
- Registry packages other than Proton, `pty`, `protoc-gen-mbt` and `moonproto` were assessed from their descriptions only.
