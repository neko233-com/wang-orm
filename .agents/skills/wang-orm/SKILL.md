---
name: wang-orm
description: "Build metadata-driven SQL, exact typed bound CRUD and additive migration planning."
---

<!-- wang-library-agent-skill:v1 -->
# wang-orm

Use the exact package API, not a guessed standard-library equivalent.

- Package: `wang-orm`, manifest version `0.1.0`, entry `src/Lib.wang`.
- Source revision: `2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3` (reviewed source, not a release tag).
- Catalog source evidence: `3ac6a9e37fb250b45da966ccd402ac8394c30d7f` (historical proof may differ from the source revision).
- Declared dependency aliases: none. Preserve a checked lock and the configured shared cache.
- Read `wang.toml`, `src/Lib.wang`, and `README.md` before implementing a consumer; exact signatures and limitations live there. Relative imports are case-sensitive.
- For a new consumer, the named-ref descriptor is `Orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }` under `[dependencies]`. Verify the resolved commit against the source you reviewed and retain its exact lock. Import with `import Orm;`. Do not silently update an existing lock.

## Choose the API

`NewEntity`, `AppendColumn`, `PlanAddOnly`, `BuildBoundInsert`, `BuildBoundUpdate`, `BuildBoundDelete`, `BuildTypedInsert`, `BuildTypedUpdate`, `BuildTypedFindByPk`, `BuildTypedDelete`, `TypeInt16`, `TypeInt32`, `TypeInt64`, `TypeBoolean`, `TypeText`, `TypeBytes`, `TypeDecimal`, `NullValue`, `BytesValue`, `DecimalValue`, `TypePostgreSqlTimestamp`, `TypePostgreSqlTimestampWithTimeZone`, `TypePostgreSqlUuid`, `PostgreSqlTimestampValue`, `PostgreSqlTimestampWithTimeZoneValue`, `PostgreSqlUuidValue`, `PostgreSqlUuidBytesValue`

- AppendColumn mutates owned metadata efficiently. Legacy AddColumn returns an independent snapshot.
- Pass bound SQL and parameter list separately to a real driver; no value interpolation for untrusted data.
- Typed CRUD uses complete exact column BindingType schema and TypedValue factories; TypeInt16/32/64, Boolean, Text, Bytes, Decimal precision/scale and explicit NullValue. Check Ok, typed order, detached Data; never interpolate values or trust arbitrary user SQL. Input schema must agree with actual database columns.
- PG/MySQL codecs have independent exact source wire-byte fixture WANG_GATE_COMPILER=wang python3 -B integration/CheckDriverShape.py using existing reviewed driver checkouts; no DB execution.
- Optional same-repo postgresql/mysql children accept typed CRUD inputs only and call exact bounded drivers. Install child/root same immutable v3 snapshot plus reviewed driver; actual cold nested list/VM/native4/4 each, locks unchanged. Real disposable PG temporal/UUID and MariaDB typed CRUD/rollback verified independently; use RunInstalledAdapterTest.sh <root exact pin> <PG exact pin> <MySQL exact pin>.
- PostgreSQL-only types preserve finite naive/UTC int64 microseconds since 2000-01-01 and canonical UUID text/raw16, no conversion. Entire MySQL/SQLite schema containing them rejects, even unused/null. PG FindByPk verifies new-kind result names/OIDs/nullability; fail close on mismatch. RunPgTemporalCrud.sh only own disposable local PG.
- MySQL FindByPk validates ordered column name/type/signed/nullability and every cell, including empty results; DECIMAL precision/scale exact, bytes/text limits and boolean0/1. DML affects at most one row (INSERT exactly1), mismatch closes with observed count and UnknownOutcome, never replay or promise rollback. RunMysqlTypedCrud.sh only own disposable MariaDB.

## Boundaries

- Root has no executing adapter or DB dependency; optional postgresql/mysql children implement bounded typed CRUD, actual synthetic protocol and scoped real PG temporal and MariaDB typed CRUD/rollback; no production DB guarantee. Legacy literal CRUD only trusted values. Typed plan max128 params,64KiB each raw bytes/text,512KiB budget; no implicit numeric/text coercion, DDL introspection, arbitrary SQL, SQLite wire or production platform claim.

## Local validation

- Start with `wang check .`; run only the affected existing test group(s): `tests/Orm.test.wang`, `tests/TypedOrm.test.wang`.
- Example from repo root: `wang test tests/Orm.test.wang --strict -j 1` and `wang test tests/Orm.test.wang --strict --native -j 1`. These are commands, not new verification receipts. Use only the changed test group during development; use explicit synthetic/local service fixtures and remove only owned scratch processes/files.
- If the checked compiler or dependency rejects older syntax, migrate intentionally with tests; never disable ownership to hide a diagnostic. Do not claim TLS, live service, platform or production acceptance beyond actual evidence.

- Exact current canonical source 2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3; strict retirement19f CWANG=0 root VM15/15 + both local adapter4/4 and independent driver wire VM/native PASS, exact PG96b3be1/MySQLdd07b3. No live DB claim.
