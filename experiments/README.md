# Phase 0 experiments

Run on 24 December 2026, Apple M6, macOS 27, `moon 0.1.20261218`. This is throwaway code that settles questions in `../PLAN.md`; it is not the product.

| Experiment | Pass mark | Result |
|---|---|---|
| Video | 1080p at 60 fps, under 30 ms added | **Pass.** 2.4 to 3.2 ms median from MoonBit's send to drawn on the canvas |
| Capture | 10 minutes with stable memory | **Pass with generated frames:** 210 to 211 MB from minute 1 to 9. **ScreenCaptureKit not run:** Screen Recording permission is missing |
| Crypto | Matches libsodium, over 100 MB/s native | **Pass.** 703 to 715 MB/s on 20 KB and larger messages |
| Protobuf | Every `oneof` variant matches Rust | **Pass with a patch** to the official generator's output |

## Video

`video/` serves a page to a Proton window and sends it VP9 over a WebSocket on 127.0.0.1. The page decodes with WebCodecs and draws to a canvas. Times include the page's reply travelling back to MoonBit.

| Stream | Drawn, median | Drawn, p99 | Drawn, max |
|---|---:|---:|---:|
| Scrolling text, 1.3 Mbit/s, 1,079 frames | 2.4 to 2.7 ms | 4.4 ms | 26.6 ms |
| Noise, 20.6 Mbit/s, 719 frames | 3.2 ms | 6.1 ms | 18.1 ms |

- All frames were decoded without errors. The capture run was going at the same time.
- "Drawn" is when the page's draw call returned. The wait for the display to refresh was not measured.
- Decoders present: VP8, VP9, VP9 4:4:4, AV1 and Opus, all software. H.264 and H.265 are missing.
- Requests without the token get 403, and the server listens only on 127.0.0.1.

## Capture

`capture/` passes frames from a source to a VP9 encoder thread, then through a bounded ring and a pipe to MoonBit. RustDesk's encoder settings are used.

A 10-minute run at 1080p with generated scrolling text:

| Measure | Result |
|---|---:|
| Frames delivered | 35,997 of 36,000 (60.0 fps) |
| Memory, minute 1 to minute 9 | 210 to 211 MB |
| Encoding time, mean | 5.2 ms |
| Source to MoonBit, median / p99 / max | 5.6 / 8.2 / 54.8 ms |

- The 3 missing frames were replaced by newer ones before encoding, as designed.
- The video tests and builds ran on the same machine during this run.

- `leaks` found none after a 5 second run.
- MoonBit's timers were at most 9.5 ms late, so the frame path does not stall the runtime.
- At RustDesk's default bitrate the encoder skips most frames of full-screen noise (9 of 479 kept). This comes from RustDesk's frame-drop setting, not from the pipeline.

## Crypto

`crypto/` has XSalsa20-Poly1305, box key agreement and keyed BLAKE2b in MoonBit. All 7 native tests pass, comparing against libsodium at every length from 0 to 399 bytes and sizes up to 1 MiB. Fixed vectors pass on native, JS, wasm and wasm-gc. JS runs at 110 to 130 MB/s on large messages.

## Protobuf

`protobuf/` compares 878 messages covering every field of all 142 message types with Rust's output.

| | Official 0.3.0 | Official, patched | moonproto 0.4.1 |
|---|---:|---:|---:|
| Same bytes as Rust | 864 | 878 | 859 |
| 100 KB frame, decode and encode | | 5.8 µs | 30 µs |
| Mouse event | | 0.24 µs | 0.69 µs |
| Generated lines | | 18,900 | 42,900 |

- moonproto's 19 differences are field order in the ones I looked at (12), which protobuf allows. Its decoded values match in all 878.
- moonproto needed enum values renamed before its output compiled.
- The two generator bugs have not been reported upstream.
- Found but not tested: `t-ujiie-g/pbf`, `Duan-lang-dev/moonproto`, `123123213weqw/moon_proto`.

## Running them

These need Homebrew's `libvpx`, `libsodium` and `protobuf`.

```bash
cd experiments/crypto && moon test --target native
```

```bash
cd experiments/capture && moon build --release && _build/native/release/build/capture.exe text 10 /tmp/stream.bin
```

Use `screen` in place of `text` for the real screen; macOS must allow Screen Recording for the app that starts it. The optional file holds the encoded picture, so leave it off when recording the real screen.

```bash
cd experiments/video && moon build --release && PROTON_RUNTIME_ROOT=$(ls -d ~/.proton/store/darwin-arm64/cef-*/runtime) PROTON_SUBPROCESS_PATH=~/.proton/subprocesses/darwin-arm64/0.12.0/cef_process _build/native/release/build/video.exe /tmp/stream.bin /tmp/last.png
```
