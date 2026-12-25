// One recording, compiled as Objective-C with ARC (see moon.pkg):
//
//   source (ScreenCaptureKit's queue, or a thread making a tone)
//     -> packets of 10 ms, of which the last ten are kept
//     -> a byte on a pipe when there was none
//     -> MoonBit, which takes them out, and only then are they encoded
//
// So a slow reader loses sound before it is encoded, as in RustDesk, and the
// decoder never misses a packet. Encoding one takes 0.05 to 0.3 ms, too little
// for a thread of its own.
//
// The `sound` lives inside a MoonBit object. It is freed only after
// `sound_close`, which joins the thread and cuts off the system, so neither can
// use it afterwards. MoonBit objects are touched only by the functions MoonBit
// calls, and so is the encoder.
#include "sound.h"

#include <AudioToolbox/AudioToolbox.h>
#include <CoreGraphics/CoreGraphics.h>
#include <fcntl.h>
#include <math.h>
#include <moonbit.h>
#include <pthread.h>
#include <stdio.h>
#include <time.h>
#include <unistd.h>

#define SECOND 1000000000ull
// RustDesk's CAPTURE_PCM_QUEUE_PACKETS.
#define QUEUE 10
// RustDesk's MAX_AUDIO_ZERO_COUNT of 800, which lets one more through.
#define MAX_SILENT 801
// RustDesk's CAPTURE_DECLICK_MS of 5.
#define FADE (RATE / 200)
// What libopus chooses by itself for these packets, and so RustDesk.
#define BITRATE 102000
// More than Opus ever needs for one frame, which is 1275 bytes and a header.
#define MAX_PACKET 1500

typedef float packet[FRAMES * CHANNELS];

struct sound {
  int closed;
  void *system;  // or NULL
  int pipe;
  double tone[CHANNELS];  // in Hz
  pthread_t generator;
  int has_generator;

  // Only for the encoder.
  AudioConverterRef encoder;
  int64_t expected;
  float last[CHANNELS];

  pthread_mutex_t lock;
  pthread_cond_t pace;  // for the generator
  // All below are guarded by `lock`.
  int stopping, ready;
  int failure;
  char failure_text[256];
  uint32_t display;
  uint64_t heard;  // when the source last gave anything
  packet filling;
  int filled;  // in frames
  int silent;
  packet queue[QUEUE];
  uint64_t queued_at[QUEUE];
  int count;
  int64_t offered;  // The one offered last is the last in the queue.
};

static uint64_t now_ns(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }

// With `lock` held. A full pipe is no loss: it wakes the reader just as well.
static void wake_reader(sound *s) { (void)!write(s->pipe, "", 1); }

void sound_ready(sound *s, uint32_t display) {
  pthread_mutex_lock(&s->lock);
  s->ready = 1;
  s->display = display;
  s->heard = now_ns();
  wake_reader(s);
  pthread_mutex_unlock(&s->lock);
}

void sound_fail(sound *s, int kind, const char *text) {
  pthread_mutex_lock(&s->lock);
  if (!s->failure) {
    s->failure = kind;
    snprintf(s->failure_text, sizeof s->failure_text, "%s", text);
    pthread_cond_broadcast(&s->pace);
    wake_reader(s);
  }
  pthread_mutex_unlock(&s->lock);
}

static void fail_with(sound *s, const char *what, OSStatus status) {
  char text[128];
  snprintf(text, sizeof text, "%s: error %d", what, (int)status);
  sound_fail(s, FAILED, text);
}

// With `lock` held: queues the packet that was filled.
static void queue_packet(sound *s) {
  int sounds = 0;
  for (int i = 0; i < FRAMES * CHANNELS && !sounds; i++) sounds = s->filling[i] != 0;
  if (sounds) s->silent = 0;
  else if (s->silent == MAX_SILENT) return;
  else s->silent++;
  int64_t at = s->offered++ % QUEUE;
  memcpy(s->queue[at], s->filling, sizeof(packet));
  s->queued_at[at] = s->heard;
  if (s->count == QUEUE) return;
  if (!s->count++) wake_reader(s);
}

void sound_offer(sound *s, CMSampleBufferRef buffer) {
  CMItemCount frames = CMSampleBufferGetNumSamples(buffer);
  if (frames <= 0) return;
  CMFormatDescriptionRef format = CMSampleBufferGetFormatDescription(buffer);
  const AudioStreamBasicDescription *f = format ? CMAudioFormatDescriptionGetStreamBasicDescription(format) : NULL;
  if (!f || f->mFormatID != kAudioFormatLinearPCM || !(f->mFormatFlags & kAudioFormatFlagIsFloat) ||
      f->mFormatFlags & kAudioFormatFlagIsBigEndian || f->mBitsPerChannel != 32 || f->mSampleRate != RATE ||
      f->mChannelsPerFrame != CHANNELS)
    return sound_fail(s, FAILED, "the sound came in another format");
  // Each channel by itself, as ScreenCaptureKit gives them, or in turns.
  int apart = (f->mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0;
  struct {
    AudioBufferList list;
    AudioBuffer second;
  } all;
  CMBlockBufferRef block = NULL;
  // It refuses a list with more room than needed.
  size_t size = apart ? sizeof all : sizeof all.list;
  OSStatus bad =
      CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(buffer, NULL, &all.list, size, NULL, NULL, 0, &block);
  if (bad) return fail_with(s, "cannot read the sound", bad);
  const AudioBuffer *parts = all.list.mBuffers;
  size_t bytes = frames * sizeof(float) * (apart ? 1 : CHANNELS);
  if (all.list.mNumberBuffers != (apart ? CHANNELS : 1) || parts[0].mDataByteSize < bytes ||
      (apart && parts[1].mDataByteSize < bytes)) {
    sound_fail(s, FAILED, "the sound came incomplete");
  } else {
    const float *left = parts[0].mData;
    const float *right = apart ? parts[1].mData : left + 1;
    int step = apart ? 1 : CHANNELS;
    pthread_mutex_lock(&s->lock);
    s->heard = now_ns();
    for (CMItemCount i = 0; i < frames; i++) {
      s->filling[s->filled * CHANNELS] = left[i * step];
      s->filling[s->filled * CHANNELS + 1] = right[i * step];
      if (++s->filled == FRAMES) {
        s->filled = 0;
        queue_packet(s);
      }
    }
    pthread_mutex_unlock(&s->lock);
  }
  CFRelease(block);
}

// Offers samples in turns, packed like those of the system. For what is
// generated.
static void offer_samples(sound *s, const float *samples, int frames, int channels, int apart) {
  float *parted = malloc(frames * channels * sizeof(float));
  AudioStreamBasicDescription f = {
      .mSampleRate = RATE,
      .mFormatID = kAudioFormatLinearPCM,
      .mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked | (apart ? kAudioFormatFlagIsNonInterleaved : 0),
      .mFramesPerPacket = 1,
      .mChannelsPerFrame = channels,
      .mBitsPerChannel = 32,
  };
  f.mBytesPerFrame = f.mBytesPerPacket = sizeof(float) * (apart ? 1 : channels);
  struct {
    AudioBufferList list;
    AudioBuffer second;
  } all;
  int parts = apart ? channels : 1;
  all.list.mNumberBuffers = parts;
  for (int c = 0; c < parts; c++) {
    all.list.mBuffers[c].mNumberChannels = channels / parts;
    all.list.mBuffers[c].mDataByteSize = frames * f.mBytesPerFrame;
    all.list.mBuffers[c].mData = parted + c * frames;
  }
  CMFormatDescriptionRef format = NULL;
  CMSampleBufferRef buffer = NULL;
  CMSampleTimingInfo timing = {CMTimeMake(1, RATE), kCMTimeZero, kCMTimeInvalid};
  OSStatus bad = parted ? CMAudioFormatDescriptionCreate(NULL, &f, 0, NULL, 0, NULL, NULL, &format) : -1;
  if (!bad) bad = CMSampleBufferCreate(NULL, NULL, false, NULL, NULL, format, frames, 1, &timing, 0, NULL, &buffer);
  if (!bad) {
    for (int i = 0; i < frames; i++)
      for (int c = 0; c < channels; c++) parted[apart ? c * frames + i : i * channels + c] = samples[i * channels + c];
    bad = CMSampleBufferSetDataBufferFromAudioBufferList(buffer, NULL, NULL, 0, &all.list);
  }
  if (bad) fail_with(s, "cannot make the tone", bad);
  else sound_offer(s, buffer);
  if (buffer) CFRelease(buffer);
  if (format) CFRelease(format);
  free(parted);
}

static void *generator_main(void *of) {
  sound *s = of;
  pthread_setname_np("desk.tone");
  pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
  enum { PIECE = 1024 };  // not a whole number of packets
  float samples[PIECE * CHANNELS];
  double turn[CHANNELS] = {0};
  sound_ready(s, 0);
  uint64_t start = now_ns();
  pthread_mutex_lock(&s->lock);
  for (uint64_t n = 1; !s->stopping && !s->failure;) {
    // Like a sound card it leaves nothing out: when late, it catches up.
    uint64_t due = start + n * PIECE * SECOND / RATE, now = now_ns();
    if (now < due) {
      struct timespec left = {0, due - now};
      pthread_cond_timedwait_relative_np(&s->pace, &s->lock, &left);
      continue;
    }
    pthread_mutex_unlock(&s->lock);
    for (int i = 0; i < PIECE * CHANNELS; i++) {
      double *t = &turn[i % CHANNELS];
      samples[i] = 0.5 * sin(2 * M_PI * *t);
      *t = fmod(*t + s->tone[i % CHANNELS] / RATE, 1);
    }
    offer_samples(s, samples, PIECE, CHANNELS, 1);
    n++;
    pthread_mutex_lock(&s->lock);
  }
  pthread_mutex_unlock(&s->lock);
  return NULL;
}

static OSStatus open_encoder(AudioConverterRef *encoder) {
  AudioStreamBasicDescription from = {
      .mSampleRate = RATE,
      .mFormatID = kAudioFormatLinearPCM,
      .mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
      .mBytesPerPacket = sizeof(float) * CHANNELS,
      .mFramesPerPacket = 1,
      .mBytesPerFrame = sizeof(float) * CHANNELS,
      .mChannelsPerFrame = CHANNELS,
      .mBitsPerChannel = 32,
  };
  AudioStreamBasicDescription to = {
      .mSampleRate = RATE,
      .mFormatID = kAudioFormatOpus,
      .mFramesPerPacket = FRAMES,
      .mChannelsPerFrame = CHANNELS,
  };
  OSStatus bad = AudioConverterNew(&from, &to, encoder);
  if (bad) return bad;
  // libopus's default, where the system's is without the constraint.
  UInt32 mode = kAudioCodecBitRateControlMode_VariableConstrained, bitrate = BITRATE;
  bad = AudioConverterSetProperty(*encoder, kAudioCodecPropertyBitRateControlMode, sizeof mode, &mode);
  if (bad) return bad;
  return AudioConverterSetProperty(*encoder, kAudioConverterEncodeBitRate, sizeof bitrate, &bitrate);
}

enum { NO_MORE = 'none' };

static OSStatus give_packet(AudioConverterRef encoder, UInt32 *frames, AudioBufferList *into,
                            AudioStreamPacketDescription **about, void *of) {
  float **samples = of;
  if (!*samples) {
    *frames = 0;
    return NO_MORE;
  }
  *frames = FRAMES;
  into->mBuffers[0].mNumberChannels = CHANNELS;
  into->mBuffers[0].mDataByteSize = sizeof(packet);
  into->mBuffers[0].mData = *samples;
  *samples = NULL;
  return 0;
}

// Returns the length, or 0 if it failed.
static int encode(sound *s, float *samples, uint8_t *out) {
  @autoreleasepool {
    AudioBufferList into = {1, {{CHANNELS, MAX_PACKET, out}}};
    AudioStreamPacketDescription about = {0};
    UInt32 count = 1;
    OSStatus bad = AudioConverterFillComplexBuffer(s->encoder, give_packet, &samples, &count, &into, &about);
    if (!bad && count == 1 && about.mDataByteSize) {
      if (about.mStartOffset) memmove(out, out + about.mStartOffset, about.mDataByteSize);
      return about.mDataByteSize;
    }
    fail_with(s, "Opus encoder", bad);
    return 0;
  }
}

static void sound_close(sound *s) {
  if (s->closed) return;
  s->closed = 1;
  if (s->system) system_close(s->system);
  pthread_mutex_lock(&s->lock);
  s->stopping = 1;
  pthread_cond_broadcast(&s->pace);
  pthread_mutex_unlock(&s->lock);
  if (s->has_generator) pthread_join(s->generator, NULL);
  if (s->encoder) AudioConverterDispose(s->encoder);
  // The end of the pipe tells a waiting reader.
  if (s->pipe >= 0) close(s->pipe);
  pthread_cond_destroy(&s->pace);
  pthread_mutex_destroy(&s->lock);
}

static void sound_finalize(void *s) { sound_close(s); }

// The same numbers as in `open` in ffi.mbt.
enum { SYSTEM = 0, TONE, FED };

// `fd` receives the end of the pipe to read, or -1.
MOONBIT_FFI_EXPORT sound *desk_sound_open(int32_t source, double left, double right, int32_t *fd) {
  sound *s = moonbit_make_external_object(sound_finalize, sizeof(sound));
  memset(s, 0, sizeof(sound));
  s->tone[0] = left;
  s->tone[1] = right;
  s->pipe = -1;
  pthread_mutex_init(&s->lock, NULL);
  pthread_cond_init(&s->pace, NULL);
  int ends[2];
  *fd = -1;
  if (pipe(ends)) return s;
  for (int i = 0; i < 2; i++) {
    fcntl(ends[i], F_SETFL, O_NONBLOCK);
    // A child process holding on to it would keep the reader waiting.
    fcntl(ends[i], F_SETFD, FD_CLOEXEC);
  }
  *fd = ends[0];
  s->pipe = ends[1];
  @autoreleasepool {
    OSStatus bad = open_encoder(&s->encoder);
    if (bad) {
      fail_with(s, "Opus encoder", bad);
      return s;
    }
  }
  if (source == SYSTEM) s->system = system_open(s);
  if (source == FED) sound_ready(s, 0);
  if (source == TONE) {
    s->has_generator = !pthread_create(&s->generator, NULL, generator_main, s);
    if (!s->has_generator) sound_fail(s, FAILED, "cannot start a thread");
  }
  return s;
}

MOONBIT_FFI_EXPORT void desk_sound_close(sound *s) { sound_close(s); }

MOONBIT_FFI_EXPORT int32_t desk_sound_running(sound *s) {
  if (s->closed) return 0;
  pthread_mutex_lock(&s->lock);
  int running = s->ready;
  pthread_mutex_unlock(&s->lock);
  return running;
}

// The kind of failure and then its text, or nothing.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_sound_failure(sound *s) {
  if (s->closed) return moonbit_make_bytes(0, 0);
  pthread_mutex_lock(&s->lock);
  // The stream of an unplugged display may just fall silent.
  int gone = s->display && now_ns() - s->heard > SECOND && !CGDisplayIsOnline(s->display);
  pthread_mutex_unlock(&s->lock);
  if (gone) sound_fail(s, NO_DISPLAY, "");
  pthread_mutex_lock(&s->lock);
  int32_t length = s->failure ? 1 + (int32_t)strlen(s->failure_text) : 0;
  moonbit_bytes_t out = moonbit_make_bytes(length, 0);
  if (length) {
    out[0] = s->failure;
    memcpy(out + 1, s->failure_text, length - 1);
  }
  pthread_mutex_unlock(&s->lock);
  return out;
}

// The oldest packet kept, or nothing. `about` receives its number, counting
// also those left out, and in nanoseconds when its sound came.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_sound_take(sound *s, int64_t *about) {
  if (s->closed) return moonbit_make_bytes(0, 0);
  packet samples;
  pthread_mutex_lock(&s->lock);
  int found = s->count > 0;
  int64_t number = s->offered - s->count;
  if (found) {
    memcpy(samples, s->queue[number % QUEUE], sizeof samples);
    about[0] = number;
    about[1] = s->queued_at[number % QUEUE];
    s->count--;
  }
  pthread_mutex_unlock(&s->lock);
  if (!found) return moonbit_make_bytes(0, 0);
  // Something was left out before it: a jump would click.
  if (number != s->expected)
    for (int i = 0; i < FADE * CHANNELS; i++) {
      float share = (float)(i / CHANNELS + 1) / FADE;
      samples[i] = s->last[i % CHANNELS] * (1 - share) + samples[i] * share;
    }
  s->expected = number + 1;
  memcpy(s->last, samples + (FRAMES - 1) * CHANNELS, sizeof s->last);
  uint8_t data[MAX_PACKET];
  int length = encode(s, samples, data);
  moonbit_bytes_t out = moonbit_make_bytes(length, 0);
  memcpy(out, data, length);
  return out;
}

// Only the tests call these.
MOONBIT_FFI_EXPORT void desk_sound_feed(sound *s, const float *samples, int32_t frames, int32_t channels, int32_t apart) {
  if (!s->closed) offer_samples(s, samples, frames, channels, apart);
}
MOONBIT_FFI_EXPORT void desk_sound_break(sound *s, int32_t kind) { sound_fail(s, kind, "for a test"); }
MOONBIT_FFI_EXPORT int64_t desk_sound_now(void) { return (int64_t)now_ns(); }
