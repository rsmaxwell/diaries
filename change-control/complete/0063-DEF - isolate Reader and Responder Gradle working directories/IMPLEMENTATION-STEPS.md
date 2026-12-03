# 0063-DEF — Implementation steps

Status: CLOSED with approved exception, 2026-12-03.

## Step 1 — Baseline and integrated implementation — CLOSED
Verify Windows pipeline checkouts and mango Playbooks branch, revisions, status and remotes; check parent/submodule state where relevant. Inspect current Jenkins jobs, pod specifications, builder provisioning/upgrade paths, Gradle properties handling, PVC mounts and actual capacity. Confirm build 89 failure evidence from 0058 and retain a safe rollback baseline. Implement the independent Gradle homes, persistent provisioning, secure properties installation and same-component concurrency protection as one coherent increment. Preserve existing caches and unrelated local changes. Validate pipeline syntax, provisioning and permissions, publish the separate repository changes and install builder configuration using the established mango workflow or a narrowly scoped non-destructive provisioning action. Record exact commands and revisions.

**Acceptance:** Integrated implementation is published and both homes are available to their respective pods, without destructive storage operations. Existing consumers remain configured.

## Step 2 — Consolidated concurrent-build regression and closure — CLOSED
Run Reader and Responder builds concurrently and confirm actual overlap of Gradle stages. Capture timestamps, effective Gradle home paths (without exposing properties), results, image tags/digests, and relevant logs. Verify same-component concurrency safeguards, persistence and repeatability; fix failures and repeat only affected checks. Do not deploy newly built images to production merely for this defect. Record rollback, final revisions and acceptance in `reports/` and `evidence/` within this defect. Obtain owner approval before marking the steps CLOSED and moving the defect to `change-control/complete/`. Run closure from outside the moved directory and close Explorer windows displaying it.

**Acceptance:** Both overlapping builds succeed with independent caches; evidence and rollback are accepted and formal closure approved.

## Closure decision — 2026-12-03
Owner approved formal closure with the concurrent Reader integration failure explicitly referred to 0064-DEF. Step 2 original acceptance was not fully met: Reader #25 failed one MQTT integration test; Responder #92 succeeded, Gradle homes were distinct, and no journal lock failure was reported. Live non-main branch and fresh-cluster tests were not performed. See consolidated acceptance and formal closure reports.
