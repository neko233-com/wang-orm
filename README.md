# wang-orm

English | [简体中文](README-CN.md)

Metadata-driven ORM helpers: entity/column metadata, DDL, add-only migration planner and an offline SQL session log. Existing literal CRUD functions are intended for trusted SQL generation only, not untrusted application values.

## Bound CRUD statements

`BuildBoundInsert`, `BuildBoundUpdate`, `BuildBoundFindByPk`, and `BuildBoundDelete` produce `BoundStatement { Ok, Sql, Parameters, Error }` without interpolating values. They support case-sensitive dialect tokens `mysql`, `postgresql`, and `sqlite`, using quoted identifiers and `?` (MySQL/SQLite) or `$1`, `$2`, etc. (PostgreSQL). Parameters are ordered by original column metadata, with the primary key appended last for update. Strings stay exact (including leading zeros, quotes, backslashes and UTF-8); no automatic number/null conversion.

```wang
var entity = orm.NewEntity("users");
entity.AppendColumn("id", "BIGINT", true, true, "");
entity.AppendColumn("name", "TEXT", false, true, "");
var values: Map<string, string> = Map.New();
values.Set("name", "O'Brien");
var statement = orm.BuildBoundUpdate("postgresql", entity, "7", values);
if (statement.Ok) {
    // SQL: UPDATE "users" SET "name" = $1 WHERE "id" = $2;
    // Pass Sql and Parameters separately to an actual bound-parameter driver.
    Io.Println(statement.Sql);
}
```

The descriptor rejects invalid or case-folded duplicate ASCII identifiers, unknown columns, empty inserts/updates, unspecified or composite primary keys for key operations, and primary-key mutation. Identifiers are at most 63 UTF-8 bytes (single table/column identifiers only; no qualified names). Up to 256 columns, 1 MiB per value, 4 MiB combined supplied map values, and 1 MiB key value are supported. No arbitrary raw WHERE clause is accepted by these new APIs.

**Execution is not implemented by this module.** A driver must perform real parameter binding, preserving declared database types. Do not concatenate `Parameters` or replace placeholders manually. Current `wang-mysql` and the checked `wang-pg` source do not expose a verified prepared-statement API for this integration; SQLite integration and live database behavior are not tested here. The existing `Session`/`ExecMigration` are offline logs, not database transactions. The add-only migration planner and legacy literal/DDL helpers still assume trusted metadata/SQL; they are outside the new binding contract.

## Verification

Wang 1.0.9 macOS arm64: `wang test tests -j 1 --strict` and `wang test tests --native -j 1 --strict` each 9/9 passed. Includes exact placeholder/order/Unicode/SQL-injection-shaped data and bad metadata rejection. No real database was contacted.


2026-12-29: canonical Wang `const` declaration migration. Current Mac arm64
compiler passed strict VM/native targeted suites 9/9 each. This receipt
does not add production transport, TLS or cross-platform guarantees.

Strict ownership follow-up: prefer Entity.AppendColumn for direct owner mutation with no snapshot allocation. Legacy AddColumn still appends to its input and returns a detached metadata snapshot rather than a borrowed alias (mutations to the returned entity no longer affect the original). Migration lookup uses indexes, session owns log writes, and parameterized builders return their own local parameter lists. Strict package and producer/consumer check, 9 original plus one isolation VM test and 10 native tests pass. No driver I/O.
