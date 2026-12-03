# Contributing

Make changes against the maintained source directory listed in the [development guide](docs/DEVELOPMENT.md). Keep each pull request focused and explain the problem, resulting behavior and checks performed.

## Change requirements

- Preserve native Panel authorization, tenancy and CSRF protection.
- Keep credentials, private configuration, recovery kits, database exports and production identifiers out of source, fixtures and reports.
- Use disposable environments for destructive and failure-path tests.
- Preserve queued class names, operation history, keys and repositories during upgrades.
- Document meaningful behavior changes in the affected project's changelog and operating guide.
- Add regression coverage for behavior that could lose data, weaken authorization or misreport completion.

## Documentation

Keep current instructions in the project README and focused guides. Put release changes in the changelog; keep raw logs, screenshots, generated packages and temporary investigation notes outside Git. Git history retains superseded implementations and reports.

Describe validation by scope: syntax, deterministic fixtures, native integration, browser acceptance and real node checks are separate evidence. Do not present an older test run as acceptance of changed code.

## Review

Run [the relevant checks](docs/DEVELOPMENT.md), inspect the exact diff and follow [the security policy](SECURITY.md) before publication. Changes to backup deletion, restore, identity or installer rollback require explicit failure-path verification.
