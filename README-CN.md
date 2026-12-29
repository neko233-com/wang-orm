# wang-orm

[English](README.md) | 简体中文

元数据驱动 ORM 工具：实体/列元数据、DDL、只增量迁移及离线 SQL 日志。既有字面量 CRUD 只接受可信 SQL，不用于不可信应用数据。

## 参数化 CRUD 描述

`BuildBoundInsert`、`BuildBoundUpdate`、`BuildBoundFindByPk`、`BuildBoundDelete` 返回 `BoundStatement { Ok, Sql, Parameters, Error }`。支持 `mysql`、`postgresql`、`sqlite`，使用引用标识符和 `?` 或 `$1`、`$2` 等占位符。参数按元数据列顺序传递，更新主键参数放最后；不内联参数字符串，保留前导零、引号、反斜杠、UTF-8 原数据，不自动推断数字/NULL。

拒绝非法 ASCII 标识符、不区分大小写的重复列、未知列、空插入/更新、主键更新、无主键或联合主键的按键操作。标识符上限 63 字节（仅单一标识符，不支持限定表名）；最多 256 列，每个值 1 MiB，map 值总计 4 MiB，主键值 1 MiB。新 API 不接受任意 WHERE 原始 SQL。

**本模块仅生成 SQL 与参数描述，不执行数据库操作。** 调用方必须通过真实驱动绑定参数并转换到数据库列类型，禁止手工替换占位符。当前已核对的 `wang-mysql` 与 `wang-pg` 接口尚未验证可执行该绑定描述；SQLite 和实际数据库执行未验证。既有 `Session`/`ExecMigration` 为离线日志，不是数据库事务；既有 DDL、迁移、字面量接口仍需可信元数据/SQL。

Wang 1.0.9 macOS arm64：`wang test tests -j 1 --strict` 和 `wang test tests --native -j 1 --strict` 各 9/9 通过，验证占位符、参数顺序、Unicode、注入形态值及非法元数据。未连接真实 DB。


2026-12-29：旧声明迁移到 `const`；当前 Mac arm64 编译器严格 VM/native 各 9/9。

严格所有权修正：推荐 Entity.AppendColumn，由实体直接修改，无快照分配。旧 AddColumn 仍向输入追加，返回独立元数据快照而非借用别名。迁移使用索引查找，会话自身写入日志，绑定参数由构造者返回本地所有列表。严格包及调用者检查通过，原有 9 项及新增 1 项 VM、Native 10 项通过；无驱动 I/O。
