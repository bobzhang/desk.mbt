// The real screen: which displays there are, the permission, and
// ScreenCaptureKit. Compiled as Objective-C with ARC (see moon.pkg).
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CoreMedia.h>
#import <Foundation/Foundation.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#include <moonbit.h>

#include "capture.h"

#define MAX_DISPLAYS 16

MOONBIT_FFI_EXPORT int32_t desk_media_may_record(void) { return CGPreflightScreenCaptureAccess(); }

MOONBIT_FFI_EXPORT int32_t desk_media_ask_to_record(void) { return CGRequestScreenCaptureAccess(); }

// For each display its id, whether it is the main one, origin and size in points,
// and scale. Returns how many there are.
MOONBIT_FFI_EXPORT int32_t desk_media_displays(double *out) {
  uint32_t ids[MAX_DISPLAYS], count = 0;
  if (CGGetActiveDisplayList(MAX_DISPLAYS, ids, &count)) return 0;
  for (uint32_t i = 0; i < count; i++) {
    CGRect bounds = CGDisplayBounds(ids[i]);
    // RustDesk asks NSScreen, which goes out of date in a program without
    // AppKit's event loop. The mode gives the same number.
    CGDisplayModeRef mode = CGDisplayCopyDisplayMode(ids[i]);
    double scale = 1;
    if (mode && CGDisplayModeGetWidth(mode) > 0)
      scale = (double)CGDisplayModeGetPixelWidth(mode) / (double)CGDisplayModeGetWidth(mode);
    CGDisplayModeRelease(mode);
    double all[] = {ids[i],          CGDisplayIsMain(ids[i]),     bounds.origin.x, bounds.origin.y,
                    CGDisplayPixelsWide(ids[i]), CGDisplayPixelsHigh(ids[i]), scale};
    memcpy(out + i * 7, all, sizeof all);
  }
  return (int32_t)count;
}

// ScreenCaptureKit and its callbacks keep this object alive for as long as they
// need it, which may be longer than the capture. So `target` is used only while
// holding the object's lock, and `screen_close` clears it.
@interface DeskScreen : NSObject <SCStreamOutput, SCStreamDelegate> {
 @public
  media *target;
  uint32_t display;
  int width, height;
  SCStreamConfiguration *config;
  SCStream *stream;
}
@end

@implementation DeskScreen

// With the lock held.
- (void)failWith:(NSError *)error {
  int kind = FAILED;
  BOOL ours = [error.domain isEqualToString:SCStreamErrorDomain];
  if (ours && error.code == SCStreamErrorUserStopped) kind = STOPPED_BY_USER;
  else if (ours && error.code == SCStreamErrorUserDeclined) kind = NOT_ALLOWED;
  else if (!CGDisplayIsOnline(display)) kind = NO_DISPLAY;
  else if (!CGPreflightScreenCaptureAccess()) kind = NOT_ALLOWED;
  NSString *text = [NSString stringWithFormat:@"%@ (%@ %ld)", error.localizedDescription, error.domain, (long)error.code];
  media_fail(target, kind, text.UTF8String);
}

- (void)openWith:(SCShareableContent *)content error:(NSError *)error {
  @synchronized(self) {
    if (!target) return;
    if (error) return [self failWith:error];
    SCDisplay *found = nil;
    for (SCDisplay *one in content.displays)
      if (one.displayID == display) found = one;
    if (!found) return media_fail(target, NO_DISPLAY, "");
    SCContentFilter *filter = [[SCContentFilter alloc] initWithDisplay:found excludingWindows:@[]];
    SCStream *made = [[SCStream alloc] initWithFilter:filter configuration:config delegate:self];
    dispatch_queue_t queue = dispatch_queue_create("desk.screen", DISPATCH_QUEUE_SERIAL);
    if (![made addStreamOutput:self type:SCStreamOutputTypeScreen sampleHandlerQueue:queue error:&error])
      return [self failWith:error];
    stream = made;
    [made startCaptureWithCompletionHandler:^(NSError *e) {
      @synchronized(self) {
        if (self->target) {
          if (e) [self failWith:e];
          else media_ready(self->target);
          return;
        }
      }
      // Closed while it was starting, when it could not be stopped yet.
      if (!e) [made stopCaptureWithCompletionHandler:nil];
    }];
  }
}

- (void)stream:(SCStream *)from didOutputSampleBuffer:(CMSampleBufferRef)buffer ofType:(SCStreamOutputType)type {
  // A screen that did not change comes as a buffer without a picture.
  CVPixelBufferRef frame = CMSampleBufferGetImageBuffer(buffer);
  if (type != SCStreamOutputTypeScreen || !frame) return;
  @synchronized(self) {
    if (!target) return;
    if (CVPixelBufferGetPixelFormatType(frame) != kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange ||
        CVPixelBufferGetWidth(frame) < (size_t)width || CVPixelBufferGetHeight(frame) < (size_t)height)
      return media_fail(target, FAILED, "the screen came in another size or format");
    media_offer(target, frame);
  }
}

- (void)stream:(SCStream *)from didStopWithError:(NSError *)error {
  @synchronized(self) {
    if (target) [self failWith:error];
  }
}
@end

void *screen_open(media *m, uint32_t display, int width, int height, int fps) {
  @autoreleasepool {
    // In a program without AppKit, ScreenCaptureKit needs this connection to
    // the window server to exist already.
    CGMainDisplayID();
    DeskScreen *screen = [DeskScreen new];
    screen->target = m;
    screen->display = display;
    screen->width = width;
    screen->height = height;
    SCStreamConfiguration *config = [SCStreamConfiguration new];
    // 4:2:0 pictures have even sizes. The extra row or column stays outside the
    // picture instead of stretching it.
    config.width = width + (width & 1);
    config.height = height + (height & 1);
    if ((width | height) & 1) config.destinationRect = CGRectMake(0, 0, width, height);
    config.pixelFormat = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    // The conversion RustDesk uses, and its viewers undo.
    config.colorMatrix = kCGDisplayStreamYCbCrMatrix_ITU_R_601_4;
    config.colorSpaceName = kCGColorSpaceSRGB;
    config.minimumFrameInterval = CMTimeMake(1, fps);
    // We hold up to four: waiting, being encoded, the one before that, and
    // replaced just now.
    config.queueDepth = 6;
    config.showsCursor = NO;
    screen->config = config;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *content, NSError *error) {
      [screen openWith:content error:error];
    }];
    return (void *)CFBridgingRetain(screen);
  }
}

void screen_set_fps(void *of, int fps) {
  @autoreleasepool {
    DeskScreen *screen = (__bridge DeskScreen *)of;
    @synchronized(screen) {
      screen->config.minimumFrameInterval = CMTimeMake(1, fps);
      [screen->stream updateConfiguration:screen->config completionHandler:nil];
    }
  }
}

// Does not wait for the system to end the stream, which takes a moment. Until
// then the stream keeps only itself and the DeskScreen alive.
void screen_close(void *of) {
  @autoreleasepool {
    DeskScreen *screen = CFBridgingRelease(of);
    SCStream *stream;
    @synchronized(screen) {
      screen->target = NULL;
      stream = screen->stream;
      screen->stream = nil;
    }
    [stream stopCaptureWithCompletionHandler:nil];
  }
}
