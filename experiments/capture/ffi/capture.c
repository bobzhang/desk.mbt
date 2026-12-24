// Compiled as Objective-C with ARC (see moon.pkg).
//
//   source (ScreenCaptureKit queue, or a generator thread)
//     -> one-slot mailbox, newest frame wins
//     -> encoder thread, VP9
//     -> bounded ring + one byte on a pipe
//     -> MoonBit, which copies out one encoded frame at a time
//
// No MoonBit object is touched outside desk_pop, desk_start and desk_stats.
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreText/CoreText.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#include <fcntl.h>
#include <mach/mach.h>
#include <moonbit.h>
#include <pthread.h>
#include <time.h>
#include <unistd.h>
#include <vpx/vp8cx.h>
#include <vpx/vpx_encoder.h>

#define RING 8

typedef struct { uint8_t *data; size_t len; uint64_t captured_ns; int64_t pts_us; int key; } packet;

static struct {
  pthread_mutex_t lock;
  pthread_cond_t ready;
  CVPixelBufferRef slot;
  uint64_t slot_ns;
  packet ring[RING];
  unsigned head, tail;
  int pipe_w, stop, width, height, fps;
  pthread_t encoder, generator;
  int generating, error;
  uint64_t start_ns;
  // Counters: produced, replaced before encoding, dropped because the ring was full, encoded, encode time.
  uint64_t produced, replaced, dropped, encoded, encode_ns, encode_max_ns;
} S = {.lock = PTHREAD_MUTEX_INITIALIZER, .ready = PTHREAD_COND_INITIALIZER};

static uint64_t now_ns(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }

static void offer(CVPixelBufferRef frame, uint64_t ns) {
  CVPixelBufferRetain(frame);
  pthread_mutex_lock(&S.lock);
  CVPixelBufferRef old = S.slot;
  S.slot = frame;
  S.slot_ns = ns;
  S.produced++;
  if (old) S.replaced++;
  pthread_cond_signal(&S.ready);
  pthread_mutex_unlock(&S.lock);
  if (old) CVPixelBufferRelease(old);
}

static int open_encoder(vpx_codec_ctx_t *ctx) {
  vpx_codec_enc_cfg_t c;
  if (vpx_codec_enc_config_default(vpx_codec_vp9_cx(), &c, 0)) return -1;
  // RustDesk's settings (libs/scrap/src/common/vpxcodec.rs) at quality ratio 1.0.
  c.g_w = S.width;
  c.g_h = S.height;
  c.g_timebase.num = 1;
  c.g_timebase.den = 1000000;
  c.rc_undershoot_pct = 95;
  c.rc_dropframe_thresh = 25;
  c.g_threads = 4;
  c.g_error_resilient = VPX_ERROR_RESILIENT_DEFAULT;
  c.rc_end_usage = VPX_CBR;
  c.kf_mode = VPX_KF_DISABLED;
  c.rc_min_quantizer = 18;
  c.rc_max_quantizer = 47;
  // RustDesk's base rate for 1080p; DESK_KBPS raises it for stress runs.
  const char *kbps = getenv("DESK_KBPS");
  c.rc_target_bitrate = kbps ? (unsigned)atoi(kbps) : 2073;
  c.g_pass = VPX_RC_ONE_PASS;
  c.g_lag_in_frames = 0;
  if (vpx_codec_enc_init(ctx, vpx_codec_vp9_cx(), &c, 0)) return -1;
  vpx_codec_control(ctx, VP8E_SET_CPUUSED, 7);
  vpx_codec_control(ctx, VP9E_SET_ROW_MT, 1);
  vpx_codec_control(ctx, VP9E_SET_TILE_COLUMNS, 4);
  return 0;
}

static void *encoder_main(void *unused) {
  pthread_setname_np("desk.encoder");
  pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
  vpx_codec_ctx_t ctx;
  if (open_encoder(&ctx)) { S.error = 1; close(S.pipe_w); return NULL; }
  int64_t last_pts = -1;
  for (;;) {
    pthread_mutex_lock(&S.lock);
    while (!S.slot && !S.stop) pthread_cond_wait(&S.ready, &S.lock);
    if (S.stop) { pthread_mutex_unlock(&S.lock); break; }
    CVPixelBufferRef frame = S.slot;
    uint64_t captured = S.slot_ns;
    S.slot = NULL;
    int full = S.head - S.tail >= RING;
    if (full) S.dropped++;
    pthread_mutex_unlock(&S.lock);
    // Dropping before the encoder keeps the stream decodable without a keyframe.
    if (full) { CVPixelBufferRelease(frame); continue; }

    uint64_t t0 = now_ns();
    CVPixelBufferLockBaseAddress(frame, kCVPixelBufferLock_ReadOnly);
    vpx_image_t img;
    memset(&img, 0, sizeof img);
    img.fmt = VPX_IMG_FMT_NV12;
    img.w = img.d_w = S.width;
    img.h = img.d_h = S.height;
    img.x_chroma_shift = img.y_chroma_shift = 1;
    img.bit_depth = 8;
    img.bps = 12;
    img.planes[0] = CVPixelBufferGetBaseAddressOfPlane(frame, 0);
    img.planes[1] = CVPixelBufferGetBaseAddressOfPlane(frame, 1);
    img.planes[2] = img.planes[1] + 1;
    img.stride[0] = (int)CVPixelBufferGetBytesPerRowOfPlane(frame, 0);
    img.stride[1] = img.stride[2] = (int)CVPixelBufferGetBytesPerRowOfPlane(frame, 1);
    int64_t pts = (int64_t)(captured - S.start_ns) / 1000;
    if (pts <= last_pts) pts = last_pts + 1;
    last_pts = pts;
    int bad = vpx_codec_encode(&ctx, &img, pts, 1000000 / S.fps, 0, VPX_DL_REALTIME);
    CVPixelBufferUnlockBaseAddress(frame, kCVPixelBufferLock_ReadOnly);
    CVPixelBufferRelease(frame);
    if (bad) { S.error = 2; continue; }
    uint64_t took = now_ns() - t0;
    vpx_codec_iter_t it = NULL;
    const vpx_codec_cx_pkt_t *p;
    while ((p = vpx_codec_get_cx_data(&ctx, &it))) {
      if (p->kind != VPX_CODEC_CX_FRAME_PKT) continue;
      packet out = {malloc(p->data.frame.sz), p->data.frame.sz, captured, pts,
                    (p->data.frame.flags & VPX_FRAME_IS_KEY) != 0};
      memcpy(out.data, p->data.frame.buf, out.len);
      pthread_mutex_lock(&S.lock);
      S.ring[S.head++ % RING] = out;
      S.encoded++;
      S.encode_ns += took;
      if (took > S.encode_max_ns) S.encode_max_ns = took;
      pthread_mutex_unlock(&S.lock);
      write(S.pipe_w, "", 1);
    }
  }
  vpx_codec_destroy(&ctx);
  close(S.pipe_w);  // end of file tells MoonBit the stream is over
  return NULL;
}

// Fills a tall page with rows of rendered text, dark on light, like a code editor.
static void draw_text(uint8_t *luma, int w, int page) {
  static const char *words[] = {"let", "frame", "=", "match", "stream.next()", "{", "Some(bytes)", "=>",
                                "decode(bytes)", "None", "break", "}", "if", "len", ">", "0", "return", "//", "relay", "id"};
  CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray();
  CGContextRef c = CGBitmapContextCreate(luma, w, page, 8, w, gray, kCGImageAlphaNone);
  CTFontRef font = CTFontCreateWithName(CFSTR("Menlo"), 14, NULL);
  uint32_t seed = 7;
  for (int y = 20; y < page; y += 20) {
    NSMutableString *s = [NSMutableString string];
    seed = seed * 1103515245 + 12345;
    for (unsigned i = 0; i < (seed >> 20) % 5; i++) [s appendString:@"    "];
    for (unsigned n = (seed >> 16) % 14; n > 0; n--) {
      seed = seed * 1103515245 + 12345;
      [s appendFormat:@"%s ", words[(seed >> 16) % 20]];
    }
    NSDictionary *a = @{(id)kCTFontAttributeName : (__bridge id)font};
    CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)[[NSAttributedString alloc] initWithString:s attributes:a]);
    CGContextSetTextPosition(c, 40, y);
    CTLineDraw(line, c);
    CFRelease(line);
  }
  CFRelease(font);
  CGContextRelease(c);
  CGColorSpaceRelease(gray);
}

// Noise that hardly compresses: the worst case for the encoder.
static void draw_noise(uint8_t *luma, int w, int page) {
  uint32_t seed = 1;
  for (int line = 0; line + 20 <= page; line += 20)
    for (int x = 20; x + 10 < w - 20; x += 10) {
      seed = seed * 1103515245 + 12345;
      if ((seed >> 16) % 7 == 0) continue;
      for (int y = 3; y < 15; y++)
        for (int k = 0; k < 7; k++)
          if ((seed >> ((y * 3 + k) % 24)) & 1) luma[(line + y) * (size_t)w + x + k] = 30;
    }
}

// Scrolls the page for two seconds, holds it for one, with a block moving throughout.
static void *generator_main(void *unused) {
  pthread_setname_np("desk.generator");
  pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
  int w = S.width, h = S.height, page = h * 4;
  uint8_t *luma = malloc((size_t)w * page);
  memset(luma, 235, (size_t)w * page);
  if (S.generating == 2) draw_noise(luma, w, page); else draw_text(luma, w, page);
  int top = 0;
  NSDictionary *attrs = @{(id)kCVPixelBufferIOSurfacePropertiesKey : @{}};
  CVPixelBufferPoolRef pool = NULL;
  NSDictionary *pixels = @{
    (id)kCVPixelBufferPixelFormatTypeKey : @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange),
    (id)kCVPixelBufferWidthKey : @(w), (id)kCVPixelBufferHeightKey : @(h),
    (id)kCVPixelBufferIOSurfacePropertiesKey : attrs[(id)kCVPixelBufferIOSurfacePropertiesKey]};
  CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)pixels, &pool);
  uint64_t period = 1000000000ull / S.fps, next = now_ns();
  for (int n = 0; !S.stop; n++) {
    CVPixelBufferRef f = NULL;
    if (CVPixelBufferPoolCreatePixelBuffer(NULL, pool, &f) == 0) {
      CVPixelBufferLockBaseAddress(f, 0);
      uint8_t *y = CVPixelBufferGetBaseAddressOfPlane(f, 0), *uv = CVPixelBufferGetBaseAddressOfPlane(f, 1);
      size_t ys = CVPixelBufferGetBytesPerRowOfPlane(f, 0), us = CVPixelBufferGetBytesPerRowOfPlane(f, 1);
      if (n % (3 * S.fps) < 2 * S.fps) top = (top + 4) % (page - h);
      for (int r = 0; r < h; r++) memcpy(y + r * ys, luma + (size_t)(top + r) * w, w);
      int bx = (n * 7) % (w - 200), by = (n * 3) % (h - 200);
      for (int r = 0; r < 200; r++) memset(y + (by + r) * ys + bx, 120, 200);
      for (int r = 0; r < h / 2; r++) memset(uv + r * us, 128, w);
      CVPixelBufferUnlockBaseAddress(f, 0);
      offer(f, now_ns());
      CVPixelBufferRelease(f);
    }
    next += period;
    uint64_t t = now_ns();
    if (next > t) usleep((useconds_t)((next - t) / 1000));
  }
  CVPixelBufferPoolRelease(pool);
  free(luma);
  return NULL;
}

@interface DeskOutput : NSObject <SCStreamOutput, SCStreamDelegate>
@end
@implementation DeskOutput
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
  CVPixelBufferRef f = CMSampleBufferGetImageBuffer(b);
  // Unchanged screens arrive as buffers without an image.
  if (t == SCStreamOutputTypeScreen && f) offer(f, now_ns());
}
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { S.error = 3; }
@end

static SCStream *stream;
static DeskOutput *output;

static int start_screen(void) {
  if (!CGPreflightScreenCaptureAccess()) return 10;
  dispatch_semaphore_t done = dispatch_semaphore_create(0);
  __block int result = 11;
  [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *c, NSError *e) {
    if (e || !c.displays.count) { dispatch_semaphore_signal(done); return; }
    SCContentFilter *filter = [[SCContentFilter alloc] initWithDisplay:c.displays[0] excludingWindows:@[]];
    SCStreamConfiguration *cfg = [SCStreamConfiguration new];
    cfg.width = S.width;
    cfg.height = S.height;
    cfg.pixelFormat = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    cfg.minimumFrameInterval = CMTimeMake(1, S.fps);
    cfg.queueDepth = 5;
    cfg.showsCursor = NO;
    output = [DeskOutput new];
    stream = [[SCStream alloc] initWithFilter:filter configuration:cfg delegate:output];
    NSError *err = nil;
    [stream addStreamOutput:output type:SCStreamOutputTypeScreen
        sampleHandlerQueue:dispatch_queue_create("desk.capture", DISPATCH_QUEUE_SERIAL) error:&err];
    [stream startCaptureWithCompletionHandler:^(NSError *e2) {
      result = e2 || err ? 12 : 0;
      dispatch_semaphore_signal(done);
    }];
  }];
  dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC));
  return result;
}

MOONBIT_FFI_EXPORT int32_t desk_start(int32_t source, int32_t w, int32_t h, int32_t fps, int32_t *fd) {
  int p[2];
  if (pipe(p)) return 1;
  fcntl(p[0], F_SETFL, O_NONBLOCK);
  fcntl(p[1], F_SETFL, O_NONBLOCK);
  *fd = p[0];
  S.pipe_w = p[1];
  S.width = w;
  S.height = h;
  S.fps = fps;
  S.start_ns = now_ns();
  if (source == 0) {
    int r = start_screen();
    if (r) return r;
  } else {
    S.generating = source;
    pthread_create(&S.generator, NULL, generator_main, NULL);
  }
  return pthread_create(&S.encoder, NULL, encoder_main, NULL);
}

MOONBIT_FFI_EXPORT void desk_stop(void) {
  if (stream) [stream stopCaptureWithCompletionHandler:^(NSError *e) {}];
  pthread_mutex_lock(&S.lock);
  S.stop = 1;
  pthread_cond_signal(&S.ready);
  pthread_mutex_unlock(&S.lock);
}

// 24-byte header (captured ns, pts us, key flag) then the VP9 frame; empty when there is none.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pop(void) {
  pthread_mutex_lock(&S.lock);
  if (S.head == S.tail) { pthread_mutex_unlock(&S.lock); return moonbit_make_bytes(0, 0); }
  packet p = S.ring[S.tail++ % RING];
  pthread_mutex_unlock(&S.lock);
  moonbit_bytes_t out = moonbit_make_bytes_raw((int32_t)p.len + 24);
  int64_t key = p.key;
  memcpy(out, &p.captured_ns, 8);
  memcpy(out + 8, &p.pts_us, 8);
  memcpy(out + 16, &key, 8);
  memcpy(out + 24, p.data, p.len);
  free(p.data);
  return out;
}

MOONBIT_FFI_EXPORT int64_t desk_now(void) { return (int64_t)now_ns(); }

MOONBIT_FFI_EXPORT int64_t desk_stat(int32_t i) {
  if (i == 7) {
    task_vm_info_data_t info;
    mach_msg_type_number_t n = TASK_VM_INFO_COUNT;
    task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&info, &n);
    return (int64_t)info.phys_footprint;
  }
  pthread_mutex_lock(&S.lock);
  uint64_t v[] = {S.produced, S.replaced, S.dropped, S.encoded, S.encode_ns, S.encode_max_ns, S.error};
  pthread_mutex_unlock(&S.lock);
  return (int64_t)v[i];
}
