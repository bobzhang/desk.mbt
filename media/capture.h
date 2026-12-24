// What the encoder in capture.c and the screen in screen.c need of each other.
#pragma once

#include <CoreGraphics/CoreGraphics.h>
#include <CoreVideo/CoreVideo.h>
#include <Foundation/Foundation.h>
#include <stdint.h>

typedef struct media media;

// The same numbers as in `failure_of` in capture.mbt.
enum { NOT_ALLOWED = 1, NO_DISPLAY, STOPPED_BY_USER, FAILED };

// All of these may be called from any thread.
void media_ready(media *m);
void media_offer(media *m, CVPixelBufferRef frame);
void media_fail(media *m, int kind, const char *text);

// `screen_open` returns at once and answers with `media_ready` or `media_fail`.
// After `screen_close` has returned, `m` is not used any more.
void *screen_open(media *m, uint32_t display, int width, int height, int fps);
void screen_set_fps(void *screen, int fps);
void screen_close(void *screen);
