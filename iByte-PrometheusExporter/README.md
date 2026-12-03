# iByte Prometheus Exporter

Native, read-only metrics for every Pelican node and game server. One administrator page manages a bearer scrape key; one endpoint serves cached metrics. No Panel core edits, database migrations or Wings changes.

## Install

1. Build or download the plugin ZIP using the [release process](../docs/RELEASING.md).
2. Import and install it through **Admin > Plugins**. Update over the existing plugin ID and keep the current scrape key.
3. Open **Prometheus Exporter** and create a key for first installation. Store it privately on the Prometheus host.
4. Configure your Panel scheduler and Prometheus using [the installation guide](docs/INSTALLATION.md).

## Reference

- [Monitoring examples and Grafana dashboard](monitoring/)
- [Metric definitions](docs/METRICS.md)
- [Addon contract](docs/ADDONS.md)
- [Testing and limits](docs/TESTING.md)
- [Changelog](CHANGELOG.md)

Collection polls stock Wings HTTPS APIs every five seconds while a key is active. Scrapes read the cache; they never call Wings. Revoke the key to stop collection and reject scrapes. Wings disk measurements have their own cache freshness.
