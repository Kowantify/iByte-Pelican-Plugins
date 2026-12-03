# iByte Egg Changer

Native Pelican game switching with resource-based game gates, local switching entitlements, recommendations and a backup-first clean reinstall.

## Install and configure

Import and install the plugin ZIP through **Admin > Plugins**, updating the existing plugin ID. Preserve tables and operation history. Older installations still require their additive migrations.

Use the administrator workspaces to manage server permissions, game gates and recommendations. Customers can search eligible games, inspect recommendations and open a destructive-action preview. Changing games does not convert existing saves.

The queued switch must create and verify its recovery backup before cleanup, change the approved egg and await native reinstall completion. Failed or uncertain work retains its journal and recovery backup for administrator reconciliation.

## Operations

Refresh Panel caches and long-lived workers after an update. Test eligibility and preview/cancel on a disposable server before enabling switching broadly. The full destructive lifecycle requires separate acceptance; see [testing](docs/TESTING.md).

Switching uses local entitlement data and does not require Paymenter availability at switch time. A later external entitlement synchronization can overwrite an administrator's local grant/revocation.

See [the changelog](CHANGELOG.md), [release process](../docs/RELEASING.md) and [security policy](../SECURITY.md).
