# protobuf

The runtime that `proto/` needs: `lib/` of <https://github.com/moonbitlang/protoc-gen-mbt> at `8f4d2ab83e5381272309d9b33eeccef3dd9737b9`, under the Apache licence 2.0 with LLVM exception; see [LICENSE](LICENSE). It is changed: `sint32` and `sint64` fields get the right length, and hostile or cut-off input is refused instead of exhausting memory or the stack or passing for complete. `moonbitlang/protobuf` 0.2.0 has none of this yet.
