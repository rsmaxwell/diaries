# 0064-DEF — Prevent premature Reader projection readiness during MQTT retained replay

## Type
Defect

## Status
To do — opened 2026-12-03. Investigation and implementation not started.

## Priority and dependencies
High (proposed): potential public Reader data completeness issue during startup/reconnection. Discovered during 0063-DEF concurrent build acceptance; independent application investigation, not a change to Gradle isolation. Coordinate with 0063 acceptance and schedule before further Reader-dependent feature work where practical. Production impact has not been reproduced.

## Summary and background
Reader build #24 and Responder #91 passed sequentially with independent Gradle homes. Concurrent Reader #25 and Responder #92 ran on pluto on 2026-12-02. Reader #25 failed one of 153 tests, `MqttReaderAclIntegrationTest.actualProjectionStoresValidImagesAndRejectsMalformedRetainedMetadata`, at line 190 (expected image count 1, actual 0). Responder #92 final result was not supplied when this record was created. Reader used `/home/gradle/.gradle-reader`; no Gradle journal lock error was reported in its console. The new defect does not establish that concurrency caused the failure.

## Observed behaviour
The test publishes valid retained image 60 and malformed retained image 61, starts the Reader and waits for `projection.status().ready()`. The initial replay snapshot was published with zero images at 21:59:24.631, 228 ms after the image subscription acknowledgement log. Malformed image 61 was rejected at 21:59:25.979, 1.348 s after snapshot publication. The test failed the image-count assertion. The later fate of image 60 is not established by this log.

## Expected behaviour
Define a truthful readiness contract: do not represent incomplete retained replay as a complete ready snapshot. Valid retained content should be projected, malformed metadata rejected and counted, and live updates handled without loss. Startup and reconnect must have bounded, explicit failure/degraded behaviour if completeness cannot be established. Preserve a legitimate empty dataset; silence alone must not be treated as proof of completeness. If the protocol cannot establish completeness with current contracts, document the limitation and agree a compatible design before implementation.

## Reproduction
Baseline Diaries parent `cb8f625fa744a27ba84a5bc0b97c1c5714caea90`, Reader submodule `0fb2b14c8e6c9d0e349d5fad1844be1cc1840faa`, Reader pipeline `6915fe28eeba713d905830f95b195ae56838893d`; Responder pipeline published revision `9918c3a`. Verify actual checked-out revisions before reproducing. Test uses disposable Mosquitto 2.0.22 via Testcontainers. Run the focused test from the Gradle root with the existing project build tooling (`:diaries-reader:test --tests '*MqttReaderAclIntegrationTest.actualProjectionStoresValidImagesAndRejectsMalformedRetainedMetadata'`). Compare isolated and concurrent Jenkins runs; add deterministic delayed-delivery/callback tests rather than rely on incidental load. Do not use production MQTT for synthetic messages.

## Evidence
See `evidence/` for original monitoring, Reader #25 console, test failure details and screenshot. See `reports/initial-analysis.md` for source observations and open questions.

## Scope
- Reader: MQTT subscription lifecycle, decoding/callback ordering, projection staging/publication and readiness consumers (including HTTP/health and user-facing behaviour).
- MQTT contract: inspect broker/Paho ordering, retained replay semantics, reconnect, ACL/SUBACK, QoS, generation isolation and potential explicit completion protocol. Consider Responder publication/contract changes only if justified and approved; no assumed database migration.
- Tests: focused deterministic regression, actual broker integration, empty dataset, delayed valid and invalid messages, reconnect, live updates, failures and stale generations; full Reader suite and concurrent Reader/Responder builds.
- Deployment: existing image publication and local smoke workflow; production rollout only after acceptance/approval. No change to Gradle homes, PVC, unrelated Playbooks or unrelated features anticipated.

## Implementation steps
See `IMPLEMENTATION-STEPS.md`.

## Acceptance criteria
- [ ] Reproduce or deterministically model the premature readiness failure and document the agreed readiness contract and root cause, distinguishing application and test defects.
- [ ] Valid image 60 is present and malformed image 61 rejected/count recorded at the appropriate agreed readiness boundary; delayed processing does not cause false completeness. No test disabled or timeout-only workaround.
- [ ] Legitimately empty datasets, delayed retained messages, live updates, reconnects, subscription failures and replay timeouts behave consistently; old generations cannot corrupt current snapshots; ACL behaviour remains intact.
- [ ] Readiness/health and public Reader behaviour reflect the agreed contract; incomplete data is not silently presented as complete.
- [ ] Focused deterministic tests and full Reader suite pass; overlapping Reader/Responder Jenkins builds pass using isolated Gradle homes. Record effective paths, revisions, timestamps and results; do not claim 0063 acceptance retrospectively without evidence.
- [ ] Relevant local smoke checks and approved production startup/reconnect verification completed or explicitly dispositioned; no synthetic production data or secrets in evidence.
- [ ] Review diffs, compatibility and rollback; classify/archive any feature tooling; record evidence and obtain formal closure approval.

## Validation and Git references
Pending. No implementation commits yet. Baseline references above are evidence, not fix revisions.

## Deployment and rollback
Prefer a backwards-compatible Reader-only change if feasible. Record previous image and configuration before deployment; rollback to prior known-good Reader image/configuration using established deployment workflow. If MQTT contract changes prove necessary, establish coordinated rollout and rollback before implementation. Preserve 0063 infrastructure and existing caches.

## Completion summary
Pending; no root cause or production fix claimed.
