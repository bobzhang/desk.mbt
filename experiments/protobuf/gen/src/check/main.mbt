///|
fn unhex(s : String) -> Bytes {
  fn nibble(c : UInt16) -> Int32 {
    let c = c.to_int()
    if c >= 97 { c - 87 } else { c - 48 }
  }

  Bytes::makei(s.length() / 2, i => {
    (nibble(s[2 * i]) * 16 + nibble(s[2 * i + 1])).to_byte()
  })
}

///|
fn rate(name : String, n : Int32, bytes : Int32, f : () -> Unit raise) -> Unit raise {
  let mut best = 1.0e18
  for _ in 0..<5 {
    let start = @bench.monotonic_clock_start()
    for _ in 0..<n {
      f()
    }
    best = best.min(@bench.monotonic_clock_end(start) / n.to_double())
  }
  println("  \{name}: \{best} us each, \{(bytes.to_double() / best).to_int()} MB/s")
}

///|
fn main raise {
  let mut same = 0
  let mut json_same = 0
  let failures = []
  for v in vectors {
    let (name, field, hex, json, json_numbers) = v
    let bytes = unhex(hex)
    try {
      let (out, text) = dispatch(name, bytes)
      if out == bytes { same += 1 } else { failures.push("\{name}.\{field} bytes\{if reordered(out, bytes) { " (same bytes, other field order)" } else { "" }}") }
      if text != "" {
        if @json.parse(text) == @json.parse(json) || @json.parse(text) == @json.parse(json_numbers) {
          json_same += 1
        } else {
          failures.push("\{name}.\{field} json \{text} want \{json}")
        }
      }
    } catch {
      e => failures.push("\{name}.\{field} raised \{e}")
    }
  }
  println("bytes equal \{same}/\{vectors.length()}, json equal \{json_same}, failures \{failures.length()}")
  for f in failures[:12] {
    println("  \{f}")
  }
  with_json.val = false
  // Truncated input must be refused or accepted, never crash.
  let mut refused = 0
  let mut accepted = 0
  for v in vectors {
    let bytes = unhex(v.2)
    if v.1 == "filled" {
      for n in 0..<bytes.length() {
        try {
          dispatch(v.0, bytes[:n].to_owned()) |> ignore
          accepted += 1
        } catch {
          _ => refused += 1
        }
      }
    }
  }
  println("truncated: \{refused} refused, \{accepted} accepted")
  // A bytes field that claims 2 GB but carries nothing.
  let huge = try { dispatch("EncodedVideoFrame", b"\x0a\xff\xff\xff\xff\x07") |> ignore; "accepted" } catch { _ => "refused" }
  println("2 GB claim: \{huge}")
  let frame = @buffer.Buffer()
  // Message.video_frame.vp9s.frames[0].data, 100,000 bytes
  let head = unhex("32ac8d0632a88d060aa48d060aa08d06")
  frame.write_bytesview(head[:])
  frame.write_bytesview(Bytes::make(100_000, b'\x5a')[:])
  let frame = frame.to_bytes()
  let mouse = unhex("5206109901188f03")
  let (again, _) = dispatch("Message", frame)
  println("frame round trip \{again == frame}, \{frame.length()} bytes")
  rate("100 KB frame decode+encode", 300, frame.length(), () => dispatch("Message", frame) |> ignore)
  rate("mouse event decode+encode", 20000, mouse.length(), () => dispatch("Message", mouse) |> ignore)
}

///|
/// Same bytes in another order, which protobuf allows between fields.
fn reordered(a : Bytes, b : Bytes) -> Bool {
  let x = a.to_array()
  let y = b.to_array()
  x.sort()
  y.sort()
  x == y
}
