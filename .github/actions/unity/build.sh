#!/bin/bash
# Runs inside the Unity image: gets a free Personal license, builds the game and gives the license back.
# Usage: build.sh <Builder method>... with UNITY_EMAIL and UNITY_PASSWORD set.
set -uo pipefail

editor=/opt/unity/Editor
client=$(find "$editor/Data" -type f -name Unity.Licensing.Client | head -1)
echo "Licensing client: ${client:-not found}"

give_back() { "$client" --return-ulf > /dev/null 2>&1 || true; }
trap give_back EXIT

"$client" --activate-all --include-personal --username "$UNITY_EMAIL" --password "$UNITY_PASSWORD" 2>&1
echo "Activation ended with $?"
"$client" --showEntitlements 2>&1 | grep -iE 'entitle|product|valid|name' | head -20
# The build itself does not need them.
unset UNITY_EMAIL UNITY_PASSWORD

for method in "$@"; do
  echo "::group::$method"
  SECONDS=0
  xvfb-run --auto-servernum "$editor/Unity" -batchmode -nographics -quit -logFile - \
    -projectPath /repo/engines/unity -buildTarget "${method%%:*}" -executeMethod "Builder.${method##*:}" 2>&1
  code=$?
  echo "::endgroup::"
  echo "$method ended with $code"
  [ $code -eq 0 ] || exit $code
  # Only the first build starts clean.
  [ -e /repo/build/unity/seconds.txt ] || echo $SECONDS > /repo/build/unity/seconds.txt
done
