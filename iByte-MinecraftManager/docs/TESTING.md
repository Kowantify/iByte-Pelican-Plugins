# Testing

Run deterministic checks from this project:

```bash
php scripts/lint.php
php scripts/test.php
php scripts/package.php --candidate
php scripts/scan.php
```

Native Panel fixtures and focused test scripts cover catalog access, migrations, scheduler, node metadata, direct installation and rendered state. They require the fixture bootstrap described by the scripts. Numbered regression filenames identify the change that introduced coverage; they are reusable tests, not separate release procedures.

## Validation boundaries

The current direct-download engine delegates payload transfer/extraction to stock Wings. The Panel validates metadata, expected size, paths and completion; published digests remain expected metadata. Full-payload checksum verification is not implemented. Failed or cancelled installs can retain partial files/startup changes; no automatic rollback guarantee is made.

Earlier browser/provider/game-startup runs cover earlier implementations. Recent focused fixtures and syntax checks do not establish current game boot or arbitrary server-pack acceptance. In particular, wrapped server-pack installation and startup still need an authorized functional test.

Before releasing engine changes, exercise disposable software/mod/plugin/modpack installation, game startup, permissions, interrupted downloads, worker recovery and external file-write conflicts. Test actual supported database/queue combinations separately. Retain fresh reports as ignored fixture output or CI artifacts, not committed release-status dumps.
