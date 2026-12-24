#!/usr/bin/env python3
"""Writes ../vectors_test.mbt: frames made by the zstd command, with the length
and SHA-256 of what they must decompress to. Run it in this directory. The
contents only depend on this file; the frames also on the zstd version. Run
`moon fmt zstd` afterwards."""

import base64, hashlib, os, random, struct, subprocess, tempfile

random.seed(2024)


def zstd(data, *options, stream=False):
    """A file has a known size, which goes into the frame; a stream has not."""
    if stream:
        run = subprocess.run(["zstd", "-q", "-c", *options], input=data, capture_output=True, check=True)
        return run.stdout
    with tempfile.NamedTemporaryFile() as file:
        file.write(data)
        file.flush()
        run = subprocess.run(["zstd", "-q", "-c", *options, file.name], capture_output=True, check=True)
        return run.stdout


words = ["".join(random.choice("etaoinshrdlucmfwyp") for _ in range(random.randint(2, 9))) for _ in range(700)]


def text(size):
    out = []
    while sum(map(len, out)) < size:
        line = " ".join(words[min(699, int(random.expovariate(1 / 90)))] for _ in range(random.randint(3, 14)))
        out.append(line.capitalize() + random.choice([".", ".", "?", ","]) + random.choice([" ", "\n"]))
    return "".join(out).encode()[:size]


sizes = [random.randrange(4000) for _ in range(30)]


def log(lines):
    return "".join(
        f"2024-05-{1 + i // 900:02} {i // 60 % 24:02}:{i % 60:02} peer {random.randrange(8):03} "
        f"{random.choice(['connected', 'closed', 'sent', 'received'])} {random.choice(sizes)} bytes\n"
        for i in range(lines)
    ).encode()


def records(count):
    return b"".join(
        struct.pack("<IHhfB3x", 1000 + i * 3, random.randrange(50), random.randrange(-9, 9), i / 7, random.randrange(4))
        for i in range(count)
    )


def cursor():
    """A 24 by 24 arrow, RGBA."""
    def pixel(x, y):
        if x > y or x + y > 26 + (y - x) // 3:
            return bytes(4)
        return b"\xff\xff\xff\xff" if 0 < x < y - 1 else b"\x00\x00\x00\xff"
    return b"".join(pixel(x, y) for y in range(24) for x in range(24))


html = b"<html><body>" + b"".join(b"<p style=\"margin:0\"><b>" + text(60) + b"</b></p>\n" for _ in range(20)) + b"</body></html>"
prose = text(40_000)
lines = log(4500)
table = records(1500)
noise = random.randbytes(3000)
far = noise + bytes(range(256)) * 5000 + noise
runs = b"".join(bytes([random.randrange(256)]) * random.randrange(1, 9000) for _ in range(100))
skewed = bytes(int(random.expovariate(0.4)) for _ in range(9000))
flat = bytes(random.randrange(24) for _ in range(6000))
early = text(400)
skip = struct.pack("<II", 0x184D2A5A, 5) + b"hello"

vectors = [
    ("empty", b"", zstd(b"")),
    ("empty stream", b"", zstd(b"", stream=True)),
    ("one byte", b"x", zstd(b"x", "--no-check")),
    ("tiny text", text(40), None, "-3"),
    ("html, level 1", html, None, "-1"),
    ("html, level 3", html, None, "-3", "--no-check"),
    ("html, level 19", html, None, "-19"),
    ("cursor, level 19", cursor(), None, "-19", "--no-check"),
    ("prose, level 1", prose[:15_000], None, "-1"),
    ("prose, level 19", prose[:40_000], None, "-19"),
    ("log, level 3", lines[:150_000], None, "-3"),
    ("log, level 19", lines[:140_000], None, "-19", "--no-check"),
    ("log, level 22, stream", lines, zstd(lines, "--ultra", "-22", stream=True)),
    ("records, level 1", table[:8000], None, "-1"),
    ("records, level 19", table, None, "-19"),
    ("far match, long window", far, zstd(far, "--long=27", stream=True)),
    ("noise", noise, None, "-3"),
    ("noise, stream", noise, zstd(noise, "--no-check", stream=True)),
    ("zeros", bytes(1_000_000), None, "-3"),
    ("zeros, stream", bytes(300_000), zstd(bytes(300_000), "-19", stream=True)),
    ("runs", runs, None, "-3"),
    ("skewed", skewed, None, "-3"),
    ("small alphabet", flat, None, "-1"),
    ("fast mode", html, None, "--fast=5"),
    ("small window", lines[:20_000], None, "-5", "--zstd=wlog=10"),
    ("two frames", early + html, zstd(early) + zstd(html, "--no-check", stream=True)),
    ("skippable frames", early, skip + zstd(early) + skip + skip),
    ("only a skippable frame", b"", skip),
]

with open(os.path.join("..", "vectors_test.mbt"), "w") as out:
    out.write("// Written by testdata/make-vectors.py.\n\n///|\n")
    out.write("/// Name, frame in base64, length and SHA-256 of the content.\n")
    out.write("let vectors : Array[(String, String, Int32, String)] = [\n")
    for name, content, frame, *options in vectors:
        frame = frame or zstd(content, *options)
        coded = base64.b64encode(frame).decode()
        digest = hashlib.sha256(content).hexdigest()
        print(f"{len(content):8} -> {len(frame):6} {name}")
        out.write(f'  (\n    "{name}",\n    (\n')
        for i in range(0, len(coded), 100):
            out.write(f"      #|{coded[i:i + 100]}\n")
        out.write(f'    ),\n    {len(content)},\n    "{digest}",\n  ),\n')
    out.write("]\n")
