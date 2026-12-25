// macOS's Opus decoder and a look at this process, for the tests of
// `media/sound`.
#include <AudioToolbox/AudioToolbox.h>
#include <mach/mach.h>
#include <moonbit.h>
#include <pthread.h>

#define CHANNELS 2

typedef struct {
  AudioConverterRef converter;
  AudioStreamPacketDescription about;
  const uint8_t *data;  // during a call, until it was given
} decoder;

static void decoder_free(void *d) {
  if (((decoder *)d)->converter) AudioConverterDispose(((decoder *)d)->converter);
}

MOONBIT_FFI_EXPORT decoder *desk_sound_decoder(void) {
  decoder *d = moonbit_make_external_object(decoder_free, sizeof(decoder));
  memset(d, 0, sizeof *d);
  // The packet says itself how long it is; this is only the most to expect.
  AudioStreamBasicDescription from = {
      .mSampleRate = 48000, .mFormatID = kAudioFormatOpus, .mFramesPerPacket = 480, .mChannelsPerFrame = CHANNELS};
  AudioStreamBasicDescription to = {
      .mSampleRate = 48000,
      .mFormatID = kAudioFormatLinearPCM,
      .mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
      .mBytesPerPacket = sizeof(float) * CHANNELS,
      .mFramesPerPacket = 1,
      .mBytesPerFrame = sizeof(float) * CHANNELS,
      .mChannelsPerFrame = CHANNELS,
      .mBitsPerChannel = 32,
  };
  AudioConverterNew(&from, &to, &d->converter);
  return d;
}

enum { NO_MORE = 'none' };

static OSStatus give(AudioConverterRef c, UInt32 *packets, AudioBufferList *into, AudioStreamPacketDescription **about,
                     void *of) {
  decoder *d = of;
  if (!d->data) {
    *packets = 0;
    return NO_MORE;
  }
  *packets = 1;
  into->mBuffers[0].mNumberChannels = CHANNELS;
  into->mBuffers[0].mDataByteSize = d->about.mDataByteSize;
  into->mBuffers[0].mData = (void *)d->data;
  if (about) *about = &d->about;
  d->data = NULL;
  return 0;
}

// Returns how many samples of each channel came, or -1.
MOONBIT_FFI_EXPORT int32_t desk_sound_decode(decoder *d, moonbit_bytes_t data, float *out) {
  if (!d->converter) return -1;
  d->data = data;
  d->about = (AudioStreamPacketDescription){.mDataByteSize = Moonbit_array_length(data)};
  UInt32 frames = Moonbit_array_length(out) / CHANNELS;
  AudioBufferList into = {1, {{CHANNELS, frames * CHANNELS * sizeof(float), out}}};
  OSStatus bad = AudioConverterFillComplexBuffer(d->converter, give, d, &frames, &into, NULL);
  return bad && bad != NO_MORE ? -1 : (int32_t)frames;
}

// How many threads of this process are named "desk.tone".
MOONBIT_FFI_EXPORT int32_t desk_sound_tone_threads(void) {
  thread_act_array_t threads;
  mach_msg_type_number_t count = 0;
  if (task_threads(mach_task_self(), &threads, &count)) return -1;
  int found = 0;
  for (mach_msg_type_number_t i = 0; i < count; i++) {
    char name[64] = "";
    pthread_t thread = pthread_from_mach_thread_np(threads[i]);
    if (thread && !pthread_getname_np(thread, name, sizeof name)) found += !strcmp(name, "desk.tone");
    mach_port_deallocate(mach_task_self(), threads[i]);
  }
  vm_deallocate(mach_task_self(), (vm_address_t)threads, count * sizeof *threads);
  return found;
}
