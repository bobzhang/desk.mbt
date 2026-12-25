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
/// Where sound goes: an `AudioContext`, and what is about to play.
#external
type Output

///|
#external
type SoundDecoder

///|
/// A piece of decoded sound.
#external
type Samples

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
/// Moves the focus here until `resume`.
extern "js" fn interrupt(id : String) =
  #|id => {
  #|  const here = document.getElementById(id), before = document.activeElement
  #|  if (!here) return
  #|  if (!here.contains(before)) globalThis.deskInterrupted = before
  #|  here.focus({ preventScroll: true })
  #|}

///|
/// Gives the focus back, unless it has gone somewhere else.
extern "js" fn resume() =
  #|() => {
  #|  const before = globalThis.deskInterrupted
  #|  globalThis.deskInterrupted = undefined
  #|  const now = document.activeElement
  #|  if (before?.isConnected && (!now || now === document.body)) before.focus({ preventScroll: true })
  #|}

///|
/// Whether this element has the focus and our window the keyboard.
extern "js" fn has_keyboard(id : String) -> Bool = "id => document.hasFocus() && document.activeElement?.id === id"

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
/// Sound goes through a meter, so that tests can tell what plays.
extern "js" fn open_output(rate : Int32) -> Output =
  #|rate => {
  #|  const context = new AudioContext({ sampleRate: rate, latencyHint: 'interactive' })
  #|  const meter = context.createAnalyser()
  #|  meter.connect(context.destination)
  #|  return { context, meter, playing: new Set(), waking: false }
  #|}

///|
/// Whether its clock runs. If not, tries to start it, which the browser only
/// allows once the user has clicked or typed something in the page.
extern "js" fn Output::wake(self : Output) -> Bool =
  #|output => {
  #|  if (output.context.state === 'running') return true
  #|  if (!output.waking && navigator.userActivation.hasBeenActive) {
  #|    output.waking = true
  #|    const done = () => { output.waking = false }
  #|    output.context.resume().then(done, done)
  #|  }
  #|  return false
  #|}

///|
/// The sample it renders next.
extern "js" fn Output::now(self : Output) -> Double = "output => output.context.currentTime * output.context.sampleRate"

///|
/// Plays the samples from `at` on, squeezed or stretched to `length`. The first
/// and the last stay as they are, so that the pieces around it still join.
extern "js" fn Output::play(
  self : Output,
  samples : Samples,
  at : Double,
  length : Int32,
) =
  #|({ context, meter, playing }, samples, at, length) => {
  #|  const buffer = context.createBuffer(2, length, context.sampleRate)
  #|  const count = samples.numberOfFrames
  #|  const from = new Float32Array(count)
  #|  for (let side = 0; side < 2; side++) {
  #|    samples.copyTo(from, { planeIndex: side, format: 'f32-planar' })
  #|    if (length === count) {
  #|      buffer.copyToChannel(from, side)
  #|      continue
  #|    }
  #|    const to = buffer.getChannelData(side)
  #|    const step = (count - 1) / Math.max(length - 1, 1)
  #|    for (let i = 0; i < length; i++) {
  #|      const place = Math.floor(i * step), part = i * step - place
  #|      const next = Math.min(place + 1, count - 1)
  #|      to[i] = from[place] * (1 - part) + from[next] * part
  #|    }
  #|  }
  #|  const source = context.createBufferSource()
  #|  source.buffer = buffer
  #|  source.connect(meter)
  #|  source.onended = () => {
  #|    source.disconnect()
  #|    playing.delete(source)
  #|  }
  #|  playing.add(source)
  #|  source.start(at / context.sampleRate)
  #|}

///|
/// Forgets everything that was to play.
extern "js" fn Output::clear(self : Output) =
  #|output => {
  #|  for (const source of output.playing) source.stop()
  #|}

///|
extern "js" fn Output::close(self : Output) = "output => { output.context.close() }"

///|
/// Milliseconds from the output's clock to the speakers.
extern "js" fn Output::delay(self : Output) -> Double = "output => (output.context.outputLatency || output.context.baseLatency) * 1000"

///|
/// The loudest sample of the last 40 ms, from 0 to 1.
extern "js" fn Output::level(self : Output) -> Double =
  #|({ context, meter }) => {
  #|  if (context.state !== 'running') return 0
  #|  const last = new Float32Array(meter.fftSize)
  #|  meter.getFloatTimeDomainData(last)
  #|  return last.reduce((most, sample) => Math.max(most, Math.abs(sample)), 0)
  #|}

///|
/// Decodes Opus, always to two sides.
extern "js" fn new_sound_decoder(
  rate : Int32,
  output : (Samples) -> Unit,
  error : () -> Unit,
) -> SoundDecoder =
  #|(rate, output, error) => {
  #|  const decoder = new AudioDecoder({ output, error: () => error() })
  #|  decoder.configure({ codec: 'opus', sampleRate: rate, numberOfChannels: 2 })
  #|  return decoder
  #|}

///|
/// Decodes what follows the first `skip` bytes. Returns whether the decoder took
/// it.
extern "js" fn SoundDecoder::decode(
  self : SoundDecoder,
  bytes : Bytes,
  skip : Int32,
) -> Bool =
  #|(decoder, bytes, skip) => {
  #|  try {
  #|    // The time stamp comes back with the samples, and nobody looks at it.
  #|    decoder.decode(new EncodedAudioChunk({
  #|      type: 'key',
  #|      timestamp: 0,
  #|      data: bytes.subarray(skip),
  #|    }))
  #|    return true
  #|  } catch {
  #|    return false
  #|  }
  #|}

///|
extern "js" fn SoundDecoder::close(self : SoundDecoder) = "decoder => { if (decoder.state !== 'closed') decoder.close() }"

///|
extern "js" fn Samples::length(self : Samples) -> Int32 = "samples => samples.numberOfFrames"

///|
extern "js" fn Samples::close(self : Samples) = "samples => { samples.close() }"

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
  global : String,
  names : FixedArray[String],
  read : (Int32) -> Double,
) =
  #|(global, names, read) => {
  #|  const stats = {}
  #|  names.forEach((name, i) => {
  #|    Object.defineProperty(stats, name, { get: () => read(i), enumerable: true })
  #|  })
  #|  Object.defineProperty(globalThis, global, { value: Object.freeze(stats) })
  #|}

///|
extern "js" fn scroll_top(event : @dom.UIEvent) -> Double = "e => e.currentTarget.scrollTop"

///|
/// How many rows fit into the list that got the key.
extern "js" fn rows_in_sight(
  event : @dom.KeyboardEvent,
  height : Int32,
) -> Int32 = "(e, height) => Math.floor(e.currentTarget.clientHeight / height)"

///|
extern "js" fn mouse_flag(event : @dom.MouseEvent, name : String) -> Bool = "(e, name) => !!e[name]"

///|
/// The number of quick clicks so far, 0 from the keyboard.
extern "js" fn clicks(event : @dom.MouseEvent) -> Int32 = "e => e.detail"

///|
/// Scrolls an element until this part of it is in sight.
extern "js" fn reveal(id : String, top : Int32, height : Int32) =
  #|(id, top, height) => {
  #|  const list = document.getElementById(id)
  #|  if (!list) return
  #|  if (top < list.scrollTop) list.scrollTop = top
  #|  const least = top + height - list.clientHeight
  #|  if (least > list.scrollTop) list.scrollTop = least
  #|}

///|
/// A time in seconds since 1970 as people here write it.
extern "js" fn date_text(seconds : Double) -> String =
  #|(() => {
  #|  let format
  #|  return seconds => {
  #|    format ??= new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' })
  #|    // What a machine sends need not be a date.
  #|    try { return format.format(seconds * 1000) } catch { return '' }
  #|  }
  #|})()
