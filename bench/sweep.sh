export ARENA_OUTPUT=/tmp/arena ARENA_MODE=stress
mkdir -p $ARENA_OUTPUT
bin=/tmp/out/Linux/GameEngineArena/Binaries/Linux/GameEngineArena-Linux-Shipping
chmod +x $bin
mkdir -p /tmp/shots
Xvfb :9 -screen 0 1600x900x24 > /dev/null 2>&1 &
export DISPLAY=:9; sleep 2; openbox > /dev/null 2>&1 &
ini=$HOME/.config/Epic/GameEngineArena/Saved/Config/Linux; mkdir -p $ini
try() {
  name=$1; args=$2; shift 2
  rm -f $ARENA_OUTPUT/*
  { echo '[SystemSettings]'; printf '%s\n' "$@"; } > $ini/Engine.ini
  timeout 420 $bin GameEngineArena -AllowCPUDevices -nosound -unattended -stdout $args > /tmp/log 2>&1 &
  sleep 20; import -window root /tmp/shots/sweep-$name.png; wait $!
  echo "RESULT $name $(cat $ARENA_OUTPUT/stress.json 2>/dev/null || echo none)"
  tr -d '\000' < /tmp/log | grep -iE 'feature level|shader platform|fatal|error' | head -5
}
ARENA_MODE= $bin GameEngineArena -AllowCPUDevices -nosound -unattended -featureleveles31 > /tmp/log 2>&1 &
sleep 40
eval "$(xdotool getactivewindow getwindowgeometry --shell)"
import -window root /tmp/shots/menu.png
xdotool mousemove $((X + 640)) $((Y + 594)); sleep 1; xdotool mousedown 1; sleep 0.3; xdotool mouseup 1
sleep 20; import -window root /tmp/shots/click.png
pkill -f GameEngineArena-Linux; sleep 3
try fles31 -featureleveles31
exit 0
