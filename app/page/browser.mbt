///|
/// The few browser functions the page needs beside Rabbita.
#external
type Event

///|
#external
type Element

///|
#external
type Socket

///|
#external
type Decoder

///|
#external
type Frame

///|
extern "js" fn now() -> Double = "() => performance.now()"

///|
extern "js" fn is_mac() -> Bool = "() => navigator.platform.startsWith('Mac')"

///|
extern "js" fn density() -> Double = "() => window.devicePixelRatio || 1"

///|
extern "js" fn after(ms : Int32, run : () -> Unit) = "(ms, run) => { setTimeout(run, ms) }"

///|
extern "js" fn every(ms : Int32, run : () -> Unit) = "(ms, run) => { setInterval(run, ms) }"

///|
extern "js" fn next_frame(run : () -> Unit) = "run => { requestAnimationFrame(() => run()) }"

///|
/// An element of index.html.
extern "js" fn element(id : String) -> Element = "id => document.getElementById(id)"

///|
extern "js" fn window_target() -> Element = "() => window"

///|
extern "js" fn document_target() -> Element = "() => document"

///|
/// Listens and may prevent the default, which passive listeners cannot.
extern "js" fn Element::listen(
  self : Element,
  event : String,
  run : (Event) -> Unit,
) =
  #|(target, event, run) => {
  #|  target.addEventListener(event, run, { passive: false })
  #|}

///|
extern "js" fn Event::number(self : Event, name : String) -> Double = "(e, name) => Number(e[name]) || 0"

///|
extern "js" fn Event::text(self : Event, name : String) -> String = "(e, name) => String(e[name] ?? '')"

///|
extern "js" fn Event::flag(self : Event, name : String) -> Bool = "(e, name) => !!e[name]"

///|
extern "js" fn Event::modifier(self : Event, name : String) -> Bool = "(e, name) => e.getModifierState(name)"

///|
extern "js" fn Event::prevent(self : Event) = "e => { e.preventDefault() }"

///|
/// Keeps getting a pointer's events when it leaves the element.
extern "js" fn Element::capture(self : Element, pointer : Double) =
  #|(target, pointer) => {
  #|  // It fails if the pointer is gone by now.
  #|  try { target.setPointerCapture(pointer) } catch {}
  #|}

///|
extern "js" fn Element::left(self : Element) -> Double = "e => e.getBoundingClientRect().left"

///|
extern "js" fn Element::top(self : Element) -> Double = "e => e.getBoundingClientRect().top"

///|
extern "js" fn Element::width(self : Element) -> Double = "e => e.clientWidth"

///|
extern "js" fn Element::height(self : Element) -> Double = "e => e.clientHeight"

///|
extern "js" fn Element::style(self : Element, name : String, value : String) = "(e, name, value) => { e.style.setProperty(name, value) }"

///|
extern "js" fn Element::class(self : Element, name : String, on : Bool) = "(e, name, on) => { e.classList.toggle(name, on) }"

///|
extern "js" fn Element::on_resize(self : Element, run : () -> Unit) = "(e, run) => { new ResizeObserver(() => run()).observe(e) }"

///|
extern "js" fn focus(id : String) = "id => { document.getElementById(id)?.focus({ preventScroll: true }) }"

///|
extern "js" fn is_hidden() -> Bool = "() => document.hidden"

///|
extern "js" fn field(id : String) -> String = "id => document.getElementById(id)?.value ?? ''"

///|
extern "js" fn empty_field(id : String) =
  #|id => {
  #|  const field = document.getElementById(id)
  #|  if (field) field.value = ''
  #|}

///|
extern "js" fn is_full_screen() -> Bool = "() => !!document.fullscreenElement"

///|
/// Full screen also hands us keys that otherwise stay with the browser, such as
/// Escape.
extern "js" fn toggle_full_screen() =
  #|() => {
  #|  if (document.fullscreenElement) {
  #|    document.exitFullscreen().catch(() => {})
  #|  } else {
  #|    document.documentElement.requestFullscreen()
  #|      .then(() => navigator.keyboard?.lock?.())
  #|      .catch(() => {})
  #|  }
  #|}

///|
/// Opens a socket to the native side. `closed` runs once, whether it could be
/// opened or not.
extern "js" fn open_socket(
  opened : () -> Unit,
  text : (String) -> Unit,
  binary : (Bytes) -> Unit,
  closed : () -> Unit,
) -> Socket =
  #|(opened, text, binary, closed) => {
  #|  const socket = new WebSocket(`ws://${location.host}/ws${location.search}`)
  #|  socket.binaryType = 'arraybuffer'
  #|  socket.onopen = () => opened()
  #|  socket.onclose = () => closed()
  #|  socket.onmessage = event => {
  #|    if (typeof event.data === 'string') text(event.data)
  #|    else binary(new Uint8Array(event.data))
  #|  }
  #|  return socket
  #|}

///|
extern "js" fn Socket::send(self : Socket, text : String) = "(socket, text) => { if (socket.readyState === 1) socket.send(text) }"

///|
/// Calls back with those of the codecs that can be decoded.
extern "js" fn supported_codecs(
  codecs : FixedArray[String],
  done : (FixedArray[String]) -> Unit,
) =
  #|(codecs, done) => {
  #|  const check = codec => globalThis.VideoDecoder
  #|    ? VideoDecoder.isConfigSupported({ codec, optimizeForLatency: true })
  #|      .then(answer => !!answer.supported, () => false)
  #|    : Promise.resolve(false)
  #|  Promise.all(codecs.map(check))
  #|    .then(answers => done(codecs.filter((_, i) => answers[i])))
  #|}

///|
extern "js" fn new_decoder(
  codec : String,
  output : (Frame) -> Unit,
  error : () -> Unit,
) -> Decoder =
  #|(codec, output, error) => {
  #|  const decoder = new VideoDecoder({ output, error: () => error() })
  #|  decoder.configure({ codec, optimizeForLatency: true })
  #|  return decoder
  #|}

///|
/// Decodes what follows the first `skip` bytes. Returns whether the decoder
/// took it. `pts` is in milliseconds.
extern "js" fn Decoder::decode(
  self : Decoder,
  bytes : Bytes,
  skip : Int32,
  key : Bool,
  pts : Double,
) -> Bool =
  #|(decoder, bytes, skip, key, pts) => {
  #|  try {
  #|    decoder.decode(new EncodedVideoChunk({
  #|      type: key ? 'key' : 'delta',
  #|      timestamp: pts * 1000,
  #|      data: bytes.subarray(skip),
  #|    }))
  #|    return true
  #|  } catch {
  #|    return false
  #|  }
  #|}

///|
extern "js" fn Decoder::close(self : Decoder) = "decoder => { if (decoder.state !== 'closed') decoder.close() }"

///|
extern "js" fn Frame::width(self : Frame) -> Int32 = "frame => frame.displayWidth"

///|
extern "js" fn Frame::height(self : Frame) -> Int32 = "frame => frame.displayHeight"

///|
/// In milliseconds.
extern "js" fn Frame::pts(self : Frame) -> Double = "frame => frame.timestamp / 1000"

///|
extern "js" fn Frame::close(self : Frame) = "frame => { frame.close() }"

///|
/// Draws the frame over the whole canvas, one pixel for each of its own.
extern "js" fn Element::draw(self : Element, frame : Frame) =
  #|(canvas, frame) => {
  #|  const { displayWidth: width, displayHeight: height } = frame
  #|  if (canvas.width !== width) canvas.width = width
  #|  if (canvas.height !== height) canvas.height = height
  #|  const context = canvas.getContext('2d', { alpha: false, desynchronized: true })
  #|  context.drawImage(frame, 0, 0, width, height)
  #|}

///|
/// Forgets the picture.
extern "js" fn Element::wipe(self : Element) = "canvas => { canvas.width = canvas.height = 1 }"

///|
/// Turns a cursor's raw pixels into an image that CSS can use, or calls back
/// with an empty string.
extern "js" fn fetch_cursor(
  id : String,
  width : Int32,
  height : Int32,
  done : (String) -> Unit,
) =
  #|async (id, width, height, done) => {
  #|  try {
  #|    const answer = await fetch(`/cursor/${encodeURIComponent(id)}${location.search}`)
  #|    const pixels = await answer.arrayBuffer()
  #|    if (!answer.ok || pixels.byteLength !== width * height * 4) return done('')
  #|    const canvas = document.createElement('canvas')
  #|    canvas.width = width
  #|    canvas.height = height
  #|    canvas.getContext('2d').putImageData(
  #|      new ImageData(new Uint8ClampedArray(pixels), width, height), 0, 0)
  #|    done(canvas.toDataURL())
  #|  } catch {
  #|    done('')
  #|  }
  #|}

///|
/// Read-only counters for tests.
extern "js" fn publish_stats(
  names : FixedArray[String],
  read : (Int32) -> Double,
) =
  #|(names, read) => {
  #|  const stats = {}
  #|  names.forEach((name, i) => {
  #|    Object.defineProperty(stats, name, { get: () => read(i), enumerable: true })
  #|  })
  #|  Object.defineProperty(globalThis, 'deskStats', { value: Object.freeze(stats) })
  #|}
