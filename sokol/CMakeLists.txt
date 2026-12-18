# Sokol.NET: SpeexDSP as one library for every platform. Upstream builds with autotools only, so this file compiles its
# sources by path and leaves every upstream file untouched. Floating point, the OggVorbis FFT (upstream's floating-point default).
cmake_minimum_required(VERSION 3.16)
project(speexdsp C)

set(SPX "${CMAKE_CURRENT_SOURCE_DIR}/..")
set(SOURCES preprocess.c mdf.c fftwrap.c filterbank.c buffer.c scal.c smallft.c resample.c jitter.c)
list(TRANSFORM SOURCES PREPEND "${SPX}/libspeexdsp/")

add_library(speexdsp ${SOURCES})
target_include_directories(speexdsp PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/include" "${CMAKE_CURRENT_SOURCE_DIR}/include/speex" "${SPX}/include")
target_compile_definitions(speexdsp PRIVATE FLOATING_POINT USE_SMALLFT)
if(MSVC)
    # MSVC refuses a dllexport definition after a plain declaration (C2375), so the symbols are exported by CMake instead.
    target_compile_definitions(speexdsp PRIVATE USE_ALLOCA "EXPORT=" _USE_MATH_DEFINES)
    set_target_properties(speexdsp PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS ON)
else()
    target_compile_definitions(speexdsp PRIVATE VAR_ARRAYS "EXPORT=__attribute__((visibility(\"default\")))")
    target_compile_options(speexdsp PRIVATE -fvisibility=hidden)
    if(NOT APPLE AND NOT EMSCRIPTEN)
        target_link_libraries(speexdsp PRIVATE m)
    endif()
endif()

# iOS: a framework, loaded as @rpath/speexdsp.framework/speexdsp
if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
    set_target_properties(speexdsp PROPERTIES FRAMEWORK TRUE FRAMEWORK_VERSION A
        MACOSX_FRAMEWORK_IDENTIFIER com.speexdsp.speexdsp XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "15.0")
endif()
