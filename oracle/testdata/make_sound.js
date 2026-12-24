// Writes sound.opus, what the test machine plays: two seconds of a quiet tone, 440 Hz on
// the left and 660 Hz on the right, in packets of 10 ms as RustDesk sends them. Each
// packet is its length (LE16), then the Opus data.
//
// Chromium's own encoder makes it. Paste this into the console of a page on localhost.
const RATE = 48000, FRAMES = 480, PACKETS = 200
const packets = []
const encoder = new AudioEncoder({
  output: chunk => {
    const data = new Uint8Array(chunk.byteLength)
    chunk.copyTo(data)
    packets.push(data)
  },
  error: error => { throw error },
})
encoder.configure({
  codec: 'opus',
  sampleRate: RATE,
  numberOfChannels: 2,
  bitrate: 64000,
  opus: { frameDuration: 10000, application: 'lowdelay' },
})
// Twice, to keep the second time: the clip then follows on itself without a click.
for (let n = 0; n < 2 * PACKETS; n++) {
  const data = new Float32Array(2 * FRAMES)
  for (let i = 0; i < FRAMES; i++) {
    const at = 2 * Math.PI * (n * FRAMES + i) / RATE
    data[i] = 0.1 * Math.sin(440 * at)
    data[FRAMES + i] = 0.1 * Math.sin(660 * at)
  }
  encoder.encode(new AudioData({
    format: 'f32-planar',
    sampleRate: RATE,
    numberOfFrames: FRAMES,
    numberOfChannels: 2,
    timestamp: n * 10000,
    data,
  }))
}
await encoder.flush()
const parts = packets.slice(PACKETS, 2 * PACKETS)
  .flatMap(data => [new Uint8Array([data.length & 255, data.length >> 8]), data])
const link = document.createElement('a')
link.href = URL.createObjectURL(new Blob(parts))
link.download = 'sound.opus'
link.click()
