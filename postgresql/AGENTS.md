# wang-orm-postgresql agent guidance

- Load [the scoped skill](.agents/skills/wang-orm-postgresql/SKILL.md). This optional package must be installed with its ORM root at one exact public snapshot and the explicitly reviewed driver commit.
- Do not accept user-provided SQL or mutable statement descriptors at the executing boundary. Keep caller's single-owner connection and transaction policy explicit; no replay on unknown outcome.
- Use local synthetic tests during development, real disposable databases only when resources permit. No credentials/logs, user DB, or GitHub Actions.
