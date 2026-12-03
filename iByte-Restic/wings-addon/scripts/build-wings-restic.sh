#!/usr/bin/env bash
# Build local addon sources against the latest published Wings, using the installer build path.
# Outputs and the verified compiler cache stay in .build; no daemon/configuration changes.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "$0")/../.." && pwd)
exec bash "$ROOT/install-wings.sh" --build-only --source-dir "$ROOT" --output "$ROOT/.build/wings" "$@"
