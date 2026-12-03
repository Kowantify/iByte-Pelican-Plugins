# Installation and recovery

Install or update through **Admin > Plugins > Import**, keeping the same plugin ID and existing database tables. Keep the Panel installation queue running until the native installation succeeds.

Refresh long-lived workers after updates. Missing schema must produce an actionable readiness error; use the plugin's additive schema repair when offered. Do not use migrate:fresh, reset, rollback or uninstall to repair a plugin installation.

If an installer process retained an older migration/class, inspect the actual worker exception and loaded plugin version. A fresh CLI process does not establish the state of the worker that failed. Import completion, migration completion and browser page availability are separate checks.

Failed or cancelled content installs can leave partial files and startup changes. The current engine does not promise automatic rollback. Take a native backup first and restore it explicitly if necessary. Preserve older recovery copies until their owner has assessed them.

Never clear journals or reservations merely to make an ambiguous operation disappear. Confirm the stopped server, original operation and file state before reconciliation.

See [testing](TESTING.md) for current acceptance gaps and the [README](../README.md) for the normal customer flow.
