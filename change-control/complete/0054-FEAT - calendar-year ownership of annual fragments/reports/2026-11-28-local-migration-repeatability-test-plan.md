# 0054 — Isolated local migration-repeatability verification

**Status:** Test runner prepared; **not executed**. Step 3 remains OPEN. Production cutover, browser acceptance, retained year-topic publications and protected rollback evidence are already accepted; do not repeat them.

## Purpose and safety

Use `tests/verify-local-migration-repeatability.sh` from the **Windows 11 Cygwin terminal**, working directory the Diaries parent repository root. The script verifies that the Docker container is the expected running `diaries-development-db` based on `postgres:18-alpine`, creates a uniquely named clone (`diaries_0054_verify_<pid>`) using `pg_dump`/`pg_restore`, and runs the **current working-tree** `tools/0054-migrate-annual-fragments.sql` on that clone twice. It records the initial SQL audit, migration outputs, SQL file checksums, Git baseline, row-content fingerprint and final constraints. It does **not** invoke SSH, stop services, or touch production. The real development database is only read by `pg_dump`.

**Important:** The current development database is already migrated. Running the feature migration twice against its clone checks repeatability from the *already-migrated* state; it does **not** prove first-time legacy-to-new transition idempotence or original legacy-row fidelity. That original transition was recorded by the development and production before/after audits and production receipt `UPDATE 9`. Repeated runs must yield the same row fingerprint, and this runner makes no claim about legacy-state replay.

## Execution and evidence

```bash
cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
bash 'change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments/tests/verify-local-migration-repeatability.sh'
```

Output transcript: `evidence/step-3/local-migration-repeatability-<UTC>.txt`. A disposable clone is intentionally **left intact**, especially after failure. Do not automatically remove it; review the output, then use an explicit database-name-specific cleanup command when evidence is accepted. An absence of `PASS` means the gate is not accepted.

## Other Step 3 gaps still separate

This test does not cover old MQTT retained-topic tombstones/second Responder restart, empty Diary/annual-only year/two Diary access, annual EPILOGUE/IMAGE end-to-end lifecycle, or migrated fragment deep links. Existing browser/development success remains accepted. Reconcile or explicitly accept these separately; do not mark them PASS based on the local migration runner.
