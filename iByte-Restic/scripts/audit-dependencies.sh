#!/usr/bin/env bash
# Audit actual prepared source and built binaries; no old Wings patch/version assumptions.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "$0")/.." && pwd)
command -v govulncheck >/dev/null || { echo 'Install govulncheck before auditing.' >&2; exit 1; }
command -v jq >/dev/null
BUILD="$ROOT/.build/wings"
SOURCE=$(jq -er '.source_dir' "$BUILD/build.json")
[[ -d $SOURCE && -f $BUILD/wings-built && -f $BUILD/node-tool-built ]] || { echo 'Run the developer Wings build first.' >&2; exit 1; }
: "${RESTIC_BINARY:?Set the actual candidate Restic binary; incomplete audits must not pass.}"
REPORT="$ROOT/.build/security"
mkdir -p "$REPORT"
failed=0
run(){ local name=$1; shift; "$@" > "$REPORT/$name.txt" 2>&1 || failed=1; }
cd "$SOURCE"
run wings-source govulncheck ./...
run wings-binary govulncheck -mode=binary "$BUILD/wings-built"
run helper-binary govulncheck -mode=binary "$BUILD/node-tool-built"
run restic-binary govulncheck -mode=binary "$RESTIC_BINARY"
echo "Reports: $REPORT"
[[ $failed == 0 ]] || { echo 'Dependency audit failed. Review findings; no suppressions applied.' >&2; exit 1; }
