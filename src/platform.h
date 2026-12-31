#pragma once
#include <stdint.h>

struct OffscreenBuffer {
    uint32_t *pixels;
    int width;
    int height;
};

// The service the game provides to whatever OS platform hosts it
void UpdateAndRender(OffscreenBuffer *buffer, int frame_offset);
