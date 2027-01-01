#!/bin/bash
set -e

mkdir -p build
COMPILER_WARNING_FLAGS="-Werror
                        -Weverything"
DISABLED_WARNINGS="-Wno-old-style-cast
                   -Wno-cast-qual
                   -Wno-gnu-anonymous-struct
                   -Wno-nested-anon-types
                   -Wno-padded
                   -Wno-unused-variable
                   -Wno-unused-parameter
                   -Wno-pedantic
                   -Wno-missing-prototypes
                   -Wno-nullable-to-nonnull-conversion
                   -Wno-c++11-long-long
                   -Wno-c++98-compat
                   -Wno-switch-enum
                   -Wno-poison-system-directories"
COMPILER_FLAGS="$COMPILER_WARNING_FLAGS $DISABLED_WARNINGS -std=c++20 -fobjc-arc -g -O0 -Isrc"
FRAMEWORKS="-framework Cocoa -framework QuartzCore"

clang++ $COMPILER_FLAGS src/platform/macos.mm src/circular_motion.cpp $FRAMEWORKS -o build/app
