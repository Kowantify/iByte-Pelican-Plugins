# Security and operating limits

The addon isolates Restic execution behind authenticated Wings routes. Paths derive from approved profiles and server identity, never arbitrary browser paths. Native permissions, root-admin reauthentication, repository generation and location checks, private state and active-operation guards remain required.

## Data and credentials

Preserve complete repositories, private node profiles/state, the Panel database and its original APP_KEY. The Panel stores recovery credentials encrypted; possession of both database and APP_KEY can expose retained repositories. Recovery kits contain secrets and must stay private. Ordinary metrics, operation summaries and customer APIs must not disclose credentials.

Downloads are decrypted archives. Treat downloaded data as confidential. Keys not captured before losing a node cannot be reconstructed.

## Restore and destructive operations

Production restore remains gated: the native public adapter contract and complete fencing of competing Files/SFTP/upload writers are not established. Isolated restore/rollback tests do not prove production writer safety.

Unresolved jobs and restore journals block upgrades or conflicting work. Preserve those records and reconcile the original operation; never delete journals to force progress. Explicit whole-repository deletion requires root/password approval and intentionally destroys locked, unknown or corrupt local snapshots. Stop external writers first. Physical S3 destruction and automatic repository relocation are unsupported.

Retained maintenance is opt-in. It does not automatically expire snapshots or remove repositories. A completely stopped Panel cannot deliver its own failure notifications.

## Acceptance limits

Linux AMD64 helper/router fixtures and two authorized node upgrades were checked with Wings rc.4. The unchanged engine also has earlier disposable real-Restic coverage. No fresh full backup/restore lifecycle was run for the installer/documentation cleanup. ARM64 runtime, remote S3 lifecycle, MariaDB/Redis races, power-loss durability and distributed transfers need dedicated acceptance.

Historical dependency reports apply to their exact old locks and binaries. They are not current vulnerability assessments. Re-run Composer and Go vulnerability audits for every release candidate; unresolved findings must be recorded and evaluated before publication. No clean dependency audit is asserted by this cleanup.

See the repository [security policy](../../SECURITY.md) and [testing guide](TESTING.md).
