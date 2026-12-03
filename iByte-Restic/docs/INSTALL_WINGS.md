# Update Wings while keeping Restic

For the current one-command installation/update flow, use [INSTALL_LATEST_WINGS.md](INSTALL_LATEST_WINGS.md). It anonymously fetches the latest upstream source and Restic patch, builds, installs and checks health, including stopped/fresh installations. The rest of this page describes the earlier immutable rc.3 offline delivery.

## Historical rc.3 offline delivery

The latest published Pelican Wings release checked on 2026-11-19 is [v1.0.0-rc.3](https://github.com/pelican/wings/releases/tag/v1.0.0-rc.3), commit `b32b813ac79bcddfb873cd27d959148aebd457ed`. Its name still denotes a release candidate. This delivery compiles the existing Restic protocol 1 addon into that upstream release with Go 1.27.4 and the existing x/net v0.60.0 security dependency patch.

Use [the rc.3 Wings bundle](../release/ibyte-restic-wings-v1.0.0-rc.3-v3.0.0-preview.2.zip), or copy the entire [rc.3 installer folder](../release/Wings%20Installer%20v1.0.0-rc.3/). The previous rc.1 delivery remains available for reference. A normal upstream Wings binary omits `/api/restic`; installing it over this addon stops Restic operations. Monitoring uses the stock Wings API and needs no Wings addon of its own.

## Before updating one node

1. Update the Panel plugin to 2.0.3 or newer. The exporter and Restic metrics addon are 2.0.1. Their manifest range is `^1.0.0-rc.2`; changing compatible Panel versions does not require another package release.
2. Wait for active backups, restores, transfers and repository maintenance to finish. Temporarily avoid starting new work on that node during the daemon restart. Upgrade one node and verify it before proceeding to the next.
3. Keep a protected backup of the node configuration, private Restic profiles and installer state. Preserve `/etc/pelican`, `/var/lib/ibyte-restic-installer`, repositories and keys. The installer also saves the current daemon before replacement.
4. Check the actual Wings unit with `systemctl show wings --property=ExecStart --value`. The defaults are service `wings` and native config `/etc/pelican/config.yml`; supply `--service UNIT --config FILE` consistently if your installation uses other values. The installer detects the executable from that unit.

## Install the copied bundle

Copy the ZIP to the Wings machine and extract it into a new directory, or copy the complete installer folder including `payload/`. Open a terminal in the extracted `Wings Installer` folder:

```bash
bash install.sh --verify-only
sudo bash install.sh --allow-preview --node-id NODE_ID
```

Replace `NODE_ID` with that machine's Panel node ID. Run this on the Wings machine. A separate Panel host does not receive a Wings binary. Both amd64 and arm64 payloads are included and selected automatically. No compiler, GitHub credentials, manual digest or network download is required.

The existing installer still requires `--allow-preview`; this does not establish new production restore acceptance. It checks pinned payload digests, accepts official stock rc.1/rc.2/rc.3 or the managed binary recorded in installer state, preserves config/profiles/data, deploys atomically, checks authenticated addon health and restores the previous daemon on a failed startup. Unknown/custom or externally replaced binaries are refused. A newly published upstream release cannot invalidate the selected verified bundle.

## Verify before proceeding

On the Wings node, use the executable shown by the unit if different from the standard location:

```bash
sudo /usr/local/bin/wings version
sudo systemctl is-active wings
sudo journalctl -u wings --since '5 minutes ago' --no-pager
```

Expect `1.0.0-rc.3+ibyte.3.0.0-preview.2` and an active unit. The addon label remains unchanged because its engine and protocol are unchanged.

On the Panel machine, from the Panel installation directory:

```bash
sudo -u www-data php artisan restic:diagnose
sudo -u www-data php artisan restic:diagnose-node HOST_ID NODE_ID
```

Expect Panel readiness, node protocol 1, recovery support and the original profile mapping. Confirm the existing Prometheus target is up and the node collection succeeds. Verify an operator-approved backup through the normal UI before upgrading the next node; a readiness response alone does not establish a completed backup or restore.

## Revert this update while retaining the previous Restic addon

From the same copied installer folder:

```bash
sudo bash install.sh --allow-preview --node-id NODE_ID --rollback-previous
```

This verifies both the current managed binary and the saved previous binary's digest, then restores that previous addon and updates installer identity. It preserves configuration, repositories and keys. Use any custom `--service` / `--config` options again. Check the service and Panel node diagnosis afterwards.

The separate `--rollback` / `--uninstall` action restores the original pre-addon stock daemon. That action removes Restic API availability while retaining its data, so it is not the usual way to revert this rc.3 update. Do not erase installer state or reinitialize repositories to resolve a failed upgrade.

## Build and verification record

The isolated route-registration and dependency patches are in [wings-addon/patches](../wings-addon/patches/). [build-wings-restic.sh](../wings-addon/scripts/build-wings-restic.sh) pins the official rc.3 commit. After a build, [package-wings-update.php](../scripts/package-wings-update.php) produces this separate delivery and checks the unchanged private Restic runtimes.

See [the dated compatibility evidence](evidence/upgrade-compatibility-2026-11-19.txt) for exact validation layers. The rc.3 binaries were built for both architectures; Linux route and helper fixtures ran without production node access. A new production Wings installation, ARM64 runtime and full restore acceptance were not performed in this change. Existing [release hardening limits](RELEASE_HARDENING.md) continue to apply.
