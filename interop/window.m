// A window for `real.mbt` to look at and to click and type in. It prints where it is and
// what reaches it, and closes when its standard input ends.
#import <Cocoa/Cocoa.h>

enum { WIDTH = 640, HEIGHT = 400, BAND = 200 };

// Four squares of known colours above a field for text.
@interface Squares : NSView
@property int clicks;
@end
@implementation Squares
- (BOOL)isFlipped { return YES; }
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
- (void)drawRect:(NSRect)dirty {
  const double colours[4][3] = {{0.8, 0.1, 0.1}, {0.1, 0.7, 0.1}, {0.1, 0.1, 0.8}, {0.5, 0.5, 0.5}};
  for (int i = 0; i < 4; i++) {
    const double *c = colours[i];
    // The last one turns black and white in turn with each click.
    double grey = self.clicks == 0 ? 0.5 : self.clicks % 2 ? 1 : 0;
    // In the display's own colours, so that nothing converts them.
    [(i == 3 ? [NSColor colorWithDeviceWhite:grey alpha:1]
             : [NSColor colorWithDeviceRed:c[0] green:c[1] blue:c[2] alpha:1]) setFill];
    NSRectFill(NSMakeRect(i * WIDTH / 4.0, 0, WIDTH / 4.0, BAND));
  }
}
- (void)mouseDown:(NSEvent *)event {
  self.clicks++;
  self.needsDisplay = YES;
}
@end

static NSPoint pointer(void) {
  CGEventRef event = CGEventCreate(NULL);
  CGPoint at = CGEventGetLocation(event);
  CFRelease(event);
  return NSPointFromCGPoint(at);
}

int main(void) {
  @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    NSApplication *app = NSApplication.sharedApplication;
    app.activationPolicy = NSApplicationActivationPolicyAccessory;
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, WIDTH, HEIGHT)
                                                   styleMask:NSWindowStyleMaskTitled
                                                     backing:NSBackingStoreBuffered
                                                       defer:NO];
    window.title = @"Testing Desk Host: please leave the mouse and keyboard alone";
    window.level = NSStatusWindowLevel;
    window.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces;
    window.releasedWhenClosed = NO;
    NSView *content = window.contentView;
    NSTextView *text = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, WIDTH, HEIGHT - BAND)];
    text.font = [NSFont systemFontOfSize:24];
    Squares *squares = [[Squares alloc] initWithFrame:NSMakeRect(0, HEIGHT - BAND, WIDTH, BAND)];
    [content addSubview:text];
    [content addSubview:squares];
    // Not in the middle, where the system's dialogs appear, above all windows.
    NSRect screen = NSScreen.screens[0].visibleFrame;
    [window setFrameTopLeftPoint:NSMakePoint(NSMinX(screen) + 40, NSMaxY(screen) - 40)];
    [window orderFrontRegardless];

    [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskAny
                                          handler:^NSEvent *(NSEvent *e) {
      switch (e.type) {
      case NSEventTypeLeftMouseDown:
      case NSEventTypeRightMouseDown:
        printf("down %d %ld %d\n", (int)e.buttonNumber, (long)e.clickCount, e.window == window);
        break;
      case NSEventTypeLeftMouseUp:
      case NSEventTypeRightMouseUp: printf("up %d\n", (int)e.buttonNumber); break;
      case NSEventTypeLeftMouseDragged: printf("drag\n"); break;
      case NSEventTypeScrollWheel: printf("scroll %g %g\n", e.scrollingDeltaX, e.scrollingDeltaY); break;
      case NSEventTypeKeyDown: printf("key %d %lx\n", e.keyCode, (long)(e.modifierFlags & 0x1f0000)); break;
      default: break;
      }
      return e;
    }];
    __block NSPoint last = pointer();
    __block NSString *typed = @"";
    __block BOOL front = NO;
    [NSTimer scheduledTimerWithTimeInterval:0.01 repeats:YES block:^(NSTimer *timer) {
      NSPoint now = pointer();
      if (!NSEqualPoints(now, last)) {
        last = now;
        NSRect frame = window.frame;
        frame.origin.y = NSMaxY(NSScreen.screens[0].frame) - NSMaxY(frame);
        // Where the pointer is elsewhere is nobody's business.
        if (NSPointInRect(now, frame)) printf("pointer %d %d\n", (int)now.x, (int)now.y);
      }
      if (![text.string isEqualToString:typed]) {
        typed = [text.string copy];
        printf("text %s\n", [typed stringByReplacingOccurrencesOfString:@"\n" withString:@"|"].UTF8String);
      }
      if (front != window.isKeyWindow) {
        front = window.isKeyWindow;
        printf(front ? "front\n" : "behind\n");
      }
    }];
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
      while (getchar() != EOF) {}
      exit(0);
    });
    // Shown for a moment before anyone reads it.
    [NSTimer scheduledTimerWithTimeInterval:0.5 repeats:NO block:^(NSTimer *timer) {
      NSRect at = [window convertRectToScreen:[content convertRect:content.bounds toView:nil]];
      printf("window %d %d\n", (int)at.origin.x, (int)(NSMaxY(NSScreen.screens[0].frame) - NSMaxY(at)));
    }];
    [app run];
  }
}
