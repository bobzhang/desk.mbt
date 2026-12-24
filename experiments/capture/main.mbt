///|
fn read_i64(b : Bytes, at : Int32) -> Int64 {
  let mut v = 0L
  for i in 0..<8 {
    v = v | (b[at + i].to_int64() << (8 * i))
  }
  v
}

///|
fn ms(ns : Int64) -> Double {
  (ns.to_double() / 10_000.0).round() / 100.0
}

///|
fn percentile(sorted : Array[Int64], p : Double) -> Int64 {
  sorted[((sorted.length() - 1).to_double() * p).to_int()]
}

///|
/// Usage: capture <text|noise|screen> <seconds> [stream file to write]
async fn main {
  let args = @env.args()
  let source = match args {
    [_, "screen", ..] => 0
    [_, "noise", ..] => 2
    _ => 1
  }
  let seconds = if args is [_, _, s, ..] { @string.parse_int(s) } else { 10 }
  let fd : FixedArray[Int32] = [0]
  let code = @ffi.start(source, 1920, 1080, 60, fd)
  guard code == 0 else {
    println(
      if code == 10 {
        "Screen Recording permission is missing"
      } else {
        "start failed: \{code}"
      },
    )
    return
  }
  let wake = @raw_fd.RawFdStream(@ffi.as_fd(fd[0]))
  let latencies : Array[Int64] = []
  let dump = @buffer.Buffer()
  let mut bytes = 0L
  let mut keys = 0
  let mut late_tick = 0L
  let begin = @ffi.now()
  @async.with_task_group(group => {
    // A 5 ms ticker shows whether the frame path ever stalls the runtime.
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        let t = @ffi.now()
        @async.sleep(5)
        late_tick = late_tick.max(@ffi.now() - t - 5_000_000L)
      }
    })
    group.spawn_bg(no_wait=true, () => {
      for n = 0;; n = n + 1 {
        println(
          "  \{n * 5} s: footprint \{@ffi.stat(7) / 1_048_576L} MB, encoded \{@ffi.stat(3)}",
        )
        @async.sleep(5_000)
      }
    })
    group.spawn_bg(no_wait=true, () => {
      @async.sleep(seconds * 1000)
      @ffi.stop()
    })
    while wake.read() is Some(_) {
      for ;; {
        let frame = @ffi.pop()
        if frame.length() == 0 {
          break
        }
        latencies.push(@ffi.now() - read_i64(frame, 0))
        bytes += (frame.length() - 24).to_int64()
        if read_i64(frame, 16) != 0L {
          keys += 1
        }
        if args.length() > 3 {
          // Little-endian length, pts and key flag, then the frame.
          dump.write_uint_le((frame.length() - 8).reinterpret_as_uint())
          dump.write_bytesview(frame[8:])
        }
      }
    }
  })
  let took = (@ffi.now() - begin).to_double() / 1.0e9
  wake.close()
  latencies.sort()
  let n = latencies.length()
  println("\{n} frames in \{took} s = \{n.to_double() / took} fps, \{keys} key, \{(bytes.to_double() * 8.0 / took / 1000.0).to_int()} kbit/s")
  println("produced \{@ffi.stat(0)}, replaced \{@ffi.stat(1)}, dropped \{@ffi.stat(2)}, encoded \{@ffi.stat(3)}, error \{@ffi.stat(6)}")
  if n > 0 {
    println("encode mean \{ms(@ffi.stat(4) / @ffi.stat(3).max(1L))} ms, max \{ms(@ffi.stat(5))} ms")
    println("source to MoonBit: median \{ms(percentile(latencies, 0.5))} ms, p99 \{ms(percentile(latencies, 0.99))} ms, max \{ms(latencies[n - 1])} ms")
  }
  println("worst timer delay in MoonBit \{ms(late_tick)} ms, footprint \{@ffi.stat(7) / 1_048_576L} MB")
  if args is [_, _, _, path, ..] {
    @fs.write_binary(path, dump.to_bytes())
  }
}
