# iByte Pelican Plugins

Native [Pelican Panel](https://pelican.dev) plugins maintained by iByte Hosting.

| Project | Purpose |
| --- | --- |
| [Restic](iByte-Restic/) | Native backup storage, retention and recovery; includes the Wings addon installer |
| [Prometheus Exporter](iByte-PrometheusExporter/) | Authenticated, read-only Panel and Wings metrics |
| [Restic Metrics Addon](iByte-PrometheusExporterAddon-Restic/) | Adds saved Restic storage measurements to the exporter |
| [Minecraft Manager](iByte-MinecraftManager/) | Minecraft software, mods, plugins and modpacks through stock Wings |
| [Egg Changer](iByte-EggChanger/) | Resource-based egg eligibility and backup-first reinstall switches |

## Installation

Each project README covers requirements and setup. Panel plugins install through **Admin > Plugins > Import > Install**. Import updates over the same plugin ID; preserve configuration and data.

Installable ZIPs are generated from source. [Release instructions](docs/RELEASING.md) explain package builds and versioned GitHub releases. Generated packages and test reports do not belong in the source tree.

For Wings with Restic, use the [node installation guide](iByte-Restic/docs/INSTALL_WINGS.md). The installer selects the latest published, non-prerelease Wings release on every run.

## Development

- [Contributing](CONTRIBUTING.md): change and review expectations
- [Development guide](docs/DEVELOPMENT.md): source layout and checks
- [Release guide](docs/RELEASING.md): versioning, packaging and publication
- [Security](SECURITY.md): reporting and release security checks

Plugin manifests are the source of truth for versions and Panel compatibility. Compatibility metadata records validation targets; it is not a promise that every supported configuration has been tested.

## License

MIT, copyright iByte Hosting. Each project includes its license. Upstream dependencies retain their own licenses.
