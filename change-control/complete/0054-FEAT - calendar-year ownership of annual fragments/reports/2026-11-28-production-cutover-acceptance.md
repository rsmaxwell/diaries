# 0054-FEAT — Production cutover and acceptance report (28 November 2026)

**Status:** Production cutover completed and principal integration checks PASS; formal change-control closure **not yet recorded**. This report supplements the feature's existing records; do not replace newer local migration, testing, or Git evidence with the older 27 November source bundle.

## Deployed release and recovery checkpoint

- Production target: `pluto`; Docker Compose services `diaries-client`, `diaries-responder`, `diaries-web` plus `diaries-db`, `diaries-mqtt`.
- Release versions confirmed running and healthy: Client `rsmaxwell/diaries-client:0.0.9-build-83`, Responder `rsmaxwell/diaries-responder:0.0.9-build-88`, Reader `rsmaxwell/diaries-web:0.0.9-build-12`.
- Previous image tags retained for recovery reference: Client `0.0.9-build-82`, Responder `0.0.9-build-87`, Reader `0.0.9-build-11`. **Do not run the previous Responder against the migrated database.** Recovery would require a coordinated data restore and compatible image set.
- Verified pre-migration complete-dataset backup ID `20261128-161628Z` (schema 2; 128 files); `pluto` capture/verification PASS, `mars` fixed pull `VERIFIED_FIXED_RECEIVE`, `mars` retained Btrfs snapshot `20261128-162013Z` full verify PASS.
- Snapshot hold on `mars`: `20261128-162013Z`, reason `0054-FEAT production pre-migration recovery`; confirmed in `btrfs-snapshot-manager hold-list`. Preserve this hold until formal closure and rollback policy acceptance.

## Production migration receipt

1. The old application services were stopped; PostgreSQL and Mosquitto remained healthy.
2. The feature-local `tools/0054-migrate-annual-fragments.sql` ran against `diaries` on `pluto` with `psql -X -v ON_ERROR_STOP=1`; output included `BEGIN`, advisory transaction lock, `UPDATE 0` (no POSTAMBLE), `UPDATE 9` (PREAMBLE ownership conversion), constraint changes, and `COMMIT`.
3. Pre- and post-migration audits showed nine PREAMBLE records with IDs `1, 2, 3, 387, 806, 1177, 1563, 1564, 1926`, unchanged years, sequences, versions and types. Annual `diary_id`, `page_id`, `month`, `day` became NULL.
4. Final production query returned 2,322 DATED fragments and nine PREAMBLE fragments, all nine matching annual null ownership. `fragment_owner_check` enforces owned-page DATED records versus `year + placement` annual records; `fragment_placement_check` permits `DATED`, `PREAMBLE`, `EPILOGUE`.
5. Ansible deployment launched from `mango:/home/richard/ansible-controller/playbooks/scripts/diaries.sh`: recap `ok=51 changed=3 failed=0 unreachable=0`; Compose template updated and service restart handler executed.
6. All five Compose containers reported healthy. Log review found no explicit `ERROR`/`FATAL` entries in the inspected window. Earlier broad matching against `exception` yielded false positives from ordinary diary text containing *exceptionally*.

**Source evidence:** User-supplied terminal transcripts from 28 November 2026, including backup at 16:16, mars pull at 16:18, snapshot at 16:20, snapshot verify at 16:21, hold at 16:22, database inventory at 16:23, migration at 16:24, Ansible at 16:27, container health at 16:28 and database constraints at 16:30. Source transcript names should be retained with existing local evidence rather than recreated from this summary.

## Browser acceptance — user-confirmed PASS

The user explicitly confirmed all five production browser checks passed:

1. Reader 1828: three PREAMBLE fragments in correct order.
2. Reader 1832: two PREAMBLE fragments.
3. Reader 1834: PREAMBLE fragment.
4. Editor: annual display, edit, reorder and persistence after refresh.
5. Editor/Reader: ordinary DATED fragments still display correctly.

No need to rerun these accepted browser checks solely to prepare closure documentation.

## MQTT evidence

- Responder startup logs showed `publish` of all nine annual year-index topics, using `diaries/years/<year>/preamble/<fragmentId>`.
- Subsequent editor activity published updated fragments 1, 2, 3 to both `diaries/fragments/<id>` and corresponding annual year topics.
- MQTT Explorer production screenshot in `evidence/step-3/production-mqtt-years-20261128-163809.png` shows nine nonempty topic payloads in the expected year/preamble hierarchy. Visible JSON includes correct ID/year/placement and annual-null date/owner fields. The screenshot does **not** explicitly expose per-message MQTT retain flags; do not overstate it as a protocol-level flag audit.

## Acceptance criteria reconciliation and unresolved evidence

| Criterion | Current evidence | Disposition |
| --- | --- | --- |
| Year-owned annual schema and existing ID/data preservation | Pre/post DB audits; nine migrated; constraints verified | PASS for production rows |
| DATED Page ownership and rendering | 2,322 DATED records and new constraint; browser regression PASS | PASS |
| Multiple annual fragments per year and ordering | 1828/1832 browser checks; Editor reorder persistence | PASS for tested years |
| Production Reader, Editor and DTO compatibility | Healthy coordinated images; browser tests; MQTT publication | PASS |
| Retained annual year/topic publication | Nine startup publication logs; MQTT Explorer tree | PASS for observed topics; retain flags not explicitly inspected |
| Recovery checkpoint | Full backup verified on independent `mars` snapshot, active retention hold | PASS |
| Year-only create, delete/tombstone, lock/unlock, annual-only years, EPILOGUE, IMAGE and two-Diary same-year edge cases | Prior local regression may cover some; **not demonstrated in this production transcript alone** | Reconcile existing accepted source/test evidence, do not infer PASS |
| Migration idempotence and deep-link compatibility | Prior local test evidence may cover; **not demonstrated in this production transcript alone** | Reconcile existing accepted evidence |
| Git revisions, raw logs and test outputs in feature | Source commit IDs reported separately; local evidence artifacts not inspected in current ZIP | Verify evidence inventory before closing |

## Decision / next actions

1. Integrate this report and screenshot with the existing 0054 evidence, without overwriting local files or changing implementation code.
2. Reconcile any remaining acceptance cases against already accepted local tests and source regression reports; run only focused missing tests if truly necessary.
3. Confirm the final 0053 consumer contract in `reports/2026-11-28-calendar-year-contract-for-0053.md`.
4. Keep **0054 IN PROGRESS** and **0053 implementation blocked** until the remaining evidence is reconciled and formal closure approved. Do not release the `mars` hold prematurely.
