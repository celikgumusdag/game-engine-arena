#!/usr/bin/env bash
# Measures every engine that is built for Linux, one after another, on a screen that only exists in
# memory: package size, startup, memory and the stress test. Pictures and results go to /tmp/shots.
# The build time comes from build/<engine>/seconds.txt, which the workflow writes.
set -u
shots=/tmp/shots
mkdir -p "$shots"
export DISPLAY=:9
Xvfb :9 -screen 0 1600x900x24 > /dev/null 2>&1 &
sleep 2
openbox > /dev/null 2>&1 &
sleep 1
lscpu | grep -E 'Model name|^CPU\(s\)' | tee "$shots/machine.txt"

# Starts the game in a process group of its own, so that everything it starts can be stopped too.
start() {
  setsid "$@" > "/tmp/$engine.log" 2>&1 &
  game=$!
}
stop() {
  kill -KILL -- "-$game" 2> /dev/null
  wait "$game" 2> /dev/null
  sleep 1
}

# compare <engine> <seconds to start> <folder of the package> <program> [arguments]
compare() {
  engine=$1
  local wait=$2 package=$3 X=0 Y=0 ready startups=() memory=0 begin
  shift 3
  if [ ! -e "$1" ]; then echo "RESULT $engine not built: $1"; return; fi
  chmod +x "$1"
  export ARENA_OUTPUT=/tmp/arena-$engine
  rm -rf "$ARENA_OUTPUT" "/tmp/$engine.zip"; mkdir -p "$ARENA_OUTPUT"
  ready=$ARENA_OUTPUT/ready.json
  (cd "$package" && zip -qr "/tmp/$engine.zip" .)

  start "$@"
  sleep "$wait"
  eval "$(xdotool getactivewindow getwindowgeometry --shell)"
  xdotool mousemove $((X + 640)) $((Y + 594))
  sleep 1
  xdotool mousedown 1; sleep 0.3; xdotool mouseup 1
  sleep 30
  import -window root "$shots/$engine-stress.png"
  stop

  export ARENA_MODE=ready
  for run in 1 2 3 4 5; do
    rm -f "$ready"
    begin=$(date +%s%3N)
    start "$@"
    until [ -s "$ready" ] || [ $(($(date +%s%3N) - begin)) -gt 120000 ]; do sleep 0.005; done
    startups+=($(($(date +%s%3N) - begin)))
    if [ "$run" = 5 ]; then
      sleep 10
      # Shared pages count once, however many processes the game has.
      for process in $(pgrep -g "$game"); do
        memory=$((memory + $(awk '/^Pss:/ { print $2 }' "/proc/$process/smaps_rollup") * 1024))
      done
    fi
    stop
  done

  export ARENA_MODE=stress
  start timeout 900 "$@"
  unset ARENA_MODE
  # A picture of the measurement itself, to see that the marks are really drawn.
  sleep 35
  import -window root "$shots/$engine-measured.png"
  wait "$game"
  if [ -s "$ARENA_OUTPUT/stress.json" ]; then
    node bench/save-result.mjs "$engine" "$ARENA_OUTPUT" "$shots/$engine.json" \
      "$(stat -c %s "/tmp/$engine.zip")" "$memory" "$(cat "build/$engine/seconds.txt")" "${startups[@]}"
    echo "RESULT $engine $(tr -d '\n ' < "$shots/$engine.json")"
  else
    echo "RESULT $engine none"; tr -d '\000' < "/tmp/$engine.log" | tail -20
  fi
}

probe() {
  echo "PROBE $1 top: $(top -b -n 2 -d 2 | awk '/^top/ {n++} n==2 && $9+0>2 {printf "%s:%s ", $12, $9}') free: $(free -m | awk '/Mem/ {print $7}') shm: $(df -m /dev/shm | awk 'END {print $3}') ipc: $(ipcs -m | wc -l)"
  rm -rf /tmp/arena-probe; mkdir -p /tmp/arena-probe
  ARENA_OUTPUT=/tmp/arena-probe ARENA_MODE=stress timeout 400 /tmp/out/Linux/GameEngineArena/Binaries/Linux/GameEngineArena-Linux-Shipping GameEngineArena -AllowCPUDevices -featureleveles31 -nosound -unattended > /tmp/probe.log 2>&1
  echo "PROBE $1 $(cat /tmp/arena-probe/stress.json)"
}
probe start
compare godot 10 build/godot/linux build/godot/linux/game-engine-arena-godot
probe after-godot
compare unity 20 build/unity/linux build/unity/linux/game-engine-arena-unity -logFile /tmp/unity-player.log
probe after-unity
# GameMaker packs its game in one file that otherwise wants to be mounted.
APPIMAGE_EXTRACT_AND_RUN=1 LD_LIBRARY_PATH=$PWD/build/gamemaker/old/usr/lib/x86_64-linux-gnu \
  compare gamemaker 10 build/gamemaker/linux build/gamemaker/linux/game_engine_arena
probe after-gamemaker
renpy=build/renpy/linux/game-engine-arena-renpy-linux
compare renpy 20 $renpy $renpy/game-engine-arena-renpy.sh
probe after-renpy
mkdir -p build/unreal && cp /tmp/out/seconds.txt build/unreal/
compare unreal 50 /tmp/out/Linux /tmp/out/Linux/GameEngineArena/Binaries/Linux/GameEngineArena-Linux-Shipping \
  GameEngineArena -AllowCPUDevices -featureleveles31 -nosound -unattended
probe after-unreal
exit 0
