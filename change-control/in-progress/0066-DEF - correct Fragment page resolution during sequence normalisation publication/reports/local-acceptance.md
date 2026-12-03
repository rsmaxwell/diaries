# 0066 — Local acceptance report

Status: narrow correction implemented and local technical tests passed; outstanding checks and deployment remain open.

## Diagnosis and independent reproduction

`FragmentSequenceNormaliser` constructs Fragment objects from DTOs retaining persisted page ID but not inflated Page. `DiaryContext.resolveFragmentState` attempted to construct Marquee before resolving Page; Marquee constructor rejected missing resolved Page. Update/delete RPC could fail after database commit. Two original `ImageWiringIntegrationTest` methods failed on isolated pre-0064 baseline (`de71077144539e2002d8f23f525edef4fab611bb`), independently of manifest changes.

Correction resolves authoritative Page via `inflatePage(fragment.getPageId())` when a marquee DTO exists, Page is absent and page ID exists. Existing Page preserved, missing lookup fails, page-less annual fragments without marquee remain valid. Marquee diagnostic clarified without relaxing guard. Six new DiaryContext tests; red run 11 total, three expected failures; green 20/20 with sequence normaliser tests. Both original real DB/MQTT integration methods passed independently (2/2), then in combined suite. Red unit XML overwritten by subsequent run; terminal result is evidence, not retained red XML. Correction isolated to DiaryContext, Marquee and DiaryContextTest; unrelated fixture maintenance attributed to 0064 (six builder expressions, five placement-related failing cases, and outdated IMAGE marquee lifecycle expectation).

## Local Editor and retained verification

Temporary TEXT DATED fragments A=2358, B=2359, C=2360 on existing page 692, marquees 2276/2277/2278. Created 8 March 2091, reordered C/A/B, moved A to 9 March, normalised B to sequence 2 on 8 March, deleted C and normalised B to sequence 1 (version 5); A sequence 1/version 6. Independent canonical payload comparisons matched database, including versions, ownership, text and geometry; C and its marquee absent. Both remaining objects survived independent restarts and were deleted without error. Final database and broker absence of all six temporary IDs verified. No production writes.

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

See [evidence index](../evidence/README.md). The 0064 protocol limitations also apply to combined publication paths; this fix does not make post-commit publication atomic.
