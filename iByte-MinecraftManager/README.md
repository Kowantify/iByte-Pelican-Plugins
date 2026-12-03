# iByte Minecraft Manager

Install Minecraft software, mods, plugins and supported modpacks through Pelican Panel and stock Wings. No Wings addon is required.

## Setup

Import and install the plugin ZIP through **Admin > Plugins**. Update over the existing plugin ID. Configure enabled providers and egg access in Minecraft Manager settings; keep the CurseForge API key in its private settings field.

On the server page, use **Software**, **Packages** and **Packs** to review compatible releases, install directly or add them to the queue. Review the selected Minecraft version, loader and required runtime before applying a pack.

## Installation behavior

Downloads and extraction run on Wings. The Panel reads bounded manifest/index JSON and filesystem metadata. Existing worlds/configuration and unrelated untracked files are preserved; managed runtime/mod files may be replaced or retired.

Take a backup first. The reminder is advisory: the plugin does not create or require a backup. Failed/cancelled installations can leave partial files and startup changes. Restore a native backup yourself when needed.

Completion and expected sizes are checked. Published hashes are expected metadata; full-payload checksum verification and automatic rollback are not implemented.

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Installation recovery](docs/INSTALLATION-RECOVERY.md)
- [Testing and acceptance limits](docs/TESTING.md)
- [Provider references](docs/REFERENCES.md)
- [Changelog](CHANGELOG.md)
- [Release process](../docs/RELEASING.md)
