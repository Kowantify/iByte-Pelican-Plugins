# Testing

The exporter has deterministic normalization tests and dedicated native Panel, transport and monitoring fixtures.

- Run tests/normalizer.php with PHP for allocation, unit and field-normalization checks.
- tests/panel.php requires a prepared native Panel fixture.
- tests/transport.py exercises real TLS sockets, bounded responses, deadlines and redirects.
- The monitoring scripts require a disposable Prometheus/Grafana setup; validate exposition with promtool and dashboard queries against actual metrics.
- Verify the admin page and sidebar through web requests with Filament component caching enabled. Successful CLI collection does not establish UI registration.

Earlier native import, two-node HTTPS collection, key rotation/revocation and Prometheus exposition checks passed. The Panel compatibility update resumed an existing scrape. They do not establish every future dependency or node combination.

Remaining acceptance includes scheduler persistence across restarts, multi-host cache behavior, broader TLS configurations and a Grafana browser walkthrough. Metrics collection remains read-only. Keep fresh test output outside Git.
