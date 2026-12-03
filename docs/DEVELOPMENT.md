# Development

## Maintained source

| Project | Source | Checks |
| --- | --- | --- |
| Restic Panel | [panel-plugin](../iByte-Restic/panel-plugin/) | [Testing](../iByte-Restic/docs/TESTING.md) |
| Restic Wings | [wings-addon](../iByte-Restic/wings-addon/) | Same Restic testing guide |
| Prometheus Exporter | [panel-plugin](../iByte-PrometheusExporter/panel-plugin/) | [Testing](../iByte-PrometheusExporter/docs/TESTING.md) |
| Restic Metrics Addon | [panel-plugin](../iByte-PrometheusExporterAddon-Restic/panel-plugin/) | [README](../iByte-PrometheusExporterAddon-Restic/README.md) |
| Minecraft Manager | [plugin](../iByte-MinecraftManager/plugin/) | [Testing](../iByte-MinecraftManager/docs/TESTING.md) |
| Egg Changer | [project root](../iByte-EggChanger/) | [Testing](../iByte-EggChanger/docs/TESTING.md) |

Use PHP 8.5 with ZIP, mbstring, intl and SQLite extensions for development fixtures. Node integration tests additionally require the corresponding upstream fixture and its dependencies. Source acquisition scripts use explicit fixture revisions for reproducibility; runtime compatibility is a separate contract.

## Repository checks

From the repository root:

```bash
php scripts/check-repository.php
bash iByte-Restic/scripts/test-latest-installer.sh
```

The first command checks tracked PHP syntax, manifests and relative Markdown links. The second uses mocked downloads and systemd in disposable directories. It does not touch a real node or prove runtime behavior.

The root GitHub workflow runs these checks, Minecraft's deterministic suite and candidate archive scan, Egg Changer eligibility tests and a source/history secret scan. Native Panel, browser, game startup and distributed backup acceptance require their dedicated fixtures and are not implied by CI.

## Build Wings from local changes

On Linux with curl, git, jq and standard archive tools:

```bash
bash iByte-Restic/wings-addon/scripts/build-wings-restic.sh
```

The shared installer build path selects the latest published Wings, applies your local addon sources and downloads a checksum-verified Go toolchain. Outputs, build receipt and compiler cache stay under the project's ignored .build/wings directory. It does not update the running daemon. Node installation uses the separate public entry point documented in the [operator guide](../iByte-Restic/docs/INSTALL_WINGS.md).

## Generated files

Use .build for local fixture/build state and dist for distributable ZIPs. Test scripts may write docs/evidence as ignored output. Keep CI reports as workflow artifacts, not committed status snapshots. Retain reusable test inputs in fixture directories.
