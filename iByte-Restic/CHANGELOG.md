# Changelog

## Unreleased

- Consolidate operator/developer documentation and the repository release process.
- Use the node installer's shared build path for local addon builds against latest published Wings.
- Allow a longer bounded startup window before installer health rollback.

## Wings installer — 2026-12-02

- Download latest published non-prerelease Wings and the public Restic patch anonymously.
- Resolve source commits, verify the Go toolchain and retain newer upstream dependencies.
- Support fresh/stopped nodes, existing private profiles and atomic installation with authenticated health checks and rollback.
- Refuse upgrades during active saved jobs or unresolved restore journals.
- Validate seven disposable installer cases and native Linux helper/router tests.
- Complete two authorized AMD64 node upgrades to Wings rc.4 with unchanged Restic profiles.

## Panel 2.0.3

- Support compatible Panel 1.x upgrades through native manifest ranges and runtime service checks.
- Validate nodes by authenticated identity, protocol and operation capabilities rather than exact release labels.
- Document web component-cache rebuilding for missing admin pages/sidebar entries.

## Panel 2.0.2

- Add process-specific binding diagnostics for long-lived worker and PHP-FPM conflicts.

## Panel 2.0.1

- Detect native PHP interfaces correctly during compatibility checks.

## Panel 2.0.0

- Package the native Restic backup host, retention, storage reporting and encrypted recovery inventory.

Earlier preview implementation notes and release reports remain in Git history. See [security and limitations](docs/SECURITY.md) for the current operating envelope.
