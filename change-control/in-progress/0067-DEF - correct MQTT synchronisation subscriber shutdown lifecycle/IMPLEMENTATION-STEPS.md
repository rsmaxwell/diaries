# Implementation steps

## Step 1 — Baseline and independent reproduction — IN PROGRESS
After 0064 and 0066 close, move the defect into in-progress. Verify parent/submodule revisions, pins, branch and status; preserve local work. Review historical commit 50ae8b4 and original rationale, Paho 1.2.5 source and dependency resolution. Inspect disconnectForcibly, close, sender stop and ClientState resource disposal. Use disposable broker and synthetic retained fixtures, including production-sized trees and repeated startup/restart cycles. Capture logs, thread/resource state and timings; agree a bounded cleanup budget and reproduction matrix. Verify historical and current symptoms are equivalent rather than assuming identical causes.

**Acceptance:** Documented baseline, evidence-supported causal hypothesis and agreed regression plan; distinguish intermittent reproduction from deterministic failure.

## Step 2 — Regression and correction design — OPEN
Create a focused regression/harness that detects asynchronous Paho sender exceptions, incomplete termination and timeout/hang behaviour (not merely a successful main thread return). Exercise normal, large replay, connection loss, disconnect timeout and partially connected paths. Evaluate bounded graceful disconnect, safe forced fallback and compatible upstream fixes; review impact on shared MQTT consumers before changing dependencies. No log suppression or arbitrary delay as the sole remedy.

**Acceptance:** Red evidence or explicitly documented intermittent reproduction; narrow reviewed correction with bounded lifecycle and no readiness contract regression.

## Step 3 — Implement and validate — OPEN
Implement approved correction in the appropriate repository. Preserve replay drain/barrier and manifest publication contract, explicit failure handling and permanent MQTT client isolation. Run focused tests and repeated real-broker scenarios with measured cleanup and startup times. Verify retained state and temporary client thread/resource termination, including failure paths. Record exact run counts and failures, not just a claim that the race is gone.

**Acceptance:** Regression passes and no observed shutdown exceptions/leaks within agreed matrix; bounded cleanup and no material startup degradation.

## Step 4 — Full regression and local acceptance — OPEN
Run relevant full Responder and Reader suites, and MQTT RPC consumer tests if dependency changed. Use existing local Docker wrappers; verify cold startup, independent Reader and Responder restarts, manifest replacement and Reader 503-to-200 recovery, per-family counts, retained payloads and Editor RPC health. Compare with 0064/0066 evidence; record warnings, skipped tests, revisions and image identities. Use disposable fixtures for destructive testing.

**Acceptance:** All required local checks pass, no unexplained failures, risk and residual limitations documented.

## Step 5 — Deployment and closure — OPEN
Prepare separate attributable commits and coordinated deployment/rollback plan. Obtain approval before production rollout; verify startup logs, reconciliation, manifest, Reader readiness and RPC health without synthetic production writes. Record final evidence and Git references; obtain explicit formal closure approval. Run closure scripts outside the directory being moved and close Explorer windows displaying it.

**Acceptance:** Approved deployment and closure, correct repository pins and permanent evidence retained.
