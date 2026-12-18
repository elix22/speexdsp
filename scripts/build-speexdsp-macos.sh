#!/bin/bash
# SpeexDSP for macOS: ./build-speexdsp-macos.sh [arm64|x86_64] [Release|Debug]  ->  libs/macos/<arm64|X64>/<release|debug>/libspeexdsp.dylib
set -e
source "$(dirname "$0")/common.sh"
ARCH="${1:-arm64}"; BUILD_TYPE="${2:-Release}"
ARCH_DIR="$ARCH"; [ "$ARCH" = "x86_64" ] && ARCH_DIR="X64"
BUILD_DIR="$SPX_DIR/build-macos-$ARCH"
cmake -S "$SPX_DIR/sokol" -B "$BUILD_DIR" "${SPX_CMAKE_COMMON[@]}" -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
    -DCMAKE_OSX_ARCHITECTURES="$ARCH" -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build "$BUILD_DIR" --config "$BUILD_TYPE" --target speexdsp -j 8
SRC=$(find "$BUILD_DIR" -name "libspeexdsp*.dylib" -type f | head -1)
OUT="$SPX_DIR/libs/macos/$ARCH_DIR/$(lower "$BUILD_TYPE")"
mkdir -p "$OUT"; rm -f "$OUT"/libspeexdsp*.dylib
cp "$SRC" "$OUT/libspeexdsp.dylib"
install_name_tool -id "@loader_path/libspeexdsp.dylib" "$OUT/libspeexdsp.dylib"
codesign --force --sign - "$OUT/libspeexdsp.dylib"
file "$OUT/libspeexdsp.dylib"
