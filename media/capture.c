// One capture, compiled as Objective-C with ARC (see moon.pkg):
//
//   source (ScreenCaptureKit's queue, or a thread drawing a pattern)
//     -> room for one picture, where the newest wins
//     -> encoder thread, VP9
//     -> room for one encoded frame, and a byte on a pipe
//     -> MoonBit, which takes it out
//
// The encoder waits until its last frame was taken, so a slow reader loses
// pictures before they are encoded and the stream stays decodable.
//
// The `media` lives inside a MoonBit object. It is freed only after
// `media_close`, which joins both threads and cuts off the screen, so none of
// them can use it afterwards. MoonBit objects are touched only by the functions
// MoonBit calls.
#include "capture.h"

#include <fcntl.h>
#include <moonbit.h>
#include <pthread.h>
#include <stdio.h>
#include <time.h>
#include <unistd.h>
#include <vpx/vp8cx.h>
#include <vpx/vpx_encoder.h>

#include "picture.h"
#include "soften.h"

#define MS 1000000ull
#define NEVER UINT64_MAX

struct media {
  int width, height, closed;
  uint32_t display;
  void *screen;  // or NULL for a pattern
  int pattern_frames;
  int pipe;
  uint64_t start;
  pthread_t encoder, generator;
  int has_encoder, has_generator;

  pthread_mutex_t lock;
  pthread_cond_t changed;  // for the encoder
  pthread_cond_t pace;     // for the generator
  // All below are guarded by `lock`.
  int stopping, source_ready, encoder_ready;
  int failure;
  char failure_text[256];
  int fps, bitrate, q_min, repeats, new_quality, want_key;
  CVPixelBufferRef slot;
  uint64_t slot_at;
  int64_t slot_number, offered;
  struct {
    uint8_t *data;  // NULL when there is none
    size_t length;
    int64_t pts, key, repeated, number, captured, took;
  } packet;
};

static uint64_t now_ns(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }

static void wait_until(pthread_cond_t *cond, pthread_mutex_t *lock, uint64_t at) {
  if (at == NEVER) {
    pthread_cond_wait(cond, lock);
    return;
  }
  uint64_t now = now_ns();
  if (at <= now) return;
  struct timespec left = {(at - now) / 1000000000, (at - now) % 1000000000};
  pthread_cond_timedwait_relative_np(cond, lock, &left);
}

// With `lock` held. A full pipe is no loss: it wakes the reader just as well.
static void wake_reader(media *m) { (void)!write(m->pipe, "", 1); }

void media_ready(media *m) {
  pthread_mutex_lock(&m->lock);
  m->source_ready = 1;
  wake_reader(m);
  pthread_mutex_unlock(&m->lock);
}

void media_fail(media *m, int kind, const char *text) {
  pthread_mutex_lock(&m->lock);
  if (!m->failure) {
    m->failure = kind;
    snprintf(m->failure_text, sizeof m->failure_text, "%s", text);
    pthread_cond_broadcast(&m->changed);
    pthread_cond_broadcast(&m->pace);
    wake_reader(m);
  }
  pthread_mutex_unlock(&m->lock);
}

void media_offer(media *m, CVPixelBufferRef frame) {
  CVPixelBufferRetain(frame);
  pthread_mutex_lock(&m->lock);
  CVPixelBufferRef old = m->slot;
  m->slot = frame;
  m->slot_at = now_ns();
  m->slot_number = m->offered++;
  pthread_cond_signal(&m->changed);
  pthread_mutex_unlock(&m->lock);
  if (old) CVPixelBufferRelease(old);
}

// RustDesk picks a power of two up to half the cores, less when the machine is
// busy. It starts a new encoder often; ours lives as long as the capture, so a
// busy moment at the start must not slow it down for good.
static int thread_count(void) {
  long half = sysconf(_SC_NPROCESSORS_ONLN) / 2;
  int count = 1;
  while (count * 2 <= half && count < 64) count *= 2;
  return count;
}

typedef struct {
  vpx_codec_ctx_t vpx;
  vpx_codec_enc_cfg_t config;
  softener softener;
  // How often pictures are halved, and how many in a row were too large for
  // that, or small enough for less.
  int softness, large, small;
} encoder;

typedef struct {
  uint8_t *data;  // NULL if the encoder left the picture out
  size_t length;
  int key;
} encoded;

static void close_encoder(encoder *e) {
  vpx_codec_destroy(&e->vpx);
  softener_free(&e->softener);
}

// RustDesk's settings, from libs/scrap/src/common/vpxcodec.rs, but for these:
// - No frames are held back, where RustDesk flushes the encoder after each.
// - The colours are declared, because browsers otherwise guess by picture size.
// - It knows that this is a screen, and so finds text again that scrolled far.
// - Pictures may be as coarse as VP9 allows, which is the default. RustDesk's
//   limit makes the encoder leave out most pictures when everything moves.
static vpx_codec_err_t open_encoder(encoder *e, int width, int height, int bitrate, int q_min) {
  memset(e, 0, sizeof *e);
  vpx_codec_enc_cfg_t *c = &e->config;
  vpx_codec_err_t bad = vpx_codec_enc_config_default(vpx_codec_vp9_cx(), c, 0);
  if (bad) return bad;
  c->g_w = width;
  c->g_h = height;
  c->g_timebase.num = 1;
  c->g_timebase.den = 1000;
  c->g_threads = thread_count();
  c->g_error_resilient = VPX_ERROR_RESILIENT_DEFAULT;
  c->g_lag_in_frames = 0;
  c->rc_undershoot_pct = 95;
  c->rc_dropframe_thresh = 25;
  c->rc_end_usage = VPX_CBR;
  c->kf_mode = VPX_KF_DISABLED;
  c->rc_target_bitrate = bitrate;
  c->rc_min_quantizer = q_min;
  if (softener_make(&e->softener, width, height)) return VPX_CODEC_MEM_ERROR;
  if ((bad = vpx_codec_enc_init(&e->vpx, vpx_codec_vp9_cx(), c, 0))) {
    softener_free(&e->softener);
    return bad;
  }
  vpx_codec_control(&e->vpx, VP8E_SET_CPUUSED, 7);
  vpx_codec_control(&e->vpx, VP9E_SET_ROW_MT, 1);
  vpx_codec_control(&e->vpx, VP9E_SET_TILE_COLUMNS, 4);
  vpx_codec_control(&e->vpx, VP9E_SET_COLOR_SPACE, VPX_CS_BT_601);
  vpx_codec_control(&e->vpx, VP9E_SET_TUNE_CONTENT, VP9E_CONTENT_SCREEN);
  return VPX_CODEC_OK;
}

// Decides how soft the next picture is, from how the encoder did with this one.
// When everything moves, even the coarsest quantizer can take several times the
// bitrate. Soft pictures then keep it, where the encoder would leave most out.
static void adapt_softness(encoder *e, size_t length) {
  int quantizer = 0;  // from 0 to 63
  vpx_codec_control(&e->vpx, VP8E_GET_LAST_QUANTIZER_64, &quantizer);
  // A little over the bitrate is no reason yet: scrolling text that still can be
  // read would get blurred. It must do for 15 of them a second.
  int large = !length || (quantizer >= 60 && length * 8 * 15 > (size_t)e->config.rc_target_bitrate * 1000);
  int small = length && quantizer <= 50;
  e->large = large ? e->large + 1 : 0;
  e->small = small ? e->small + 1 : 0;
  // One large picture is not yet motion: another window may have come up.
  if (e->large >= 2 && e->softness < SOFTEST) e->softness++;
  else if (e->small >= 5 && e->softness > 0) e->softness--;
  else return;
  e->large = e->small = 0;
}

static nv12 planes_of(CVPixelBufferRef frame) {
  return (nv12){{CVPixelBufferGetBaseAddressOfPlane(frame, 0), CVPixelBufferGetBaseAddressOfPlane(frame, 1)},
                {CVPixelBufferGetBytesPerRowOfPlane(frame, 0), CVPixelBufferGetBytesPerRowOfPlane(frame, 1)}};
}

// `before` is the picture before this one, or NULL if the screen is still, which
// makes the picture sharp again. The caller frees what `out` gets.
static vpx_codec_err_t encode(encoder *e, CVPixelBufferRef frame, CVPixelBufferRef before, int64_t pts, int key, encoded *out) {
  memset(out, 0, sizeof *out);
  if (!before) e->softness = e->large = e->small = 0;
  if (CVPixelBufferLockBaseAddress(frame, kCVPixelBufferLock_ReadOnly)) return VPX_CODEC_INVALID_PARAM;
  nv12 planes = planes_of(frame);
  if (e->softness) {
    if (CVPixelBufferLockBaseAddress(before, kCVPixelBufferLock_ReadOnly)) {
      CVPixelBufferUnlockBaseAddress(frame, kCVPixelBufferLock_ReadOnly);
      return VPX_CODEC_INVALID_PARAM;
    }
    planes = soften(&e->softener, planes, planes_of(before), e->softness);
    CVPixelBufferUnlockBaseAddress(before, kCVPixelBufferLock_ReadOnly);
  }
  vpx_image_t image;
  memset(&image, 0, sizeof image);
  image.fmt = VPX_IMG_FMT_NV12;
  image.cs = VPX_CS_BT_601;
  image.w = image.d_w = e->config.g_w;
  image.h = image.d_h = e->config.g_h;
  image.x_chroma_shift = image.y_chroma_shift = 1;
  image.bit_depth = 8;
  image.bps = 12;
  image.planes[0] = (uint8_t *)planes.data[0];
  image.planes[1] = (uint8_t *)planes.data[1];
  image.planes[2] = image.planes[1] + 1;
  image.stride[0] = (int)planes.stride[0];
  image.stride[1] = image.stride[2] = (int)planes.stride[1];
  vpx_codec_err_t bad = vpx_codec_encode(&e->vpx, &image, pts, 1, key ? VPX_EFLAG_FORCE_KF : 0, VPX_DL_REALTIME);
  CVPixelBufferUnlockBaseAddress(frame, kCVPixelBufferLock_ReadOnly);
  if (bad) return bad;
  vpx_codec_iter_t at = NULL;
  const vpx_codec_cx_pkt_t *p;
  // At most one, as no frames are held back.
  while ((p = vpx_codec_get_cx_data(&e->vpx, &at))) {
    if (p->kind != VPX_CODEC_CX_FRAME_PKT || out->data) continue;
    out->length = p->data.frame.sz;
    out->key = (p->data.frame.flags & VPX_FRAME_IS_KEY) != 0;
    out->data = malloc(out->length);
    if (out->data) memcpy(out->data, p->data.frame.buf, out->length);
  }
  if (before) adapt_softness(e, out->length);
  return VPX_CODEC_OK;
}

static void fail_encoder(media *m, vpx_codec_ctx_t *vpx, vpx_codec_err_t bad) {
  const char *detail = vpx ? vpx_codec_error_detail(vpx) : NULL;
  char text[256];
  snprintf(text, sizeof text, "VP9 encoder: %s%s%s", vpx_codec_err_to_string(bad), detail ? ", " : "", detail ? detail : "");
  media_fail(m, FAILED, text);
}

static void *encoder_main(void *of) {
  media *m = of;
  pthread_setname_np("desk.encoder");
  pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
  encoder e;
  vpx_codec_err_t bad = open_encoder(&e, m->width, m->height, m->bitrate, m->q_min);
  if (bad) {
    fail_encoder(m, NULL, bad);
    return NULL;
  }

  // The picture encoded last. The screen sends nothing while it is still, so it
  // is kept for a key frame, and to send it again: each time a little sharper.
  CVPixelBufferRef last = NULL;
  uint64_t captured = 0, sent = 0, checked = now_ns();
  int64_t number = 0, last_pts = -1;
  // RustDesk's rule (video_service/static_refresh.rs) with a higher limit: that
  // many such frames, and 100 attempts that the encoder leaves out for lack of
  // bitrate.
  int repeated = 0, limit = 0, silent = 0;

  pthread_mutex_lock(&m->lock);
  m->encoder_ready = 1;
  wake_reader(m);
  while (!m->stopping && !m->failure) {
    uint64_t now = now_ns();
    if (m->screen && now - checked >= 1000 * MS) {
      // The stream of an unplugged display may just fall silent.
      checked = now;
      pthread_mutex_unlock(&m->lock);
      if (!CGDisplayIsOnline(m->display)) media_fail(m, NO_DISPLAY, "");
      pthread_mutex_lock(&m->lock);
      continue;
    }
    int fresh = m->slot != NULL;
    uint64_t next = m->screen ? checked + 1000 * MS : NEVER;
    int turn = 0;
    if (!m->packet.data) {
      turn = fresh || (last && m->want_key);
      if (limit < m->repeats) limit = m->repeats;
      if (!turn && last && repeated < limit && silent < 100) {
        // Two frames' time, or a slow source would find its turn taken.
        uint64_t pause = 2000 * MS / m->fps;
        uint64_t due = sent + (pause > 100 * MS ? pause : 100 * MS);
        turn = now >= due;
        if (due < next) next = due;
      }
    }
    if (!turn) {
      wait_until(&m->changed, &m->lock, next);
      continue;
    }

    int key = m->want_key;
    m->want_key = 0;
    CVPixelBufferRef old = NULL;
    if (fresh) {
      old = last;
      last = m->slot;
      m->slot = NULL;
      captured = m->slot_at;
      number = m->slot_number;
    } else {
      captured = now;
    }
    if (fresh || key) repeated = limit = silent = 0;
    int new_quality = m->new_quality;
    m->new_quality = 0;
    e.config.rc_target_bitrate = m->bitrate;
    e.config.rc_min_quantizer = m->q_min;
    pthread_mutex_unlock(&m->lock);

    int64_t pts = (int64_t)((captured - m->start) / MS);
    if (pts <= last_pts) pts = last_pts + 1;
    last_pts = pts;
    encoded out;
    if (new_quality) bad = vpx_codec_enc_config_set(&e.vpx, &e.config);
    if (!bad) bad = encode(&e, last, old, pts, key, &out);
    if (old) CVPixelBufferRelease(old);
    if (bad) {
      fail_encoder(m, &e.vpx, bad);
      pthread_mutex_lock(&m->lock);
      break;
    }
    sent = now_ns();

    pthread_mutex_lock(&m->lock);
    if (out.data) {
      if (!fresh && !key) repeated++;
      m->packet.data = out.data;
      m->packet.length = out.length;
      m->packet.pts = pts;
      m->packet.key = out.key;
      m->packet.repeated = !fresh;
      m->packet.number = number;
      m->packet.captured = captured;
      m->packet.took = sent - now;
      wake_reader(m);
    } else {
      silent++;
    }
  }
  pthread_mutex_unlock(&m->lock);
  if (last) CVPixelBufferRelease(last);
  close_encoder(&e);
  return NULL;
}

typedef struct {
  picture picture;
  CVPixelBufferPoolRef pool;
} pattern;

static void close_pattern(pattern *p) {
  CVPixelBufferPoolRelease(p->pool);
  picture_free(&p->picture);
}

static int open_pattern(pattern *p, int width, int height) {
  memset(p, 0, sizeof *p);
  NSDictionary *format = @{
    (id)kCVPixelBufferPixelFormatTypeKey : @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange),
    (id)kCVPixelBufferWidthKey : @(width),
    (id)kCVPixelBufferHeightKey : @(height),
  };
  if (!picture_make(&p->picture, width, height) &&
      !CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)format, &p->pool))
    return 0;
  close_pattern(p);
  return -1;
}

// Picture `n`, or NULL. The caller releases it.
static CVPixelBufferRef draw_pattern(pattern *p, int n) {
  CVPixelBufferRef frame = NULL;
  if (CVPixelBufferPoolCreatePixelBuffer(NULL, p->pool, &frame)) return NULL;
  CVPixelBufferLockBaseAddress(frame, 0);
  uint8_t *uv = CVPixelBufferGetBaseAddressOfPlane(frame, 1);
  picture_draw(&p->picture, n, CVPixelBufferGetBaseAddressOfPlane(frame, 0), CVPixelBufferGetBytesPerRowOfPlane(frame, 0), uv,
               uv + 1, CVPixelBufferGetBytesPerRowOfPlane(frame, 1), 2);
  CVPixelBufferUnlockBaseAddress(frame, 0);
  return frame;
}

static void *generator_main(void *of) {
  media *m = of;
  pthread_setname_np("desk.pattern");
  pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
  pattern p;
  if (open_pattern(&p, m->width, m->height)) {
    media_fail(m, FAILED, "no memory for the pattern");
    return NULL;
  }
  media_ready(m);
  uint64_t next = now_ns();
  pthread_mutex_lock(&m->lock);
  for (int n = 0; !m->stopping && !m->failure;) {
    uint64_t now = now_ns();
    // Like the screen, it sends nothing when nothing moves any more.
    if (m->pattern_frames >= 0 && n >= m->pattern_frames) next = NEVER;
    if (now < next) {
      wait_until(&m->pace, &m->lock, next);
      continue;
    }
    uint64_t period = 1000 * MS / m->fps;
    next = next + period > now ? next + period : now + period;
    pthread_mutex_unlock(&m->lock);
    CVPixelBufferRef frame = draw_pattern(&p, n);
    if (frame) {
      media_offer(m, frame);
      CVPixelBufferRelease(frame);
      n++;
    } else {
      media_fail(m, FAILED, "no memory for a frame of the pattern");
    }
    pthread_mutex_lock(&m->lock);
  }
  pthread_mutex_unlock(&m->lock);
  close_pattern(&p);
  return NULL;
}

// Waits for a frame that is being encoded.
static void media_close(media *m) {
  if (m->closed) return;
  m->closed = 1;
  if (m->screen) screen_close(m->screen);
  pthread_mutex_lock(&m->lock);
  m->stopping = 1;
  pthread_cond_broadcast(&m->changed);
  pthread_cond_broadcast(&m->pace);
  pthread_mutex_unlock(&m->lock);
  if (m->has_generator) pthread_join(m->generator, NULL);
  if (m->has_encoder) pthread_join(m->encoder, NULL);
  if (m->slot) CVPixelBufferRelease(m->slot);
  m->slot = NULL;
  free(m->packet.data);
  m->packet.data = NULL;
  // The end of the pipe tells a waiting reader.
  if (m->pipe >= 0) close(m->pipe);
  pthread_cond_destroy(&m->changed);
  pthread_cond_destroy(&m->pace);
  pthread_mutex_destroy(&m->lock);
}

static void media_finalize(void *m) { media_close(m); }

// `fd` receives the end of the pipe to read, or -1.
MOONBIT_FFI_EXPORT media *desk_media_open(int32_t pattern, uint32_t display, int32_t frames, int32_t width, int32_t height,
                                          int32_t fps, int32_t bitrate, int32_t q_min, int32_t repeats, int32_t *fd) {
  media *m = moonbit_make_external_object(media_finalize, sizeof(media));
  memset(m, 0, sizeof(media));
  m->width = width;
  m->height = height;
  m->display = display;
  m->pattern_frames = frames;
  m->fps = fps;
  m->bitrate = bitrate;
  m->q_min = q_min;
  m->repeats = repeats;
  m->start = now_ns();
  m->pipe = -1;
  pthread_mutex_init(&m->lock, NULL);
  pthread_cond_init(&m->changed, NULL);
  pthread_cond_init(&m->pace, NULL);
  int ends[2];
  *fd = -1;
  if (pipe(ends)) return m;
  for (int i = 0; i < 2; i++) {
    fcntl(ends[i], F_SETFL, O_NONBLOCK);
    // A child process holding on to it would keep the reader waiting.
    fcntl(ends[i], F_SETFD, FD_CLOEXEC);
  }
  *fd = ends[0];
  m->pipe = ends[1];
  // Before the encoder starts, which reads it.
  if (!pattern) m->screen = screen_open(m, display, width, height, fps);
  m->has_encoder = !pthread_create(&m->encoder, NULL, encoder_main, m);
  if (pattern) m->has_generator = !pthread_create(&m->generator, NULL, generator_main, m);
  if (!m->has_encoder || (pattern && !m->has_generator)) media_fail(m, FAILED, "cannot start a thread");
  return m;
}

MOONBIT_FFI_EXPORT void desk_media_close(media *m) { media_close(m); }

MOONBIT_FFI_EXPORT int32_t desk_media_running(media *m) {
  if (m->closed) return 0;
  pthread_mutex_lock(&m->lock);
  int running = m->source_ready && m->encoder_ready;
  pthread_mutex_unlock(&m->lock);
  return running;
}

// The kind of failure and then its text, or nothing.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_media_failure(media *m) {
  if (m->closed) return moonbit_make_bytes(0, 0);
  pthread_mutex_lock(&m->lock);
  int32_t length = m->failure ? 1 + (int32_t)strlen(m->failure_text) : 0;
  moonbit_bytes_t out = moonbit_make_bytes(length, 0);
  if (length) {
    out[0] = m->failure;
    memcpy(out + 1, m->failure_text, length - 1);
  }
  pthread_mutex_unlock(&m->lock);
  return out;
}

// The encoded frame, or nothing. `about` receives the time stamp, whether it is
// a key frame, whether its picture was sent before, the number of its picture,
// and in nanoseconds when that was captured and how long encoding took.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_media_take(media *m, int64_t *about) {
  if (m->closed) return moonbit_make_bytes(0, 0);
  pthread_mutex_lock(&m->lock);
  uint8_t *data = m->packet.data;
  int32_t length = data ? (int32_t)m->packet.length : 0;
  int64_t all[] = {m->packet.pts,    m->packet.key,      m->packet.repeated,
                   m->packet.number, m->packet.captured, m->packet.took};
  m->packet.data = NULL;
  if (data) pthread_cond_signal(&m->changed);
  pthread_mutex_unlock(&m->lock);
  moonbit_bytes_t out = moonbit_make_bytes(length, 0);
  if (data) {
    memcpy(out, data, length);
    memcpy(about, all, sizeof all);
    free(data);
  }
  return out;
}

MOONBIT_FFI_EXPORT void desk_media_want_key(media *m) {
  if (m->closed) return;
  pthread_mutex_lock(&m->lock);
  m->want_key = 1;
  pthread_cond_signal(&m->changed);
  pthread_mutex_unlock(&m->lock);
}

MOONBIT_FFI_EXPORT void desk_media_set_quality(media *m, int32_t bitrate, int32_t q_min, int32_t repeats) {
  if (m->closed) return;
  pthread_mutex_lock(&m->lock);
  m->bitrate = bitrate;
  m->q_min = q_min;
  m->repeats = repeats;
  m->new_quality = 1;
  pthread_mutex_unlock(&m->lock);
}

MOONBIT_FFI_EXPORT void desk_media_set_fps(media *m, int32_t fps) {
  if (m->closed) return;
  pthread_mutex_lock(&m->lock);
  int changed = m->fps != fps;
  m->fps = fps;
  pthread_cond_signal(&m->changed);
  pthread_cond_signal(&m->pace);
  pthread_mutex_unlock(&m->lock);
  if (changed && m->screen) screen_set_fps(m->screen, fps);
}

// Only the tests call these.
MOONBIT_FFI_EXPORT void desk_media_break(media *m, int32_t kind) { media_fail(m, kind, "for a test"); }
MOONBIT_FFI_EXPORT int64_t desk_media_now(void) { return (int64_t)now_ns(); }

// The encoder alone, given numbers of the pattern's pictures one by one with
// times of the test's choosing, so that a slow machine changes nothing.
typedef struct {
  encoder encoder;
  pattern pattern;
  CVPixelBufferRef last;
} trial;

static void trial_finalize(void *of) {
  trial *t = of;
  if (t->last) CVPixelBufferRelease(t->last);
  close_pattern(&t->pattern);
  close_encoder(&t->encoder);
}

MOONBIT_FFI_EXPORT trial *desk_media_trial(int32_t width, int32_t height, int32_t bitrate, int32_t q_min) {
  trial *t = moonbit_make_external_object(trial_finalize, sizeof(trial));
  memset(t, 0, sizeof *t);
  if (open_encoder(&t->encoder, width, height, bitrate, q_min) || open_pattern(&t->pattern, width, height)) abort();
  return t;
}

// The frame, or nothing if the encoder left it out. A `number` below 0 is the
// last picture again.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_media_trial_encode(trial *t, int32_t number, int64_t pts) {
  CVPixelBufferRef before = NULL;
  if (number >= 0) {
    before = t->last;
    t->last = draw_pattern(&t->pattern, number);
  }
  encoded out;
  if (!t->last || encode(&t->encoder, t->last, before, pts, 0, &out)) abort();
  if (before) CVPixelBufferRelease(before);
  moonbit_bytes_t data = moonbit_make_bytes((int32_t)out.length, 0);
  if (out.data) memcpy(data, out.data, out.length);
  free(out.data);
  return data;
}
