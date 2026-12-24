// Mouse and keyboard events for macOS. The frameworks are loaded when first
// needed, so that nothing has to be linked and this compiles everywhere.
//
// Making an event has no effect; only `desk_input_post` does something.
#include <moonbit.h>
#include <stdint.h>

#ifdef __APPLE__
#include <ApplicationServices/ApplicationServices.h>
#include <dlfcn.h>
#include <time.h>

#define FUNCTIONS(DO)                  \
  DO(AXIsProcessTrusted)               \
  DO(AXIsProcessTrustedWithOptions)    \
  DO(CFDictionaryCreate)               \
  DO(CFRelease)                        \
  DO(CGDisplayBounds)                  \
  DO(CGEventCreate)                    \
  DO(CGEventCreateKeyboardEvent)       \
  DO(CGEventCreateMouseEvent)          \
  DO(CGEventCreateScrollWheelEvent2)   \
  DO(CGEventGetFlags)                  \
  DO(CGEventGetIntegerValueField)      \
  DO(CGEventGetLocation)               \
  DO(CGEventGetType)                   \
  DO(CGEventKeyboardGetUnicodeString)  \
  DO(CGEventKeyboardSetUnicodeString)  \
  DO(CGEventPost)                      \
  DO(CGEventSetFlags)                  \
  DO(CGEventSetIntegerValueField)      \
  DO(CGEventSourceCreate)              \
  DO(CGGetActiveDisplayList)           \
  DO(CGPreflightPostEventAccess)

// `CGEventPost_` is a pointer to `CGEventPost`, and so on.
#define DECLARE(name) static __typeof__(name) *name##_;
FUNCTIONS(DECLARE)

// Events come from the login session, as RustDesk's do, so that whatever blocks
// the Mac's own mouse and keyboard can tell them apart. `blank` has no keys down.
static CGEventSourceRef source, blank;
static void *kit;

static int ready(void) {
  static int state;
  if (state == 0) {
    int found = 1;
    kit = dlopen("/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices", RTLD_LAZY);
#define FIND(name) found &= (name##_ = (__typeof__(name) *)dlsym(RTLD_DEFAULT, #name)) != 0;
    if (kit) { FUNCTIONS(FIND) }
    if (kit && found) {
      source = CGEventSourceCreate_(kCGEventSourceStateCombinedSessionState);
      blank = CGEventSourceCreate_(kCGEventSourceStatePrivate);
    }
    state = source && blank ? 1 : -1;
  }
  return state > 0;
}

MOONBIT_FFI_EXPORT int32_t desk_input_may_control(void) {
  // Accessibility includes the right to post events, but not the reverse.
  return ready() && (CGPreflightPostEventAccess_() || AXIsProcessTrusted_());
}

MOONBIT_FFI_EXPORT int32_t desk_input_ask(void) {
  if (!ready()) return 0;
  const void **option = dlsym(RTLD_DEFAULT, "kAXTrustedCheckOptionPrompt");
  const void **yes = dlsym(RTLD_DEFAULT, "kCFBooleanTrue");
  const CFDictionaryKeyCallBacks *keys = dlsym(RTLD_DEFAULT, "kCFTypeDictionaryKeyCallBacks");
  const CFDictionaryValueCallBacks *values = dlsym(RTLD_DEFAULT, "kCFTypeDictionaryValueCallBacks");
  if (!option || !yes || !keys || !values) return 0;
  CFDictionaryRef options = CFDictionaryCreate_(0, option, yes, 1, keys, values);
  int32_t trusted = AXIsProcessTrustedWithOptions_(options);
  CFRelease_(options);
  return trusted;
}

MOONBIT_FFI_EXPORT void *desk_input_key(int32_t code, int32_t down, int32_t repeat, uint32_t flags) {
  if (!ready()) return 0;
  CGEventRef event = CGEventCreateKeyboardEvent_(source, (CGKeyCode)code, down);
  CGEventRef plain = CGEventCreateKeyboardEvent_(blank, (CGKeyCode)code, down);
  if (event && plain) {
    // Arrows, function keys and the keypad have flags of their own, without which
    // some shortcuts do not work.
    CGEventFlags own = CGEventGetFlags_(plain) &
                       ~(CGEventFlags)(kCGEventFlagMaskAlphaShift | kCGEventFlagMaskShift | kCGEventFlagMaskControl |
                                       kCGEventFlagMaskAlternate | kCGEventFlagMaskCommand | 0xFFFF);
    CGEventSetFlags_(event, own | flags);
    if (repeat) CGEventSetIntegerValueField_(event, kCGKeyboardEventAutorepeat, 1);
  }
  if (plain) CFRelease_(plain);
  return (void *)event;
}

// `text` is UTF-16.
MOONBIT_FFI_EXPORT void *desk_input_text(moonbit_bytes_t text, int32_t down, uint32_t flags) {
  if (!ready()) return 0;
  CGEventRef event = CGEventCreateKeyboardEvent_(source, 0, down);
  if (event) {
    CGEventKeyboardSetUnicodeString_(event, Moonbit_array_length(text) / 2, (const UniChar *)text);
    CGEventSetFlags_(event, flags);
  }
  return (void *)event;
}

static CGEventRef mouse(CGEventType type, int32_t button, int32_t x, int32_t y, int32_t count, int32_t number,
                        uint32_t flags) {
  if (!ready()) return 0;
  CGEventRef event = CGEventCreateMouseEvent_(source, type, CGPointMake(x, y), (CGMouseButton)button);
  if (event) {
    CGEventSetFlags_(event, flags);
    if (type != kCGEventMouseMoved) {
      CGEventSetIntegerValueField_(event, kCGMouseEventClickState, count);
      CGEventSetIntegerValueField_(event, kCGMouseEventNumber, number);
    }
  }
  return event;
}

// Buttons are numbered as macOS does: left, right, middle and the rest.
MOONBIT_FFI_EXPORT void *desk_input_button(int32_t button, int32_t down, int32_t x, int32_t y, int32_t count,
                                           int32_t number, uint32_t flags) {
  CGEventType type = button == 0   ? (down ? kCGEventLeftMouseDown : kCGEventLeftMouseUp)
                     : button == 1 ? (down ? kCGEventRightMouseDown : kCGEventRightMouseUp)
                                   : (down ? kCGEventOtherMouseDown : kCGEventOtherMouseUp);
  return (void *)mouse(type, button, x, y, count, number, flags);
}

// No button is -1.
MOONBIT_FFI_EXPORT void *desk_input_move(int32_t button, int32_t x, int32_t y, int32_t count, int32_t number,
                                         uint32_t flags) {
  CGEventType type = button < 0    ? kCGEventMouseMoved
                     : button == 0 ? kCGEventLeftMouseDragged
                     : button == 1 ? kCGEventRightMouseDragged
                                   : kCGEventOtherMouseDragged;
  return (void *)mouse(type, button < 0 ? 0 : button, x, y, count, number, flags);
}

MOONBIT_FFI_EXPORT void desk_input_move_by(void *event, int32_t dx, int32_t dy) {
  if (!event) return;
  CGEventSetIntegerValueField_(event, kCGMouseEventDeltaX, dx);
  CGEventSetIntegerValueField_(event, kCGMouseEventDeltaY, dy);
}

MOONBIT_FFI_EXPORT void *desk_input_scroll(int32_t x, int32_t y, int32_t exact, uint32_t flags) {
  if (!ready()) return 0;
  CGEventRef event = CGEventCreateScrollWheelEvent2_(
      source, exact ? kCGScrollEventUnitPixel : kCGScrollEventUnitLine, 2, y, x, 0);
  if (event) CGEventSetFlags_(event, flags);
  return (void *)event;
}

// Takes the event.
MOONBIT_FFI_EXPORT void desk_input_post(void *event) {
  if (!event) return;
  CGEventPost_(kCGHIDEventTap, event);
  CFRelease_(event);
}

// For tests: what an event says, and then the UTF-16 it types. Takes the event.
MOONBIT_FFI_EXPORT int64_t *desk_input_read(void *event) {
  static const CGEventField fields[] = {
      kCGKeyboardEventKeycode,         kCGKeyboardEventAutorepeat,      kCGMouseEventButtonNumber,
      kCGMouseEventClickState,         kCGMouseEventNumber,             kCGMouseEventDeltaX,
      kCGMouseEventDeltaY,             kCGScrollWheelEventDeltaAxis2,   kCGScrollWheelEventDeltaAxis1,
      kCGScrollWheelEventPointDeltaAxis2, kCGScrollWheelEventPointDeltaAxis1, kCGScrollWheelEventIsContinuous,
  };
  enum { count = sizeof fields / sizeof *fields };
  if (!event) return moonbit_make_int64_array(0, 0);
  UniChar text[64];
  UniCharCount length = 0;
  CGEventType type = CGEventGetType_(event);
  if (type == kCGEventKeyDown || type == kCGEventKeyUp) CGEventKeyboardGetUnicodeString_(event, 64, &length, text);
  int64_t *out = moonbit_make_int64_array(4 + count + (int32_t)length, 0);
  out[0] = type;
  out[1] = (int64_t)CGEventGetFlags_(event);
  out[2] = (int64_t)CGEventGetLocation_(event).x;
  out[3] = (int64_t)CGEventGetLocation_(event).y;
  for (int i = 0; i < count; i++) out[4 + i] = CGEventGetIntegerValueField_(event, fields[i]);
  for (UniCharCount i = 0; i < length; i++) out[4 + count + i] = text[i];
  CFRelease_(event);
  return out;
}

// The system itself has no public way. This is what the Lock Screen menu uses.
MOONBIT_FFI_EXPORT int32_t desk_input_lock(void) {
  void *login = dlopen("/System/Library/PrivateFrameworks/login.framework/login", RTLD_LAZY);
  int (*lock)(void) = login ? (int (*)(void))dlsym(login, "SACLockScreenImmediate") : 0;
  if (!lock) return 0;
  lock();
  return 1;
}

// Left, top, width and height of each display.
MOONBIT_FFI_EXPORT int32_t *desk_input_displays(void) {
  CGDirectDisplayID ids[32];
  uint32_t count = 0;
  if (!ready() || CGGetActiveDisplayList_(32, ids, &count) != kCGErrorSuccess) count = 0;
  int32_t *out = moonbit_make_int32_array((int32_t)count * 4, 0);
  for (uint32_t i = 0; i < count; i++) {
    CGRect area = CGDisplayBounds_(ids[i]);
    out[i * 4] = (int32_t)area.origin.x;
    out[i * 4 + 1] = (int32_t)area.origin.y;
    out[i * 4 + 2] = (int32_t)area.size.width;
    out[i * 4 + 3] = (int32_t)area.size.height;
  }
  return out;
}

// The left half is x and the right half y.
MOONBIT_FFI_EXPORT int64_t desk_input_pointer(void) {
  CGPoint at = {0, 0};
  CGEventRef event = ready() ? CGEventCreate_(0) : 0;
  if (event) {
    at = CGEventGetLocation_(event);
    CFRelease_(event);
  }
  return (int64_t)((uint64_t)(uint32_t)(int32_t)at.x << 32 | (uint32_t)(int32_t)at.y);
}

// The key that types this character alone, or -1. An event made for a key says
// what it types. RustDesk asks HIToolbox, which stops the program when that is
// not done on the main thread.
MOONBIT_FFI_EXPORT int32_t desk_input_key_of(int32_t wanted) {
  if (!ready()) return -1;
  // The main block, then two keys of Japanese keyboards; not the keypad.
  for (int32_t code = 0; code <= 0x5E; code = code == 0x32 ? 0x5D : code + 1) {
    CGEventRef event = CGEventCreateKeyboardEvent_(blank, (CGKeyCode)code, 1);
    if (!event) continue;
    UniChar typed[4];
    UniCharCount length = 0;
    CGEventKeyboardGetUnicodeString_(event, 4, &length, typed);
    CFRelease_(event);
    if (length == 1 && typed[0] == wanted) return code;
  }
  return -1;
}

MOONBIT_FFI_EXPORT int64_t desk_input_now(void) { return (int64_t)(clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1000000); }

#else

MOONBIT_FFI_EXPORT int32_t desk_input_may_control(void) { return 0; }
MOONBIT_FFI_EXPORT int32_t desk_input_ask(void) { return 0; }
MOONBIT_FFI_EXPORT void *desk_input_key(int32_t code, int32_t down, int32_t repeat, uint32_t flags) { return 0; }
MOONBIT_FFI_EXPORT void *desk_input_text(moonbit_bytes_t text, int32_t down, uint32_t flags) { return 0; }
MOONBIT_FFI_EXPORT void *desk_input_button(int32_t button, int32_t down, int32_t x, int32_t y, int32_t count,
                                           int32_t number, uint32_t flags) {
  return 0;
}
MOONBIT_FFI_EXPORT void *desk_input_move(int32_t button, int32_t x, int32_t y, int32_t count, int32_t number,
                                         uint32_t flags) {
  return 0;
}
MOONBIT_FFI_EXPORT void desk_input_move_by(void *event, int32_t dx, int32_t dy) {}
MOONBIT_FFI_EXPORT void *desk_input_scroll(int32_t x, int32_t y, int32_t exact, uint32_t flags) { return 0; }
MOONBIT_FFI_EXPORT void desk_input_post(void *event) {}
MOONBIT_FFI_EXPORT int64_t *desk_input_read(void *event) { return moonbit_make_int64_array(0, 0); }
MOONBIT_FFI_EXPORT int32_t desk_input_lock(void) { return 0; }
MOONBIT_FFI_EXPORT int32_t *desk_input_displays(void) { return moonbit_make_int32_array(0, 0); }
MOONBIT_FFI_EXPORT int64_t desk_input_pointer(void) { return 0; }
MOONBIT_FFI_EXPORT int32_t desk_input_key_of(int32_t wanted) { return -1; }
MOONBIT_FFI_EXPORT int64_t desk_input_now(void) { return 0; }

#endif
