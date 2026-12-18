# Shared settings for the SpeexDSP library builds (sourced by build-speexdsp-*.sh). The CMake build is sokol/CMakeLists.txt.
SPX_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPX_CMAKE_COMMON=(
    -DBUILD_SHARED_LIBS=ON
    -DCMAKE_PLATFORM_NO_VERSIONED_SONAME=ON
)
lower() { echo "$1" | tr '[:upper:]' '[:lower:]'; }
