#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
pin=44a32bfbfe1407e34cb26b686f602a5cd1ffd777
if [[ ! -d source ]]; then
    git clone --no-checkout https://github.com/mauricristiano95-hub/F1_CE_PS3.git source
    git -C source checkout --detach "$pin"
fi
[[ $(git -C source rev-parse HEAD) == "$pin" ]] || { echo 'Check the upstream revision.' >&2; exit 1; }
if [[ ${1:-} == --prepare ]]; then
    python3 prepare.py source
    exit 0
fi
test -f source/ally-frontend.lua || { echo 'Run bash build.sh --prepare first.' >&2; exit 1; }
test -s source/input/EBOOT.elf
test -f source/third_party/SDL3-3.4.18/CMakeLists.txt
test -f source/third_party/glslang/CMakeLists.txt
test -f source/third_party/imgui-1.93.0/imgui.cpp
for face in BlackItalic SemiBoldItalic Medium; do test -s "source/third_party/exo2/Exo2-$face.ttf"; done
test -f source/third_party/imgui-1.93.0/imgui.cpp
for face in BlackItalic SemiBoldItalic Medium; do test -s "source/third_party/exo2/Exo2-$face.ttf"; done
export CMAKE_BUILD_PARALLEL_LEVEL="${JOBS:-4}"
bash source/linux/build.sh --no-appimage
