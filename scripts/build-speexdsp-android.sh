#!/bin/bash
# SpeexDSP for Android: ./build-speexdsp-android.sh [arm64-v8a|armeabi-v7a|x86_64] [Release|Debug]  (ANDROID_NDK or ANDROID_NDK_HOME)
#   ->  libs/android/<abi>/<release|debug>/libspeexdsp.so   (16 KB page aligned, every ABI)
set -e
source "$(dirname "$0")/common.sh"
ABI="${1:-arm64-v8a}"; BUILD_TYPE="${2:-Release}"
NDK="${ANDROID_NDK:-$ANDROID_NDK_HOME}"; [ -d "$NDK" ] || { echo "set ANDROID_NDK"; exit 1; }
BUILD_DIR="$SPX_DIR/build-android-$ABI"
cmake -S "$SPX_DIR/sokol" -B "$BUILD_DIR" "${SPX_CMAKE_COMMON[@]}" -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" -DANDROID_ABI="$ABI" -DANDROID_PLATFORM=android-26 \
    -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384"
cmake --build "$BUILD_DIR" --config "$BUILD_TYPE" --target speexdsp -j 8
SRC=$(find "$BUILD_DIR" -name "libspeexdsp.so" -type f | head -1)
OUT="$SPX_DIR/libs/android/$ABI/$(lower "$BUILD_TYPE")"
mkdir -p "$OUT"; cp "$SRC" "$OUT/libspeexdsp.so"
READELF=$(find "$NDK/toolchains/llvm/prebuilt" -name llvm-readelf | head -1)
echo "$OUT/libspeexdsp.so: LOAD alignment $("$READELF" -l "$OUT/libspeexdsp.so" | awk '/LOAD/ {print $NF; exit}'), SONAME $("$READELF" -d "$OUT/libspeexdsp.so" | awk '/SONAME/ {print $NF}')"
