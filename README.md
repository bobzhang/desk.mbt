# desk

A remote desktop client in [MoonBit](https://www.moonbitlang.com) that speaks RustDesk's protocol. It is not affiliated with RustDesk.

The protocol core works: messages, encryption, framing and handshakes, checked against RustDesk's own code. There is no viewer or host to run yet. [PLAN.md](PLAN.md) has the design and the next phases.

| Directory | Contents |
|---|---|
| `proto/` | RustDesk's protobuf messages, generated |
| `crypto/` | XSalsa20-Poly1305 and keyed BLAKE2b |
| `wire/` | Frames and the encrypted stream |
| `handshake/` | Key exchange as viewer, host and server client |
| `oracle/`, `interop/` | Live tests against RustDesk's source |
| `vendor/` | The protobuf generator and runtime, with fixes |
| `experiments/` | Throwaway code that settled questions in the plan |

## Testing

On an Apple silicon Mac with MoonBit and Homebrew's `libsodium`:

```bash
moon test --target all
```

For a quick run while editing:

```bash
moon test --target wasm
```

The live tests need Rust as well; see [oracle/README.md](oracle/README.md).

## Licence

AGPL-3.0-only, like RustDesk, whose message definitions this uses. See [LICENSE](LICENSE). `vendor/protoc-gen-mbt` is Apache-2.0; see [its licence](vendor/protoc-gen-mbt/LICENSE).
