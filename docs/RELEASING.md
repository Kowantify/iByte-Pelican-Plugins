# Releasing

Each Panel plugin versions independently. Its maintained plugin manifest supplies the ID, version and Panel compatibility range. Changelogs explain user-visible changes; compatibility metadata records source baselines and the scope of tests performed.

## Prepare

1. Review source, permissions, migrations and upgrade behavior.
2. Run repository checks and the project's relevant integration/failure tests.
3. Bump the manifest for changed package contents. Keep the existing plugin ID.
4. Update the changelog and validation metadata. Do not claim broader acceptance than demonstrated.
5. Follow the [security checks](../SECURITY.md).

Restic's engine version is independent of the Panel package. Do not lock node readiness to an upstream release label: retain authenticated identity, protocol and operation capability checks. The default Wings installer selects upstream's latest published non-prerelease release; a changed routing contract must fail before replacing the installed daemon.

## Package

From the repository root, choose one project:

```bash
php scripts/package-plugin.php iByte-Restic
```

Supported arguments are the five project directory names in the root README. The package tool creates dist/PLUGIN-ID-vVERSION.zip and a SHA-256 file. It uses the manifest, includes the license, excludes tests and local tooling, and verifies ZIP root/entry names. Build from a clean reviewed commit for a release. Existing same-version packages with different bytes are refused.

## Publish

Create a tag in the form PLUGIN-ID-vVERSION, matching that project's manifest exactly. The root release workflow runs the checks, builds that one plugin and publishes the ZIP and checksum as a GitHub release. Never reuse or move a published tag. Corrections need a new version.

Wings source installation does not depend on a GitHub release asset. Keep the public install-wings.sh URL stable. Validate current-source builds and upgrade/rollback behavior before changing its download or installation logic.

## After publication

Verify the downloadable package/checksum, perform an authorized install/update smoke check and record its actual scope. Keep rollback binaries and private configuration on the node; do not publish them. Refresh long-lived Panel workers and PHP, rebuild Filament component caches when needed, and verify admin pages in web mode.
