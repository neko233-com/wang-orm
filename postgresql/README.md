# wang-orm-postgresql

Optional typed ORM adapter. Parent package remains dependency-free. This child accepts only typed CRUD inputs and an existing caller-owned bounded session. It builds its SQL plan internally, lowers exact parameters, and calls the reviewed driver. There is no execute-arbitrary-statement API.

- Insert, Update, Delete, FindByPk (at most one row). PG ExecuteBinary; explicit maxReplyBytes 128–2097152; uncompressed typed binary response.
- Exact driver source: wang-pg 01ce1b73e797532e48ce15353433acaa2a960e63. Child and root use the same public ORM snapshot; an application declares the root/member and driver direct sources and records a single exact v3 lock via explicit get --install/--commit --reachable. No tracked self-referential lock.
- Preserve driver's Ok/UnknownOutcome/error/state. Invalid ORM input never writes. Unknown outcome is not replayed automatically; caller decides reconciliation. Do not share session between concurrent operations, use existing explicit transaction controls. No auth, TLS or connection constructor provided by this child.
- The ORM binding schema must match actual database columns; query result metadata is returned by the driver. This is a bounded single-key CRUD subset, not arbitrary SQL, relational mapping or schema introspection.

## Evidence / 边界

Exact Wang 1.0.10 Mac compiler 35f2e625b11b2976bb646ea1b2ea1d656bec898b7ce970b9dbd0c335d49573df: strict source/consumer check and focused synthetic transport VM/native 3/3 each. The tests execute the real driver code over an owned deterministic in-memory protocol peer (not a running database) for actual emitted prepared SQL/parameter order, valid DML/select, known rejection, unknown no replay. App cold package acceptance and disposable actual database gate are separate; live execution remains pending. Run from parent: WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh.

强类型 CRUD 可选子包，只接受明确 Entity、完整绑定类型和实际强类型值/主键，由内部生成 SQL，不接受外部可变计划或任意 SQL。需调用方独立拥有已认证的驱动会话；事务、连接、TLS、错误后恢复由驱动与应用决定。未知结果不自动重放。当前仅独立模拟协议和 VM/native 的受影响测试；未完成真实数据库与跨平台上线验收。
