///|
priv struct Frame {
  pts_us : Int64
  /// What goes over the WebSocket: index, key flag, then the VP9 frame.
  packet : Bytes
}

///|
fn u32(b : BytesView, at : Int32) -> UInt32 {
  b[at].to_uint() |
  (b[at + 1].to_uint() << 8) |
  (b[at + 2].to_uint() << 16) |
  (b[at + 3].to_uint() << 24)
}

///|
/// Reads what `capture ... <file>` wrote: length, pts, key flag, frame.
fn parse_stream(b : Bytes) -> Array[Frame] {
  let frames = []
  let mut at = 0
  while at < b.length() {
    let len = u32(b, at).reinterpret_as_int()
    let body = b[at + 4:at + 4 + len]
    let index = frames.length().reinterpret_as_uint()
    let packet = Bytes::makei(len - 8, i => {
      if i < 4 {
        (index >> (8 * i)).to_byte()
      } else if i < 8 {
        body[8 + i - 4]
      } else {
        body[16 + i - 8]
      }
    })
    let pts_us = u32(body, 0).to_uint64() | (u32(body, 4).to_uint64() << 32)
    frames.push({ pts_us: pts_us.reinterpret_as_int64(), packet })
    at += 4 + len
  }
  frames
}

///|
fn report(name : String, times : Array[Double]) -> Unit {
  times.sort()
  let n = times.length()
  if n == 0 {
    println("\{name}: none")
    return
  }
  let at = p => (times[((n - 1).to_double() * p).to_int()] / 10.0).round() / 100.0
  println("\{name}: \{n} frames, median \{at(0.5)} ms, p99 \{at(0.99)} ms, max \{at(1.0)} ms")
}

///|
async fn play(ws : @websocket.Conn, frames : Array[Frame], png : String) -> Unit {
  println(ws.recv().text.read_all())
  let clock = @bench.monotonic_clock_start()
  let sent = Array::make(frames.length(), 0.0)
  let stages : Array[Array[Double]] = [[], [], []]
  @async.with_task_group(group => {
    group.spawn_bg(() => {
      let first = frames[0].pts_us
      for i, frame in frames {
        let due = (frame.pts_us - first).to_double() / 1000.0
        let wait = due - @bench.monotonic_clock_end(clock) / 1000.0
        if wait > 1.0 {
          @async.sleep(wait.to_int())
        }
        sent[i] = @bench.monotonic_clock_end(clock)
        ws.send_binary(frame.packet)
      }
      @async.sleep(300)
      ws.send_text("done")
    })
    for ;; {
      let msg = ws.recv()
      if msg.kind is Text {
        println(msg.text.read_all())
        break
      }
      let ack = msg.read_all()
      let i = u32(ack, 0).reinterpret_as_int()
      let stage = u32(ack, 4).reinterpret_as_int()
      stages[stage].push(@bench.monotonic_clock_end(clock) - sent[i])
    }
  })
  let seconds = @bench.monotonic_clock_end(clock) / 1.0e6
  println("played \{frames.length()} frames in \{seconds} s")
  // Each time runs from just before the send until the page's ack is back in MoonBit.
  report("received", stages[0])
  report("drawn", stages[1])
  report("next animation frame", stages[2])
  @fs.write_binary(png, ws.recv().read_all())
}

///|
/// Usage: video <stream file> <png to write>
async fn main {
  guard @env.args() is [_, stream, png, ..] else { println("usage: video <stream> <png>") }
  let frames = parse_stream(@fs.read_binary(stream))
  let page = @fs.read_text("page.html")
  let token = @hex.encode(@env.rand(16).unwrap())
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let origin = "http://\{server.local_addr()}"
  println("serving \{origin}")
  let app = @proton.url("VP9 test", "\{origin}/?\{token}", width=1280, height=720)
  app.identifier("dev.desk-experiments.video")
  app.setup(context => {
    context.task_group().spawn_bg(no_wait=true, () => {
      server.run_forever((request, conn) => {
        match request.path {
          path if path == "/?\{token}" => {
            conn.send_response(200, "OK", extra_headers={
              "Content-Type": "text/html",
            })
            conn.text.write(page)
          }
          path if path == "/ws?\{token}" &&
            request.headers.get("Origin") == Some(origin) => {
            let ws = @websocket.from_http_server(request, conn)
            defer ws.close()
            play(ws, frames, png)
            context.exit()
          }
          _ => conn.send_response(403, "Forbidden")
        }
      })
    })
  })
  app.run_or_abort()
}
