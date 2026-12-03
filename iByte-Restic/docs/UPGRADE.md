# Upgrade

Panel package 2.0.3 uses Pelican's native `^1.0.0-rc.2` range and runtime service checks. Compatible Panel 1.x updates no longer disable the plugin merely because their release number changed. Wings identity, Restic protocol 1 and operation capabilities are checked independently of release labels. Exact build/installer artifact hashes remain verified.

For this Panel-only fix, existing working Restic nodes require no reinstall. To receive the current upstream Wings fixes too, follow [INSTALL_WINGS.md](INSTALL_WINGS.md) for the separate rc.3 bundle, one node at a time.

1. Keep protected Panel database/APP_KEY and node config/key/installer-state backups. Preserve the existing plugin ID and repositories.
2. Import `ibyte-restic-v2.0.3.zip` over the installed plugin through Admin > Plugins. Use Install if offered and enable the plugin. Import exporter 2.0.1 and its Restic addon 2.0.1 over their existing IDs too. Finish all imports and activation before rebuilding the UI registry. The shared scrape key, settings and saved measurements are preserved; this release introduces no new migration.
3. From the Panel directory, as its service user, rebuild Filament's component registry, clear compiled routes/views and gracefully refresh long-lived workers. For the usual installation:

   ```bash
   sudo -u www-data php artisan filament:clear-cached-components
   sudo -u www-data php artisan filament:cache-components
   sudo -u www-data php artisan route:clear
   sudo -u www-data php artisan view:clear
   sudo -u www-data php artisan queue:restart
   sudo systemctl reload php8.5-fpm
   sudo -u www-data php artisan restic:diagnose
   ```

4. Reload the administrator UI and verify both sidebar entries, all three Restic tabs, the exporter settings page and the Restic host's view/edit pages. Filament bypasses its compiled component cache in console mode, so a passing `restic:diagnose` or CLI route listing cannot verify these web pages. Check the existing Prometheus target after the next scrape.
5. Verify each linked node with `restic:diagnose-node HOST_ID NODE_ID`. Compare actual queued operation outcomes when validating backups; fresh CLI readiness does not prove a completed backup or restore. This update never requires reinitializing a repository or discarding keys.

The earlier migration, restore and backend limits in [RELEASE_HARDENING.md](RELEASE_HARDENING.md) remain applicable. For a missing-table repair, follow [INSTALL_PANEL.md](INSTALL_PANEL.md); do not reset or roll back the database to repair installation.
