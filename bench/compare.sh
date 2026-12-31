#!/usr/bin/env bash
# Runs the stress test of every engine that is built for Linux, one after another, on a screen that
# only exists in memory. Pictures go to /tmp/shots, results to /tmp/shots/<engine>.json.
set -u
shots=/tmp/shots
mkdir -p "$shots"
# GameMaker packs its game in one file that otherwise wants to be mounted.
export DISPLAY=:9 APPIMAGE_EXTRACT_AND_RUN=1
Xvfb :9 -screen 0 1600x900x24 > /dev/null 2>&1 &
sleep 2
openbox > /dev/null 2>&1 &
sleep 1
lscpu | grep -E 'Model name|^CPU\(s\)' | tee "$shots/machine.txt"

# compare <engine> <seconds to start> <program> [arguments]
compare() {
  local engine=$1 wait=$2 X=0 Y=0
  shift 2
  if [ ! -e "$1" ]; then echo "$engine: not built"; return; fi
  chmod +x "$1"
  "$@" > "/tmp/$engine.log" 2>&1 &
  sleep "$wait"
  eval "$(xdotool getactivewindow getwindowgeometry --shell)"
  xdotool mousemove $((X + 640)) $((Y + 594))
  sleep 1
  xdotool mousedown 1; sleep 0.3; xdotool mouseup 1
  sleep 7
  import -window root "$shots/$engine-stress.png"
  kill $! 2> /dev/null; pkill -f "$(basename "$1")"; sleep 3

  export ARENA_OUTPUT=/tmp/arena-$engine
  mkdir -p "$ARENA_OUTPUT"
  ARENA_MODE=stress timeout 600 "$@" > "/tmp/$engine.log" 2>&1
  if [ -s "$ARENA_OUTPUT/stress.json" ]; then
    cp "$ARENA_OUTPUT/stress.json" "$shots/$engine.json"
    echo "RESULT $engine $(cat "$shots/$engine.json")"
  else
    echo "RESULT $engine none"; tr -d '\000' < "/tmp/$engine.log" | tail -20
  fi
}

compare godot 10 build/godot/linux/game-engine-arena-godot
compare unity 20 build/unity/linux/game-engine-arena-unity -logFile /tmp/unity-player.log
LD_LIBRARY_PATH=$PWD/build/gamemaker/old/usr/lib/x86_64-linux-gnu compare gamemaker 10 build/gamemaker/linux/game_engine_arena
compare renpy 20 "$HOME/renpy/renpy.sh" engines/renpy
compare unreal 50 /tmp/out/Linux/GameEngineArena/Binaries/Linux/GameEngineArena-Linux-Shipping GameEngineArena -AllowCPUDevices -sm5 -nosound -unattended
grep -aiE '^renderer:|llvmpipe' /tmp/unity-player.log | head -3
exit 0
