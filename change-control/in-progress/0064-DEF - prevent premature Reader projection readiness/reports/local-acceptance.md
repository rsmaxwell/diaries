# 0064 — Local acceptance report

Status: implementation and technical local validation passed; deployment and closure open.

## Diagnosis and correction

A quiet-period timer and SUBACK did not establish completion of retained replay. Deterministic delayed-image regression reproduced premature readiness. Agreed protocol: retained QoS 1 `diaries/manifest`, schemaVersion 1, distinct canonical topic counts for diaries, pages, fragments, marquees and images. Responder invalidates old manifest before reconciliation, checks reconciled key equality, publishes acknowledged manifest; runtime canonical membership updates serialised with data acknowledgement before count publication. Reader subscribes manifest first, then canonical filters; readiness requires valid manifest, acknowledged subscriptions and exact per-family membership. Duplicates idempotent, tombstones remove membership; malformed canonical payload membership separate from validity. Timeout fails rather than declares ready. Live invalidation withdraws readiness and replacement recovers on existing connection. Quiet-period configuration removed; local and Playbooks ACL/config coordinated. No new RPC permissions for Reader.

Focused verification: 13 Responder unit tests and two real-broker manifest tests passed, including 12600-topic fixture repeated three times. Reader delayed-image regression green; focused manifest/readiness/MQTT tests, nine broker integration tests and two lifecycle tests passed (subsets of full suite, not added to totals). Broker ACL withheld image prevented readiness even with SUBACK; production-sized replay 5376 objects in 507 ms after canonical subscription. Local initial startup replay 514 ms; manifest preceded canonical subscription, readiness only after full replay.

## Residual protocol limitations

Counts are not identities or content fingerprints; equal-count stale or substituted objects cannot be detected by manifest alone. Publication is not a transactional batch across database and MQTT; failures latch recovery-required and attempt manifest invalidation; a disconnected publisher may be unable to invalidate stale manifest. Restart/reconciliation is required after latched failure. Acknowledged publishes add latency. Strict Reader config rejects removed quiet-period property: coordinate image, ACL and configuration on deployment and rollback. No epoch or revision protocol introduced.

## Shared integrated validation — 3 December 2026

Baseline parent HEAD `017b7b14a19475d6f3c9c93318c0038043936caa`, Reader `0fb2b14c8e6c9d0e349d5fad1844be1cc1840faa`, Responder `de71077144539e2002d8f23f525edef4fab611bb`, Editor `d9046b902f4d92d15cd4ac12bcc5ffedef1d3aa8`. Tests used uncommitted implementation changes on those revisions, not released images.

| Suite | Total | Passed | Failed/errors | Skipped |
|---|---:|---:|---:|---:|
| Reader | 169 | 169 | 0 | 0 |
| Responder (disposable PostgreSQL 18 and Mosquitto) | 389 | 388 | 0 | 1 |
| Total | 558 | 557 | 0 | 1 |

The skipped test was `filesDialogDeletionEndToEnd`, requiring a browser client fixture. The full Responder run finished at approximately 18:56 UTC. Earlier failures exposed 0066 and outdated placement/IMAGE marquee test expectations; the final integrated run passed. No production database was used for the disposable integration tests. Schema was copied from local development; synthetic seed records were used. No new migration required.

Local Docker builds succeeded using existing Windows wrappers. Initial reported image IDs: Editor `ad99c3e3c3e9`, Reader `893a5410570e`, Responder `7e0cdfd9856d` (not publication digests). All five local containers healthy. Published smoke stopped before local Docker-build started because both use the common database directory. Eight initial Reader browser checks passed by owner confirmation.

| Family | Baseline | With three test fragments | After deleting C | Final cleanup |
|---|---:|---:|---:|---:|
| Diaries | 10 | 10 | 10 | 10 |
| Pages | 683 | 683 | 683 | 683 |
| Fragments | 2331 | 2334 | 2333 | 2331 |
| Marquees | 2269 | 2272 | 2271 | 2269 |
| Images | 85 | 85 | 85 | 85 |
| Total | 5378 | 5384 | 5382 | 5378 |

Independent broker topic membership, database, manifest and Reader counts agreed at initial and final baseline. All six synthetic canonical topics absent after cleanup; no remaining test IDs, 2091 fragments or locks in database. Reader ready with zero invalid messages and all reported relationship counters zero. Entity counts and targeted checks do not prove every historical row unchanged.

Independent Reader restart reconstructed 5382 objects with other container start times unchanged; canonical subscription to snapshot publication 509 ms. Independent Responder restart left Reader running; observed HTTP 200 -> 503 -> 200 (first 503 at 19:35:58.335, first recovered 200 at 19:36:05.049 UTC). Reconciliation succeeded, replacement manifest published, Reader recovered all 5382 objects. Owner confirmed remaining test fragments visible in Editor after restarts and deleted without errors.

A Paho 1.2.5 temporary synchronisation subscriber `pendingFlows` NullPointerException occurred after successful reconciliation and manifest publication. Same exception recorded in September and November historical logs; shutdown implementation unchanged. Permanent RPC listener subsequently answered health successfully. Root cause not proven; deferred separately to 0067, not a demonstrated regression. No log suppression.

## Outstanding before closure

- Explicit Reader confirmation that year 2091 has disappeared and post-operation/restart browser presentation checks not already confirmed. Independent local date/page alias payload verification has not been completed; canonical checks alone do not establish alias consistency. Review original 0066 cross-page and chronology acceptance coverage rather than claim every scenario independently exercised.
- Resolve disposition of skipped browser test (manual equivalent or explicit approved deferral).
- Separate attributable Git commits, pins and publication; record final image digests and deployed configuration. Overlapping Reader/Responder Jenkins builds and effective Gradle isolation checks required by 0064 remain outstanding; run published-image smoke with matching configuration, not simultaneously with local Docker-build.
- Coordinated production rollout and rollback review and explicit approval; verify read-only production acceptance, no synthetic production writes. No production rollout yet.
- Archive private evidence securely, classify temporary tools/worktrees, record final revisions and obtain explicit formal closure approval. Move directories from outside them with Explorer windows closed.

Shared raw evidence index: [0066 evidence](../../0066-DEF%20-%20correct%20Fragment%20page%20resolution%20during%20sequence%20normalisation%20publication/evidence/README.md). Existing 0064 Jenkins build-25 and concurrency evidence remains in its own evidence directory.
