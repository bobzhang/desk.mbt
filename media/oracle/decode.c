// For the tests of desk/media: libvpx's decoder, and what this process uses.
#include <fcntl.h>
#include <mach/mach.h>
#include <math.h>
#include <moonbit.h>
#include <string.h>
#include <unistd.h>
#include <vpx/vp8dx.h>
#include <vpx/vpx_decoder.h>

#include "../picture.h"

typedef struct {
  vpx_codec_ctx_t vpx;
  vpx_image_t *image;
  picture expected;
} decoder;

static void finalize(void *of) {
  decoder *d = of;
  vpx_codec_destroy(&d->vpx);
  picture_free(&d->expected);
}

MOONBIT_FFI_EXPORT decoder *desk_media_decoder(void) {
  decoder *d = moonbit_make_external_object(finalize, sizeof(decoder));
  memset(d, 0, sizeof *d);
  vpx_codec_dec_init(&d->vpx, vpx_codec_vp9_dx(), NULL, 0);
  return d;
}

// Whether it gave exactly one picture.
MOONBIT_FFI_EXPORT int32_t desk_media_decode(decoder *d, moonbit_bytes_t data) {
  d->image = NULL;
  if (vpx_codec_decode(&d->vpx, data, Moonbit_array_length(data), NULL, 0)) return 0;
  vpx_codec_iter_t at = NULL;
  d->image = vpx_codec_get_frame(&d->vpx, &at);
  return d->image && d->image->fmt == VPX_IMG_FMT_I420 && !vpx_codec_get_frame(&d->vpx, &at);
}

MOONBIT_FFI_EXPORT int32_t desk_media_width(decoder *d) { return d->image ? d->image->d_w : 0; }
MOONBIT_FFI_EXPORT int32_t desk_media_height(decoder *d) { return d->image ? d->image->d_h : 0; }
MOONBIT_FFI_EXPORT int32_t desk_media_colours(decoder *d) { return d->image ? d->image->cs : -1; }

static double likeness(const uint8_t *a, int a_stride, const uint8_t *b, int b_stride, int w, int h) {
  double sum = 0;
  for (int y = 0; y < h; y++)
    for (int x = 0; x < w; x++) {
      double off = a[(size_t)y * a_stride + x] - b[(size_t)y * b_stride + x];
      sum += off * off;
    }
  return sum == 0 ? 100 : 10 * log10(255.0 * 255.0 * w * h / sum);
}

// PSNR of Y, U and V against the pattern's picture with this number, in dB.
MOONBIT_FFI_EXPORT void desk_media_compare(decoder *d, int32_t number, double *out) {
  out[0] = out[1] = out[2] = 0;
  vpx_image_t *i = d->image;
  if (!i) return;
  int w = i->d_w, h = i->d_h, cw = (w + 1) / 2, ch = (h + 1) / 2;
  if (d->expected.width != w || d->expected.height != h) {
    picture_free(&d->expected);
    if (picture_make(&d->expected, w, h)) return;
  }
  uint8_t *y = malloc((size_t)w * h + 2 * (size_t)cw * ch);
  if (!y) return;
  uint8_t *u = y + (size_t)w * h, *v = u + (size_t)cw * ch;
  picture_draw(&d->expected, number, y, w, u, v, cw, 1);
  out[0] = likeness(i->planes[0], i->stride[0], y, w, w, h);
  out[1] = likeness(i->planes[1], i->stride[1], u, cw, cw, ch);
  out[2] = likeness(i->planes[2], i->stride[2], v, cw, cw, ch);
  free(y);
}

// The mean Y, U and V of a part of the picture that lies within it.
MOONBIT_FFI_EXPORT void desk_media_mean(decoder *d, int32_t x, int32_t y, int32_t w, int32_t h, double *out) {
  out[0] = out[1] = out[2] = -1;
  vpx_image_t *image = d->image;
  if (!image || x < 0 || y < 0 || w < 2 || h < 2 || w > (int)image->d_w - x || h > (int)image->d_h - y) return;
  for (int plane = 0; plane < 3; plane++) {
    int half = plane > 0, columns = w >> half, rows = h >> half;
    double sum = 0;
    for (int row = 0; row < rows; row++) {
      const uint8_t *line = image->planes[plane] + (size_t)((y >> half) + row) * image->stride[plane] + (x >> half);
      for (int column = 0; column < columns; column++) sum += line[column];
    }
    out[plane] = sum / columns / rows;
  }
}

MOONBIT_FFI_EXPORT int32_t desk_media_threads(void) {
  thread_act_array_t threads;
  mach_msg_type_number_t count = 0;
  if (task_threads(mach_task_self(), &threads, &count)) return -1;
  for (mach_msg_type_number_t i = 0; i < count; i++) mach_port_deallocate(mach_task_self(), threads[i]);
  vm_deallocate(mach_task_self(), (vm_address_t)threads, count * sizeof *threads);
  return count;
}

// Those that we started, which have names. The system's come and go.
MOONBIT_FFI_EXPORT int32_t desk_media_own_threads(void) {
  thread_act_array_t threads;
  mach_msg_type_number_t count = 0;
  if (task_threads(mach_task_self(), &threads, &count)) return -1;
  int32_t ours = 0;
  for (mach_msg_type_number_t i = 0; i < count; i++) {
    thread_extended_info_data_t info;
    mach_msg_type_number_t n = THREAD_EXTENDED_INFO_COUNT;
    ours += !thread_info(threads[i], THREAD_EXTENDED_INFO, (thread_info_t)&info, &n) &&
            !strncmp(info.pth_name, "desk.", 5);
    mach_port_deallocate(mach_task_self(), threads[i]);
  }
  vm_deallocate(mach_task_self(), (vm_address_t)threads, count * sizeof *threads);
  return ours;
}

MOONBIT_FFI_EXPORT int32_t desk_media_files(void) {
  int count = 0;
  for (int fd = 0; fd < 1024; fd++) count += fcntl(fd, F_GETFD) != -1;
  return count;
}

// In bytes, as Activity Monitor counts.
MOONBIT_FFI_EXPORT int64_t desk_media_memory(void) {
  task_vm_info_data_t info;
  mach_msg_type_number_t n = TASK_VM_INFO_COUNT;
  task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&info, &n);
  return info.phys_footprint;
}
