# SpeexDSP for Sokol.NET

This branch (`sokol-dev`) is upstream SpeexDSP (github.com/xiph/speexdsp, `master` here mirrors it) plus what Sokol.NET needs:
C# bindings and libraries for every platform, built by CI. Upstream builds with autotools only; `sokol/CMakeLists.txt` compiles
its sources by path, so no upstream file is changed (only `.gitignore` gets the local build folders).

Used for the acoustic echo canceller (`speex_echo_*`, mdf.c) and its residual echo suppression (`speex_preprocess_*`): an app
that plays a voice and listens at the same time removes its own voice from the microphone.

| Path | What |
|---|---|
| `bindings/csharp/SpeexDSP.cs` | the generated C# bindings (namespace `Sokol`, class `SpeexDSP`, library `speexdsp`); the `SPEEX_*` request numbers of the `_ctl` functions are added as constants |
| `sokol/CMakeLists.txt` | the library: floating point, the OggVorbis FFT (upstream's floating-point default), symbols hidden but the API |
| `sokol/include/speex/speexdsp_config_types.h` | what upstream's configure writes from `speexdsp_config_types.h.in` |
| `sokol/bindgen/` | `gen_csharp.py`, `gen_ir.py`, `gen_util.py` = copies of the public Sokol.NET generator; `gen_speexdsp.py` = everything SpeexDSP-specific |
| `scripts/` | `generate-bindings.sh`, `build-speexdsp-<platform>` (macOS, iOS, Android, Linux, Windows, web), `build-all.sh` |
| `sokol/checks/exportcheck.py` | every C# entry point is exported by the built library |
| `libs/` | committed by CI only (`.github/workflows/build-libs.yml`), never by hand |

The API has no structs (opaque states) and returns no struct by value: no struct-size check and no web wrappers are needed.
The resampler (`speex_resampler.h`) is not bound: its header requires a symbol prefix (`RANDOM_PREFIX`) set at build time.

## Regenerate the bindings

```bash
./scripts/generate-bindings.sh                         # python3 + clang
```
