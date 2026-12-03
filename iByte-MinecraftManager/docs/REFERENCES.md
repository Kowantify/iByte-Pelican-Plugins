# Integration references

Use primary upstream sources when changing provider, Panel or Wings integration:

- [Pelican Panel](https://github.com/pelican/panel) and [Wings](https://github.com/pelican/wings): native plugin import, permissions, queue/scheduler, file pulls, extraction and startup services.
- [Pelican plugin documentation](https://pelican.dev/docs/panel/advanced/plugins/).
- [Modrinth API](https://docs.modrinth.com/api/): exact project/version identity, server environment, file metadata and dependencies.
- [Modrinth pack format](https://support.modrinth.com/en/articles/8802351-modrinth-modpack-format-mrpack): runtime dependencies and override precedence.
- [CurseForge API](https://docs.curseforge.com/): project/file identity, server-pack availability and bulk lookups.
- [MCJars](https://mcjars.app/): supported runtime discovery and exact installation recipes.

Recheck actual source/response shapes for the versions under test. Compatibility metadata records fixture baselines; old source inspection or provider captures do not establish current runtime acceptance.

Wings handles payload transfer/extraction. Provider hashes remain expected metadata; the current engine has no full-payload hashing pass or automatic rollback guarantee. See [testing](TESTING.md) and [installation recovery](INSTALLATION-RECOVERY.md).
