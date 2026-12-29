---
name: wang-orm
description: "Build metadata-driven SQL and bound CRUD descriptors with additive migration planning."
---

<!-- wang-library-agent-skill:v1 -->
# wang-orm

Use the exact package API, not a guessed standard-library equivalent.

- Package: `wang-orm`, manifest version `0.1.0`, entry `src/lib.wang`.
- Source revision: `16201d8abf51e2768d5dc09344f4d335e32c8e6d` (reviewed source, not a release tag).
- Catalog source evidence: `16201d8abf51e2768d5dc09344f4d335e32c8e6d` (historical proof may differ from the source revision).
- Declared dependency aliases: none. Preserve a checked lock and the configured shared cache.
- Read `wang.toml`, `src/lib.wang`, and `README.md` before implementing a consumer; exact signatures and limitations live there. Relative imports are case-sensitive.
- For a new consumer, the named-ref descriptor is `orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }` under `[dependencies]`. Verify the resolved commit against the source you reviewed and retain its exact lock. Import with `import orm;`. Do not silently update an existing lock.

## Choose the API

`NewEntity`, `AppendColumn`, `PlanAddOnly`, `BuildBoundInsert`, `BuildBoundUpdate`, `BuildBoundDelete`, `BuildTypedInsert`, `BuildTypedUpdate`, `BuildTypedFindByPk`, `BuildTypedDelete`

- AppendColumn mutates owned metadata efficiently. Legacy AddColumn returns an independent snapshot.
- Pass bound SQL and parameter list separately to a real driver; no value interpolation for untrusted data. Typed planners use explicit complete column binding schema, exact type/null/decimal/raw bytes and detached parameters; check Ok before dispatch. Existing PG/MySQL codecs have an independent exact wire-byte fixture: WANG_GATE_COMPILER=wang python3 -B integration/CheckDriverShape.py. It does not execute SQL.

## Boundaries

- No executing ORM adapter or actual DB transaction driver/relational mapping. Legacy literal CRUD only for trusted values.

## Local validation

- Start with `wang check .`; run only the affected existing test group(s): `tests/Orm.test.wang`.
- Example from repo root: `wang test tests/Orm.test.wang --strict -j 1` and `wang test tests/Orm.test.wang --strict --native -j 1`. These are commands, not new verification receipts. Use only the changed test group during development; use explicit synthetic/local service fixtures and remove only owned scratch processes/files.
- If the checked compiler or dependency rejects older syntax, migrate intentionally with tests; never disable ownership to hide a diagnostic. Do not claim TLS, live service, platform or production acceptance beyond actual evidence.
