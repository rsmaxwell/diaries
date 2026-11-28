# 0054-FEAT — Current test-source closure reconciliation (28 November 2026)

**Disposition: production implementation accepted; Step 3 remains OPEN for narrowly scoped evidence gaps; formal feature closure is not approved.** This report is additive and is based on the 15-file `0054-closure-source-review.zip` from the current Windows checkout, not the older 27 November source bundle. No tests were run for this review; passing build/test evidence is cited from the existing Step 2/3 reports.

## Source and execution evidence

- Windows checkout inventory (user terminal `note(20261128-164316).txt`): parent `6633cc2632be800ca10aeb6a5199add37a60a8ad`, client `ea3aed71392a0428d8e770e6ba37048d07e24174`, responder `1c9ad84ddeb48857b03664f265fc212450c4090d`, reader `f4182c2a4837a816ad4deb62629b3749ded92fbb`; all `main`; no submodule modifications. New feature reports/evidence are untracked and must be preserved.
- Accepted regression summaries: Angular 289/289 and build (`reports/2026-11-28-step-2-acceptance.md`); Java responder/Reader Gradle `BUILD SUCCESSFUL` and development PostgreSQL/MQTT tests (`reports/2026-11-28-step-3-development-acceptance-and-production-preflight.md`). The reports do not establish which individual tests ran beyond their recorded scope.
- Production migration, backup/hold, image/health, five browser acceptances, database constraints and MQTT annual publications: `reports/2026-11-28-production-cutover-acceptance.md`, plus `evidence/step-3/production-before-0054.txt`, `production-migration-0054.txt`, `production-after-0054.txt`, `production-mqtt-years-20261128-163809.png`.
- The current `IMPLEMENTATION-STEPS.md` still describes Step 3 as entirely pre-cutover, which is historically accurate for its 12:04 revision but superseded by the production acceptance record. Update that document at formal Step 3 disposition, preserving original acceptance history.

## Source-level coverage confirmed in inspected test files

| Contract | Source evidence | Finding |
| --- | --- | --- |
| Year-only annual ownership; DATED physical ownership | `diaries-responder/.../model/FragmentOwnershipTest.java`; `diaries-client/src/app/model/annual-fragments.spec.ts` | **Unit contract covered** for PREAMBLE/EPILOGUE, null diary/page/date, and dated validation. |
| Two canonical annual topics and identity topic; DATED date topic; DTO removal | `diaries-responder/.../dto/FragmentAnnualTopicTest.java` | **Unit contract covered** for PREAMBLE and EPILOGUE; `publish(map)`/`remove(map)` confirm in-memory removal, **not real broker reconciliation**. |
| PREAMBLE and EPILOGUE rich-text creation, unchanged edit, cancel, retry after failed Save, unlock failure | `diaries-client/.../annual-editor/annual-editor.component.spec.ts` | **Mocked component tests covered**, plus accepted development Editor checks in Step 2. Creation is mocked RPC and does not prove persisted EPILOGUE end to end. |
| Annual ordering / reorder / lock acquisition / RPC failure rollback | `annual-editor.component.spec.ts`, `fragment-reorder.service.spec.ts`, `diaries-responder/.../utilities/FragmentSequenceNormaliserTest.java` | **Unit/service coverage**, including renumbering PREAMBLE without touching DATED/EPILOGUE; production PREAMBLE reorder additionally browser accepted. |
| Fragment lock/unlock conflict by user/session and retained lock field | `diaries-responder/.../handlers/FragmentLifecycleContractTest.java` | **Handler-level tests for DATED TEXT/IMAGE**: all seeds set `DATED` and have a Page. **Does not prove annual lock lifecycle at handler level**. Angular annual lock workflows have mocked coverage. |
| Annual IMAGE ownership and references | `annual-fragments.spec.ts` plus existing DATED IMAGE handler cases in `FragmentLifecycleContractTest.java` | **Validation-level support**, but not annual IMAGE create/update/delete persisted through full stack. |
| Reader year-owned PREAMBLE decode; tombstone handling | `diaries-web/.../mqtt/RetainedContractTest.java` | **Decoder-level coverage** of year-owned PREAMBLE payload and empty-payload tombstones; not EPILOGUE UI or end-to-end old-topic cleanup. |
| MQTT retained startup, live updates, tombstone, reconnect; Reader restart | `diaries-web/.../mqtt/MqttProjectionIntegrationTest.java` | **Generic Reader integration coverage** using physical-Diary fixture and IMAGE catalogue; not the 0054 year-owned legacy-topic reconciliation/second Responder restart requested in Step 3. |
| Production PREAMBLE end-to-end and DATED regression | Production cutover acceptance and 5/5 user-confirmed browser tests | **PASS for specifically exercised production years** 1828, 1832, 1834 and ordinary DATED. |

## Acceptance cases still not proved by these 15 files and cited reports

1. **Legacy retained annual-topic cleanup and convergence**: start Responder against legacy `diaryId/year` retained topics; confirm zero-byte tombstones for obsolete annual aliases, nine canonical annual retained records and preserved DATED/identity topics; restart again and demonstrate no further differences. Existing `FragmentAnnualTopicTest` does not exercise `Synchronise` against a broker.
2. **Annual-only year and empty physical Diary, shared collection across two physical Diaries**: component tests use a fixed `diaryId=1` and `year=1830`, and year initialisation uses DATED fragments. No supplied integration evidence shows manual year entry with zero pages, or two physical Diaries observing the same year-owned objects.
3. **EPILOGUE full lifecycle and IMAGE annual lifecycle**: the Editor's mocked PREAMBLE/EPILOGUE creation and reorder tests pass per accepted Angular suite, and a development EPILOGUE deletion was accepted for temporary IDs 2355/2356. This does not establish an end-to-end EPILOGUE create/update/delete **and** annual IMAGE create/update/delete across database, broker and Reader.
4. **Annual-specific lock/normalisation and cross-client visibility**: lock and sequence algorithms are covered separately, but the handler-level lock tests seed only DATED records. Confirm annual transactional behaviour end to end locally, especially placement-specific renumbering after delete/move.
5. **Legacy URL and fragment deep links**: Reader physical-Diary route `/diaries/11/2026/09?fragment=33` is covered by generic integration; no supplied test asserts compatibility of migrated annual fragment URLs and cross-Diary entry navigation.
6. **Migration second-run/idempotency/provenance**: successful production `UPDATE 9` and before/after audit prove the first transaction, not its repeatability or exhaustive original text/image/lock data manifest. The actual migration SQL and full pre-cutover row contents are outside this 15-file review. Evaluate migration idempotence locally only, never rerun an unreviewed migration against production.
7. **Paho temporary shutdown exception**: earlier development report describes a start/shutdown exception with recovered RPC; no supplied source test or subsequent error-free production window establishes the underlying exception is fixed. Keep separate and avoid blocking unrelated acceptance unless reproducible/material.

These are **unverified acceptance points, not observed production defects**. The `MqttProjectionIntegrationTest` is Testcontainers-based; source presence and accepted Gradle build do not by themselves prove Docker-dependent tests were executed in the captured run.

## Proposed final consolidated development acceptance run

- Preserve production unchanged and the active `mars` snapshot hold `20261128-162013Z` containing backup `20261128-161628Z`.
- Add one feature-local automated integration suite, or a small number of coherent test fixtures, to exercise **(a)** a local fresh/legacy MQTT tree with two Responder restarts, tombstones and canonical topics; **(b)** one calendar year reached through two Diaries plus an empty Diary/annual-only year; **(c)** EPILOGUE and IMAGE annual create/update/delete with lock, sequence, Reader and deep-link assertions; **(d)** second local SQL migration execution and original-row field fidelity/provenance. Prefer tests and fixtures under the feature `tests/` and permanent application tests in the appropriate component. Avoid writes to production.
- Run one consolidated targeted regression/build after those changes, capture exact executed tests and transcripts in this feature `evidence/step-3/`, and document any Docker/Testcontainers skips explicitly. Do not repeat accepted 289 Angular tests or the production browser checks without affected changes.
- If full integration fixtures are disproportionately expensive, the feature owner may **explicitly accept** a narrower closure scope or defer particular low-risk cases. Record accepted limitations rather than silently marking them PASS.
- Only after acceptance: update Step 3 status and 0053 dependency notes. Moving the feature from `in-progress` to `complete` and releasing the retention hold remain separate formal actions.

## Immediate recommendation

**Do not close Step 3 on the current record alone.** The core release is successful; close the remaining uncertainty with one integrated local verification package, not a sequence of incremental production experiments. The current source review does not justify changing live code before focused tests identify a failure.
