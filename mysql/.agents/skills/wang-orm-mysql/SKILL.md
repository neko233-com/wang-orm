---
name: wang-orm-mysql
description: "Use opt-in bounded typed ORM CRUD on an owned wang-mysql session, with exact parameter binding and explicit unknown outcomes."
---
# wang-orm-mysql

- Read scoped README and src/Lib.wang. Root wang-orm stays driver-free. Reviewed public root/member source snapshot: `9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. The caller must acquire the reviewed same-repo root and member at one exact commit, plus driver wang-mysql commit 524e6747a36e1c392fc0066e123ed58b98345938; retain the app-owned v3 lock.
- Use Insert, Update, Delete, FindByPk with explicit Entity, complete BindingType map, TypedValue map and typed key; do not pass raw SQL/plan. FindByPk has at most one result row. MySQL ExecPrepared/QueryPreparedTyped; session owns reply/operation deadline; Int16/Int32 widened exactly to signed Int64.
- Check Ok and UnknownOutcome. Known validation failure does not dispatch. After uncertain dispatch never replay automatically. Transaction begin/commit/rollback and authentication/TLS are caller-owned driver APIs, not provided by this adapter.
- No live database or production claim yet: focused synthetic protocol checks only; actual cold same-snapshot v3 install and offline ordinary app VM/native3/3 verified; the earlier installed `wang test` rejection is resolved by Wang 6d03c20e; actual fresh locked nested test list3/VM3/native3 with Git disabled now passes. Use WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh from parent checkout or RunColdAdapter.sh with exact reviewed public commit. Never use a real user DB for fixtures.

- Exact cold application lock SHA-256 `89b658117103c5e7998848cfe92b53df7dae496a5790bb9a46b3563b6f3f9aea` with Git transport disabled. No user cache or database changed.

- For actual cold installed test CLI on compiler with TestFile support, `WANG_GATE_COMPILER=wang bash integration/RunInstalledAdapterTest.sh 9d2da5374b0fdc409d0eb9b0e285247a8ea58494`. This remains synthetic protocol behavior; no live DB.

- Current driver exact `794936c61e7c1a569bf3a226e9af54ad4202200d`; prior pins historical. FindByPk strictly validates ordered name, signed int16/32/64, BOOLEAN TINYINT(1) 0/1, text/raw, signed DECIMAL precision/scale, nullability, bounded per-cell bytes. Mismatch closes unknown/no partial even empty result metadata. DML affected0/1 (INSERT exactly1), anomalous multiple actual affected count retained/closed/no replay.
- Actual disposable MariaDB11.8.10 Mac VM/native CRUD/rollback, raw BLOB/Decimal65,38/UTF8/NULL, independent SQL exact two rows, actual schema/boolean/multiple-affected drift refused; strict6/296/44, synthetic MySQL4/4 and PG4/4 each. Use integration/RunMysqlTypedCrud.sh only cached disposable Kiri. No remote/TLS/live Oracle/PG temporal coercion. Current cold public exact receipt separate.

- Current exact cold nested gate: root/member `3ac6a9e37fb250b45da966ccd402ac8394c30d7f` + driver `794936c61e7c1a569bf3a226e9af54ad4202200d`, three-row v3 lock `8e867bae2613140fbd187db66a374cb484cadab6cb3895da574a2f5a4f951dcf`, no-network nested tests VM/native4/4 each, unchanged lock; see README.

- Exact current canonical source 2427a1a45fe0e1cfe5692be0ebccb01eddab2ee3; strict retirement19f CWANG=0 root VM15/15 + both local adapter4/4 and independent driver wire VM/native PASS, exact PG96b3be1/MySQLdd07b3. No live DB claim.
