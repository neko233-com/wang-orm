---
name: wang-orm-postgresql
description: "Use opt-in bounded typed ORM CRUD on an owned wang-pg session, with exact parameter binding and explicit unknown outcomes."
---
# wang-orm-postgresql

- Read scoped README and src/Lib.wang. Root wang-orm stays driver-free. Reviewed public root/member source snapshot: `9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. The caller must acquire the reviewed same-repo root and member at one exact commit, plus driver wang-pg commit 01ce1b73e797532e48ce15353433acaa2a960e63; retain the app-owned v3 lock.
- Use Insert, Update, Delete, FindByPk with explicit Entity, complete BindingType map, TypedValue map and typed key; do not pass raw SQL/plan. FindByPk has at most one result row. PG ExecuteBinary; explicit maxReplyBytes 128–2097152; uncompressed typed binary response.
- Check Ok and UnknownOutcome. Known validation failure does not dispatch. After uncertain dispatch never replay automatically. Transaction begin/commit/rollback and authentication/TLS are caller-owned driver APIs, not provided by this adapter.
- No live database or production claim yet: focused synthetic protocol checks only; actual cold same-snapshot v3 install and offline ordinary app VM/native3/3 verified; the earlier installed `wang test` rejection is resolved by Wang 6d03c20e; actual fresh locked nested test list3/VM3/native3 with Git disabled now passes. Use WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh from parent checkout or RunColdAdapter.sh with exact reviewed public commit. Never use a real user DB for fixtures.

- Exact cold application lock SHA-256 `3f2b2b81138a892d69d8c0418ccee5980aeb32bfd5cd1e5a0ce095537c23dd8f` with Git transport disabled. No user cache or database changed.

- For actual cold installed test CLI on compiler with TestFile support, `WANG_GATE_COMPILER=wang bash integration/RunInstalledAdapterTest.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. This remains synthetic protocol behavior; no live DB.

- Current PG temporal/UUID source requires driver exact pin `1e58cdfd97db51c6b47eac2785d0862d9c297c1d`; historical root/driver pin above is only for its previous receipt. Use root TypePostgreSqlTimestamp/TypePostgreSqlTimestampWithTimeZone/TypePostgreSqlUuid and matching values; finite exact signed micros since PG2000 epoch, no timezone coercion, raw UUID16 or canonical text, typed null. New kinds' returned column names/OIDs and nullability verified; mismatch closes/unknown. MySQL and SQLite reject this schema.
- Actual local disposable PG16.16 VM/native typed CRUD transaction/rollback independently verified by psql; synthetic transport4/4 each. Run integration/RunPgTemporalCrud.sh only with cached disposable Kiri and headroom. No remote/TLS/live MySQL production scope. Current cold exact lock receipt follows.

- Current cold exact root/member `9770acd031d99f6cb61f92ee32f04ca1fe56c9eb` and driver pin above: fresh three-row v3 lock `3a8524d597d73c0b956dbab8d410c90318729d3df410ac7c74d0c5b9ac493296`; Git disabled, nested list4 and VM/native4/4, lock unchanged. RunInstalledAdapterTest.sh <root exact pin> <PG exact pin>. Prior live separate local fixture.

- Exact current canonical source 2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3; strict retirement19f CWANG=0 root VM15/15 + both local adapter4/4 and independent driver wire VM/native PASS, exact PG96b3be1/MySQLdd07b3. No live DB claim.
