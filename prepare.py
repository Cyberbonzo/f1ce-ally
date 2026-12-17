"""Patch a separate local checkout. Verify every original and output before writing."""
from pathlib import Path
from hashlib import sha256
import json,sys
here=Path(__file__).resolve().parent
runtime=Path(sys.argv[1]).resolve()/'runtime'
def digest(s):
    return sha256(s.encode()).hexdigest()
outputs={}
for name,rule in json.loads((here/'runtime-edits.json').read_text()).items():
    target=runtime/name
    text=target.read_text(encoding='utf8')
    if digest(text)!=rule['before']:
        sys.exit(f'Unexpected input {name}. Supply a fresh checkout of the pinned revision.')
    lines=text.splitlines(True)
    for start,end,insert in reversed(rule['edits']):
        lines[start:end]=insert
    changed=''.join(lines)
    if digest(changed)!=rule['after']:
        sys.exit('Unexpected patch result in '+name)
    outputs[target]=changed
lua=outputs[runtime/'hle_frontend.cpp'].split('const char kPatch[] = R"LUA(')[1].split(')LUA"')[0]
# Keep the original menu navigation and quit handling. Add the P000 hooks.
lines=lua.splitlines(True)
lua=''.join(lines[:426]+lines[690:705]+lines[725:726])+(here/'ally.lua').read_text()+'\n'
if digest(lua)!='d3e4e86a77a684df6445d6830f2cb552b1daf328ccb6378ff8e2bfd6d9031e1f':sys.exit('Lua composition failed')
outputs[runtime.parent/'ally-frontend.lua']=lua
outputs[runtime/'audio_target.h']=(here/'audio_target.h').read_text()
for target in outputs:
    if target.is_symlink() or (target.exists() and target.name in ('ally-frontend.lua','audio_target.h')):
        sys.exit('Refusing to overwrite '+target.name)
for target,content in outputs.items():
    target.write_bytes(content.encode())
print('Verified and patched eight runtime files and generated the local frontend.')
