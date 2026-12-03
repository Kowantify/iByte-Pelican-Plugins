# Installation and operation

Import and install the plugin ZIP through **Admin > Plugins**. Keep existing settings when updating. The manifest declares Panel compatibility.

## Scraping

Create a scrape key in **Prometheus Exporter**. Save it in a private token file on your Prometheus host and use authorization.credentials_file in the [example configuration](../monitoring/prometheus.example.yml). Scrape HTTPS /ibyte-prometheus-exporter/metrics on the Panel.

Keep the ordinary Panel scheduler running every minute; Laravel's sub-minute scheduler drives five-second collection. Multi-host Panels need shared plugin storage and a lock-capable shared cache. Scrapes read cached measurements and do not multiply Wings requests.

Validate Prometheus configuration with promtool, reload it, and confirm target health. Import [the Grafana dashboard](../monitoring/dashboard.json) and choose your Prometheus data source. [Monitoring setup](../monitoring/README.md) provides a separate example stack.

## Update and missing sidebar entries

After imports and activation, run from the Panel directory:

```bash
sudo -u www-data php artisan filament:clear-cached-components
sudo -u www-data php artisan filament:cache-components
sudo -u www-data php artisan route:clear
sudo -u www-data php artisan view:clear
sudo -u www-data php artisan queue:restart
sudo systemctl reload php8.5-fpm
```

Use your actual service user and PHP unit. Verify the sidebar/settings page in a web request with component caching enabled. A working CLI collector or scrape does not prove the admin registry is current.

The plugin has no SQL migrations. Disabling it stops its route/collection; Prometheus history and Grafana remain external.
