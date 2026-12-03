# Changelog

## Unreleased

- Improve Forge runtime handling and provider optional/server-pack selection.
- Show dedicated CurseForge server-pack availability.
- Normalize supported wrapped server-pack directories without accepting arbitrary scripts.

These local development changes require their focused regressions and functional server-pack/startup acceptance before release.

## 2.0.0

- Provide native software, package and modpack management through stock Wings.
- Use direct provider transfers and bounded metadata operations.
- Preserve existing worlds/configuration and unrelated untracked files.
- Report partial failure honestly; backups remain advisory and full-payload hash verification is not implemented.

Earlier preview notes and detailed reports remain in Git history. [Testing](docs/TESTING.md) records the current validation boundaries.
