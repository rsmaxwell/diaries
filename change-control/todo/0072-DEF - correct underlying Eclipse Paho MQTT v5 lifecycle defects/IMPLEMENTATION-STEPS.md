# 0072-DEF — Implementation steps

**Status:** TODO

## Step 1 — Upstream baseline and issue review — OPEN

Review 0067 evidence, pin upstream revisions, identify relevant
v3/v5 differences and existing issue or patch candidates.
Confirm the two defects against the selected baseline.

## Step 2 — Regression tests and correction design — OPEN

Design deterministic tests for worker startup and termination,
including adverse connection failures, interruptions, races and
deadlocks. Review lock ordering, self-join and bounded shutdown.
Agree the correction and upstream contribution strategy.

## Step 3 — Candidate implementation and library validation — OPEN

Evaluate available upstream corrections or develop a reviewed
patch. Run focused and full library regressions and the 0067
diagnostic matrix. Preserve source and artifact provenance.

## Step 4 — Consumer compatibility and adoption decision — OPEN

Assess MQTT RPC and Diaries compatibility and other affected
consumers. Agree official release, pinned upstream build or
maintained patch policy, if adoption is warranted.
Require explicit approval before dependency changes.

## Step 5 — Acceptance and closure — OPEN

Record tests, remaining limitations, upstream disposition,
dependency decisions and rollback requirements. Obtain
explicit closure approval.
