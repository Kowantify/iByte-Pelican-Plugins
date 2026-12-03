# Architecture

Minecraft Manager uses native Pelican plugin pages, permissions, queue/scheduler and startup services with stock Wings file APIs. It ships no Panel core or Wings patch.

## Installation flow

1. Server-side adapters resolve exact provider/project/release identities and produce a reviewed plan tied to the server, profile and policy.
2. Confirmation claims a unique per-server operation slot. The queued worker reauthorizes the actor and checks identity, plan, permissions and stopped-server state.
3. Wings downloads provider payloads into operation-owned temporary locations. Transfers use bounded concurrency; cancellation/failure settles current requests before stopping further work.
4. Pack preparation reads bounded manifest/index JSON and filesystem metadata, resolves supported exact runtime recipes and applies native extraction/moves. Arbitrary bootstrap scripts are not executed on Panel.
5. Managed inventory determines runtime/mod replacements. Existing worlds/configuration and unrelated untracked files are preserved.
6. Startup/image/variables update through native services with approved egg images and current permissions. The operation records its terminal result and releases its slot.

## Data boundaries

The Panel does not routinely read archive bodies, JARs or final file contents. Expected sizes and completion are checked; publisher hashes remain metadata. There is no full-payload hash pass or automatic rollback. Failure can retain partial files and startup changes. The backup reminder is advisory.

Provider API credentials remain private and are not forwarded to artifact hosts. URL, identity, path, size, runtime and native permissions remain enforced. Provider metadata is untrusted and rendered escaped.

The plugin's slot coordinates its own operations; it does not fence all external Files/SFTP/power writers. Leave servers stopped and avoid concurrent edits. Installation completion does not prove Java startup or game health.

## Queue and UI

A dedicated database/Redis queue and minecraft-manager:work command use the existing Panel scheduler. The native default queue does not automatically consume this connection. Worker timeout and reservation lengths must remain coordinated.

Catalog/release browsing stays separate from actual operation state. The authorized child status component reads a bounded progress projection; parent catalog pages do not poll whole journals.

See [testing](TESTING.md), [installation recovery](INSTALLATION-RECOVERY.md) and [integration references](REFERENCES.md).
