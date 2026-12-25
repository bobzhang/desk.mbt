// What the encoder in sound.c and the capture in system.c need of each other.
#pragma once

#include <CoreMedia/CoreMedia.h>
#include <Foundation/Foundation.h>
#include <stdint.h>

// RustDesk's, for a source that has them: stereo, in packets of 10 ms.
#define RATE 48000
#define CHANNELS 2
#define FRAMES (RATE / 100)

typedef struct sound sound;

// The same numbers as in `failure_of` in sound.mbt.
enum { NOT_ALLOWED = 1, NO_DISPLAY, STOPPED_BY_USER, FAILED };

// All of these may be called from any thread. `display` is what the capture
// depends on, or 0.
void sound_ready(sound *s, uint32_t display);
void sound_offer(sound *s, CMSampleBufferRef buffer);
void sound_fail(sound *s, int kind, const char *text);

// `system_open` returns at once and answers with `sound_ready` or `sound_fail`.
// After `system_close` has returned, `s` is not used any more.
void *system_open(sound *s);
void system_close(void *system);
