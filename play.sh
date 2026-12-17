#!/usr/bin/env bash
set -euo pipefail
game=$(realpath "${1:?Pass the path to the US PS3_GAME directory}")
cd "$(dirname "$0")"
test -d "$game/USRDIR"
test -x source/build-linux-native/f1ce
test -f source/ally-frontend.lua
# Isolate the default profile from existing installations.
export XDG_DATA_HOME="${F1CE_PROFILE_ROOT:-$PWD/private/data}"
mkdir -p "$XDG_DATA_HOME"
exec 9>"$XDG_DATA_HOME/.f1ce.lock"
flock -n 9 || { echo 'Profile in use.' >&2; exit 1; }
source ./profile.sh
unset LSFGVK_CONFIG
export DISABLE_LSFGVK=1 F1CE_RENDERER=vulkan F1CE_FULLSCREEN=1
export F1CE_ALLY_AUTOSAVE=1 F1CE_LUA_PATCH="$PWD/source/ally-frontend.lua" F1CE_SKIP_INTRO=1
python3 recover.py
exec source/build-linux-native/f1ce --direct --game-dir "$game"
