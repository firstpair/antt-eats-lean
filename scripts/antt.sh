#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
d=$(docker exec rattle-build mktemp -d /var/tmp/courier.XXXXXXXX)
echo "$d"
docker cp examples/. "rattle-build:$d/"
docker exec -i -w "$d" rattle-build bash -s <<'SH'
set -eu
sed -i 's|../../rattle/antt|/workspace/antt|g' antt-project.json
export ANTT_CACHE_DIR="$PWD/cache"
export PATH=/workspace/rattle/build/cargo/release:$PATH
antt check --no-cache src
antt check src
core=$(find /tmp -path '*/release/antt-core' -type f -print -quit)
"$core" --kernel both --allow-native-ext nat -j 2 "$ANTT_CACHE_DIR"
SH
