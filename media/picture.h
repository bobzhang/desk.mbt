// The generated picture: colour bars behind scrolling rows of letter-like marks,
// and a block that moves across them. The test's decoder draws it again to
// compare, so it depends only on the size and the number of the frame.
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// The marks repeat after this many rows.
#define PICTURE_PERIOD 1024

typedef struct {
  int width, height;
  uint8_t *luma;  // `height + PICTURE_PERIOD` rows
} picture;

static uint32_t picture_mix(uint32_t x) {
  x = (x ^ (x >> 16)) * 0x45d9f3bu;
  x = (x ^ (x >> 16)) * 0x45d9f3bu;
  return x ^ (x >> 16);
}

static int picture_make(picture *p, int width, int height) {
  p->width = width;
  p->height = height;
  int rows = height + PICTURE_PERIOD;
  p->luma = malloc((size_t)width * rows);
  if (!p->luma) return -1;
  memset(p->luma, 235, (size_t)width * rows);
  for (int y = 0; y < rows; y++) {
    int line = y % PICTURE_PERIOD / 16, in_line = y % 16;
    if (in_line < 3 || in_line > 12) continue;
    for (int column = 0; column * 8 + 7 <= width; column++) {
      // Lines of different length, next to each other.
      if (column % 130 >= 10 + picture_mix(line * 31 + column / 130) % 120) continue;
      uint32_t letter = picture_mix(line * 977 + column);
      if (letter % 6 == 0) continue;
      // Strokes two rows high, from one of 40 shapes.
      uint32_t strokes = picture_mix(1000 + letter % 40 * 8 + (in_line - 3) / 2);
      for (int x = 1; x < 7; x++)
        if (strokes >> x & 1) p->luma[(size_t)y * width + column * 8 + x] = 40;
    }
  }
  return 0;
}

static void picture_free(picture *p) {
  free(p->luma);
  p->luma = NULL;
}

// `step` is the distance between two values of the same colour plane: 1, or 2
// when both planes share their rows.
static void picture_draw(const picture *p, int number, uint8_t *y, size_t y_stride, uint8_t *u, uint8_t *v,
                         size_t uv_stride, int step) {
  static const uint8_t bars[8][2] = {{128, 128}, {60, 150}, {180, 100}, {100, 200}, {200, 140}, {90, 90}, {150, 180}, {128, 60}};
  int w = p->width, h = p->height, cw = (w + 1) / 2, ch = (h + 1) / 2;
  const uint8_t *top = p->luma + (size_t)(number * 4 % PICTURE_PERIOD) * w;
  for (int r = 0; r < h; r++) memcpy(y + r * y_stride, top + (size_t)r * w, w);
  for (int x = 0; x < cw; x++) {
    u[x * step] = bars[x * 8 / cw][0];
    v[x * step] = bars[x * 8 / cw][1];
  }
  for (int r = 1; r < ch; r++) {
    memcpy(u + r * uv_stride, u, (size_t)(cw - 1) * step + 1);
    memcpy(v + r * uv_stride, v, (size_t)(cw - 1) * step + 1);
  }
  // Even positions, so that the block covers whole colour values.
  int bw = w < 200 ? w : 200, bh = h < 200 ? h : 200;
  int bx = number * 7 % (w - bw + 1) & ~1, by = number * 3 % (h - bh + 1) & ~1;
  for (int r = by; r < by + bh; r++) memset(y + r * y_stride + bx, 120, bw);
  for (int r = by / 2; r < (by + bh + 1) / 2; r++)
    for (int x = bx / 2; x < (bx + bw + 1) / 2; x++) {
      u[r * uv_stride + x * step] = 90;
      v[r * uv_stride + x * step] = 210;
    }
}
