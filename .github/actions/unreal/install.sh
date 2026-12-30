#!/usr/bin/env bash
# Unpacks Epic's Linux image of Unreal straight from the network into ~/unreal. The image and its
# unpacked files do not fit on the disk together, so "docker pull" is not an option.
# Needs TOKEN (a GitHub token that may read Epic's packages), OWNER (its account) and VERSION.
set -euo pipefail

image=epicgames/unreal-engine
root=$HOME/unreal
types="application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json"

# The registry's own tokens only last a few minutes, so every download gets a new one.
fetch() {
  local bearer
  bearer=$(curl -fsS -u "$OWNER:$TOKEN" "https://ghcr.io/token?service=ghcr.io&scope=repository:$image:pull" | jq -r .token)
  echo "::add-mask::$bearer" >&2
  curl -fsSL --retry 3 -H "Authorization: Bearer $bearer" -H "Accept: $types" "https://ghcr.io/v2/$image/$1"
}

echo "Making room"
sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /opt/hostedtoolcache /usr/local/share/boost \
  /usr/share/swift /usr/local/.ghcup /opt/microsoft /opt/google /usr/lib/jvm /opt/az /usr/share/miniconda \
  /usr/local/julia* /usr/local/share/chromium /usr/local/share/powershell /usr/lib/google-cloud-sdk /usr/lib/llvm-*
sudo docker system prune --all --force > /dev/null
df -h / | tail -1

manifest=$(fetch "manifests/dev-slim-$VERSION")
digest=$(jq -r '.manifests[0].digest // empty' <<< "$manifest")
if [ -n "$digest" ]; then manifest=$(fetch "manifests/$digest"); fi
sudo mkdir -p "$root"
for layer in $(jq -r '.layers[].digest' <<< "$manifest"); do
  fetch "blobs/$layer" | pigz --decompress | sudo tar --extract --directory "$root" --numeric-owner --same-permissions \
    --exclude '*/.wh.*' --exclude '*/UnrealEngine/Templates/*' --exclude '*/UnrealEngine/Samples/*' --exclude '*/UnrealEngine/FeaturePacks/*'
  echo "$(jq -r --arg digest "$layer" '.layers[] | select(.digest == $digest).size / 1e6 | floor' <<< "$manifest") MB, $(df -h --output=avail / | tail -1) left"
done
