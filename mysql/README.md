# wang-orm-mysql

Optional typed ORM adapter. Parent package remains dependency-free. This child accepts only typed CRUD inputs and an existing caller-owned bounded session. It builds its SQL plan internally, lowers exact parameters, and calls the reviewed driver. There is no execute-arbitrary-statement API.

- Insert, Update, Delete, FindByPk (at most one row). MySQL ExecPrepared/QueryPreparedTyped; session owns reply/operation deadline; Int16/Int32 widened exactly to signed Int64.
- Exact driver source: wang-mysql 524e6747a36e1c392fc0066e123ed58b98345938. Child and root use the same public ORM snapshot; an application declares the root/member and driver direct sources and records a single exact v3 lock via explicit get --install/--commit --reachable. No tracked self-referential lock.
- Preserve driver's Ok/UnknownOutcome/error/state. Invalid ORM input never writes. Unknown outcome is not replayed automatically; caller decides reconciliation. Do not share session between concurrent operations, use existing explicit transaction controls. No auth, TLS or connection constructor provided by this child.
- The ORM binding schema must match actual database columns; query result metadata is returned by the driver. This is a bounded single-key CRUD subset, not arbitrary SQL, relational mapping or schema introspection.

## Evidence / 边界

Exact Wang 1.0.10 Mac compiler 35f2e625b11b2976bb646ea1b2ea1d656bec898b7ce970b9dbd0c335d49573df: strict source/consumer check and focused synthetic transport VM/native 3/3 each. The tests execute the real driver code over an owned deterministic in-memory protocol peer (not a running database) for actual emitted prepared SQL/parameter order, valid DML/select, known rejection, unknown no replay. Cold exact package acceptance is now verified as below; disposable actual database gate remains pending. Run from parent: WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh.

强类型 CRUD 可选子包，只接受明确 Entity、完整绑定类型和实际强类型值/主键，由内部生成 SQL，不接受外部可变计划或任意 SQL。需调用方独立拥有已认证的驱动会话；事务、连接、TLS、错误后恢复由驱动与应用决定。未知结果不自动重放。当前仅独立模拟协议和 VM/native 的受影响测试；未完成真实数据库与跨平台上线验收。

Cold public application pin: `9d2da5374b0fdc409d0eb9b0e285247a8ea58494` (same root/member snapshot), exact driver above. Isolated fresh WANG_HOME resolved three-package v3 lock SHA-256 `89b658117103c5e7998848cfe92b53df7dae496a5790bb9a46b3563b6f3f9aea`. With Git transport disabled: strict installed ownership, ordinary filesystem VM/native each three identical synthetic driver scenario bodies passed, lock unchanged, owned scratch removed. The earlier Wang 1.0.10 compiler refused direct installed `wang test` with `E_GIT_PACKAGE_SCOPE`; that ordinary app fixture is historical, not a test-runner claim. Current fixed compiler proof below. Live real database remains pending. Reproduce `WANG_GATE_COMPILER=wang bash integration/RunColdAdapter.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494` from parent.

Wang [6d03c20e](https://github.com/neko233-com/wang-mig/commit/6d03c20e383c1526cd88e8e86680b797477b5ced) resolves the installed test-entry blocker. Exact grouped 1.0.10 Mac compiler SHA256 `b0f1664c7dc80e63d75d9bc056843f7ec85a7c25c75868f59c0381fcb2a8baed`: fresh public exact root/member and driver lock (same `89b658117103c5e7998848cfe92b53df7dae496a5790bb9a46b3563b6f3f9aea`), Git disabled, real nested `wang test --list --json` three cases, strict VM/native 3/3 each, lock unchanged. Run `WANG_GATE_COMPILER=wang bash integration/RunInstalledAdapterTest.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. Same deterministic mock protocol tests, not live DB validation.

Current root/member `9770acd031d99f6cb61f92ee32f04ca1fe56c9eb` with
the previously reviewed exact MySQL driver: fresh isolated three-row v3
lock `ca39ea0c85481462b7e54a4cb7682ff4dac6b03ccedbe050979765d3f78b8e1a`,
Git disabled, nested list3 and strict VM/native3/3, unchanged lock.
PostgreSQL-specific schema types are rejected by this adapter; no MySQL
temporal support or live MySQL ORM acceptance.

## Current exact typed result schema and actual disposable MariaDB

Current driver source `794936c61e7c1a569bf3a226e9af54ad4202200d`; the
older driver pin applies only to historical synthetic receipts. Current
FindByPk validates actual ordered column names, exact signed integer widths
(SMALLINT/INT/BIGINT), BOOLEAN's signed TINYINT(1) metadata and integer
0/1 values, text vs raw bytes, exact signed DECIMAL precision/scale,
declared nullable/NOT NULL and PK constraints, and text/raw result
≤65536 bytes. A zero-row result still requires exact metadata. Mismatch
closes, returns unknown outcome/no partial results. Explicit result
bounds; DML single-key affected0/1 (INSERT exactly1) otherwise fail-close
and retain observed affected count. This is not automatic rollback or
replay after an already attempted statement. MySQL/SQLite reject PG-only
timestamp/UUID schema even if unused/null.

Actual independent cached MariaDB11.8.10 ARM64 Kiri local synthetic
native-password at 384MiB/1CPU, Mac VM/native both: exact typed
INSERT/UPDATE/FIND/DELETE rollback, signed minima, BOOLEAN0/1,
DECIMAL65,38 no float, quote/semicolon+UTF8 safely bound, raw BLOB NUL and
nonUTF8, NULL and empty text/bytes distinct. Invalid local input and
PG-only schema refuse predispatch; actual wrong result schema, actual
BOOLEAN=2 and actual nonunique key affecting2 fail-close with explicit
unknown/affected receipt, no auto replay. Independent mariadb SQL verified
two committed exact rows plus zero remaining drift fixture rows; only
disposable container/scratch removed.

Strict6 modules/296 functions/44 structs actual consumer; focused
synthetic current MySQL4/4 and adjacent PG4/4 each VM/native (not full
regression). Compiler Wang1.0.10
`d96b52521219155ef07e0081250776515ac77ad1e186493973f2aef539a770c6`.
Run `integration/RunMysqlTypedCrud.sh` from parent only with already
cached disposable MariaDB and Kiri headroom. No user's database, remote
TLS/Oracle auth, other platforms or general transaction guarantee.
Fresh public current child/root installed test receipt follows.

当前 MySQL 适配器对实际有序列名、精确有符号宽度、BOOLEAN
TINYINT(1) 和0/1结果、text/bytes、DECIMAL精度/scale、空值约束
及每列64KiB进行严格验证，空行结果仍验证元数据。单主键 DML
影响0/1（插入精确1），异常关闭保留实际数，未知不自动重放。
实际独立 MariaDB11.8.10 Mac VM/native 插入/更新/查询/删除回滚
及错误类型、布尔2、多影响行均通过；独立 SQL 精确观察两行及
漂移模拟零剩余。仅自有测试资源，无真实远程/生产全平台承诺。

Exact installed receipt (Wang 1.0.10 SHA256 `d96b52521219155ef07e0081250776515ac77ad1e186493973f2aef539a770c6`): child/root source `3ac6a9e37fb250b45da966ccd402ac8394c30d7f`, reviewed MySQL driver `794936c61e7c1a569bf3a226e9af54ad4202200d`, fresh isolated three-row v3 lock `8e867bae2613140fbd187db66a374cb484cadab6cb3895da574a2f5a4f951dcf`; offline installed nested list4, VM/native4/4 each, lock unchanged. Independent PG child lock `66d617230db1f4f6aa23b3b393298c3da1beffbcf2f1042567ad156e575c94b1`, same ORM source and PG driver `1e58cdfd97db51c6b47eac2785d0862d9c297c1d`, nested list4 and VM/native4/4 each. Cold nested synthetic tests are separate from the real disposable MariaDB CRUD proof.

Canonical PascalCase current source: `Orm`, `Pg`, `Mysql`, explicit `OrmAdapter` for one selected driver child. Preserve Git origin/subdir and exact application pins; no retired alias. Current PG96b3be1 and MySQLdd07b3 exact source, strict retirement19f2689 CWANG=0 primary VM15/15 root + adapter4/4 each and independent local PG/MySQL wire shape VM/native actual. Root API88/15 regenerated, no live DB qualification. Historical receipts stay version-bound.

## Exact canonical installed receipt

Current immutable public source 2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3, exact application v3 lock 4b1f52c96adb99e380f5b408afeeae2ac3d2e61b88401ba24204b89f47356f24 unchanged, strict retirement19f2689 CWANG=0 Git-only PATH with network denied after acquisition: ok: 6 module(s), 297 function(s), 44 struct(s); ownership: ok (single-owner model). No actual live service/new native claim.
