# Recovery and retained repositories

The root-only **Restic Backups > Administrative** inventory survives deletion of native server/user rows. Search saved server, owner, node and host metadata to identify a repository. Names are searchable metadata; UUIDs and captured locations establish identity.

## Preserve recovery material

Keep complete repositories, private node profiles/state, captured credentials, the Panel database and its original APP_KEY. Repository key files and passwords are both required. Credentials never captured before losing the node cannot be reconstructed.

New server repositories use independent random passwords. Existing shared-profile repositories use an escrow-acknowledged key upgrade; preserve its journal and original wrapper until completion. Unexpected external location or credential changes fail closed.

## Reveal and export

Open **View keys**, **Key history** or **Download recovery kit** and confirm the current Panel password. Grants are short-lived, actor/repository-bound and single-use. HTTPS is required. Historical keys retain their captured locations/generations; they only unlock copies containing the corresponding key wrappers.

Recovery-kit base64 fields are encoded secrets, not encrypted attachments. Store kits privately. Never put them in this public repository, ordinary logs or support issues.

## Retained server data

A normal protected delete/transfer prepares a fresh locked backup, verifies completion and requires the native confirmation flow. A free quota slot is required; preparation does not evict the prior recovery point. Older locked snapshots, pending work or uncertain escrow can block the transition.

Transfers do not relocate repositories. Destination backups use a separate node identity and repository/key. Original-node retained maintenance/export remains available when that node and its approved profile are reachable. Saved key history remains readable when the node is offline.

Use **Export backup files** for supported retained snapshot archives. Links are password-confirmed, actor-bound and single-use; Panel streams decrypted files. A recovery kit supports manual recovery into a separate empty directory. Neither path automatically recreates servers or adopts arbitrary old Pterodactyl repositories.

## Cleanup choices

**Remove Panel records** or **Remove stale Panel record** removes metadata without node I/O, including explicitly approved locked/pending records. It retains credentials/history and unresolved restore protection. It does not cancel node jobs, delete storage or prove a snapshot is absent.

**Delete entire repository** permanently destroys the approved local repository, including locked, unknown or damaged snapshots. It requires root/password confirmation and a reachable matching node/profile/location, safe filesystem roots and no conflicting addon work. Stop external writers first. Physical S3 destruction is unsupported.

After verified local deletion, native creation can prepare a new generation/key on the same host. Prior keys/locations remain in history. Stale jobs cannot be applied to the new generation.

Uncertain or interrupted operations require reconciliation of their original identity. Never delete journals, regenerate passwords or wipe repositories to clear an error. See [security limits](SECURITY.md) and [troubleshooting](TROUBLESHOOTING.md).
