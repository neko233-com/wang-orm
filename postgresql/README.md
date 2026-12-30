# wang-orm-postgresql

Optional typed ORM adapter. Parent package remains dependency-free. This child accepts only typed CRUD inputs and an existing caller-owned bounded session. It builds its SQL plan internally, lowers exact parameters, and calls the reviewed driver. There is no execute-arbitrary-statement API.

- Insert, Update, Delete, FindByPk (at most one row). PG ExecuteBinary; explicit maxReplyBytes 128–2097152; uncompressed typed binary response.
- Exact driver source: wang-pg 01ce1b73e797532e48ce15353433acaa2a960e63. Child and root use the same public ORM snapshot; an application declares the root/member and driver direct sources and records a single exact v3 lock via explicit get --install/--commit --reachable. No tracked self-referential lock.
- Preserve driver's Ok/UnknownOutcome/error/state. Invalid ORM input never writes. Unknown outcome is not replayed automatically; caller decides reconciliation. Do not share session between concurrent operations, use existing explicit transaction controls. No auth, TLS or connection constructor provided by this child.
- The ORM binding schema must match actual database columns; query result metadata is returned by the driver. This is a bounded single-key CRUD subset, not arbitrary SQL, relational mapping or schema introspection.

## Evidence / 边界

Exact Wang 1.0.10 Mac compiler 35f2e625b11b2976bb646ea1b2ea1d656bec898b7ce970b9dbd0c335d49573df: strict source/consumer check and focused synthetic transport VM/native 3/3 each. The tests execute the real driver code over an owned deterministic in-memory protocol peer (not a running database) for actual emitted prepared SQL/parameter order, valid DML/select, known rejection, unknown no replay. Cold exact package acceptance is now verified as below; disposable actual database gate remains pending. Run from parent: WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh.

强类型 CRUD 可选子包，只接受明确 Entity、完整绑定类型和实际强类型值/主键，由内部生成 SQL，不接受外部可变计划或任意 SQL。需调用方独立拥有已认证的驱动会话；事务、连接、TLS、错误后恢复由驱动与应用决定。未知结果不自动重放。当前仅独立模拟协议和 VM/native 的受影响测试；未完成真实数据库与跨平台上线验收。

Cold public application pin: `9d2da5374b0fdc409d0eb9b0e285247a8ea58494` (same root/member snapshot), exact driver above. Isolated fresh WANG_HOME resolved three-package v3 lock SHA-256 `3f2b2b81138a892d69d8c0418ccee5980aeb32bfd5cd1e5a0ce095537c23dd8f`. With Git transport disabled: strict installed ownership, ordinary filesystem VM/native each three identical synthetic driver scenario bodies passed, lock unchanged, owned scratch removed. The earlier Wang 1.0.10 compiler refused direct installed `wang test` with `E_GIT_PACKAGE_SCOPE`; that ordinary app fixture is historical, not a test-runner claim. Current fixed compiler proof below. Live real database remains pending. Reproduce `WANG_GATE_COMPILER=wang bash integration/RunColdAdapter.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494` from parent.

Wang [6d03c20e](https://github.com/neko233-com/wang-mig/commit/6d03c20e383c1526cd88e8e86680b797477b5ced) resolves the installed test-entry blocker. Exact grouped 1.0.10 Mac compiler SHA256 `b0f1664c7dc80e63d75d9bc056843f7ec85a7c25c75868f59c0381fcb2a8baed`: fresh public exact root/member and driver lock (same `3f2b2b81138a892d69d8c0418ccee5980aeb32bfd5cd1e5a0ce095537c23dd8f`), Git disabled, real nested `wang test --list --json` three cases, strict VM/native 3/3 each, lock unchanged. Run `WANG_GATE_COMPILER=wang bash integration/RunInstalledAdapterTest.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. Same deterministic mock protocol tests, not live DB validation.

## Current temporal/UUID extension

Driver pin for current source: `1e58cdfd97db51c6b47eac2785d0862d9c297c1d`
(the older pin above applies only to historical receipts). Root temporal/UUID
types use finite int64 PostgreSQL2000 epoch microseconds, distinct naive vs
UTC instant, and raw UUID16/strict text, typed null. Exact result metadata
name and OID and non-nullable new kinds enforced, malformed result fails
closed/unknown/no replay. Root and other dialects remain driver-free and
reject these PG-only schema types. Actual synthetic transport4/4 VM/native
and real disposable PG16.16 local Mac VM/native insert/update/find/delete
rollback, independent psql exact two UUID rows, pre-epoch -1,
9007199254740993 micros. No auth/TLS/remote server or broad ORM guarantee.
Run integration/RunPgTemporalCrud.sh from parent, no user DB. Compiler
b0f1664c7dc80e63d75d9bc056843f7ec85a7c25c75868f59c0381fcb2a8baed.
Current exact fresh cold lock receipt follows after publication.

Current exact public root/member `9770acd031d99f6cb61f92ee32f04ca1fe56c9eb`
with PG `1e58cdfd97db51c6b47eac2785d0862d9c297c1d`: fresh isolated v3
three-row graph, offline nested installed list4 and VM/native4/4 each,
unchanged SHA256 lock `3a8524d597d73c0b956dbab8d410c90318729d3df410ac7c74d0c5b9ac493296`.
Same root and historical unchanged MySQL driver, fresh exact three-row
lock `ca39ea0c85481462b7e54a4cb7682ff4dac6b03ccedbe050979765d3f78b8e1a`,
offline list3 and VM/native3/3. Git disabled after acquisition. These are
actual installed synthetic protocol tests, separate from live local PG gate.
Run integration/RunInstalledAdapterTest.sh with both exact root and PG pins.

Canonical PascalCase current source: `Orm`, `Pg`, `Mysql`, explicit `OrmAdapter` for one selected driver child. Preserve Git origin/subdir and exact application pins; no retired alias. Current PG96b3be1 and MySQLdd07b3 exact source, strict retirement19f2689 CWANG=0 primary VM15/15 root + adapter4/4 each and independent local PG/MySQL wire shape VM/native actual. Root API88/15 regenerated, no live DB qualification. Historical receipts stay version-bound.

## Exact canonical installed receipt

Current immutable public source 2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3, exact application v3 lock 0bb6dbdf78a7fbf08872d6fb0c9a21484292faf1656ddb7cab1b925ea2de6a01 unchanged, strict retirement19f2689 CWANG=0 Git-only PATH with network denied after acquisition: ok: 6 module(s), 274 function(s), 37 struct(s); ownership: ok (single-owner model). No actual live service/new native claim.
Locked direct package API regenerated: {"curated": 4, "entries": 4, "omittedGlobalDeclarations": 0, "structuralOnly": 0}.
