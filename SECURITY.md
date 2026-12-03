# Security policy

Do not post credentials, recovery kits or exploitable vulnerability details in public issues. Report privately to the repository owner using GitHub's private vulnerability reporting when available, or an established private contact channel.

## Public repository checks

Before publishing:

1. Review the exact staged diff and package inputs.
2. Scan source and Git history with Gitleaks using the root configuration.
3. Extract generated archives into a disposable bounded directory and scan their contents.
4. Check dependency advisories for the actual candidate versions; record unresolved findings with their scope.
5. Verify that packages exclude private configuration, keys, exports, databases, agent files and local tooling.

Use redacted scanner reports. Fixture credentials must be obvious disposable values. Do not suppress a finding by excluding an entire product, release directory or Git history. If a real secret is exposed, revoke it and coordinate history cleanup; deleting the current file does not remove prior public copies.

## Product boundaries

- Metrics collection is read-only. Node configuration and authentication tokens must never become metrics or labels.
- Administrative actions require root-admin authorization. Customer actions must retain native tenant and permission checks.
- HTTPS and certificate verification remain enabled for secret-bearing transport.
- Restic updates preserve private profiles, keys, journals and repositories. Unresolved restore state blocks destructive work.
- Downloaded Minecraft content is untrusted; preserve path, archive, provider and runtime validation.
- Egg changes require the verified recovery backup before cleanup.

See [Restic security and limitations](iByte-Restic/docs/SECURITY.md) and each project's testing guide for acceptance gaps. A clean secret scan is not a dependency audit or a full security assessment.
