# Restic Metrics Addon

Adds the saved repository statistics from **Restic Backups > Stats** to the base Prometheus Exporter's existing scrape. It reads Restic tables and cached measurements only; it never contacts nodes or writes backup data.

## Install

1. Install and enable iByte Prometheus Exporter, and create its scrape key.
2. Install iByte Restic with its tables and repository measurements.
3. Import and install this addon's ZIP through **Admin > Plugins**.

The existing exporter scrape receives the extra families automatically. No extra key, admin page or scrape job is required. An optional separate endpoint is available at /ibyte-prometheus-exporter-addon-restic/metrics using the same bearer key. Disabling the parent exporter makes this addon inert.

## Metrics

All families use the ibyte_pelican_restic_ prefix:

| Suffix | Meaning |
| --- | --- |
| repo_info | Repository identity, server, owner, host, backend, profile and generation |
| repo_file_bytes / repo_files_measured | Measured local repository files and availability |
| repo_blobs_compressed_bytes / repo_blobs_uncompressed_bytes | Referenced unique blob sizes |
| repo_logical_bytes / repo_snapshots | Total restore data and snapshot count |
| repo_compression_ratio / repo_compression_space_saving | Compression measurements |
| repo_measured_timestamp_seconds | Saved measurement time |
| addon_success | Latest collector round success |

Missing measurements are omitted. Values are saved measurements, not real-time filesystem or cloud-billing totals.

Compare the scrape with **Restic Backups > Stats** and confirm addon_success is 1. Verify 401 responses for an invalid key and when the parent is inactive. These checks require a disposable native Panel fixture; no full integration run is implied by documentation cleanup.

See the [release process](../docs/RELEASING.md), [base addon contract](../iByte-PrometheusExporter/docs/ADDONS.md) and [changelog](CHANGELOG.md).
