# Architecture

Pelican retains native Backups, Schedules, permissions, quotas and host/node associations. The plugin adds a Restic backup-host schema and isolated Wings addon; no Panel core patch is installed.

## Code map

| Path | Responsibility |
| --- | --- |
| panel-plugin/src/Providers | Bindings, routes, commands and scheduled maintenance |
| panel-plugin/src/Backups | Operations, retention and downloads |
| panel-plugin/src/Integration | Native service bridges and lifecycle guards |
| panel-plugin/src/Nodes | Authenticated transport, identity/protocol/capability contracts |
| panel-plugin/src/Recovery | Encrypted escrow, retained inventory and privileged recovery actions |
| panel-plugin/src/Storage | Persisted measurements |
| panel-plugin/src/Support | Readiness, additive installation and diagnostics |
| wings-addon/ibyte/restic | Protected routes and isolated execution engine |
| wings-addon/cmd/node-tool | Private configuration, upgrade-state and authenticated health checks |
| wings-addon/patches | Minimal Wings route-registration patch |
| install-wings.sh | Anonymous source resolution, build, atomic install and rollback |

## Backup flow

Native initiation checks permissions, quota, host/node identity and recovery escrow before dispatching a durable operation through the existing queue. Wings runs Restic against an approved profile and server root. Completion must match the persisted request and snapshot mapping before Panel records success.

Storage measurements follow successful backups/pruning. A measurement failure records a warning without changing a verified backup into a failure. The existing Panel scheduler dispatches bounded synchronization for missing/stale escrow or measurements. Rendering saved statistics never calls a node.

Identity includes host, node, profile, server UUID, generation and immutable backup/snapshot mappings. Names are display metadata. Node state uses private durable files; interrupted mutations remain unknown until reconciled. Fixed argv, bounded output/deadlines and approved roots prevent arbitrary shell/path access.

## Integration boundaries

Wings source changes are isolated under ibyte plus one protected router-registration hook. The build retains newer upstream dependencies and enforces the documented security minimum. Normal Wings/S3 calls continue through native behavior.

Panel readiness detects required services and bindings. Node readiness requires authenticated identity, protocol 1 and operation capabilities. Version labels are diagnostics and build provenance.

Restore is separately gated. Staging, journaled commit, rollback and quarantine do not establish complete external-writer fencing. See [security and operating limits](SECURITY.md).

Recovery escrow is encrypted at rest. Reveals and kits require root-admin reauthentication and expiring single-use grants. Ordinary forms, metrics and job summaries never carry decrypted keys. See [recovery](RECOVERY.md), [retention](RETENTION.md) and [storage/lifecycle](STORAGE_AND_LIFECYCLE.md).
