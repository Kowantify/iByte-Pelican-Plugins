#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
mkdir -p .upstream
fetch(){ local name=$1 url=$2 sha=$3; if [[ ! -d .upstream/$name/.git ]]; then git init ".upstream/$name"; git -C ".upstream/$name" remote add origin "$url"; git -C ".upstream/$name" fetch --depth 1 origin "$sha"; git -C ".upstream/$name" checkout --detach FETCH_HEAD; fi; [[ $(git -C ".upstream/$name" rev-parse HEAD) == "$sha" ]] || { echo "Wrong pinned source: $name" >&2; exit 1; }; }
fetch panel https://github.com/pelican/panel.git f64a167eea349bfbb89cda8732eacf682a82a4b3
fetch wings https://github.com/pelican/wings.git b32b813ac79bcddfb873cd27d959148aebd457ed
fetch legacy https://github.com/Kowantify/Restic-Wings-V2.0.git 4ce6c042086f8e359ce5910422e02823b500ec12
fetch restic https://github.com/restic/restic.git 6aa3a516ce654808a1f28f9fa21e9b7c8e6e90bf
