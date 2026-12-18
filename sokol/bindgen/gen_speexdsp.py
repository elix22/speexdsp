#!/usr/bin/env python3
"""Generate the SpeexDSP C# bindings (bindings/csharp/SpeexDSP.cs) from include/speex/speex_echo.h and speex_preprocess.h.

gen_csharp.py / gen_ir.py / gen_util.py are copies of the PUBLIC Sokol.NET generator (Sokol.NET/bindgen). Everything
SpeexDSP-specific lives in this file, so a newer copy of those three can be dropped in unchanged.
Run: scripts/generate-bindings.sh (needs python3 + clang). Then sokol/checks/exportcheck.py must pass on a built library.
SpeexDSP has no structs in its API (opaque states only) and returns no struct by value, so there are no web wrappers."""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
os.chdir(HERE)
sys.path.insert(0, HERE)
import gen_csharp

gen_csharp.module_names['speex_'] = 'SpeexDSP'
gen_csharp.library_names['speex_'] = 'speexdsp'
gen_csharp.c_source_paths['speex_'] = 'c/speexdsp.c'
gen_csharp.output_dirs['speex_'] = os.path.join(ROOT, 'bindings', 'csharp')
gen_csharp.extra_include_dirs['speex_'] = [os.path.join(ROOT, 'include'), os.path.join(ROOT, 'sokol', 'include'), os.path.join(ROOT, 'sokol', 'include', 'speex')]

# Opaque states are IntPtr; the sample buffers are spx_int16_t / spx_int32_t pointers (blittable short* / int*).
_orig_arg = gen_csharp.as_csharp_arg_type
def _arg(arg_prefix, arg_type, prefix):
    pre = '' if arg_prefix is None else arg_prefix
    if re.match(r'^Speex\w+State \*$', arg_type):
        return f'IntPtr{pre}'
    m = re.match(r'^(const )?spx_(u?int)(16|32)_t \*$', arg_type)
    if m:
        return ('ushort*' if m.group(2) == 'uint' else 'short*') + pre if m.group(3) == '16' else ('uint*' if m.group(2) == 'uint' else 'int*') + pre
    return _orig_arg(arg_prefix, arg_type, prefix)
gen_csharp.as_csharp_arg_type = _arg

gen_csharp.prepare()
gen_csharp.web_wrapper_struct_return_functions = {}
gen_csharp.gen(os.path.join(ROOT, 'include', 'speex', 'speex_echo.h'), 'speex_', [])
path = os.path.join(ROOT, 'bindings', 'csharp', 'SpeexDSP.cs')
cs = open(path, encoding='utf-8').read()

# The SPEEX_* request numbers of the _ctl functions are #defines, which the generator does not read: they are added as constants.
consts = []
for h in ('speex_echo.h', 'speex_preprocess.h'):
    for name, value in re.findall(r'^#define (SPEEX_\w+)\s+(-?\d+)\s*$', open(os.path.join(ROOT, 'include', 'speex', h), encoding='utf-8').read(), re.M):
        consts.append(f'    public const int {name} = {value};')
i = cs.rindex('}', 0, cs.rindex('}'))   # the end of the class (the last brace closes the namespace)
cs = cs[:i] + '\n    // the request numbers of speex_echo_ctl / speex_preprocess_ctl (#defines in the headers)\n' + '\n'.join(consts) + '\n' + cs[i:]
open(path, 'w', encoding='utf-8', newline='\n').write(cs)

bad = cs.count('// FIXME') + cs.count('???') + len(re.findall(r'static extern [^;]*\b(bool|string)\b', cs))
print(f'SpeexDSP.cs: {cs.count("DllImport(")} imports, {len(consts)} constants, {bad} FIXME/???/bool/string')
sys.exit(1 if bad else 0)
