// The Trash of macOS. Foundation is loaded when first needed and called through
// the Objective-C runtime, so that nothing has to be linked and this compiles
// everywhere. On other systems there is no Trash yet.
//
// Paths end with a zero byte.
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
    void *kit = dlopen("/System/Library/Frameworks/Foundation.framework/Foundation", RTLD_LAZY);
    get_class = (id(*)(const char *))dlsym(RTLD_DEFAULT, "objc_getClass");
    selector = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "sel_registerName");
    pool_push = (void *(*)(void))dlsym(RTLD_DEFAULT, "objc_autoreleasePoolPush");
    pool_pop = (void (*)(void *))dlsym(RTLD_DEFAULT, "objc_autoreleasePoolPop");
    send_message = dlsym(RTLD_DEFAULT, "objc_msgSend");
    state = kit && get_class && selector && pool_push && pool_pop && send_message &&
                    get_class("NSFileManager")
                ? 1
                : -1;
  }
  return state > 0;
}

// `objc_msgSend` must be called with the method's own signature: the type of its
// result, then those of its arguments.
#define CALL(result, ...) ((result(*)(id, void *, ##__VA_ARGS__))send_message)

static id manager(void) { return CALL(id)(get_class("NSFileManager"), selector("defaultManager")); }

static id url_of(moonbit_bytes_t path) {
  return CALL(id, const char *, signed char, id)(
      get_class("NSURL"), selector("fileURLWithFileSystemRepresentation:isDirectory:relativeToURL:"),
      (const char *)path, 0, 0);
}

static moonbit_bytes_t bytes_of(const char *text) {
  int32_t length = text ? (int32_t)strlen(text) : 0;
  moonbit_bytes_t out = moonbit_make_bytes(length, 0);
  if (length) memcpy(out, text, length);
  return out;
}

MOONBIT_FFI_EXPORT int32_t desk_trash_ready(void) { return ready(); }

// Whether the disk that a path is on has one, or lets it be made: an external disk
// gets its Trash when it is first needed.
MOONBIT_FFI_EXPORT int32_t desk_trash_takes(moonbit_bytes_t path) {
  void *pool = pool_push();
  // 102 is NSTrashDirectory and 1 NSUserDomainMask.
  id trash = CALL(id, unsigned long, unsigned long, id, signed char, id *)(
      manager(), selector("URLForDirectory:inDomain:appropriateForURL:create:error:"), 102, 1, url_of(path), 1, 0);
  pool_pop(pool);
  return trash != 0;
}

// Says why not, or nothing if it is done.
MOONBIT_FFI_EXPORT moonbit_bytes_t desk_trash_put(moonbit_bytes_t path) {
  void *pool = pool_push();
  id error = 0;
  signed char done = CALL(signed char, id, id *, id *)(
      manager(), selector("trashItemAtURL:resultingItemURL:error:"), url_of(path), 0, &error);
  moonbit_bytes_t out;
  if (done) {
    out = bytes_of(0);
  } else {
    id text = error ? CALL(id)(error, selector("localizedDescription")) : 0;
    const char *reason = text ? CALL(const char *)(text, selector("UTF8String")) : 0;
    out = bytes_of(reason && *reason ? reason : "the Trash does not take it");
  }
  pool_pop(pool);
  return out;
}

#else

MOONBIT_FFI_EXPORT int32_t desk_trash_ready(void) { return 0; }

MOONBIT_FFI_EXPORT int32_t desk_trash_takes(moonbit_bytes_t path) { return 0; }

MOONBIT_FFI_EXPORT moonbit_bytes_t desk_trash_put(moonbit_bytes_t path) { return moonbit_make_bytes(0, 0); }

#endif
