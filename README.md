# wang-orm

English | [简体中文](README-CN.md)

Metadata-driven ORM helpers: entity/column metadata, DDL, add-only migration planner and an offline SQL session log. Existing literal CRUD functions are intended for trusted SQL generation only, not untrusted application values.

## Bound CRUD statements

`BuildBoundInsert`, `BuildBoundUpdate`, `BuildBoundFindByPk`, and `BuildBoundDelete` produce `BoundStatement { Ok, Sql, Parameters, Error }` without interpolating values. They support case-sensitive dialect tokens `mysql`, `postgresql`, and `sqlite`, using quoted identifiers and `?` (MySQL/SQLite) or `$1`, `$2`, etc. (PostgreSQL). Parameters are ordered by original column metadata, with the primary key appended last for update. Strings stay exact (including leading zeros, quotes, backslashes and UTF-8); no automatic number/null conversion.

```wang
var entity = Orm.NewEntity("users");
entity.AppendColumn("id", "BIGINT", true, true, "");
entity.AppendColumn("name", "TEXT", false, true, "");
var values: Map<string, string> = Map.New();
values.Set("name", "O'Brien");
var statement = Orm.BuildBoundUpdate("postgresql", entity, "7", values);
if (statement.Ok) {
    // SQL: UPDATE "users" SET "name" = $1 WHERE "id" = $2;
    // Pass Sql and Parameters separately to an actual bound-parameter driver.
    Io.Println(statement.Sql);
}
```

The descriptor rejects invalid or case-folded duplicate ASCII identifiers, unknown columns, empty inserts/updates, unspecified or composite primary keys for key operations, and primary-key mutation. Identifiers are at most 63 UTF-8 bytes (single table/column identifiers only; no qualified names). Up to 256 columns, 1 MiB per value, 4 MiB combined supplied map values, and 1 MiB key value are supported. No arbitrary raw WHERE clause is accepted by these new APIs.

**Execution is not implemented by this module.** A driver must perform real parameter binding, preserving declared database types. Do not concatenate `Parameters` or replace placeholders manually. The current checked `wang-mysql` and `wang-pg` sources now expose bounded prepared/binary parameter APIs. The standalone typed fixture below verifies codec compatibility, not an executing ORM adapter, SQLite integration or ORM live database behavior. The existing `Session`/`ExecMigration` are offline logs, not database transactions. The add-only migration planner and legacy literal/DDL helpers still assume trusted metadata/SQL; they are outside the new binding contract.

## Verification

Wang 1.0.9 macOS arm64: `wang test tests -j 1 --strict` and `wang test tests --native -j 1 --strict` each 9/9 passed. Includes exact placeholder/order/Unicode/SQL-injection-shaped data and bad metadata rejection. No real database was contacted.


2026-12-29: canonical Wang `const` declaration migration. Current Mac arm64
compiler passed strict VM/native targeted suites 9/9 each. This receipt
does not add production transport, TLS or cross-platform guarantees.

Strict ownership follow-up: prefer Entity.AppendColumn for direct owner mutation with no snapshot allocation. Legacy AddColumn still appends to its input and returns a detached metadata snapshot rather than a borrowed alias (mutations to the returned entity no longer affect the original). Migration lookup uses indexes, session owns log writes, and parameterized builders return their own local parameter lists. Strict package and producer/consumer check, 9 original plus one isolation VM test and 10 native tests pass. No driver I/O.

## Typed CRUD descriptors

Use `BuildTypedInsert`, `BuildTypedUpdate`, `BuildTypedFindByPk`, or
`BuildTypedDelete` with a trusted `Entity`, a complete exact
`Map<string,BindingType>` (one entry per declared column) and typed values.
The schema is explicit: use `TypeInt16/Int32/Int64`, `TypeBoolean`, `TypeText`,
`TypeBytes`, or `TypeDecimal(precision,scale)`; use the paired `Int16/32/64Value`,
`BooleanValue`, `TextValue`, `BytesValue`, `DecimalValue`, `NullValue`.
`Column.SqlType` remains trusted DDL text, not inferred or introspected
server schema; ensure binding types agree with the real database schema.

```wang
const player=NewEntity("players");
player.AppendColumn("id","BIGINT",true,true,"");
player.AppendColumn("gold","DECIMAL(9,2)",false,true,"");
const schema:Map<string,BindingType> = Map.New();
schema.Set("id",TypeInt64()); schema.Set("gold",TypeDecimal(9,2));
const values:Map<string,TypedValue> = Map.New();
values.Set("gold",DecimalValue("123.40"));
const plan=BuildTypedUpdate("postgresql",player,schema,Int64Value(7),values);
Assert(plan.Ok); // UPDATE "players" SET "gold" = $1 WHERE "id" = $2;
```

The existing bound renderer is the single SQL shape source: it receives
only column-name ordering sentinels, never typed data. Parameter order is
entity column order, followed by the primary key for update, with exact
`TypedParameter.Column`, declared `Kind`, `IsNull`, `Precision`/`Scale` and
independent raw `Data`. Values never enter SQL. Null is distinct from empty
text/bytes, and prohibited for declared NotNull or primary-key columns.
Omitted insert columns remain omitted for database defaults/generated keys;
there is no actual DDL introspection. Int16/32 range is checked, all signed
Int64 values are exact, text is UTF-8 with no embedded NUL (use bytes), and
decimal text has fixed declared scale, precision 1–65, scale 0–38, no
plus/exponent/leading zeros/negative zero/rounding/float coercion.

Limits: existing safe single identifiers ≤63 bytes and ≤256 columns, max
128 parameters, each raw bytes/text ≤64 KiB, combined typed payload ≤512 KiB
(conservative scalar accounting). Validation precedes output allocation;
rejected plans have empty SQL/parameters and generic error. Inputs already
exist in caller memory and must not be mutated concurrently. Bytes are
detached snapshots. The ordinary string `BuildBound*` APIs remain unchanged.

Exact Wang 1.0.10 macOS arm64 compiler SHA-256
`35f2e625b11b2976bb646ea1b2ea1d656bec898b7ce970b9dbd0c335d49573df`: strict
package and typed consumer, typed VM/native 4/4 each; existing reused bound
SQL cases VM/native 2/2 each. Independent Python packet verification of an
actual typed-to-wire fixture under VM and native using exact locally
committed PG `01ce1b73e797532e48ce15353433acaa2a960e63` and MySQL
`524e6747a36e1c392fc0066e123ed58b98345938` (reviewed pins in `integration/CheckDriverShape.py`) checks PG
Parse OIDs/binary Bind and MySQL COM_STMT_EXECUTE types/null bitmap/raw typed
bytes. MySQL fixture widens Int16/Int32 exactly to signed 64-bit. It opens
no connection and does not execute SQL. Run
`WANG_GATE_COMPILER=wang python3 -B integration/CheckDriverShape.py` with
existing reviewed driver checkouts; no fetch, dependency change or user DB.
No executing ORM adapter, transaction, real DB, SQLite wire, platform or
performance acceptance in this stage.

Optional same-repo `postgresql` and `mysql` children now contain a bounded executing typed CRUD path with exact reviewed driver mapping and synthetic protocol tests. Root remains driver-free. Real database acceptance is explicitly pending; see scoped child README/skills for boundaries and exact app lock workflow.

Both optional adapter children now pass actual cold exact public same-snapshot application installation (source `9d2da5374b0fdc409d0eb9b0e285247a8ea58494`, fixed reviewed PG/MySQL root driver). Isolated v3 locks remain byte-identical with Git disabled through strict ownership and ordinary filesystem native/VM synthetic scenario bodies 3/3 each child. The historical direct installed `wang test` E_GIT_PACKAGE_SCOPE rejection is now resolved by Wang 6d03c20e; ordinary consumer evidence remains separate. No actual database acceptance yet.

Actual fixed Wang 1.0.10 Mac compiler SHA256 b0f1664c7dc80e63d75d9bc056843f7ec85a7c25c75868f59c0381fcb2a8baed: fresh exact installed root/member plus driver graphs, Git disabled; both nested `wang test --list --json` three cases and strict VM/native3/3 each, identical prior lock SHA256. Reproduce via `integration/RunInstalledAdapterTest.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. No live DB acceptance.

## PostgreSQL exact temporal and UUID typed CRUD

PostgreSQL-only schema types `TypePostgreSqlTimestamp`,
`TypePostgreSqlTimestampWithTimeZone`, `TypePostgreSqlUuid` and matching
`PostgreSqlTimestampValue`, `PostgreSqlTimestampWithTimeZoneValue`,
`PostgreSqlUuidValue` / `PostgreSqlUuidBytesValue` preserve int64 signed
microseconds since 2000-01-01 (naive wall timestamp vs UTC instant),
finite [-211813488000000000,9223371331200000000), canonical 36-character UUID
or exact16 bytes. Explicit typed null and owned bytes; no interpolation,
calendar conversion, generation, float coercion. Every binding schema
containing these kinds is rejected by MySQL and SQLite, including omitted
or null values.

Optional postgresql adapter binds driver OIDs1114/1184/2950, exact driver
source `1e58cdfd97db51c6b47eac2785d0862d9c297c1d`. FindByPk verifies
the new temporal/UUID result columns' name/OID even for empty results,
nullability, exact Kind. A mismatched result closes and returns unknown
outcome with no partial row. No auto-replay.

Actual independent cached disposable PG16.16 local SCRAM (Kiri 1CPU/256MiB):
Mac VM/native typed Insert/Update/FindByPk/Delete and rollback confirmed
two UUID-key records, naive -1 and UTC signed 9007199254740993 microseconds
via independent psql. Invalid wrong timestamp kind fails before dispatch,
typed null distinct. Run integration/RunPgTemporalCrud.sh (only disposable
server, deletes own scratch/container). Root focused typed5/5 each and
PG synthetic wire4/4 each; unchanged MySQL adapter3/3 each. No live
MySQL/remote TLS or full ORM/platform production claim.

Generated [API reference](docs/Api.md): checked signatures and explicitly scoped bilingual behavior.

### MySQL typed ORM actual disposable database

The MySQL adapter now verifies returned schema/name/width/decimal precision/
scale/nullability and BOOLEAN0/1, preserves raw/text/NULL distinction,
and rejects unexpected multi-row DML affected counts with fail-close/no
automatic replay. Actual cached disposable MariaDB11.8.10 Mac VM/native
typed CRUD/rollback, independent SQL exact two rows (DECIMAL65,38,
UTF8, raw BLOB/empty/NULL, signed widths) and actual schema/boolean/multiple
affected drift rejected. Current exact driver794936c; see [child evidence](mysql/README.md).
No PG temporal coercion, user DB, TLS adapter or remote production proof.

Canonical PascalCase current source: `Orm`, `Pg`, `Mysql`, explicit `OrmAdapter` for one selected driver child. Preserve Git origin/subdir and exact application pins; no retired alias. Current PG96b3be1 and MySQLdd07b3 exact source, strict retirement19f2689 CWANG=0 primary VM15/15 root + adapter4/4 each and independent local PG/MySQL wire shape VM/native actual. Root API88/15 regenerated, no live DB qualification. Historical receipts stay version-bound.
