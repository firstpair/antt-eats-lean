#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
d=$(docker exec rattle-build mktemp -d /var/tmp/courier-lab.XXXXXXXX)
docker cp examples/. "rattle-build:$d/"
docker exec -i -w "$d" rattle-build bash -s <<'SH'
set -eu
sed -i 's|../../rattle/antt|/workspace/antt|g' antt-project.json
export PATH=/workspace/rattle/build/cargo/release:$PATH
export ANTT_CACHE_DIR=$PWD/cache
cp src/Lib.antt saved
trap 'cp saved src/Lib.antt' EXIT
sed 's/^finish (go d r) = .*/finish (go d r) = ?next/' saved >src/Lib.antt
antt check --allow-holes src/Lib.antt || true
for edit in '/^unfolding back$/d' 's/^as-function :.*/as-function : (λ d. back (back d)) ≡ (λ d. d)/' 's/n + 3 ≤ cap/n + 1 ≤ cap/' 's/^stay P a x = .*/stay P a x = refl/' ; do
 sed "$edit" saved >src/Lib.antt
 rc=0
 antt check src || rc=$?
 test "$rc" = 1
done
SH
