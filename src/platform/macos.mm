#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <stdint.h>
#include <stdlib.h>
#include "platform.h"


static bool global_running = true;

@interface WindowDelegate : NSObject <NSWindowDelegate>
@end

@implementation WindowDelegate
- (void)windowWillClose:(NSNotification *)notification {
    global_running = false;
}
@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        // Initialize the macOS application environment
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];

        int width = 800;
        int height = 600;

        // Create the window
        NSRect frame = NSMakeRect(0, 0, width, height);
        NSWindowStyleMask style = NSWindowStyleMaskTitled |
                                  NSWindowStyleMaskClosable |
                                  NSWindowStyleMaskMiniaturizable;

        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame
                                                       styleMask:style
                                                         backing:NSBackingStoreBuffered
                                                           defer:NO];
        [window setTitle:@"Software Renderer"];
        [window center];

        WindowDelegate *delegate = [[WindowDelegate alloc] init];
        [window setDelegate:delegate];

        // Enable layer-backing so we can assign a CGImage directly to the view
        NSView *view = [window contentView];
        [view setWantsLayer:YES];

        [window makeKeyAndOrderFront:nil];
        [NSApp activateIgnoringOtherApps:YES];

        // Allocate the CPU pixel buffer
        OffscreenBuffer buffer = {};
        buffer.width = width;
        buffer.height = height;
        size_t pixel_count = (size_t)width * (size_t)height;
        buffer.pixels = (uint32_t *)calloc(pixel_count, sizeof(uint32_t));

        CGColorSpaceRef color_space = CGColorSpaceCreateDeviceRGB();
        int frame_offset = 0;

        // Main Game Loop
        while (global_running) {
            @autoreleasepool {
                // 1. Poll and drain all OS events without blocking
                NSEvent *event;
                while ((event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                                   untilDate:nil
                                                      inMode:NSDefaultRunLoopMode
                                                     dequeue:YES])) {
                    [NSApp sendEvent:event];
                }

                UpdateAndRender(&buffer, frame_offset++);

                size_t bytes_per_row = (size_t)buffer.width * sizeof(uint32_t);
                size_t total_bytes = bytes_per_row * (size_t)buffer.height;
                // 3. Wrap the raw pixel array in a CGImage and blit to the window
                CGDataProviderRef provider = CGDataProviderCreateWithData(
                    NULL,
                    buffer.pixels,
                    total_bytes,
                    NULL
                );

                CGImageRef image = CGImageCreate(
                    (size_t)buffer.width,
                    (size_t)buffer.height,
                    8,                                      // Bits per component
                    32,                                     // Bits per pixel
                    bytes_per_row,
                    color_space,
                    (CGBitmapInfo)kCGBitmapByteOrder32Little | (CGBitmapInfo)kCGImageAlphaNoneSkipFirst,
                    provider,
                    NULL,
                    false,
                    kCGRenderingIntentDefault
                );

                // Push the image directly to the window's CoreAnimation layer
                view.layer.contents = (__bridge id)image;

                CGImageRelease(image);
                CGDataProviderRelease(provider);
            }
        }

        CGColorSpaceRelease(color_space);
        free(buffer.pixels);
    }
    return 0;
}