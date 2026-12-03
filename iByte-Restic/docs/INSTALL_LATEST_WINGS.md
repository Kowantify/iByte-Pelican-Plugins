# Install or update Wings with Restic

Run this on the Wings node:

```bash
curl -fsSL https://raw.githubusercontent.com/Kowantify/iByte-Pelican-Plugins/main/iByte-Restic/install-wings.sh -o install-wings.sh
sudo bash install-wings.sh
```

The script does three things:

1. Downloads the latest published, non-prerelease Wings release and the current Restic patch source from `Kowantify/iByte-Pelican-Plugins`, anonymously over HTTPS.
2. Applies the routing patch, builds and atomically installs Wings with Restic, preserving existing configuration, credentials and repositories. It automatically downloads a checksum-verified Go compiler and retains the previous daemon for rollback.
3. Checks the installed version, starts the configured service and verifies the authenticated Restic readiness endpoint. A failed health check restores the previous daemon.

No `git clone`, `gh auth login`, GitHub token, release tag, ZIP, manual Go install or `--allow-preview` is needed. On Debian/Ubuntu, missing download/build prerequisites are installed automatically. ARM64 and AMD64 select their native toolchain automatically. The public repo is `Kowantify/iByte-Pelican-Plugins`; the retired `Kowantify/Restic-Wings` URL returns 404 and can cause Git to ask for credentials.

An existing Wings service can be stopped before installation. Existing private Restic configuration supplies the node identity automatically. Active Restic jobs and unresolved restore journals block replacement until they finish or are resolved; they are never deleted to force an update. A repeated run that builds the same daemon preserves the actual prior binary and does not restart an already-running unchanged daemon.

## First installation

An empty machine needs no existing Wings binary or service. The installer places the patched binary and creates the systemd unit. Add the normal node configuration from Pelican to `/etc/pelican/config.yml`, then run:

```bash
sudo bash install-wings.sh --node-id NUMBER
```

Replace NUMBER with the Panel's numeric node ID. This one-time option creates the private Restic profile; existing nodes do not need it. Docker and the normal Panel-issued node configuration are required to run Wings. The installer cannot invent Panel credentials. With no node configuration yet, the installed binary is version-verified and the service is left stopped for configuration.

## Rollback

```bash
sudo bash install-wings.sh --rollback
```

This restores the previous saved daemon without downloading from GitHub. Current and rollback digests must still match installer state. Configuration, keys and repositories remain intact. The older offline installer's `--rollback` has different semantics; use the same entry script that performed the update.

## Verification and release selection

The installer records the exact upstream tag/commit, patch-source commit and installed binary SHA-256 in `/var/lib/ibyte-restic-installer/latest-release.json`. Build output is kept in its private `latest-build.log`; Go tools/modules are cached under `/var/cache/ibyte-restic` to speed later updates.

The upstream selection is GitHub's `releases/latest` channel, with draft/prerelease flags rejected. As checked on 2026-12-02, that release is `v1.0.0-rc.4`; the tag still contains RC even though upstream marks it as its current published release. A future release is resolved on every run. A source/API incompatibility fails before replacing the installed daemon instead of silently falling back to an older release or installing unpatched stock Wings.

Seven disposable installer scenarios and the native Linux helper/route suites are recorded in [the validation evidence](evidence/latest-source-installer-2026-12-02.txt). Fresh-service tests use mocked systemd/compiler/downloads; an empty production machine and full restore acceptance are separate from those fixtures. Existing [release hardening limits](RELEASE_HARDENING.md) remain applicable.
