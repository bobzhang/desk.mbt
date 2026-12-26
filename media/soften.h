// Makes a picture coarser without changing its size, so that VP9 needs fewer
// bits for it than with its coarsest quantizer. Each step halves the picture and
// all are doubled again at the end, which leaves a soft picture without blocks.
//
// Pictures are NV12: brightness, and behind it colours in pairs at half the size.
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// An eighth of the width and height.
#define SOFTEST 3
// What did not change since the picture before stays sharp, in squares of this
// size.
#define SQUARE 16

typedef struct {
  const uint8_t *data[2];
  size_t stride[2];
} nv12;

typedef struct {
  int width, height;
  uint8_t *out, *small[SOFTEST];
  uint16_t *line;
} softener;

static inline int half(int n) { return (n + 1) / 2; }

static void softener_free(softener *s) {
  free(s->out);
  for (int i = 0; i < SOFTEST; i++) free(s->small[i]);
  free(s->line);
  memset(s, 0, sizeof *s);
}

static int softener_make(softener *s, int width, int height) {
  s->width = width;
  s->height = height;
  s->out = malloc((size_t)width * height + 2 * (size_t)half(width) * half(height));
  // A value more on each side.
  s->line = malloc((width + 8) * sizeof *s->line);
  int made = s->out && s->line;
  for (int i = 0; i < SOFTEST; i++) {
    width = half(width);
    height = half(height);
    // The colours of a tiny picture take one value more than its brightness.
    s->small[i] = malloc((size_t)(width + 1) * height);
    made = made && s->small[i];
  }
  if (!made) softener_free(s);
  return made ? 0 : -1;
}

// `step` is how many values belong together: 1, or 2 for the colours. It is a
// constant wherever these are used, so that the compiler can do many at once.
static inline void halve(const uint8_t *in, size_t stride, int width, int height, uint8_t *out, int step) {
  int pairs = width / 2;
  for (int y = 0; y < height; y += 2) {
    const uint8_t *a = in + y * stride, *b = y + 1 < height ? a + stride : a;
    for (int x = 0; x < pairs; x++)
      for (int c = 0; c < step; c++) {
        int left = 2 * x * step + c, right = left + step;
        out[x * step + c] = (a[left] + a[right] + b[left] + b[right] + 2) >> 2;
      }
    if (width & 1)
      for (int c = 0; c < step; c++) out[pairs * step + c] = (a[2 * pairs * step + c] + b[2 * pairs * step + c] + 1) >> 1;
    out += half(width) * step;
  }
}

// `width` and `height` are those of the larger picture.
static inline void twice(const uint8_t *in, uint8_t *out, int width, int height, uint16_t *line, int step) {
  int columns = half(width), rows = half(height);
  uint16_t *t = line + step;
  for (int y = 0; y < height; y++) {
    int near = y / 2, far = y & 1 ? near + 1 : near - 1;
    if (far < 0 || far >= rows) far = near;
    const uint8_t *a = in + (size_t)near * columns * step, *b = in + (size_t)far * columns * step;
    for (int i = 0; i < columns * step; i++) t[i] = 3 * a[i] + b[i];
    for (int c = 0; c < step; c++) {
      t[c - step] = t[c];
      t[columns * step + c] = t[(columns - 1) * step + c];
    }
    for (int x = 0; x < width / 2; x++)
      for (int c = 0; c < step; c++) {
        int i = x * step + c;
        out[2 * x * step + c] = (3 * t[i] + t[i - step] + 8) >> 4;
        out[(2 * x + 1) * step + c] = (3 * t[i] + t[i + step] + 8) >> 4;
      }
    if (width & 1)
      for (int c = 0; c < step; c++) {
        int i = (columns - 1) * step + c;
        out[(width - 1) * step + c] = (3 * t[i] + t[i - step] + 8) >> 4;
      }
    out += width * step;
  }
}

static inline void soften_plane(softener *s, const uint8_t *in, size_t stride, const uint8_t *before, size_t before_stride,
                                uint8_t *out, int width, int height, int step, int times) {
  int widths[SOFTEST + 1] = {width}, heights[SOFTEST + 1] = {height};
  for (int i = 0; i < times; i++) {
    halve(i ? s->small[i - 1] : in, i ? (size_t)widths[i] * step : stride, widths[i], heights[i], s->small[i], step);
    widths[i + 1] = half(widths[i]);
    heights[i + 1] = half(heights[i]);
  }
  for (int i = times - 1; i >= 0; i--) twice(s->small[i], i ? s->small[i - 1] : out, widths[i], heights[i], s->line, step);

  int square = SQUARE / step;
  for (int y = 0; y < height; y += square)
    for (int x = 0; x < width; x += square) {
      int rows = height - y < square ? height - y : square;
      size_t length = (size_t)(width - x < square ? width - x : square) * step;
      const uint8_t *now = in + y * stride + x * step, *then = before + y * before_stride + x * step;
      int same = 1;
      for (int r = 0; r < rows && same; r++) same = !memcmp(now + r * stride, then + r * before_stride, length);
      for (int r = 0; r < rows && same; r++) memcpy(out + (size_t)(y + r) * width * step + x * step, now + r * stride, length);
    }
}

// Halves `now` from 1 to SOFTEST times. The result is valid until the next call.
static nv12 soften(softener *s, nv12 now, nv12 before, int times) {
  int width = s->width, height = s->height;
  uint8_t *colours = s->out + (size_t)width * height;
  soften_plane(s, now.data[0], now.stride[0], before.data[0], before.stride[0], s->out, width, height, 1, times);
  soften_plane(s, now.data[1], now.stride[1], before.data[1], before.stride[1], colours, half(width), half(height), 2, times);
  return (nv12){{s->out, colours}, {width, 2 * (size_t)half(width)}};
}
