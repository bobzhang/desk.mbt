///|
/// Throughput in MB/s: best of 5 runs over about 64 MB each.
fn rate(size : Int32, f : () -> Unit) -> Double {
  let n = (64 << 20) / size
  let mut best = 0.0
  for _ in 0..<5 {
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
fn main raise {
  let key = @oracle.random(32)
  let nonce = @oracle.random(24)
  for size in [64, 1024, 20_000, 200_000] {
    let msg = @oracle.random(size)
    let boxed = @crypto.secretbox_seal(msg, nonce~, key~)
    let seal = rate(size, () => {
      try! (@crypto.secretbox_seal(msg, nonce~, key~) |> ignore)
    })
    let open = rate(size, () => {
      try! (@crypto.secretbox_open(boxed, nonce~, key~) |> ignore)
    })
    let sodium = rate(size, () => {
      @oracle.sodium_secretbox(msg, nonce, key) |> ignore
    })
    println(
      "\{size} bytes: seal \{seal.to_int()} open \{open.to_int()} libsodium \{sodium.to_int()} MB/s",
    )
  }
}
