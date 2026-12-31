#include "platform.h"

void UpdateAndRender(OffscreenBuffer *buffer, int frame_offset) {
    for (int y = 0; y < buffer->height; ++y) {
        for (int x = 0; x < buffer->width; ++x) {
            uint8_t red   = (uint8_t)(x + frame_offset);
            uint8_t green = (uint8_t)(y + frame_offset);
            uint8_t blue  = 128;
            uint8_t alpha = 255;

            buffer->pixels[y * buffer->width + x] =
                ((uint32_t)alpha << 24) | ((uint32_t)red << 16) | ((uint32_t)green << 8) | (uint32_t)blue;
        }
    }
}
