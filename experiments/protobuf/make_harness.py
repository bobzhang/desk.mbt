"""Turns vectors.tsv into the two MoonBit check programs (one per generator)."""
import json, pathlib
rows = [l.rstrip("\n").split("\t") for l in open("vectors.tsv", encoding="utf-8")]
types = sorted({r[0].split(":")[0] for r in rows})
q = lambda s: json.dumps(s, ensure_ascii=False)
ren = json.load(open("protos/renamed.json"))
def rename(j):
    for a, b in ren.items():
        j = j.replace(f': "{a}"', f': "{b}"').replace(f'["{a}"', f'["{b}"').replace(f', "{a}"', f', "{b}"')
    return j
data = "///|\nlet vectors : Array[(String, String, String, String, String)] = [\n" + "".join(
    f"  ({q(n.split(':')[0])}, {q(n.split(':')[1])}, {q(h)}, {q(j)}, {q(k)}),\n" for n, h, j, k in rows) + "]\n"
def dispatch(pkg):
    return "\n///|\nfn dispatch(name : String, b : Bytes) -> (Bytes, String) raise {\n  match name {\n" + "".join(
        f'    "{t}" => trip({mk(pkg, t)}, b)\n' for t in types) + '    _ => fail("unknown type")\n  }\n}\n'
def mk(pkg, t):
    if pkg == "moonproto" and t == "Hash": t = "Hash_"
    return f"(@lib.Read::read(@lib.BytesReader::from_bytes(b) as &@lib.Reader) : @hbb.{t})" if pkg == "official" else f"@hbb.{t}::new()"
pathlib.Path("gen/src/check/vectors.mbt").write_text(data + dispatch("official"))
pathlib.Path("moonproto/check/vectors.mbt").write_text(data + dispatch("moonproto"))
