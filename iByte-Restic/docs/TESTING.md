# Testing

Use disposable files, repositories and databases. Preserve the distinction between deterministic fixtures, native integration and an authorized node check.

## Quick checks

From the repository root:

```bash
php scripts/check-repository.php
bash iByte-Restic/scripts/test-latest-installer.sh
php iByte-Restic/scripts/test-node-contract.php
```

Installer fixtures cover a fresh machine, a stopped service, repeat installation, failed-health rollback, anonymous download failure, active-job refusal and routing-patch failure, plus local build-only service isolation. These use mocked systemd/downloads and do not validate a real daemon.

## Native Panel

From this project, prepare the pinned fixture using scripts/fetch-upstream.sh and install the fixture's Composer dependencies. Build a Panel package, then run scripts/test-panel.php and scripts/test-panel-queue.php with PHP. Those tests exercise native importer, migrations, bindings, authorization, lifecycle and serialized queue behavior with mocked node responses. They do not prove distributed node execution.

After import, verify the three Restic admin tabs, native backup-host view/edit and exporter navigation in web mode with Filament's component cache enabled. CLI registration bypasses that cache. See [Panel installation](INSTALL_PANEL.md) for cache refresh commands.

## Wings

The [developer build](../../docs/DEVELOPMENT.md) uses latest published Wings and local addon sources. In a prepared upstream source tree, run:

```bash
go test ./ibyte/restic ./ibyte/cmd/node-tool
RESTIC_TEST_BINARY=/absolute/verified/restic go test -race ./ibyte/restic/engine
```

The engine suite needs a real verified Restic runtime and disposable private Linux paths. Race tests need a compatible C compiler. Native route tests require the addon overlay and routing patch in the upstream Wings tree.

## Current validation record

On 2026-12-02, eight installer fixtures and native Linux helper/router tests passed against Wings v1.0.0-rc.4. Two authorized AMD64 nodes completed authenticated addon health checks after upgrade; their Restic profiles were preserved. Node #1 first exercised automatic failed-health rollback before a successful retry. This proves those installation paths, not a new complete backup/restore lifecycle.

Earlier disposable engine, queue and browser work remains in Git history. Historical report totals are not current acceptance gates. Retain fresh reports as ignored build output or CI artifacts.

[Security and operating limits](SECURITY.md) list outstanding acceptance.
