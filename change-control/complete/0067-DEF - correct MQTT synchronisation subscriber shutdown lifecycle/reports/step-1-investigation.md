# Step 1 — Investigation and approved design baseline

Completed 2026-12-05; D01–D10 explicitly approved in the conversation on that date. Step 2 starts with design, not implementation or deployment approval.

## Baseline and findings

Parent baseline af4c96a; Responder 0a1b6d7ff1a43a7ea3d396bc72e421b576fa52ab; Editor 2335b918c88445029d1d7014a0cb79204dfe245e; Reader 7714fb7a484ef13fb836cdd586f28d4e81a3db8e. Paho MQTT v5 1.2.5, Java 25.0.2 development runtime. Recheck actual checkout before changes. Historical evidence remains in initial-analysis.md. The original forced-disconnect rationale dates to 50ae8b4: avoid a readiness dependency while unwinding large replay.

Ten normal Responder startups succeeded with 10,661 retained and database entries; nine thread inspections showed no surviving temporary workers. Full startup averaged approximately 17.96 s; manifest to permanent connection initiation approximately 103 ms (not isolated cleanup). R01 independently reproduced the exact historical pendingFlows NPE at ClientState.get:844 and CommsSender.run:130. Bytecode and source support a race: target STOPPED makes isRunning false before actual worker exit; close nulls state while a sender may still access it. Exact historical interleaving not directly observed. R04 twice reproduced a connection task stuck in CommsReceiver.start:86 / ConnectBG.run:785 despite cancellation. The startup loop ignores interruption; the precise state transition is inferred.

## Experimental record

All diagnostic runs used the installed runtime; normal replay read the existing development retained tree, not PostgreSQL. Network-fault injection and held-worker tests were local to diagnostic processes. Preserve original build evidence directories; the transcript names below identify evidence supplied for review. No private logs or effective configuration copied into this report.

| Test | Result | Observation | Transcript (20261205 time) |
|---|---|---|---|
| B01–B10 | 10/10 PASS | Normal startup; no observed exceptions | 084654, 085141, 085530, 090529, 090939, 091925 |
| R01 | Diagnostic FAIL; reproduction PASS | 10,661 topics; original NPE, 1 error | 094118 |
| R02 | Not executed | Artificial scheduling unnecessary for independent reproduction; deterministic regression remains useful | — |
| R03 initial + batch | 51/51 PASS | Batch 50: replay min/mean/max 1380/1547.08/1707 ms; each cleanup 1 ms | 094423, 094943 |
| R04 | FAIL twice | Non-terminating Paho connection task; close prohibited | 095756, 100003 |
| R05 original | Functional pass, runner FAIL | Deliberate socket closure counted as unexpected by initial assertions | 100257 |
| R06 | PASS | 352 ms wait for synthetic held task | 100517 |
| R07 | PASS | 3006 ms wait; close prohibited until synthetic task released | 100649 |
| R08 | PASS | 151 ms; interrupt preserved; close prohibited until release | 100901 |
| R05 corrected Java | Java PASS, runner FAIL | Expected socket error logged; runner still rejected severe log | 101604 |
| R05 corrected runner | PASS | Snapshot rejected; 1 expected error, 0 unexpected; no survivors | 101818, 101935 |
| R03 final regression | PASS (total 52/52) | 1551 ms replay, 1 ms cleanup, no errors or survivors | 101935 |
| R09 | PASS | Real stuck non-daemon worker; intentional exit 2; process exited in 3600 ms, no external timeout | 105932 |

Final R05 evidence: `build/development-infrastructure/0067-lifecycle-R05-20261205-101757-216`; final R03: `0067-lifecycle-R03-20261205-101803-801`; R09: `0067-lifecycle-R09-20261205-105908-683` under the same build directory. R01: `0067-lifecycle-R01-20261205-094029-203`; R03 batch: `0067-lifecycle-R03-20261205-094550-473`; R04: `0067-lifecycle-R04-20261205-095732-874` and `0067-lifecycle-R04-20261205-095939-092`. Earlier failures are retained, not overwritten by later PASS results. R05 permits only the narrowly classified deliberate subscriber socket-closure error, not generic Paho errors. R07/R08 release synthetic workers for recovery; they do not repair a stuck library task. R09 is a separate JVM probe, not actual Responder shutdown-hook validation.

## Upstream investigation

Repository https://github.com/eclipse-paho/paho.mqtt.java ; latest stable release identified in investigation 1.2.5, development 1.2.6-SNAPSHOT. GitHub retrieval found identical MQTT v5 blobs across v1.2.5, master and develop: CommsReceiver 5ab52b4b1045b6414c6c49dd4c2a94207e35a58a; CommsSender 6c8146ce70cac4eacb7150e42a767fca76a72f83; ClientState 216d62c2d89e5f67f40e2d261d1683faa14ab38f; ClientComms 7a8463242fdc1cb25bd0f38d7a23d39da0c5a605; CommsCallback 7e7cdd7a312aaf90a4cb8225613c1acfdcc2cfec. MQTT v3 contains startup/termination changes but unbounded joins and ignored interrupts require caution. Historical deadlock commits f0eae3a, d97cc69, 33ec0bf. No verified upstream MQTT v5 fix selected. Separate library investigation approved; no direct port of v3 code or upstream contribution yet.

## Approved decisions

| ID | Decision |
|---|---|
| D01 | Retain official Paho 1.2.5. |
| D02 | Separate six-thread scheduled executor per temporary synchronisation client. |
| D03 | Confirm executor termination before client close. |
| D04 | Initial two-second executor termination wait; shutdownNow escalation and further one-second wait. |
| D05 | Normal cleanup target below 250 ms per client. |
| D06 | Propagate unsafe cleanup to existing fatal Responder exit path. |
| D07 | Retain Docker restart policies. |
| D08 | Distinguish valid Reader projection readiness from Responder RPC readiness; incomplete projection must not become ready. |
| D09 | Separate change-control investigation of underlying Paho defects. |
| D10 | Separate investigation of potential production Responder health-check discrepancy. |

## Step 2–4 requirements and residual risks

- Design bounded disconnect as well as bounded executor waits; disconnectForcibly timeout is not a total operation bound. No arbitrary sleeps, suppression, reflection or unsafe close. Handle failed construction, partial connect, interrupted wait, independent publisher/subscriber cleanup and original/suppressed errors. Do not initiate permanent RPC if temporary cleanup fails.
- Existing Responder main catches MQTT and other exceptions and calls System.exit(1/2). Verify actual process termination including shutdown hooks, Docker restart and recovery; R09 does not prove this integration behaviour.
- Keep manifest publication/invalidation and Reader projection correctness; a valid projection can be readable while RPC is unavailable. Exercise failure before manifest and failure after valid publication, then restart and Reader recovery. Preserve 0064/0066 guarantees.
- Existing Compose/template restart policy unless-stopped is retained. Production template HTTP health check appears weaker than local MQTT RPC health check; actual deployed configuration unverified. Investigate separately, not a 0067 Playbooks change.
- Regression design must explicitly cover normal and large replay, partial connection, network loss, termination timeout, interruption, fatal exit and repeated startup. Retain Paho 1.2.5 and assess full application behaviour. Finite tests do not prove absence of races; 250 ms target is normal operation only. No production rollout approved.
- D09/D10 are approved follow-on scopes; assign identifiers and create backlog records after verifying current change-control allocation, not from a possibly stale bundle.
