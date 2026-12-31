#!/bin/bash
set -e

mkdir -p build

COMPILER_FLAGS="-std=c++20 -fobjc-arc -g -O0 -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wno-unused-parameter -Isrc"
FRAMEWORKS="-framework Cocoa -framework QuartzCore"

clang++ $COMPILER_FLAGS src/platform/macos.mm src/circular_motion.cpp $FRAMEWORKS -o build/app
