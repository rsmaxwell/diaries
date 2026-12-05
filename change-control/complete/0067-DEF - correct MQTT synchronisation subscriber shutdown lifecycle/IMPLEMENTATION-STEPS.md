# Implementation steps

## Step 1 — Baseline and independent reproduction — COMPLETE (2026-12-05)
After 0064 and 0066 close, move the defect into in-progress. Verify parent/submodule revisions, pins, branch and status; preserve local work. Review historical commit 50ae8b4 and original rationale, Paho 1.2.5 source and dependency resolution. Inspect disconnectForcibly, close, sender stop and ClientState resource disposal. Use existing local development broker for read-only production-sized replay and disposable JVM probes; reserve isolated synthetic fixtures for destructive tests. Capture logs, thread/resource state and timings; agree a bounded cleanup budget and reproduction matrix. Verify historical and current symptoms are equivalent rather than assuming identical causes.

**Acceptance:** Documented baseline, evidence-supported causal hypothesis and agreed regression plan; distinguish intermittent reproduction from deterministic failure.

**Outcome:** R01 reproduced the original exception; R03 passed 52/52; R04 exposed a separate startup loop; R05–R09 passed their respective functional/containment checks. D01–D10 approved 2026-12-05. See `reports/step-1-investigation.md`.

## Step 2 — Regression and correction design — COMPLETE (2026-12-05)
Create a focused regression/harness that detects asynchronous Paho sender exceptions, incomplete termination and timeout/hang behaviour (not merely a successful main thread return). Exercise normal, large replay, connection loss, disconnect timeout and partially connected paths. Evaluate bounded graceful disconnect, safe forced fallback and compatible upstream fixes; review impact on shared MQTT consumers before changing dependencies. No log suppression or arbitrary delay as the sole remedy.

Design the approved separate executor ownership and cleanup helper, including constructor/connect failure, disconnect bounds, independent cleanup of both clients, original/suppressed exceptions, interrupt preservation and fatal startup propagation. Specify actual Responder exit/shutdown-hook tests, Docker restart/recovery tests and Reader manifest versus RPC readiness tests. The 3-second executor wait allowance does not bound the preceding disconnection call. Retain Paho 1.2.5; no library fork or dependency upgrade in 0067.

**Acceptance:** Red evidence or explicitly documented intermittent reproduction; narrow reviewed correction with bounded lifecycle and no readiness contract regression.

**Outcome:** D11–D20 approved 2026-12-05. Detailed lifecycle design, timing allowances, readiness contract and regression matrix recorded in `reports/step-2-design.md`. Step 1 reproduction supplies red evidence; permanent implementation tests were subsequently implemented and validated in Step 3.

## Step 3 — Implement and validate — COMPLETE (2026-12-05)
Implement approved correction in the appropriate repository. Preserve replay drain/barrier and manifest publication contract, explicit failure handling and permanent MQTT client isolation. Run focused tests and repeated real-broker scenarios with measured cleanup and startup times. Verify retained state and temporary client thread/resource termination, including failure paths. Record exact run counts and failures, not just a claim that the race is gone.

Implement and test the approved helper and orchestration; follow the U/S/I matrix in `reports/step-2-design.md`. Actual process and deployment tests A01–A09 may span Steps 3–4; do not equate diagnostic JVM results with application acceptance.

**Acceptance:** Regression passes and no observed unexpected shutdown exceptions/leaks within agreed matrix; bounded cleanup and no material startup degradation.

**Outcome:** Implementation-level acceptance passed: 38 focused tests, 50/50 real-broker replay cycles, 10/10 full corrected startups, adverse-condition containment and actual early fatal Responder exit. Parent d31d575 pins Responder c652c97. See `reports/step-3-implementation.md` and `reports/EVIDENCE-INDEX.md`. Full application acceptance and private evidence backup/cleanup remain outstanding.

## Step 4 — Local acceptance — COMPLETE (reduced scope, 2026-12-05)
Run relevant full Responder and Reader suites, and MQTT RPC consumer tests if dependency changed. Use existing local Docker wrappers; verify cold startup, independent Reader and Responder restarts, manifest replacement and Reader 503-to-200 recovery, per-family counts, retained payloads and Editor RPC health. Compare with 0064/0066 evidence; record warnings, skipped tests, revisions and image identities. Use disposable fixtures for destructive testing.

**Acceptance:** All required local checks pass, no unexplained failures, risk and residual limitations documented.

**Outcome:** User confirmed all four local browser checks passed on 2026-12-05. The agreed reduced scope relies on Step 3 diagnostics and normal browser smoke acceptance; the additional full suites, restart and fault scenarios were not undertaken in Step 4. See `reports/step-4-local-acceptance.md`. Original broader criteria remain open where not demonstrated.

## Step 5 — Deployment and closure — IN PROGRESS (deployment and acceptance complete; closure approval pending)
Prepare separate attributable commits and coordinated deployment/rollback plan. Obtain approval before production rollout; verify startup logs, reconciliation, manifest, Reader readiness and RPC health without synthetic production writes. Record final evidence and Git references; obtain explicit formal closure approval. Run closure scripts outside the directory being moved and close Explorer windows displaying it.

**Acceptance:** Approved deployment and closure, correct repository pins and permanent evidence retained.

**Outcome:** Production deployment approved and completed 2026-12-05. Responder build 95 healthy; manifest publication, temporary client cleanup (25/108 ms), permanent RPC and getVersion status 200 verified; all four production browser checks passed. Playbooks ccc4d28 published. See `reports/step-5-production-acceptance.md`. User agreed to transfer private evidence backup verification and build housekeeping to 0074 without deleting originals. Await explicit formal closure approval.

## Formal closure - COMPLETE (2026-12-05)

Formal closure approved by Richard on 2026-12-05.
Production acceptance passed with Responder build 95.
Outstanding private evidence backup verification and build housekeeping transferred to 0074.
Original build evidence retained pending independent backup verification.
