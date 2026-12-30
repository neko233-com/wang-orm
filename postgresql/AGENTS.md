# wang-orm-postgresql agent guidance

- Load [the scoped skill](.agents/skills/wang-orm-postgresql/SKILL.md). This optional package must be installed with its ORM root at one exact public snapshot and the explicitly reviewed driver commit.
- Do not accept user-provided SQL or mutable statement descriptors at the executing boundary. Keep caller's single-owner connection and transaction policy explicit; no replay on unknown outcome.
- Use local synthetic tests during development, real disposable databases only when resources permit. No credentials/logs, user DB, or GitHub Actions.

<!-- wang-cwang-policy:v2 -->
## Native dependency policy

- Default validation and final acceptance for every official Wang library/feature, including optional TLS, H2, H3 and QUIC, require explicit `CWANG=0` with compiler-shipped verified target providers. No user-installed external archive, native library or C toolchain for official features. Prefer only affected VM/WBC or supported stock native tests.
- Never silently set `CWANG=1` or retry using a hosted toolchain after a stock failure. Unset transitional behavior or a link-only artifact is not proof of stock native execution. Report unsupported targets and actual gaps honestly.
- `CWANG=1` is restricted to an explicitly selected user-supplied foreign C ABI, dynamic library or external provider. Current official adapters that still need a separately supplied archive may have explicitly selected `CWANG=1` transitional compatibility receipts only; this is not final/default acceptance. Keep exact pins and do not broaden runtime/platform claims.
<!-- /wang-cwang-policy:v2 -->

Canonical PascalCase current source: `Orm`, `Pg`, `Mysql`, explicit `OrmAdapter` for one selected driver child. Preserve Git origin/subdir and exact application pins; no retired alias. Current PG96b3be1 and MySQLdd07b3 exact source, strict retirement19f2689 CWANG=0 primary VM15/15 root + adapter4/4 each and independent local PG/MySQL wire shape VM/native actual. Root API88/15 regenerated, no live DB qualification. Historical receipts stay version-bound.
