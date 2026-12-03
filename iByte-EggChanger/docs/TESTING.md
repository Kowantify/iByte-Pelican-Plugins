# Testing

Run tests/evaluator.php with PHP for resource eligibility boundaries and package composition. Run tests/lint.sh for packaged PHP syntax, or use the root repository checker.

Native importer/schema and UI checks establish only their exercised paths. The full backup, cleanup, egg change, reinstall and completion-callback lifecycle has not yet been exercised end to end on a disposable node.

Before approving destructive lifecycle changes, prove that backup failure prevents deletion, eligibility/permissions are rechecked, late callbacks cannot invent success and failed/uncertain operations retain their recovery backup and journal. Verify administrator reconciliation after the completion window.

Only server owners can request switches. Delegated subuser policy, cooldowns and automated late-callback catch-up remain future work. Existing allocations, server identity and recovery backups must be preserved.
