"""Copies both .proto files with enum values moonproto cannot generate renamed. Wire bytes do not change."""
import json, pathlib, re
libs = pathlib.Path("../../.repos/rustdesk/libs")
out = pathlib.Path("protos"); out.mkdir(exist_ok=True)
renamed = {}
def fix(m):
    def value(v):
        old = v.group(2)
        new = "UnknownValue" if old == "Unknown" else old[0].upper() + old[1:]
        if new != old: renamed[old] = new
        return v.group(1) + new + v.group(3)
    return m.group(1) + re.sub(r"(^\s*)(\w+)(\s*=\s*\d+)", value, m.group(2), flags=re.M) + "}"
for f in ["base/protos/message.proto", "hbb_common/protos/rendezvous.proto"]:
    text = re.sub(r"(enum\s+\w+\s*\{)([^}]*)\}", fix, (libs / f).read_text())
    (out / pathlib.Path(f).name).write_text(text)
pathlib.Path("protos/renamed.json").write_text(json.dumps(renamed, indent=1))
print(renamed)
