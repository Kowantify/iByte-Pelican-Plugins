# iByte Restic Backups

Native Restic backup storage for Pelican Panel and Wings. Uses the existing Backups, Schedules and Backup Hosts interfaces, with retention, storage measurements, encrypted recovery escrow and retained-repository administration.

## Install and update

- [Panel installation](docs/INSTALL_PANEL.md)
- [Wings installation](docs/INSTALL_WINGS.md): latest published Wings plus the public Restic addon, without GitHub login
- [Troubleshooting](docs/TROUBLESHOOTING.md)

Update over the existing plugin ID. Preserve profiles, keys, repositories and operation journals.

## Operation and development

- [Recovery and retained repositories](docs/RECOVERY.md)
- [Retention](docs/RETENTION.md)
- [Storage and lifecycle](docs/STORAGE_AND_LIFECYCLE.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Security and current limitations](docs/SECURITY.md)
- [Testing](docs/TESTING.md)
- [Changelog](CHANGELOG.md)
- [Repository release process](../docs/RELEASING.md)

Panel compatibility is declared in the manifest and checked against required services at runtime. Node readiness checks authenticated identity, protocol 1 and operation capabilities. Exact build revisions establish provenance; they do not impose an exact installed Wings version.
