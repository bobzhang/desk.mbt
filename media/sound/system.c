// What this Mac plays, from ScreenCaptureKit. Compiled as Objective-C with ARC
// (see moon.pkg).
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CoreMedia.h>
#import <Foundation/Foundation.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#include <moonbit.h>

#include "sound.h"

MOONBIT_FFI_EXPORT int32_t desk_sound_may_record(void) { return CGPreflightScreenCaptureAccess(); }

// ScreenCaptureKit and its callbacks keep this object alive for as long as they
// need it, which may be longer than the recording. So `target` is used only
// while holding the object's lock, and `system_close` clears it.
@interface DeskSound : NSObject <SCStreamOutput, SCStreamDelegate> {
 @public
  sound *target;
  uint32_t display;
  SCStream *stream;
}
@end

@implementation DeskSound

// With the lock held.
- (void)failWith:(NSError *)error {
  int kind = FAILED;
  BOOL ours = [error.domain isEqualToString:SCStreamErrorDomain];
  if (ours && error.code == SCStreamErrorUserStopped) kind = STOPPED_BY_USER;
  else if (ours && error.code == SCStreamErrorUserDeclined) kind = NOT_ALLOWED;
  else if (display && !CGDisplayIsOnline(display)) kind = NO_DISPLAY;
  else if (!CGPreflightScreenCaptureAccess()) kind = NOT_ALLOWED;
  NSString *text = [NSString stringWithFormat:@"%@ (%@ %ld)", error.localizedDescription, error.domain, (long)error.code];
  sound_fail(target, kind, text.UTF8String);
}

- (void)openWith:(SCShareableContent *)content error:(NSError *)error {
  @synchronized(self) {
    if (!target) return;
    if (error) return [self failWith:error];
    // All sound of the Mac comes with any of its displays.
    SCDisplay *found = content.displays.firstObject;
    for (SCDisplay *one in content.displays)
      if (one.displayID == CGMainDisplayID()) found = one;
    if (!found) return sound_fail(target, NO_DISPLAY, "");
    display = found.displayID;
    SCStreamConfiguration *config = [SCStreamConfiguration new];
    config.capturesAudio = YES;
    config.excludesCurrentProcessAudio = YES;
    config.sampleRate = RATE;
    config.channelCount = CHANNELS;
    // The pictures cannot be turned off, only made small and rare. Nobody gets
    // them.
    config.width = 2;
    config.height = 2;
    config.minimumFrameInterval = CMTimeMake(1, 1);
    config.showsCursor = NO;
    SCContentFilter *filter = [[SCContentFilter alloc] initWithDisplay:found excludingWindows:@[]];
    SCStream *made = [[SCStream alloc] initWithFilter:filter configuration:config delegate:self];
    dispatch_queue_t queue = dispatch_queue_create("desk.sound", DISPATCH_QUEUE_SERIAL);
    if (![made addStreamOutput:self type:SCStreamOutputTypeAudio sampleHandlerQueue:queue error:&error])
      return [self failWith:error];
    stream = made;
    [made startCaptureWithCompletionHandler:^(NSError *e) {
      @synchronized(self) {
        if (self->target) {
          if (e) [self failWith:e];
          else sound_ready(self->target, self->display);
          return;
        }
      }
      // Closed while it was starting, when it could not be stopped yet.
      if (!e) [made stopCaptureWithCompletionHandler:nil];
    }];
  }
}

- (void)stream:(SCStream *)from didOutputSampleBuffer:(CMSampleBufferRef)buffer ofType:(SCStreamOutputType)type {
  if (type != SCStreamOutputTypeAudio) return;
  @synchronized(self) {
    if (target) sound_offer(target, buffer);
  }
}

- (void)stream:(SCStream *)from didStopWithError:(NSError *)error {
  @synchronized(self) {
    if (target) [self failWith:error];
  }
}
@end

void *system_open(sound *s) {
  @autoreleasepool {
    // In a program without AppKit, ScreenCaptureKit needs this connection to
    // the window server to exist already.
    CGMainDisplayID();
    DeskSound *system = [DeskSound new];
    system->target = s;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *content, NSError *error) {
      [system openWith:content error:error];
    }];
    return (void *)CFBridgingRetain(system);
  }
}

// Does not wait for the system to end the stream, which takes a moment. Until
// then the stream keeps only itself and the DeskSound alive.
void system_close(void *of) {
  @autoreleasepool {
    DeskSound *system = CFBridgingRelease(of);
    SCStream *stream;
    @synchronized(system) {
      system->target = NULL;
      stream = system->stream;
      system->stream = nil;
    }
    [stream stopCaptureWithCompletionHandler:nil];
  }
}
