# wang-orm-postgresql agent guidance

- Load [the scoped skill](.agents/skills/wang-orm-postgresql/SKILL.md). This optional package must be installed with its ORM root at one exact public snapshot and the explicitly reviewed driver commit.
- Do not accept user-provided SQL or mutable statement descriptors at the executing boundary. Keep caller's single-owner connection and transaction policy explicit; no replay on unknown outcome.
- Use local synthetic tests during development, real disposable databases only when resources permit. No credentials/logs, user DB, or GitHub Actions.

<!-- wang-cwang-policy:v1 -->
## Native dependency policy

- Default validation is explicit `CWANG=0`. Prefer `CWANG=0 wang check .` and only the affected VM/WBC or supported stock native tests. Keep normal Wang packages free of unnecessary system toolchain/library dependencies.
- Never silently set `CWANG=1` or retry using a hosted toolchain after a stock failure. Unset transitional behavior or a link-only artifact is not proof of stock native execution. Report unsupported targets and actual gaps honestly.
- `CWANG=1` is restricted to an explicitly selected, separately documented external C/native-adapter build (such as a reviewed TLS archive or FFI); it is not the normal/default validation gate. Preserve exact dependency pins and do not broaden runtime/platform claims.
<!-- /wang-cwang-policy:v1 -->
