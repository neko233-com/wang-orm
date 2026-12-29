---
name: wang-orm-postgresql
description: "Use opt-in bounded typed ORM CRUD on an owned wang-pg session, with exact parameter binding and explicit unknown outcomes."
---
# wang-orm-postgresql

- Read scoped README and src/Lib.wang. Root wang-orm stays driver-free. The caller must acquire the reviewed same-repo root and member at one exact commit, plus driver wang-pg commit 01ce1b73e797532e48ce15353433acaa2a960e63; retain the app-owned v3 lock.
- Use Insert, Update, Delete, FindByPk with explicit Entity, complete BindingType map, TypedValue map and typed key; do not pass raw SQL/plan. FindByPk has at most one result row. PG ExecuteBinary; explicit maxReplyBytes 128–2097152; uncompressed typed binary response.
- Check Ok and UnknownOutcome. Known validation failure does not dispatch. After uncertain dispatch never replay automatically. Transaction begin/commit/rollback and authentication/TLS are caller-owned driver APIs, not provided by this adapter.
- No live database or production claim yet: focused synthetic protocol checks only; cold package proof separately recorded when verified. Use WANG_GATE_COMPILER=wang bash integration/RunAdapterMock.sh from parent checkout or RunColdAdapter.sh with exact reviewed public commit. Never use a real user DB for fixtures.
