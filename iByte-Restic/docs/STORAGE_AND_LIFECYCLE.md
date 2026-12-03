# Storage and lifecycle

## Size accounting

Native backup **Size** reports new compressed blob bytes added when that snapshot was created. Logical restore size is separate. Shared data has no permanent snapshot owner: added bytes are not exclusive current usage and do not predict reclaimable space.

Repository statistics distinguish measured local file lengths, referenced compressed/uncompressed blobs, total logical restore data and snapshot count. Local file totals include metadata and unpruned packs; they are not allocated disk blocks. Remote S3 physical/billing usage is unavailable rather than estimated as zero.

Measurements are saved after backup/prune and synchronized through the Panel scheduler. Admin, customer and Prometheus views read those saved values with timestamps; rendering does not run Restic or contact nodes. Unavailable measurements stay unavailable.

## Encryption and downloads

Restic repositories remain encrypted. Native downloads authorize through Panel permissions and an expiring single-use link, decrypt on the assigned node and stream a plaintext archive through Panel. Protect the downloaded archive.

Recovery credentials are stored in private node state and encrypted Panel escrow. Root password-confirmed reveals/kits are separate privileged flows. Preserve complete repository/key files, node profiles/state, the database and original APP_KEY.

## Server deletion and transfer

Protected delete/transfer retains the verified final managed source backup according to the native confirmation flow. It does not relocate the repository. New destination backups use their own identity and key.

Retained repositories can be measured, checked, pruned and exported on their original node. Optional automatic retained maintenance is opt-in and does not expire snapshots or remove repositories. Lost/unreachable source nodes require saved recovery material.

Explicit root-approved metadata cleanup differs from physical repository destruction. See [recovery](RECOVERY.md). [Retention](RETENTION.md) explains quota/bucket policy, and [security](SECURITY.md) records restore, S3 and distributed-lifecycle limits.
