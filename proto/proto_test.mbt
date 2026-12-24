///|
fn type_of(name : String) -> String {
  name.split(":").to_array()[0].to_owned()
}

///|
test "every field of every message round-trips to rust-protobuf's bytes" {
  assert_eq(vectors.length(), 878)
  for vector in vectors {
    let (name, hex) = vector
    let again = @hex.encode(round_trip(type_of(name), @hex.decode(hex)))
    guard again == hex else { fail("\{name}: \{again} instead of \{hex}") }
  }
}

///|
/// Whether damaged input parses does not matter; it must only never crash.
test "damaged messages raise at worst" {
  let rng = @random.Rand::new()
  let mut refused = 0
  for vector in vectors {
    let bytes = @hex.decode(vector.1)
    for round in 0..<20 {
      if bytes.length() == 0 {
        break
      }
      let at = rng.int(limit=bytes.length())
      let damaged = if round < 5 {
        bytes[:at].to_owned()
      } else {
        let flip = (1 << rng.int(limit=8)).to_byte()
        Bytes::makei(bytes.length(), i => {
          if i == at {
            bytes[i] ^ flip
          } else {
            bytes[i]
          }
        })
      }
      (round_trip(type_of(vector.0), damaged) |> ignore) catch {
        _ => refused += 1
      }
    }
  }
  assert_true(refused > 1000)
}

///|
fn refuses(name : String, bytes : Bytes) -> Bool {
  try {
    round_trip(name, bytes) |> ignore
    false
  } catch {
    _ => true
  }
}

///|
test "hostile lengths and nesting are refused" {
  // A bytes field that claims 2 GB, plain and inside another message.
  assert_true(refuses("EncodedVideoFrame", b"\x0a\xff\xff\xff\xff\x07"))
  assert_true(
    refuses("EncodedVideoFrames", b"\x0a\x06\x0a\xff\xff\xff\xff\x07"),
  )
  // A million nested groups.
  assert_true(refuses("Message", Bytes::make(1_000_000, b'\x0b')))
}
