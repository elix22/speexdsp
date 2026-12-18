#!/bin/bash
# Build every SpeexDSP library this machine can (CI builds them all: .github/workflows/build-libs.yml).
set -e
D="$(dirname "$0")"
case "$(uname -s)" in
    Darwin*) "$D/build-speexdsp-macos.sh" arm64; "$D/build-speexdsp-macos.sh" x86_64; "$D/build-speexdsp-ios.sh" ;;
    Linux*)  "$D/build-speexdsp-linux.sh" ;;
esac
if [ -n "$ANDROID_NDK$ANDROID_NDK_HOME" ]; then "$D/build-speexdsp-android-all.sh"; fi
if command -v emcmake > /dev/null; then "$D/build-speexdsp-web.sh"; fi
