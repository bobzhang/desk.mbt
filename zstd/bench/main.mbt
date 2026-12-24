///|
/// Millions of bytes a second: the best of several runs in about 0.3 s.
fn rate(size : Int32, f : () -> Unit) -> Int32 {
  let mut best = 0.0
  let mut spent = 0.0
  let n = (400_000 / size).max(1)
  while spent < 300_000.0 {
    let start = @clock.monotonic_clock_start()
    for _ in 0..<n {
      f()
    }
    let us = @clock.monotonic_clock_end(start)
    best = best.max(n.to_double() * size.to_double() / us)
    spent += us
  }
  best.to_int()
}

///|
fn main raise {
  for
    entry in [
      ("text", @samples.text(8 << 20)),
      ("picture", @samples.picture(8 << 20)),
    ] {
    let (name, data) = entry
    for size in [20_000, 200_000, 8 << 20] {
      let plain = data[:size].to_owned()
      let packed = @zstd.compress(plain)
      guard! @zstd.decompress(packed, limit=size) == plain
      let c = rate(size, () => ignore(@zstd.compress(plain)))
      let d = rate(size, () => {
        ignore(@zstd.decompress(packed, limit=size)) catch {
          _ => ()
        }
      })
      println(
        "\{name} \{size} -> \{packed.length()}: compress \{c}, decompress \{d} MB/s",
      )
    }
  }
}
