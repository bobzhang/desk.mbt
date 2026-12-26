// The macOS pasteboard. AppKit is loaded when first needed and called through
// the Objective-C runtime, so that nothing has to be linked and this compiles
// everywhere. On other systems there is no clipboard yet.
//
// An empty name means the user's own clipboard.
#include <moonbit.h>
#include <stdint.h>
#include <string.h>

#ifdef __APPLE__
#include <dlfcn.h>

typedef void *id;

static id (*get_class)(const char *);
static void *(*selector)(const char *);
static void *(*pool_push)(void);
static void (*pool_pop)(void *);
static void *send_message;

static int ready(void) {
  static int state;
  if (state == 0) {
    void *kit = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_LAZY);
    get_class = (id(*)(const char *))dlsym(RTLD_DEFAULT, "objc_getClass");
    selector = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "sel_registerName");
    pool_push = (void *(*)(void))dlsym(RTLD_DEFAULT, "objc_autoreleasePoolPush");
    pool_pop = (void (*)(void *))dlsym(RTLD_DEFAULT, "objc_autoreleasePoolPop");
    send_message = dlsym(RTLD_DEFAULT, "objc_msgSend");
    state = kit && get_class && selector && pool_push && pool_pop && send_message &&
                    get_class("NSPasteboard")
                ? 1
                : -1;
  }
  return state > 0;
}

// `objc_msgSend` must be called with the method's own signature: the type of its
// result, then those of its arguments.
#define CALL(result, ...) ((result(*)(id, void *, ##__VA_ARGS__))send_message)

// CGRect.
struct frame {
  double x, y, width, height;
};

static id string(const void *text, int32_t length) {
  id made = CALL(id)(get_class("NSString"), selector("alloc"));
  made = CALL(id, const void *, unsigned long, unsigned long)(
      made, selector("initWithBytes:length:encoding:"), text, (unsigned long)length, 4);
  return CALL(id)(made, selector("autorelease"));
}

static id string_of(moonbit_bytes_t text) { return string(text, Moonbit_array_length(text)); }

static id board(moonbit_bytes_t name) {
  id kind = get_class("NSPasteboard");
  if (Moonbit_array_length(name) == 0) return CALL(id)(kind, selector("generalPasteboard"));
  return CALL(id, id)(kind, selector("pasteboardWithName:"), string_of(name));
}

static unsigned long length_of(id data) {
  return data ? CALL(unsigned long)(data, selector("length")) : 0;
}

// Nothing for no data and for more than `limit` bytes.
static moonbit_bytes_t bytes_of(id data, int32_t limit) {
  unsigned long length = length_of(data);
  if (length > (unsigned long)limit) length = 0;
  moonbit_bytes_t out = moonbit_make_bytes((int32_t)length, 0);
  if (length) memcpy(out, CALL(const void *)(data, selector("bytes")), length);
  return out;
}

static id content(moonbit_bytes_t name, moonbit_bytes_t type) {
  return CALL(id, id)(board(name), selector("dataForType:"), string_of(type));
}

MOONBIT_FFI_EXPORT int32_t desk_pasteboard_ready(void) { return ready(); }

MOONBIT_FFI_EXPORT int64_t desk_pasteboard_count(moonbit_bytes_t name) {
  void *pool = pool_push();
  int64_t count = CALL(long)(board(name), selector("changeCount"));
  pool_pop(pool);
  return count;
}

// One type on each line, of all items together.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_types(moonbit_bytes_t name) {
  void *pool = pool_push();
  id from = board(name);
  id all = CALL(id)(get_class("NSMutableArray"), selector("array"));
  id types = CALL(id)(from, selector("types"));
  if (types) CALL(void, id)(all, selector("addObjectsFromArray:"), types);
  id items = CALL(id)(from, selector("pasteboardItems"));
  unsigned long count = items ? CALL(unsigned long)(items, selector("count")) : 0;
  for (unsigned long i = 0; i < count; i++) {
    id item = CALL(id, unsigned long)(items, selector("objectAtIndex:"), i);
    CALL(void, id)(all, selector("addObjectsFromArray:"), CALL(id)(item, selector("types")));
  }
  id lines = CALL(id, id)(all, selector("componentsJoinedByString:"), string("\n", 1));
  moonbit_bytes_t out = bytes_of(CALL(id, unsigned long)(lines, selector("dataUsingEncoding:"), 4), INT32_MAX);
  pool_pop(pool);
  return out;
}

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_get(moonbit_bytes_t name, moonbit_bytes_t type, int32_t limit) {
  void *pool = pool_push();
  moonbit_bytes_t out = bytes_of(content(name, type), limit);
  pool_pop(pool);
  return out;
}

// Many programs offer images only as TIFF, which the system can turn into PNG.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_tiff_as_png(moonbit_bytes_t name, int32_t limit) {
  void *pool = pool_push();
  id data = CALL(id, id)(board(name), selector("dataForType:"), string("public.tiff", 11));
  id png = 0;
  // Not compressed, it is larger than the PNG.
  if (data && length_of(data) / 4 <= (unsigned long)limit) {
    id image = CALL(id, id)(get_class("NSBitmapImageRep"), selector("imageRepWithData:"), data);
    // 4 is NSBitmapImageFileTypePNG.
    if (image) {
      png = CALL(id, unsigned long, id)(image, selector("representationUsingType:properties:"), 4,
                                        CALL(id)(get_class("NSDictionary"), selector("dictionary")));
    }
  }
  moonbit_bytes_t out = bytes_of(png, limit);
  pool_pop(pool);
  return out;
}

// Width and height, four bytes each, and then the pixels as red, green, blue and
// alpha, not multiplied. Nothing if they take more than `limit` bytes. CoreGraphics
// comes with AppKit.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_pixels(moonbit_bytes_t png, int32_t limit) {
  void *(*make_space)(const void *) = (void *(*)(const void *))dlsym(RTLD_DEFAULT, "CGColorSpaceCreateWithName");
  void *(*make_canvas)(void *, size_t, size_t, size_t, size_t, void *, uint32_t) =
      (void *(*)(void *, size_t, size_t, size_t, size_t, void *, uint32_t))dlsym(RTLD_DEFAULT, "CGBitmapContextCreate");
  void (*draw)(void *, struct frame, void *) =
      (void (*)(void *, struct frame, void *))dlsym(RTLD_DEFAULT, "CGContextDrawImage");
  void (*free_space)(void *) = (void (*)(void *))dlsym(RTLD_DEFAULT, "CGColorSpaceRelease");
  void (*free_canvas)(void *) = (void (*)(void *))dlsym(RTLD_DEFAULT, "CGContextRelease");
  const void **srgb = (const void **)dlsym(RTLD_DEFAULT, "kCGColorSpaceSRGB");
  moonbit_bytes_t out = 0;
  if (!make_space || !make_canvas || !draw || !free_space || !free_canvas || !srgb) return moonbit_make_bytes(0, 0);

  void *pool = pool_push();
  id data = CALL(id, const void *, unsigned long)(get_class("NSData"), selector("dataWithBytes:length:"), png,
                                                  (unsigned long)Moonbit_array_length(png));
  id image = CALL(id, id)(get_class("NSBitmapImageRep"), selector("imageRepWithData:"), data);
  long width = image ? CALL(long)(image, selector("pixelsWide")) : 0;
  long height = image ? CALL(long)(image, selector("pixelsHigh")) : 0;
  if (width > 0 && height > 0 && width <= INT16_MAX && height <= INT16_MAX &&
      (int64_t)width * height * 4 <= (int64_t)limit) {
    int32_t size = (int32_t)(width * height * 4);
    out = moonbit_make_bytes(size + 8, 0);
    uint8_t *pixels = (uint8_t *)out + 8;
    void *space = make_space(*srgb);
    // 1 is kCGImageAlphaPremultipliedLast: it cannot draw to anything else.
    void *canvas = make_canvas(pixels, (size_t)width, (size_t)height, 8, (size_t)width * 4, space, 1);
    void *drawn = CALL(void *)(image, selector("CGImage"));
    int done = canvas && drawn;
    if (done) draw(canvas, (struct frame){0, 0, (double)width, (double)height}, drawn);
    if (canvas) free_canvas(canvas);
    if (space) free_space(space);
    for (int32_t i = 0; done && i < size; i += 4) {
      uint32_t alpha = pixels[i + 3];
      if (alpha == 0 || alpha == 255) continue;
      for (int c = 0; c < 3; c++) {
        uint32_t plain = (pixels[i + c] * 255u + alpha / 2) / alpha;
        pixels[i + c] = plain > 255 ? 255 : (uint8_t)plain;
      }
    }
    for (int i = 0; i < 4; i++) {
      out[i] = (uint8_t)(width >> (8 * i));
      out[i + 4] = (uint8_t)(height >> (8 * i));
    }
    if (!done) {
      moonbit_decref(out);
      out = 0;
    }
  }
  pool_pop(pool);
  return out ? out : moonbit_make_bytes(0, 0);
}

// `desk_pasteboard_put` takes the item back.
MOONBIT_FFI_EXPORT void *desk_pasteboard_item(void) {
  return CALL(id)(CALL(id)(get_class("NSPasteboardItem"), selector("alloc")), selector("init"));
}

MOONBIT_FFI_EXPORT void desk_pasteboard_add(void *item, moonbit_bytes_t type, moonbit_bytes_t bytes) {
  void *pool = pool_push();
  id data = CALL(id, const void *, unsigned long)(get_class("NSData"), selector("dataWithBytes:length:"), bytes,
                                                  (unsigned long)Moonbit_array_length(bytes));
  CALL(signed char, id, id)(item, selector("setData:forType:"), data, string_of(type));
  pool_pop(pool);
}

// The count that follows this change, even if the next one is already there.
MOONBIT_FFI_EXPORT int64_t desk_pasteboard_put(moonbit_bytes_t name, void *item) {
  void *pool = pool_push();
  id to = board(name);
  int64_t count = CALL(long)(to, selector("clearContents"));
  id items = CALL(id, id)(get_class("NSArray"), selector("arrayWithObject:"), item);
  CALL(signed char, id)(to, selector("writeObjects:"), items);
  CALL(void)(item, selector("release"));
  pool_pop(pool);
  return count;
}

MOONBIT_FFI_EXPORT void desk_pasteboard_remove(moonbit_bytes_t name) {
  void *pool = pool_push();
  if (Moonbit_array_length(name) > 0) CALL(void)(board(name), selector("releaseGlobally"));
  pool_pop(pool);
}

#else

// Only the first may be called when it says no.
MOONBIT_FFI_EXPORT int32_t desk_pasteboard_ready(void) { return 0; }
MOONBIT_FFI_EXPORT int64_t desk_pasteboard_count(moonbit_bytes_t name) { return 0; }
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_types(moonbit_bytes_t name) { return moonbit_make_bytes(0, 0); }
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_get(moonbit_bytes_t name, moonbit_bytes_t type, int32_t limit) {
  return moonbit_make_bytes(0, 0);
}
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_tiff_as_png(moonbit_bytes_t name, int32_t limit) {
  return moonbit_make_bytes(0, 0);
}
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_pasteboard_pixels(moonbit_bytes_t png, int32_t limit) {
  return moonbit_make_bytes(0, 0);
}
MOONBIT_FFI_EXPORT void *desk_pasteboard_item(void) { return 0; }
MOONBIT_FFI_EXPORT void desk_pasteboard_add(void *item, moonbit_bytes_t type, moonbit_bytes_t bytes) {}
MOONBIT_FFI_EXPORT int64_t desk_pasteboard_put(moonbit_bytes_t name, void *item) { return 0; }
MOONBIT_FFI_EXPORT void desk_pasteboard_remove(moonbit_bytes_t name) {}

#endif
