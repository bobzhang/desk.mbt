# Vendored code

`protoc-gen-mbt/` is <https://github.com/moonbitlang/protoc-gen-mbt> at `8f4d2ab83e5381272309d9b33eeccef3dd9737b9` (Apache-2.0), without its tests, plus `protoc-gen-mbt.patch`. `lib/` is the runtime; our code uses the copy in `protobuf/`, which `proto/generate.sh` renews; `cli/` is the generator that `proto/generate.sh` runs.

The patch fixes:

- `sint32` and `sint64` fields were sized as plain varints but written zigzag, so messages containing negative values had wrong lengths.
- JSON output for `repeated bytes` did not compile.
- A bytes field allocated its claimed length before checking that the input was that long.
- Unknown groups could nest without limit and overflow the stack.
- Input cut off inside a field tag, or shorter than an enclosing length promised, was accepted as complete.

None of these are reported upstream yet.

Format our own packages by name (`moon fmt proto crypto zstd zstd/samples zstd/bench zstd/oracle wire handshake session hosting transfer files input net viewer interop`). A plain `moon fmt` also rewrites this directory.
