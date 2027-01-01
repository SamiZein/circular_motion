#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <stdint.h>
#include <stdlib.h>
#include "platform.h"
#include <stdio.h>


static bool global_running = true;

@interface WindowDelegate : NSObject <NSWindowDelegate>
@end

@implementation WindowDelegate
- (void)windowWillClose:(NSNotification *)notification {
    global_running = false;
}
@end

static void ProcessButton(ButtonState *state, bool is_down){
    if (state->is_down == is_down) return;
    state->is_down = is_down;
    state->half_transition_count += 1;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        // Initialize the macOS application environment
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        [NSApp finishLaunching];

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

        [window setReleasedWhenClosed:NO];

        WindowDelegate *delegate = [[WindowDelegate alloc] init];
        [window setDelegate:delegate];

        // Enable layer-backing so we can assign a CGImage directly to the view
        NSView *view = [window contentView];
        [view setWantsLayer:YES];

        [window makeKeyAndOrderFront:nil];
        [NSApp activate];
        

        // Allocate the CPU pixel buffer
        OffscreenBuffer buffer = {};
        buffer.width = width;
        buffer.height = height;
        size_t pixel_count = (size_t)width * (size_t)height;
        buffer.pixels = (uint32 *)calloc(pixel_count, sizeof(uint32_t));

        CGColorSpaceRef color_space = CGColorSpaceCreateDeviceRGB();
        int frame_offset = 0;

        Input input = {};
        
        while (global_running) {
            @autoreleasepool {
                for (int i = 0; i < 9; i++){
                    input.buttons[i].half_transition_count = 0;
                }
                input.scroll_delta_x = 0.0f;
                input.scroll_delta_y = 0.0f;

                NSEvent *event;
                while ((event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                                   untilDate:nil
                                                      inMode:NSDefaultRunLoopMode
                                                     dequeue:YES])) {
                    
                    switch([event type]){
                        case NSEventTypeKeyDown:
                        case NSEventTypeKeyUp:{
                            if ([event isARepeat]) break;
                            bool is_down = ([event type] == NSEventTypeKeyDown);
                            uint16 key_code = [event keyCode];

                            if (key_code == 13 || key_code == 126){
                                ProcessButton(&input.move_up, is_down);
                            } else if (key_code == 1 || key_code == 125) {  // S or Down Arrow
                                ProcessButton(&input.move_down, is_down);
                            } else if (key_code == 0 || key_code == 123) {  // A or Left Arrow
                                ProcessButton(&input.move_left, is_down);
                            } else if (key_code == 2 || key_code == 124) {  // D or Right Arrow
                                ProcessButton(&input.move_right, is_down);
                            } else if (key_code == 53) {                    // Escape
                                ProcessButton(&input.escape, is_down);
                                if (is_down) global_running = false;
                            }

                            if ([event modifierFlags] & NSEventModifierFlagCommand){
                                [NSApp sendEvent:event];
                            }
                        } break;
                    
                        case NSEventTypeMouseMoved:
                        case NSEventTypeLeftMouseDragged:
                        case NSEventTypeRightMouseDragged: {
                            NSPoint location = [event locationInWindow];
                            input.mouse_x = (int)location.x;
                            input.mouse_y = buffer.height - (int)location.y;
                            [NSApp sendEvent:event];
                        } break;

                        case NSEventTypeLeftMouseDown:
                        case NSEventTypeLeftMouseUp: {
                            bool is_down = ([event type] == NSEventTypeLeftMouseDown);
                            ProcessButton(&input.left_click, is_down);
                            printf("left mouse click\n");
                            [NSApp sendEvent:event];
                        } break;

                        case NSEventTypeRightMouseDown:
                        case NSEventTypeRightMouseUp: {
                            bool is_down = ([event type] == NSEventTypeRightMouseDown);
                            ProcessButton(&input.right_click, is_down);
                            [NSApp sendEvent:event];
                        } break;

                        case NSEventTypeScrollWheel: {
                            float dx = (float)[event scrollingDeltaX];
                            float dy = (float)[event scrollingDeltaY];
                            if (![event hasPreciseScrollingDeltas]){
                                dx *= 10.0f;
                                dy *= 10.0f;
                            }
                            input.scroll_delta_x += dx;
                            input.scroll_delta_y += dy;
                            [NSApp sendEvent:event];
                        } break;

                        default: {
                            [NSApp sendEvent:event];
                        } break;
                    }
                }

                //if (!global_running) break;

                UpdateAndRender(&buffer, frame_offset++);

                size_t bytes_per_row = (size_t)buffer.width * sizeof(uint32);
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
