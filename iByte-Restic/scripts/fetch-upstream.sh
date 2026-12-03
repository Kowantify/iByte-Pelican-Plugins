#!/usr/bin/env bash
set -euo pipefail
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=Never GIT_ASKPASS=/bin/false
cd -- "$(dirname -- "$0")/.."
mkdir -p .upstream
fetch(){ local name=$1 url=$2 sha=$3; if [[ ! -d .upstream/$name/.git ]]; then git init ".upstream/$name"; git -C ".upstream/$name" remote add origin "$url"; git -C ".upstream/$name" fetch --depth 1 origin "$sha"; git -C ".upstream/$name" checkout --detach FETCH_HEAD; fi; [[ $(git -C ".upstream/$name" rev-parse HEAD) == "$sha" ]] || { echo "Wrong pinned source: $name" >&2; exit 1; }; }
fetch panel https://github.com/pelican/panel.git f64a167eea349bfbb89cda8732eacf682a82a4b3
fetch wings https://github.com/pelican/wings.git 507dbeed6988daf83e0725c18cc73ef240d07d8c
fetch restic https://github.com/restic/restic.git 6aa3a516ce654808a1f28f9fa21e9b7c8e6e90bf
