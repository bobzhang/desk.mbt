"""Writes vectors_test.mbt from the Rust oracle: `cargo run` output of experiments/protobuf/oracle.

Usage: make_vectors.py vectors.tsv > vectors_test.mbt
"""
import sys

rows = [line.rstrip("\n").split("\t")[:2] for line in open(sys.argv[1], encoding="utf-8")]
types = sorted({name.split(":")[0] for name, _ in rows})
print("///|\n/// Type and field, then the bytes rust-protobuf writes. Made by make_vectors.py.")
print("let vectors : Array[(String, String)] = [")
for name, data in rows:
    print(f'  ("{name}", "{data}"),')
print("]\n\n///|\nfn round_trip(name : String, bytes : BytesView) -> Bytes raise {\n  match name {")
for t in types:
    print(f'    "{t}" => @proto.encode((@proto.decode(bytes) : @proto.{t}))')
print('    _ => fail("unknown type \\{name}")\n  }\n}')
