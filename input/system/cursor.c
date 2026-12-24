// The cursor macOS shows, through the Objective-C runtime; see
// clipboard/system/pasteboard.c for why nothing is linked.
#include <moonbit.h>
#include <math.h>
#include <stdint.h>

#ifdef __APPLE__
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>

typedef void *id;

static id (*get_class)(const char *);
static void *(*selector)(const char *);
static void *(*pool_push)(void);
static void (*pool_pop)(void *);
static void *send_message;
static int (*cursor_seed)(void);
static __typeof__(CGColorSpaceCreateWithName) *new_color_space;
static __typeof__(CGBitmapContextCreate) *new_context;
static __typeof__(CGContextSetInterpolationQuality) *set_quality;
static __typeof__(CGContextDrawImage) *draw_image;
static __typeof__(CGContextRelease) *free_context;
static CGColorSpaceRef colors;

#define FIND(to, name) (to = (__typeof__(to))dlsym(RTLD_DEFAULT, name))

static int ready(void) {
  static int state;
  if (state == 0) {
    void *kit = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_LAZY);
    const CFStringRef *name = dlsym(RTLD_DEFAULT, "kCGColorSpaceSRGB");
    int found = kit && name && FIND(get_class, "objc_getClass") && FIND(selector, "sel_registerName") &&
                FIND(pool_push, "objc_autoreleasePoolPush") && FIND(pool_pop, "objc_autoreleasePoolPop") &&
                FIND(send_message, "objc_msgSend") && FIND(new_color_space, "CGColorSpaceCreateWithName") &&
                FIND(new_context, "CGBitmapContextCreate") && FIND(draw_image, "CGContextDrawImage") &&
                FIND(set_quality, "CGContextSetInterpolationQuality") && FIND(free_context, "CGContextRelease");
    // Private, and only saves work, so do without it if it is gone.
    FIND(cursor_seed, "CGSCurrentCursorSeed");
    if (found) colors = new_color_space(*name);
    state = colors ? 1 : -1;
  }
  return state > 0;
}

#define CALL(result, ...) ((result(*)(id, void *, ##__VA_ARGS__))send_message)

MOONBIT_FFI_EXPORT double desk_cursor_double_click(void) {
  return ready() ? CALL(double)(get_class("NSEvent"), selector("doubleClickInterval")) : 0;
}

// Changes with every change of the cursor. -1 when that is not known.
MOONBIT_FFI_EXPORT int64_t desk_cursor_seed(void) {
  return ready() && cursor_seed ? (int64_t)(uint32_t)cursor_seed() : -1;
}

// Empty when there is none. Otherwise width, height and hotspot as 32-bit
// numbers, then RGBA multiplied by alpha, from the top.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_cursor_picture(double scale, int32_t limit) {
  if (!ready()) return moonbit_make_bytes(0, 0);
  void *pool = pool_push();
  moonbit_bytes_t out = 0;
  id cursor = CALL(id)(get_class("NSCursor"), selector("currentSystemCursor"));
  id image = cursor ? CALL(id)(cursor, selector("image")) : 0;
  CGSize size = image ? CALL(CGSize)(image, selector("size")) : CGSizeMake(0, 0);
  if (size.width >= 1 && size.height >= 1) {
    scale = fmin(scale, limit / fmax(size.width, size.height));
    int32_t width = (int32_t)fmax(1, fmin(limit, round(size.width * scale)));
    int32_t height = (int32_t)fmax(1, fmin(limit, round(size.height * scale)));
    CGPoint hot = CALL(CGPoint)(cursor, selector("hotSpot"));
    // The same picture in several sizes: the smallest that is large enough, or
    // else the largest.
    id pictures = CALL(id)(image, selector("representations"));
    unsigned long count = CALL(unsigned long)(pictures, selector("count"));
    id best = 0;
    long best_width = 0;
    for (unsigned long i = 0; i < count; i++) {
      id each = CALL(id, unsigned long)(pictures, selector("objectAtIndex:"), i);
      long wide = CALL(long)(each, selector("pixelsWide"));
      if (!best || (best_width < width ? wide > best_width : wide >= width && wide < best_width)) {
        best = each;
        best_width = wide;
      }
    }
    CGRect area = CGRectMake(0, 0, width, height);
    CGImageRef picture = best ? CALL(CGImageRef, CGRect *, id, id)(
                                    best, selector("CGImageForProposedRect:context:hints:"), &area, 0, 0)
                              : 0;
    if (picture) {
      out = moonbit_make_bytes(16 + width * height * 4, 0);
      int32_t *header = (int32_t *)out;
      header[0] = width;
      header[1] = height;
      header[2] = (int32_t)fmax(0, fmin(width - 1, hot.x * scale));
      header[3] = (int32_t)fmax(0, fmin(height - 1, hot.y * scale));
      CGContextRef context = new_context(out + 16, width, height, 8, (size_t)width * 4, colors,
                                         (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
      if (context) {
        set_quality(context, kCGInterpolationHigh);
        draw_image(context, CGRectMake(0, 0, width, height), picture);
        free_context(context);
      }
    }
  }
  pool_pop(pool);
  return out ? out : moonbit_make_bytes(0, 0);
}

#else

MOONBIT_FFI_EXPORT double desk_cursor_double_click(void) { return 0; }
MOONBIT_FFI_EXPORT int64_t desk_cursor_seed(void) { return -1; }
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_cursor_picture(double scale, int32_t limit) {
  return moonbit_make_bytes(0, 0);
}

#endif
