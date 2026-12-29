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
