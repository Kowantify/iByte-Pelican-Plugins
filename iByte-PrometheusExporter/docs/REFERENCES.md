# Integration references

Use official [Pelican Panel](https://github.com/pelican/panel), [Wings](https://github.com/pelican/wings), [plugin documentation](https://pelican.dev/docs/panel/advanced/plugins/) and [Prometheus exposition documentation](https://prometheus.io/docs/instrumenting/exposition_formats/) when updating contracts.

The original fixture baseline is recorded in compatibility/versions.json. It is a reproducible source reference, not an exact runtime-version lock.

## Contracts to recheck

- The stock authenticated GET /api/servers response contains sensitive configuration alongside utilization. Export only allowlisted fields.
- Wings CPU absolute values use 100 for one logical core. Memory usage excludes inactive cache where upstream provides it.
- Game-data disk totals can be cached independently; the response does not guarantee a fresh directory scan on every collection.
- Panel allocation units and unlimited values need explicit normalization.
- Owner eager loading requires owner_id in the selected server columns.
- Native scheduling, shared cache locks and plugin activation govern collection.
- The [append-only addon event](ADDONS.md) must preserve the base exposition.

Source inspection, deterministic normalization and real TLS/native collection are distinct validation layers. See [testing](TESTING.md).
