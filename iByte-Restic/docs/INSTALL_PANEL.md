# Install or update the Panel plugin

The Panel plugin supports `^1.0.0-rc.2` and checks the actual required Panel services at runtime. Wings compatibility follows authenticated node identity, Restic protocol 1 and operation capabilities; release/build pins in `compatibility/versions.json` are metadata. Review [security and operating limits](SECURITY.md) for remaining acceptance limits.

1. For a new node, install the matching Restic protocol 1 addon first (INSTALL_WINGS.md). Keep profiles, keys and rollback state. Existing compatible Restic protocol 1 addon nodes need no reinstall for this Panel-only update.
2. In **Admin > Plugins > Import from file**, upload `Panel Plugin/ibyte-restic-v2.0.3.zip`, then use Install if offered. Update over the existing plugin ID; do not uninstall, unlink nodes or delete backups.
3. Wait for native installation success. Upload alone does not prove dependencies, assets or migrations completed; keep the existing queue worker and Panel scheduler running.
4. After all plugin imports and activation finish, rebuild Filament's compiled component registry and clear compiled routes/views. Reload PHP and gracefully refresh the actual long-lived worker:

   ```bash
   sudo -u www-data php artisan filament:clear-cached-components
   sudo -u www-data php artisan filament:cache-components
   sudo -u www-data php artisan route:clear
   sudo -u www-data php artisan view:clear
   sudo -u www-data php artisan queue:restart
   sudo systemctl reload php8.5-fpm
   ```

   From the Panel directory, run `sudo -u www-data php artisan restic:diagnose`. It checks required Panel services and safety bindings without contacting nodes. Separately verify the sidebar and admin pages in a web request: console diagnostics bypass Filament's compiled component cache. If not ready, see [troubleshooting](TROUBLESHOOTING.md). Existing configured hosts can be kept; steps below cover new setup.

   For escrow/check failures, open **Restic Backups > Administrative > Node diagnostics**, select the host and linked node, and optionally copy an operation ID from Needs attention. This read-only check fetches no keys and never resubmits a job.
5. Create **Admin > Backup Hosts**, choose Schema **Restic**, explicitly link the correct nodes, select local filesystem and profile `default`, then save. That page contains basic storage configuration and the native backup list.
6. Open **Restic Backups > Administrative > Preview settings**, select the new host and enable preview for disposable staging servers. Leave restore fixture testing off unless following the isolated acceptance procedure. Safety settings remain immutable while native backups reference the host.
7. Use the server's native Backups and Schedules. Set native count limits normally; optional calendar retention and cached customer storage remain on that existing interface.

The left sidebar has **one Restic Backups entry**. Its three tabs are inside that page:

| Tab | Purpose |
|---|---|
| Servers | Search server/owner inventory, see source retention and last successful backup, open structured repository details and native server pages. |
| Stats | Saved repository file totals, logical restore data, deduplication and compression, coverage and measurement dates. Missing measurements show unavailable. Definitions explain shared chunks and per-backup added bytes. |
| Administrative | Password-protected keys/history/export and repository deletion; forced Panel record cleanup; preview settings, optional maintenance, diagnostics and additive table repair. |

Keys are captured before dispatch and existing repositories synchronize through the native scheduler. Statistics are saved after backups and pruning. Viewing tabs makes no node requests. No routine key capture or statistics refresh is required. Only root administrators can access this area; key disclosure/export and destructive overrides require their current Panel password.

If a previous incomplete install left missing tables, use **Restic Backups > Administrative > Finish installation / Repair tables**. The equivalent additive repair from the Panel directory is:

```bash
sudo -u www-data php artisan restic:repair-installation
sudo -u www-data php artisan queue:restart
```

Use your actual service user/unit. Repair preserves existing data and handles tables missing despite recorded migrations. It cannot reconstruct historical keys lost from a deleted database table for an offline/deleted node. Never use migrate:fresh, reset or rollback for repair. Wings/S3 remain independent.

To discard missing or stuck backups, use **Administrative > Remove Panel records** beside the server, or **Remove stale Panel record** in the header for one backup. Approve with your current Panel password. This removes metadata even for locked/pending backups without contacting Wings. Keys/history and unresolved restore protection remain; node storage is not deleted.

To destroy actual storage, use **Administrative > More > Delete entire repository** on the correct row. The warning identifies the local repository. Your current Panel password approves permanent destruction of all its snapshots, including locked/unrecognized/corrupt data. Stop external Restic writers first. An updated reachable source node, safe path and no active addon work are required. Panel records are removed only after verified node success. Retained sources after server deletion/transfer are supported; physical S3 deletion is not.

After confirmed local deletion, create normally on the same host. The matching node implementation proves absence, prepares the next generation and a fresh key, and keeps old key/location pairs in **Administrative > Key history**. Native schedules use the same path. No new host or manual capture is required. See RECOVERY.md for retry and recovery limits.

## Delete a server without keeping backups

Open the native admin server Delete dialog. Keep a fresh final backup is the default. To discard everything, choose Force delete server and destroy all Restic repositories, then enter your current Panel password. No server UUID is requested. The server is force deleted and captured local repository cleanup runs in the existing queue, without creating a final backup. Offline nodes stay pending until deletion is verified; encrypted keys/history remain. S3 and uncaptured repositories are unsupported for this combined action. See RECOVERY.md. Compatible nodes do not require a reinstall for a Panel-only update.
