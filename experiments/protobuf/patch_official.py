"""Works around two bugs in moonbitlang/protoc-gen-mbt 0.3.0, writing gen_patched/ from gen/."""
import pathlib, re, shutil
shutil.rmtree("gen_patched", ignore_errors=True)
shutil.copytree("gen", "gen_patched", ignore=shutil.ignore_patterns("_build", ".mooncakes"))
for f in ["message", "rendezvous"]:
    p = pathlib.Path(f"gen_patched/src/hbb/{f}.mbt")
    out, sizes, lists = [], 0, 0
    for b in re.split(r"(?=^pub\(all\) struct )", p.read_text(), flags=re.M):
        # 1. sint fields are written zigzag but sized as plain varints.
        for x in set(re.findall(r"write_sint(?:32|64)\((?:self\.)?(\w+)\)", b)):
            b, k = re.subn(rf"@lib\.size_of\(self\.{x}\)", f"@lib.size_of(@lib.SInt(self.{x}))", b); sizes += k
        # 2. JSON for `repeated bytes` encodes the array as if it were one value.
        for x in re.findall(r"mut (\w+) : Array\[Bytes\]", b):
            b, k = re.subn(rf"Json\(@lib\.base64_encode\(self\.{x}\)\)",
                           f"Json::array(self.{x}.map(v => Json::string(@lib.base64_encode(v))))", b); lists += k
        out.append(b)
    p.write_text("".join(out)); print(f, "sizes", sizes, "lists", lists)
