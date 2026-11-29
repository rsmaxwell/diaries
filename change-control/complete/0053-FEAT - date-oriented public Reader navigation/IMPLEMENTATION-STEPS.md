# 0053-FEAT — Implementation steps (calendar-only design revision, 2026-11-29)

**Feature status:** COMPLETE — Steps 1, 2 and 3 CLOSED; formal closure approved 2026-11-29.

The binding requirement is that **the date of the historical entry** drives all Reader navigation and canonical URLs. Source Diary/Page/Marquee IDs exist internally only for provenance and displaying the original manuscript, not as primary public navigation identifiers. See `README.md` and `reports/2026-11-29-calendar-only-reader-design.md`.

## Step 1 — Confirm baseline and historical-date/annual ownership contract — CLOSED

- Windows Cygwin source baseline recorded 2026-11-28 19:57:39 UTC: parent `94c5930a`, client `ea3aed71`, responder `1c9ad84d`, Reader `f4182c2a`; checked submodule pointers and clean application checkouts, nine source checksums matching uploaded 2026-11-28 bundle.
- Development Reader readiness: HTTP 200; MQTT subscriptions acknowledged; projection relationship inconsistency counts zero. Existing `invalidMessages: 9` recorded, not attributed to 0053.
- Reuse formally accepted 0054-FEAT closure evidence for calendar-year annual-fragment ownership, retained publication and historical-data correctness. Do **not** repeat those checks as a 0053 prerequisite.
- **2026-11-29 change:** supersede the previously frozen hybrid routing contract with the calendar-only historical-entry-date contract. This is a documented design refinement, not grounds to reopen previously accepted Step 1 data verification.

**Gate:** Accepted. See existing Step 1 closure report and 0054 feature evidence.

## Step 2 — Implement one coherent historical-calendar Reader workflow — OPEN

1. Verify current Windows Git/submodule/worktree state before applying source changes. **Do not apply** `0053-FEAT-step1-closure-step2-reader-implementation.zip` (2026-11-28): it implements the superseded hybrid URL design. If already applied, reconcile it carefully rather than blindly reverting working files.
2. Build read-only immutable indices keyed by the **recorded DATED historical entry date**, from valid resolved retained entities; year, month, day and per-day fragment. Include 0054 year-owned annual PREAMBLE/EPILOGUE indices; annual-only years. Retain source IDs and sequence only for deterministic ordering and actual scan/Marquee provenance; rebuild atomically on replay/reconnect/tombstones.
3. Implement mount-relative canonical paths: `/`, `/{YYYY}`, `/{YYYY}/{MM}`, `/{YYYY}/{MM}/{DD}`, `/{YYYY}/{MM}/{DD}/{fragmentId}`, `/{YYYY}/preamble`, `/{YYYY}/epilogue`. Month/day are padded, actual historical calendar validity is enforced; no annual day is invented. Keep a stable fragment anchor within annual sections for multiple fragments.
4. Update `SiteUrls`, HTTP handlers, year/month/day/fragment templates, breadcrumbs and previous/next navigation. The Calendar is the **only** primary Reader browse tree. Do not offer a parallel physical-Diary index/menu. Annual sections are rendered once at year scope, not duplicated in physical month pages.
5. Integrate source manuscript/Page/Marquee viewer using true retained Diary/Page IDs *internally*; switch scans correctly when selected entries cross physical sources, without replacing canonical calendar URLs. Preserve browser Back/Forward and shareable per-fragment links.
6. Implement compatibility redirects for previous `/diaries/{diaryId}/...`, physical source page and `/fragments/{fragmentId}` links where mapping is unique. For ambiguous multi-date source pages, use a narrow legacy view or chooser instead of guessing. Treat `/diaries/` as a possible **deployment mount prefix**, not an archival primary navigation contract.
7. Preserve GET/HEAD, method restrictions, CSP, sanitisation, typed media safety, ETags/cache, 404 for absent data and 503 for Reader unready; no Reader writes, no database/MQTT/responder/client changes.
8. Add projection and HTTP tests for historical-date vs source-page ownership, January–February 1830 crossing, same-day multi-Diary entries, precise fragment URL selection, annual-only year, multiple annual sections, legacy unambiguous/ambiguous redirects, source scan switching, images, missing dates/periods, 404/503, replay and tombstones.

**Gate:** Integrated calendar-only implementation and tests ready for consolidated verification. Do not mark CLOSED based on writing code alone.

## Step 3 — Consolidated test, browser acceptance, release and closure — OPEN

- On the verified **Windows 11 Cygwin** checkout (repository root), run `./gradlew :diaries-web:test :diaries-web:build`; capture diagnostic output and exact Git/submodule revisions under this feature's `evidence/step-03/`.
- Exercise the development Reader on desktop/mobile: index/year/month/day; explicit fragment links; January/February 1830; multiple entries per historical date from separate physical Diaries; correct original scans/Marquees; 1828/1829 annual content; annual-only year; old links; missing/ambiguous source links; IMAGE/unavailable media; Back/Forward. Inspect Reader/responder logs and MQTT state only for new defects, without repeating accepted 0054 verification.
- Fix failures, rerun affected tests, record rollback/release evidence within this feature. No production deployment without explicit authorisation. Formal feature closure remains a separate acceptance decision.

**Gate:** Accepted integrated Reader and explicit release/closure evidence.

## Final closure reconciliation — 2026-11-29

- **Step 1 CLOSED** — baseline, historical-date contract and accepted 0054 annual ownership.
- **Step 2 CLOSED** — integrated calendar-only Reader implementation, supporting regression and browser acceptance.
- **Step 3 CLOSED** — 152 regression tests; local published-image smoke; production build 13 deployment and all four production browser checks accepted; release/rollback evidence recorded.

The earlier OPEN headings and plan text are retained above as historical implementation records. See `reports/2026-11-29-formal-closure.md` for the approved closure decision. The directory move and Git push remain separate operations to verify from actual command output.
