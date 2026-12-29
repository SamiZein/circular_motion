#!/bin/sh

set -e

mkdir -p build
cd build

# Compile application code.
clang++ -std=c++20 -Wall -Wextra -Wpedantic -g \
    -I../src \
    -c ../src/circular_motion.cpp \
    -o circular_motion.o

# Compile macOS platform code.
clang++ -std=c++20 -Wall -Wextra -g -fobjc-arc \
    -I../src \
    -c ../src/platform/macos.mm \
    -o macos.o

# Link executable.
clang++ circular_motion.o macos.o \
    -framework AppKit \
    -framework CoreGraphics \
    -o circular_motion

echo "Build successful!"