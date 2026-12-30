# wang-orm

[English](README.md) | 简体中文

元数据驱动 ORM 工具：实体/列元数据、DDL、只增量迁移及离线 SQL 日志。既有字面量 CRUD 只接受可信 SQL，不用于不可信应用数据。

## 参数化 CRUD 描述

`BuildBoundInsert`、`BuildBoundUpdate`、`BuildBoundFindByPk`、`BuildBoundDelete` 返回 `BoundStatement { Ok, Sql, Parameters, Error }`。支持 `mysql`、`postgresql`、`sqlite`，使用引用标识符和 `?` 或 `$1`、`$2` 等占位符。参数按元数据列顺序传递，更新主键参数放最后；不内联参数字符串，保留前导零、引号、反斜杠、UTF-8 原数据，不自动推断数字/NULL。

拒绝非法 ASCII 标识符、不区分大小写的重复列、未知列、空插入/更新、主键更新、无主键或联合主键的按键操作。标识符上限 63 字节（仅单一标识符，不支持限定表名）；最多 256 列，每个值 1 MiB，map 值总计 4 MiB，主键值 1 MiB。新 API 不接受任意 WHERE 原始 SQL。

**本模块仅生成 SQL 与参数描述，不执行数据库操作。** 调用方必须通过真实驱动绑定参数并转换到数据库列类型，禁止手工替换占位符。当前已核对的 `wang-mysql` 与 `wang-pg` 驱动提供受限参数绑定接口，下文验证实际编码兼容，但尚未验证执行型 ORM 适配器、SQLite 和数据库执行。既有 `Session`/`ExecMigration` 为离线日志，不是数据库事务；既有 DDL、迁移、字面量接口仍需可信元数据/SQL。

Wang 1.0.9 macOS arm64：`wang test tests -j 1 --strict` 和 `wang test tests --native -j 1 --strict` 各 9/9 通过，验证占位符、参数顺序、Unicode、注入形态值及非法元数据。未连接真实 DB。


2026-12-29：旧声明迁移到 `const`；当前 Mac arm64 编译器严格 VM/native 各 9/9。

严格所有权修正：推荐 Entity.AppendColumn，由实体直接修改，无快照分配。旧 AddColumn 仍向输入追加，返回独立元数据快照而非借用别名。迁移使用索引查找，会话自身写入日志，绑定参数由构造者返回本地所有列表。严格包及调用者检查通过，原有 9 项及新增 1 项 VM、Native 10 项通过；无驱动 I/O。

## 强类型 CRUD 描述

`BuildTypedInsert/Update/FindByPk/Delete` 需要可信 Entity、每列显式 `BindingType`（Int16/32/64、Boolean、Text、Bytes、Decimal）及独立 TypedValue。实际数据库列类型一致性由调用者维护；DDL SqlType 不自动推断。使用原有参数化 SQL 生成器，仅输入列名占位顺序，不输入值，保持唯一 SQL 形状来源。参数按实体列顺序，更新的主键最后；保留列名、声明类型、NULL 标志、精度/小数位、独立 raw bytes。非空列/主键拒绝 NULL，未提供的 insert 字段保持省略（由数据库默认值/生成键处理）。

Int16/32 范围严格，Int64 精确；UTF-8 文本禁止 NUL（使用 bytes），NULL 与空串/空字节不同；DECIMAL 精度 1–65、小数位 0–38，固定小数位，拒绝指数、正号、前导零、负零、舍入或浮点转换。共 128 参数、单文本/二进制 64 KiB、原始数据合计 512 KiB；失败 SQL/参数均空，错误不回显值。构造好的描述不与输入 bytes 共享，调用者不得同时修改输入。旧字符串 BuildBound API 不变。

Wang 1.0.10 Mac arm64 精确编译器 SHA256 `35f2e625b11b2976bb646ea1b2ea1d656bec898b7ce970b9dbd0c335d49573df`：严格包/调用者、Typed VM/native 各 4/4、旧 Bound 受影响各 2/2；独立 Python 对真实 PG Parse OID/Binary Bind 和 MySQL COM_STMT_EXECUTE 类型/NULL 位图/字节作 VM/native 两次校验（固定公开源版本见脚本）。执行 `WANG_GATE_COMPILER=wang python3 -B integration/CheckDriverShape.py` 使用已有驱动 checkout，不下载或连接数据库。PG/MySQL 现有驱动支持真实参数绑定；本阶段只证明纯 ORM 描述和编码兼容，不是执行型 ORM 适配器、事务、真数据库、SQLite wire 或跨平台验收。

可选同仓 `postgresql` 与 `mysql` 子包包含受限执行型强类型 CRUD 路径及模拟协议测试；根包无驱动依赖。实际数据库验收仍待完成，边界及精确安装方式见子包文档。

两个可选执行子包已实际从公开源 `9d2da5374b0fdc409d0eb9b0e285247a8ea58494` 冷安装同仓根/子包及独立固定驱动，三包 v3 锁离线不变，普通文件应用严格所有权与模拟协议 VM/native 各 3/3 通过。此前直接安装包 `wang test` 拒绝 E_GIT_PACKAGE_SCOPE，已由 Wang 6d03c20e 修复；普通应用证据单独记录，真实数据库仍未验收。

修复后精确 Wang 1.0.10 Mac 编译器 SHA256 b0f1664c7dc80e63d75d9bc056843f7ec85a7c25c75868f59c0381fcb2a8baed：两子包重新实际冷安装精确三包锁、离线 `wang test --list` 各三例、VM/native 各 3/3，锁与此前 SHA256 完全一致。复验脚本 integration/RunInstalledAdapterTest.sh，未测试真实数据库。

## PostgreSQL 精确时间戳 / UUID 强类型 CRUD

TypePostgreSqlTimestamp / TypePostgreSqlTimestampWithTimeZone /
TypePostgreSqlUuid 及对应 PostgreSqlTimestampValue、
PostgreSqlTimestampWithTimeZoneValue、PostgreSqlUuidValue /
PostgreSqlUuidBytesValue 为 PG 专属绑定类型。时间戳原样保存
2000-01-01 起 int64 微秒（无时区 / UTC 瞬时），有限区间
[-211813488000000000,9223371331200000000)，UUID 标准文本或16原始
字节快照、typed null。MySQL/SQLite 整个 schema 遇到任一 PG 专属
类型（即使 omitted/null）拒绝，禁止隐式转换。PG 子包绑定
OID1114/1184/2950，FindByPk 对新增类型验证列名/OID、Kind、非空约束；
不一致关闭、未知结果、无部分行/不自动重放。

真实独立 PG16.16 Kiri（1CPU/256MiB、本机随机端口/合成 SCRAM）
Mac VM/native 均实际插入、更新、查询、删除回滚，独立 psql
确认两行 UUID + naive -1 + UTC 9007199254740993 微秒。根层
typed5/5、PG 模拟协议4/4、MySQL 邻接3/3 均 VM/native。
integration/RunPgTemporalCrud.sh 仅清理自有容器及临时产物；
无真实 MySQL、远程 TLS 或全平台生产结论。

自动生成 [API 参考](docs/Api.md)：编译器签名及明确范围的双语行为说明。

### MySQL 强类型 ORM 真实独立数据库验收

MySQL 子包严格校验结果列名/类型/宽度/decimal精度及scale/可空性/
BOOLEAN0或1，严格区分原始二进制/UTF8/NULL；单主键 DML 异常
多影响行关闭并保留实际数量，不自动重放。实际缓存独立
MariaDB11.8.10 Mac VM/native CRUD/回滚、独立 SQL 精确两行，
含DECIMAL65,38、UTF8、NUL/非UTF8 BLOB、空及NULL，实际
schema/布尔2/多影响行拒绝。驱动794936c；无远程/TLS/生产全平台
结论，见 mysql/README.md。

Canonical PascalCase current source: `Orm`, `Pg`, `Mysql`, explicit `OrmAdapter` for one selected driver child. Preserve Git origin/subdir and exact application pins; no retired alias. Current PG96b3be1 and MySQLdd07b3 exact source, strict retirement19f2689 CWANG=0 primary VM15/15 root + adapter4/4 each and independent local PG/MySQL wire shape VM/native actual. Root API88/15 regenerated, no live DB qualification. Historical receipts stay version-bound.
