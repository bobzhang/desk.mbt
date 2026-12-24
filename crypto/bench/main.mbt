///|
/// Throughput in MB/s: best of 7 runs over about 8 MB each.
fn rate(size : Int32, f : () -> Unit) -> Double {
  let n = (8 << 20) / size
  let mut best = 0.0
  for _ in 0..<7 {
    let start = @bench.monotonic_clock_start()
    for _ in 0..<n {
      f()
    }
    let us = @bench.monotonic_clock_end(start)
    best = best.max(n.to_double() * size.to_double() / us)
  }
  best
}

///|
/// Refusing a forged message costs the authentication alone, so the third
/// column shows how much of the time is Poly1305.
fn main raise {
  let key = Bytes::makei(32, i => (i * 7).to_byte())
  let nonce = Bytes::makei(24, i => (i * 5).to_byte())
  for size in [64, 1024, 20_000, 200_000] {
    let msg = Bytes::makei(size, i => (i * 3).to_byte())
    let boxed = @crypto.secretbox_seal(msg, nonce~, key~)
    let forged = Bytes::makei(boxed.length(), i => {
      if i == 0 {
        boxed[0] ^ b'\x01'
      } else {
        boxed[i]
      }
    })
    let run = (boxed : Bytes) => {
      () => {
        ignore(@crypto.secretbox_open(boxed, nonce~, key~)) catch {
          _ => ()
        }
      }
    }
    let seal = rate(size, () => {
      ignore(@crypto.secretbox_seal(msg, nonce~, key~)) catch {
        _ => ()
      }
    })
    println(
      "\{size} bytes: seal \{seal.to_int()}, open \{rate(size, run(boxed)).to_int()}, authenticate \{rate(size, run(forged)).to_int()} MB/s",
    )
  }
}
