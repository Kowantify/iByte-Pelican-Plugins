# Troubleshooting

Start with the actual sanitized exception, operation ID, process and timestamp. Preserve backups, keys and journals. Do not submit duplicate jobs, wipe repositories or blanket-retry queues.

| Symptom | Check |
| --- | --- |
| Missing sidebar or admin page returns 500 | Finish imports/activation, rebuild Filament components, clear compiled routes/views and reload PHP; see [Panel installation](INSTALL_PANEL.md). Check web mode. |
| CLI reports ready but queued work fails | Inspect the actual long-lived worker bindings/code paths. Refresh the real worker after import. A new CLI process cannot inspect its memory. |
| Missing tables | Use additive installation repair. Never reset, rollback or uninstall to repair history tables. |
| Recovery escrow unavailable | Check the assigned node/profile, TLS and protocol/capability diagnostics. Do not bypass escrow or regenerate keys. |
| Statistics unavailable | Check scheduler/queue and the recorded measurement warning. Missing data is not zero. |
| GitHub asks for a login | Use [the public source installer](INSTALL_WINGS.md). Retired or misspelled clone URLs can return 404 and trigger Git credential prompts. |
| Installer refuses a routing patch | Latest upstream source changed the integration contract. Existing Wings is preserved; update/test the addon patch. |
| Installer restores the previous binary | New authenticated health failed. Inspect the protected service logs and TLS/readiness; keep rollback state. |
| Saved running job or restore journal blocks an upgrade | Resolve the original operation. Never remove state to force replacement. |
| Restore refuses | Preserve the default safety gate; [restore acceptance limits](SECURITY.md) remain. |
| Missing files still have Panel backup records | Root-only metadata cleanup can remove stale records while retaining keys/history. It does not delete node data or cancel running jobs. |

From the Panel directory, restic:diagnose checks local bindings without node I/O. Administrative > Node diagnostics provides the assigned node's read-only readiness check. Repair is available through restic:repair-installation and runs additive plugin migrations.

Use the actual service user/unit when refreshing processes. Share redacted errors only; raw logs, APP_KEY, profiles and recovery kits are sensitive.
