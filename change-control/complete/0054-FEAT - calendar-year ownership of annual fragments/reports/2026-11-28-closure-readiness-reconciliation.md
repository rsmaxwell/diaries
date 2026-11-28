# 0054-FEAT — Closure readiness and evidence reconciliation (28 November 2026)

**Disposition: production cutover ACCEPTED; formal feature closure NOT YET APPROVED.** This is an additive report. It does not supersede a newer Windows working-tree Step 3 record or claim tests that have not been evidenced.

## Sources and precedence

- `reports/2026-11-28-step-3-development-acceptance-and-production-preflight.md` in the supplied Step 3 update: accepted Angular 289/289, Gradle builds, development annual database and MQTT state, delete/tombstone absence of 2355/2356, Reader 1828/1832/1834, Quill Save recovery and drag/reorder checks.
- `reports/2026-11-28-production-cutover-acceptance.md` from the previously prepared additive ZIP: fresh backup, successful migration, deployment, database validation, production browser tests and publication logs.
- `reports/2026-11-28-calendar-year-contract-for-0053.md` from the same ZIP: annual model and Reader handoff.
- User's MQTT Explorer screenshot `evidence/step-3/production-mqtt-years-20261128-163809.png` shows nine year/preamble topic payloads. Screenshot does not expose retain flags explicitly.
- Production terminal evidence reviewed in chat on 28 November 2026; preserve original user logs under feature evidence when available. The 2026-11-27 source bundle predates implementation and does not establish the exact currently installed source.

## Accepted production facts — no need to rerun

1. Backup `20261128-161628Z` verified on pluto and after pull on mars; immutable Btrfs snapshot `20261128-162013Z` verified and protected by a `0054-FEAT production pre-migration recovery` hold.
2. PostgreSQL migration completed with `UPDATE 0` POSTAMBLE, `UPDATE 9` annual owner conversion, `COMMIT`. Nine PREAMBLE records preserved IDs, years, sequences and versions, with NULL diary/page/month/day. DATED count 2,322; ownership and placement constraints verified.
3. Ansible deployment recap `ok=51 changed=3 failed=0 unreachable=0`; client `0.0.9-build-83`, responder `0.0.9-build-88`, Reader `0.0.9-build-12` confirmed running and healthy; database and broker healthy.
4. User confirmed all five production browser checks PASS: 1828 three preambles, 1832 two, 1834 one; Editor annual edits/order persisted after refresh; ordinary DATED reading/editing regression.
5. Responder startup logs show publication of all nine annual year topics; subsequent Editor operations publish both fragment-identity and year-index topics. MQTT Explorer shows corresponding nine non-empty JSON payloads. Responder ERROR/FATAL search had no matches in inspected window.

## Criterion-level reconciliation

| Acceptance area | Evidence available | Disposition |
| --- | --- | --- |
| Core calendar-year ownership; persisted schema and unchanged migrated identities | Production migration before/after and constraints | **PASS** |
| Existing DATED Page ownership/rendering | Production DB and fifth browser test | **PASS** |
| Multiple PREAMBLE entries/order; edit persistence | 1828 and 1832 production browser tests, Editor updates | **PASS (PREAMBLE)** |
| Year index/fragment MQTT publications and Reader compatibility | Startup logs, MQTT Explorer screenshot, Reader browser acceptance | **PASS (observed production cases)** |
| Development source regression | Accepted Angular 289/289; Java/Reader Gradle builds; prior local checks | **PASS for documented scope** |
| Development deletion/tombstone absence | Deleted IDs 2355/2356 absent from database, retained fragment and year topic scan | **PASS for tested deletion** |
| Production rollback source availability | Pre-cutover complete backup and held verified mars snapshot | **PASS for backup integrity; live restore not performed** |
| Annual-only year and empty-Diary entry; two Diaries sharing a calendar year | Explicitly outstanding in Step 3 preflight | **NOT PROVED in supplied evidence** |
| EPILOGUE creation/update/delete and ordering; annual IMAGE | EPILOGUE absent in production; focused workflow reports not supplied | **NOT PROVED in supplied evidence** |
| Lock/unlock and sequence normalisation across year-only annual fragments | Step 2 implementation target; complete focused test receipts not supplied | **NOT PROVED in supplied evidence** |
| Legacy retained topic cleanup, reconnection/replay and second restart convergence | Step 3 explicitly requested; log shows new publication, not comprehensive cleanup/restart test | **NOT PROVED in supplied evidence** |
| Deep link `/fragments/{id}` and physical Reader URL compatibility | 0054 criterion; no explicit accepted deep-link receipt seen | **NOT PROVED in supplied evidence** |
| Repeated migration idempotence, anomaly reporting, text/image/lock content checksums and old diary provenance manifest | Transaction and row inventory shown; no full second-run or provenance evidence reviewed | **PARTIAL — reconcile existing migration reports** |
| Versioned source / Git status, original terminal transcripts and rollback runbook receipts | Commit references reported earlier; not inspected in latest Windows tree | **EVIDENCE INDEX PENDING** |

The missing cases are *evidence gaps*, not observed production defects. Review existing current feature `reports/`, `tests/` and `evidence/` on Windows before running anything. If a test is already accepted, cite its actual report instead of repeating it. Use focused **local** tests for remaining functional cases; avoid destructive production trials or restore drills where existing accepted recovery evidence is sufficient.

## Shortest route to closure

1. Apply this additive file alongside the previous production-evidence ZIP using Beyond Compare; preserve all newer local work.
2. On Windows, inventory actual current feature reports, evidence, tests and Git revisions; match each unresolved row above to an existing test/report. Preserve raw transcripts in this feature directory, not `/home/richard` or the Playbooks repo.
3. For any genuine gap, perform one consolidated set of focused development integration checks covering annual-only year, two-Diary access, EPILOGUE and IMAGE, lock/order, replay/legacy tombstones and links. Prefer tests over manual production data mutation. Record outputs under the feature.
4. Update the Step 3 acceptance report and implementation steps only after evidence supports the status. Do not mark Step 3 CLOSED or move the feature to `complete` without formal acceptance.
5. Once the full feature is accepted, coordinate the 0053 dependency release and decide when to release the mars snapshot hold. Preserve rollback compatibility until then.

## 0053 coordination

Annual ownership and the nine production year/preamble topics are verified. 0053 must consume `(year, placement, sequence, id)` for annual content, preserve physical Page/Diary on DATED content, and not introduce fake annual owner IDs. Canonical calendar-first routes are 0053 scope. Treat EPILOGUE ordering and year-only cases as acceptance points, not as proven from the existing production screenshot.
