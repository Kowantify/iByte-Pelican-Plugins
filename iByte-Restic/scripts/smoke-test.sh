#!/usr/bin/env bash
# Native Panel fixture and real Restic engine checks; never target an operator Panel.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "$0")/.." && pwd)
: "${RESTIC_TEST_BINARY:?Set an absolute verified Restic runtime.}"
cd "$ROOT"
php scripts/package-panel-plugin.php
php scripts/test-panel.php
php scripts/test-panel-queue.php
bash scripts/test-latest-installer.sh
(cd wings-addon; go test -v ./ibyte/restic/engine)
