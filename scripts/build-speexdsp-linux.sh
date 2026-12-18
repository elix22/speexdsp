#!/bin/bash
# SpeexDSP for Linux x64: ./build-speexdsp-linux.sh [Release|Debug]  ->  libs/linux/X64/<release|debug>/libspeexdsp.so
set -e
source "$(dirname "$0")/common.sh"
BUILD_TYPE="${1:-Release}"
BUILD_DIR="$SPX_DIR/build-linux"
cmake -S "$SPX_DIR/sokol" -B "$BUILD_DIR" "${SPX_CMAKE_COMMON[@]}" -DCMAKE_BUILD_TYPE="$BUILD_TYPE"
cmake --build "$BUILD_DIR" --config "$BUILD_TYPE" --target speexdsp -j "$(nproc)"
SRC=$(find "$BUILD_DIR" -name "libspeexdsp.so" -type f | head -1)
OUT="$SPX_DIR/libs/linux/X64/$(lower "$BUILD_TYPE")"
mkdir -p "$OUT"; cp "$SRC" "$OUT/libspeexdsp.so"; file "$OUT/libspeexdsp.so"
