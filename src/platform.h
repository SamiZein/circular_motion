#pragma once
#include <stdint.h>
#include <stddef.h>

typedef int8_t int8;
typedef int16_t int16;
typedef int32_t int32;
typedef int64_t int64;

typedef uint8_t uint8;
typedef uint16_t uint16;
typedef uint32_t uint32;
typedef uint64_t uint64;

typedef size_t umm;
typedef ptrdiff_t smm;

struct OffscreenBuffer {
    uint32 *pixels;
    int width;
    int height;
};

struct ButtonState {
    bool is_down;
    int half_transition_count;
};

#define ArrayCount(Array) (sizeof(Array) / sizeof(Array[0]))
struct Input {
    union {
        ButtonState buttons[9];
        struct{
            ButtonState left_click;
            ButtonState right_click;
            ButtonState scroll_up;
            ButtonState scroll_down;
            ButtonState move_left;
            ButtonState move_right;
            ButtonState move_up;
            ButtonState move_down;
            ButtonState escape;
            ButtonState _terminator;
        };
    };
    int mouse_x;
    int mouse_y;
    float scroll_delta_x;
    float scroll_delta_y;
};

static_assert(sizeof(Input::buttons) == offsetof(Input, _terminator),
            "Button array size does not match named ButtonState fields!");

// The service the game provides to whatever OS platform hosts it
void UpdateAndRender(OffscreenBuffer *buffer, int frame_offset);
