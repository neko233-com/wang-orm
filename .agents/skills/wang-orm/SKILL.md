---
name: wang-orm
description: "Build metadata-driven SQL, exact typed bound CRUD and additive migration planning."
---

<!-- wang-library-agent-skill:v1 -->
# wang-orm

Use the exact package API, not a guessed standard-library equivalent.

- Package: `wang-orm`, manifest version `0.1.0`, entry `src/lib.wang`.
- Source revision: `aa738e9b353ce5a11a1e465c450a7c202ddddf67` (reviewed source, not a release tag).
- Catalog source evidence: `aa738e9b353ce5a11a1e465c450a7c202ddddf67` (historical proof may differ from the source revision).
- Declared dependency aliases: none. Preserve a checked lock and the configured shared cache.
- Read `wang.toml`, `src/lib.wang`, and `README.md` before implementing a consumer; exact signatures and limitations live there. Relative imports are case-sensitive.
- For a new consumer, the named-ref descriptor is `orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }` under `[dependencies]`. Verify the resolved commit against the source you reviewed and retain its exact lock. Import with `import orm;`. Do not silently update an existing lock.

## Choose the API

`NewEntity`, `AppendColumn`, `PlanAddOnly`, `BuildBoundInsert`, `BuildBoundUpdate`, `BuildBoundDelete`, `BuildTypedInsert`, `BuildTypedUpdate`, `BuildTypedFindByPk`, `BuildTypedDelete`, `TypeInt16`, `TypeInt32`, `TypeInt64`, `TypeBoolean`, `TypeText`, `TypeBytes`, `TypeDecimal`, `NullValue`, `BytesValue`, `DecimalValue`

- AppendColumn mutates owned metadata efficiently. Legacy AddColumn returns an independent snapshot.
- Pass bound SQL and parameter list separately to a real driver; no value interpolation for untrusted data.
- Typed CRUD uses complete exact column BindingType schema and TypedValue factories; TypeInt16/32/64, Boolean, Text, Bytes, Decimal precision/scale and explicit NullValue. Check Ok, typed order, detached Data; never interpolate values or trust arbitrary user SQL. Input schema must agree with actual database columns.
- PG/MySQL codecs have independent exact source wire-byte fixture WANG_GATE_COMPILER=wang python3 -B integration/CheckDriverShape.py using existing reviewed driver checkouts; no DB execution.

## Boundaries

- No executing ORM adapter/live DB transaction/relational mapping; legacy literal CRUD only trusted values. Typed plan max128 params,64KiB each raw bytes/text,512KiB budget; no implicit numeric/text coercion, DDL introspection, raw SQL interpolation, SQLite wire or production platform claim.

## Local validation

- Start with `wang check .`; run only the affected existing test group(s): `tests/Orm.test.wang`, `tests/TypedOrm.test.wang`.
- Example from repo root: `wang test tests/Orm.test.wang --strict -j 1` and `wang test tests/Orm.test.wang --strict --native -j 1`. These are commands, not new verification receipts. Use only the changed test group during development; use explicit synthetic/local service fixtures and remove only owned scratch processes/files.
- If the checked compiler or dependency rejects older syntax, migrate intentionally with tests; never disable ownership to hide a diagnostic. Do not claim TLS, live service, platform or production acceptance beyond actual evidence.
