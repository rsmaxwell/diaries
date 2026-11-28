# 0054-FEAT — Calendar-year ownership of annual fragments

## Change control

- **Type:** FEAT
- **Status:** COMPLETE — formally approved 2026-11-28; Steps 1–3 CLOSED
- **Priority:** Before 0053-FEAT
- **Primary components:** `diaries-responder`, `diaries-client`, `diaries-web`, PostgreSQL/JPA and canonical retained MQTT projection
- **Dependency:** Complete and verify 0054 before implementing calendar-navigation 0053.
- **Related:** 0053-FEAT (calendar-oriented public Reader); existing 0029 work is background only; avoid repeating accepted migrations.
- **Original basis:** `diaries-sources-20261127-203046.zip` (historical source snapshot). Accepted implementation baseline: parent `6633cc2`, client `ea3aed7`, responder `1c9ad84`, Reader `f4182c2`; see Step 3 closure report.

## Problem

PREAMBLE and legacy POSTAMBLE (renamed EPILOGUE by 0054) are editorial content about a historical calendar year, not a physical volume. Currently `Fragment.diary`/`diary_id` owns annual fragments, `AddAnnualFragment` requires `diaryId`, and the Reader requires `diaryId` on annual retained records. When a year crosses physical Diaries (January/February 1830), year-level content is artificially split or tied to an arbitrary volume.

## Objective

Represent annual PREAMBLE and EPILOGUE as **calendar-year-owned Fragments**, independent of physical Diary/Page ownership. Preserve DATED fragments as Page-owned records and preserve existing fragment IDs, content, sequence, IMAGE references and locks. Allow the Reader and editor to handle a year as one logical annual section, and establish a stable contract consumed by 0053.

## Proposed model and contracts

1. Reuse `Fragment` for both DATED and annual material; do not introduce a parallel annual text object without evidence it is necessary.
2. `DATED`: `placement=DATED`, mandatory Page; physical Diary is derived via Page; real date remains authoritative. `PREAMBLE`/`EPILOGUE`: mandatory `year`, **no Page, Marquee or owning Diary**; `month/day` are not semantically meaningful. Maintain a valid transitional wire representation if necessary while keeping the data model unambiguous.
3. Define the authoritative year key and order: annual fragments indexed by `(year, placement, sequence, id)`; multiple preambles or postambles for a year are supported. No arbitrary deduplication; do not enforce one-per-year unless explicitly approved.
4. Preserve **source provenance separately from ownership**, only when grounded in actual data. An optional `sourceDiaryId` may describe the originating physical Diary, but must not affect ownership or sorting. Do not simply rename the old owning `diaryId` without deciding and recording provenance semantics. For migrated annual material, preserve a traceable old `diary_id` mapping in the feature evidence/migration manifest regardless of whether a new provenance field is introduced.
5. Update JPA/database constraints and repositories, creation/update/delete/normalisation, locking, DTOs, validation and responder MQTT publication so year-owned annual fragments work without a Diary. Retain existing fragment topic identity and tombstone semantics; avoid new MQTT topic families unless justified.
6. Update editor annual creation/listing/editing/navigation to use year rather than Diary; retain Quill editing and lock behaviour where currently supported. Ensure annual-only years remain reachable.
7. Update `diaries-web` retained validation, year index/annual resolution and old fragment deep links for the new contract. During 0054 retain existing physical-volume Reader URLs wherever meaningful; no new calendar-first navigation (belongs to 0053).
8. Plan the compatibility order for publication and readers: ensure no window where a deployed consumer rejects all new annual records; use coordinated versions or a deliberately bounded dual-read transition and remove temporary scaffolding once safe. Explicitly plan retained replay of updated records and recovery of old records/tombstones.
9. Migration is **idempotent, backed up, auditable and reversible**: inventory annual records, detect anomalies/conflicting provenance and existing duplicate sequences, preserve original IDs/versions as appropriate, move annual ownership without changing DATED Page relationships, reconcile retained state, and produce counts/checksums and a rollback plan. No destructive production migration or deployment without explicit authorisation.

## Boundaries

**In scope:** persisted annual ownership, DTO/RPC/MQTT representation, client annual editing and list views, Reader compatibility, one-time migration tools and integrated tests.

**Out of scope:** 0053 calendar navigation/route redesign; rewriting dated archival ownership; new editorial publishing policy; bulk image catalogue migrations; unrelated backup/Ansible changes.

## Acceptance criteria (original design checklist; final accepted evidence is recorded below)

- [ ] Annual Fragment creation, editing, normalisation, locking, deletion and MQTT publication work using **year alone**, with no owning `diaryId` or Page/Marquee.
- [ ] DATED fragments still require valid Page ownership, and are unaffected in rendering, editing and MQTT projection.
- [ ] Multiple annual fragments per year, both placements, annual-only years and content spanning two physical Diaries behave deterministically.
- [ ] Migration inventory/receipts show no lost IDs/text/IMAGE links/locks and map all former annual Diary associations; repeat runs are safe, anomalies are reported not silently discarded.
- [ ] Existing editor and Reader deep links remain meaningful, including annual `/fragments/{id}`; physical volume links and provenance behave under a documented compatibility policy.
- [ ] A compatible deployed Reader accepts new retained records; replay/reconnect, update, delete/tombstone and recovery cases pass.
- [ ] Schema/RPC/DTO/Reader/unit and end-to-end regression results, revisions, deployment and rollback evidence are recorded under this feature.
- [ ] Only after 0054 is accepted as complete may 0053 implementation use year-owned annual fragments as its baseline.

## Accepted implementation and current status (2026-11-28)

**Steps 1, 2 and 3 CLOSED; formal 0054 feature closure APPROVED 2026-11-28.** The original problem statement and proposed model above are retained for design history; `POSTAMBLE` is a legacy name and the implemented placement is `EPILOGUE`.

- PostgreSQL production migration: nine PREAMBLE rows moved to calendar-year ownership; 2,322 DATED rows preserved; checks verified. New canonical retained year topics: `diaries/years/{year}/{placement-lowercase}/{fragmentId}`.
- Coordinated deployed versions: Client `0.0.9-build-83`, Responder `0.0.9-build-88`, Reader `0.0.9-build-12`; production all healthy after deployment.
- Five production browser checks and six special-case local browser checks accepted. Angular 289/289, consolidated Java test/build evidence, migration repeatability and local retained MQTT legacy-topic tombstone/two-restart convergence accepted.
- Recovery: complete schema-2 production backup `20261128-161628Z`, fully verified on `mars` in snapshot `20261128-162013Z`, with retention hold active.
- **Accepted exception:** reverse reconciliation using a restored pre-migration database and the old Responder was NOT TESTED; user expressly approved Step 3 closure with this case deferred and non-blocking. Do not report it as PASS.

See [approved Step 3 closure](reports/2026-11-28-step-3-final-acceptance-review.md), [production cutover acceptance](reports/2026-11-28-production-cutover-acceptance.md), [0053 handoff contract](reports/2026-11-28-calendar-year-contract-for-0053.md), and [formal feature closure readiness](reports/2026-11-28-formal-feature-closure-readiness.md).

Formal 0054 feature closure was approved 2026-11-28 and the full feature directory moved to `complete`. **Retain the `mars` snapshot hold until a separate release decision.** 0053 is now unblocked but its own implementation and acceptance remain open.
