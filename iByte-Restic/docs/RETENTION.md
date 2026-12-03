# Retention

Restic uses native Panel backup permissions, server backup limits, locks and Schedules. It does not introduce a second backup scheduler.

## Count limits

When a full quota requires replacement, the plugin selects an eligible unlocked completed backup through the native delete service. Locked, pending or protected records are not silently evicted. If every copy is protected, creation refuses.

Quota replacement can forget an eligible point before the new backup starts. A later creation failure cannot recover that forgotten point. Lock backups that must survive a failed replacement and keep appropriate independent recovery copies.

## Calendar policy

The native Backups retention control can keep the newest eligible point per configured hourly/daily/weekly bucket. Calendar retention is a rollup policy, not a minimum age before deletion. It does not create missing historical snapshots.

Cleanup recomputes current policy, limits and locks, processes bounded work through the normal queue and skips unsafe pending/uncertain states. A failed backup does not justify cleanup. Review the policy before enabling it if multiple manual snapshots in the same time bucket must remain distinct.

## Forget and prune

Forgetting removes a managed snapshot reference. Pruning reclaims unreferenced repository data separately and can be delayed/coalesced. Shared chunks remain while any retained snapshot needs them. Neither operation is a whole-repository wipe.

Statistics are refreshed after successful backup/prune; cached views show measurement timestamps and warnings. A failed measurement must not invent zero usage or invalidate an already verified backup.

## Verification

Before changing retention behavior, use disposable repositories to test quota replacement, all-locked refusal, bucket boundaries/timezones, late locks, failed creation, interrupted queues and backup/prune contention. Exercise the intended database/queue deployment separately. [Testing](TESTING.md) and [security limits](SECURITY.md) distinguish demonstrated checks from outstanding acceptance.
