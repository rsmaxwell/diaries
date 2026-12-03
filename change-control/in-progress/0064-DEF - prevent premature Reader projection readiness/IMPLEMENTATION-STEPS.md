# Implementation steps

## Step 1 — Investigation and integrated correction — IMPLEMENTED; local validation passed
Verify working trees, source and image revisions; inspect test fixture, Paho callbacks, projection scheduler, retained topic contract, broker behaviour and readiness consumers. Establish whether a genuine completion boundary is possible (SUBACK/quiet period alone is not proof of replay completion). Examine already queued timer callbacks and invalid-message handling; establish a deterministic regression for delayed delivery/processing, including empty dataset and reconnect. Agree any cross-component protocol change before implementation. Implement the smallest coherent correction and associated tests/documentation together. Preserve existing local work and 0063 isolation.

**Acceptance:** Root cause and readiness semantics documented, regression demonstrates defect and passes after correction; applicable compatibility and failure-path checks pass.

## Step 2 — Consolidated validation and closure — IN PROGRESS
Run focused and full Reader tests, overlapping Reader/Responder Jenkins builds, local published-image smoke and appropriate startup/reconnect checks. Capture revisions, effective Gradle homes, test results, logs and image tags/digests. Review production deployment and rollback; obtain approval for any production rollout and record acceptance. Classify any temporary tools and remove/archive as appropriate. Record residual risks and relationship to 0063. Obtain formal closure approval before moving to complete; run closure scripts from outside the moved directory and close Explorer windows displaying it.

**Acceptance:** Required behaviour verified, relevant builds/tests pass, evidence and rollback accepted, owner approves closure.

## Progress record — 2026-12-03

See [local acceptance report](reports/local-acceptance.md) for verified results and remaining checks. Original acceptance criteria remain applicable; no production deployment or closure approval has been given.
