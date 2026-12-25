# Oracle

A Rust program that checks the MoonBit handshakes against RustDesk's own code. It compiles `tcp.rs`, `bytes_codec.rs` and `stream.rs` from `.repos/rustdesk` unmodified, and `build.rs` copies the handshake functions out of `common.rs`, `client.rs` and `server.rs`. Only `src/shims.rs` and the peers of other versions in `src/main.rs` are ours.

It needs Homebrew's `libsodium`, `pkgconf` and `zstd`. From the repository root, fetch RustDesk's source once:

```bash
oracle/fetch-rustdesk.sh
```

Then build:

```bash
SODIUM_USE_PKG_CONFIG=1 cargo build --manifest-path oracle/Cargo.toml
```

`oracle serve` also runs a rendezvous server, a relay and a controlled machine (`src/world.rs`). The machine shows two displays with the clips in `testdata/`, made by `make_clips.c`, and plays a quiet tone in Opus, made by `make_sound.js`. It answers each clipboard with one of its own, whose text `testdata/copy.zst` was packed by the `zstd` command. It also takes connections by address, unencrypted, and to viewers of `rendezvous_lan` it is a machine in the same network, which they reach without the relay. To those of `rendezvous_punch` it opens its router with RustDesk's own code. To a login for files it serves the folder named in `ORACLE_FILES`, and refuses every path outside it. It does so with RustDesk's `fs.rs`, from which `build.rs` only removes the parts that need serde, and with the functions that carry out a viewer's requests, copied from `ui_cm_interface.rs`; `src/files.rs` passes the messages between them. It uses RustDesk's identity handshake and password check; the servers are ours, written from how RustDesk's client and host talk to them.

The lines `cut`, `offline` and `online` on its standard input take the machine away and bring it back; see `src/world.rs`.

The other way round, `src/visitor.rs` lets a machine of ours register and then visits it. The viewer uses RustDesk's `secure_connection`, and the server its way of packing addresses; what the viewer sends after the handshake is ours, written from RustDesk's client.

For finding machines in the network, `src/lan.rs` runs both sides of RustDesk's `lan.rs`. `build.rs` changes one thing in them: they ask and listen on the loopback address only, so a test never reaches the network it runs in. `visit <address>` and `visit nearby <port>` on standard input go to an address and look for machines.

That server also takes our own viewer to our machine. One case does this with the host program, which has to be built first. Run every case live over loopback, or name the ones to run:

```bash
moon build --release --target native host/main
moon run interop
moon run interop -- hosting session
```

The case `real` runs only when named. It shares this Mac's real screen, mouse and keyboard with our viewer, and needs `host/bundle.sh` and [macOS's permissions](../host/README.md). Leave the mouse and keyboard alone for the ten seconds it takes.

The case `server` also runs only when named. It starts the host with a pattern for a screen and connects our viewer to it, through the server here, or through the one in the host's settings file that `DESK_SETTINGS` names. That registers the host with that server while it runs.

Record the fixed handshakes that `moon test` replays on every backend:

```bash
oracle/target/debug/oracle vectors > handshake/vectors_test.mbt && moon fmt handshake
```
