# 0054 → 0053 handoff — Year-owned annual fragment contract (28 November 2026)

**Scope:** Observed/verified 0054 production contract for designing 0053; this document does not authorise implementation or closure of 0053.

## Owner and shape

- A DATED fragment remains associated with a physical Page and Diary and carries an actual `year/month/day`. Production ownership constraints require non-null `page_id`, `diary_id`, year, month and day for DATED records.
- `PREAMBLE` and `EPILOGUE` represent content belonging to the **calendar year**, with no owning Diary or Page. Persisted `diary_id`, `page_id`, `month` and `day` are NULL for annual rows. `year` is mandatory (1–9999 enforced in observed constraint). The enum/check permits `DATED`, `PREAMBLE`, `EPILOGUE`.
- Identifiers are stable: production migration preserved all nine existing PREAMBLE fragment IDs, years, sequences, types and versions. No production EPILOGUE rows existed during cutover.
- Annual order should be `(year, placement, sequence, id)`, with PREAMBLE before DATED content and EPILOGUE after; the final tie-breaking/UI policy beyond the tested existing PREAMBLE years should be verified in 0053 Step 1.

## Canonical observed retained topics

- Per-fragment identity remains `diaries/fragments/<fragmentId>`.
- Annual year index is `diaries/years/<year>/preamble/<fragmentId>` for PREAMBLE, for example `diaries/years/1828/preamble/1` and `diaries/years/1832/preamble/1564`.
- Responders published both topic families when production annual fragments were edited. Payloads shown in MQTT Explorer include `id`, `version`, `year`, `month:null`, `day:null`, `sequence`, `placement:"PREAMBLE"`, `type`, `diaryId:null`, `pageId:null`. Confirm exact EPILOGUE subtopic naming from deployed source/tests before coding if it is not already documented; the screenshot contains only PREAMBLE records.
- MQTT replay/tombstone semantics require independent source/test evidence and must not be inferred solely from these publication logs.

## Reader implications for 0053

- Build annual sections by calendar year, not by physical Diary, and do not require a fake Page/Marquee or date for annual material.
- Combine DATED entries from all physical Diaries that cover a year (notably January/February 1830). Preserve physical source Page/Diary for DATED entries and existing archival links.
- Keep year-only annual sections discoverable even where no DATED Page exists for the year, subject to focused 0053 tests.
- Avoid re-running the 0054 data migration or reintroducing `diaryId` as annual ownership.
- 0053's proposed URL contract (`/`, `/years/{year}`, `/years/{year}/{month}`, `/diaries`, and canonical `/fragments/{id}`) remains a **0053 design decision**, not something delivered by 0054.

## Readiness

0054's production DB, Reader/Editor browser checks, deployment health and year-index publications have passed. Formal 0054 closure and reconciliation of edge-case regression evidence remain pending; do not mark the 0053 dependency unblocked solely from this handoff report.
