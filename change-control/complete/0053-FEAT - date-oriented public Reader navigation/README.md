# 0053-FEAT — Historical-entry-date public Reader navigation

## Change control

- **Type:** FEAT
- **Status:** COMPLETE — formally approved 2026-11-29; Steps 1–3 CLOSED.
- **Priority:** Normal
- **Opened:** 2026-11-26
- **Design decision:** 2026-11-29 — calendar-only Reader navigation and canonical URLs, using the **date of the historical entry**
- **Primary component:** `diaries-web` (read-only Java Reader)
- **Prerequisite:** 0054-FEAT — calendar-year ownership of annual fragments; formally completed and accepted 2026-11-28
- **Related:** 0028-FEAT (separate embedded-image work); 0029 (historical context)
- **Evidence:** [2026-11-28 Step 1 closure](reports/2026-11-28-step-1-closure-and-step-2-handoff.md) in the preceding package, referencing accepted 0054 closure evidence; [2026-11-29 calendar-only decision](reports/2026-11-29-calendar-only-reader-design.md)

## Problem

The public Reader historically navigates through physical Diaries and scanned Pages. A historical year can cross a physical-Diary boundary: January 1830 occurs in `diary-1828-and-1829-and-jan-1830`, with subsequent months in `diary-1830`. A reader should navigate the **date when an entry was made**, not its storage Diary, Page, scan date, import timestamp or publication date.

0054 made annual PREAMBLE and EPILOGUE fragments belong to calendar years rather than physical Diaries. 0053 extends this principle to all Reader navigation.

## Objective and central rule

**The Reader is wholly driven by the historical entry date, including its canonical URL scheme.** Its primary model is year → month → day → entry. Physical Diary, Page and optional Marquee IDs remain available **internally for provenance and original-manuscript viewing**, but are not primary public navigation identifiers.

This changes *presentation/navigation*, not the authoritative DATED ownership model: DATED fragments retain their Page → Diary relationships. Annual fragments retain year + placement from 0054, with no fabricated day, Page or Diary ownership.

## Canonical URLs

The paths below are relative to the Reader application's mount/base path (for example, when served under `/diaries/`, `/1828/06` appears externally as `/diaries/1828/06`). Do not confuse the mount prefix with a physical Diary ID.

| Purpose | Reader-relative canonical path | Example with `/diaries` mount |
|---|---|---|
| Historical-year index | `/` | `/diaries/` |
| Historical year, including annual sections | `/{YYYY}` | `/diaries/1828` |
| Historical month | `/{YYYY}/{MM}` | `/diaries/1828/06` |
| Historical day | `/{YYYY}/{MM}/{DD}` | `/diaries/1828/06/15` |
| Particular DATED fragment | `/{YYYY}/{MM}/{DD}/{fragmentId}` | `/diaries/1828/06/15/598` |
| Year PREAMBLE section | `/{YYYY}/preamble` | `/diaries/1828/preamble` |
| Year EPILOGUE section | `/{YYYY}/epilogue` | `/diaries/1828/epilogue` |

- Use zero-padded two-digit month/day in generated URLs. Accept or redirect other valid numeric forms consistently; reject invalid dates. No day route is fabricated for annual fragments.
- A day may have multiple entries, including entries from multiple physical Diaries. Fragment IDs distinguish them; the date is the **historical date attached to each DATED entry**.
- A year may contain several PREAMBLE or EPILOGUE fragments: the section URL identifies the section, with stable fragment anchors for individual pieces; never invent a date or a single-fragment assumption.
- The year view integrates preambles before dated material and epilogues after it; section routes are stable deep links to those same year-scoped contents, not duplicates in every month.
- Year/month/day paths with no readable data return 404; an unready projection returns 503. Do not invent calendar dates from Page location or source order.

## Functional requirements

1. **Historical-date index:** Build year, month, day and fragment navigation solely from each DATED fragment's recorded historical date. A single day aggregates entries regardless of physical Diary. Years with only annual fragments are visible.
2. **Chronology and order:** Chronological year/month/day traversal crosses physical volumes, including January → February 1830. Within a date, use a deterministic documented order using available source sequence/IDs, preserving all distinct valid fragments and avoiding date inference.
3. **Annual fragments:** Reuse 0054 `year + placement`. Display all PREAMBLE content before dated entries and all EPILOGUE content after them, stable by annual sequence/ID; no Page, Marquee, Diary or day invented. Provide annual-only years and multiple annual fragments.
4. **Provenance, not navigation:** Preserve true originating Diary/Page/Marquee IDs in Reader projection and rendering data. Provide a **View original manuscript/page** affordance that shows the actual scan and relevant Marquee when available, without changing the calendar-based canonical navigation URL to a physical ID URL. Source metadata may be shown as explanatory provenance, never as a second primary navigation tree.
5. **Selected entries:** A canonical dated-fragment URL addresses the precise entry; support browser Back/Forward, copying links and selection changes, with correct switching of displayed source scans across Diary/Page boundaries.
6. **Legacy links:** Preserve old physical-Diary and Page URLs as backwards-compatible aliases or redirectors, resolving to the canonical historical-date URL whenever a unique mapping exists. If a physical page contains multiple historical dates or has no unambiguous historical-date target, retain a narrowly scoped read-only legacy source-page view or explicit chooser—not an invented date or arbitrary redirect. `/fragments/{fragmentId}` resolves directly to the canonical day/fragment or year/annual anchor. Document redirect status and ambiguity handling; don't make old physical routes part of navigation menus.
7. **Data contract:** Consume only valid retained MQTT entities and the existing atomic snapshot/replay mechanism. No independent publication flag currently exists. Preserve typed TEXT/IMAGE and legacy MARQUEE behaviour, safe unavailable-media handling, sanitisation, CSP, GET/HEAD-only public semantics, ETag/cache policies and readiness/error contracts.
8. **Presentation:** Responsive calendar breadcrumbs, previous/next chronological navigation, accessible pointer/keyboard entry selection and year/month/day summaries; preserve original-manuscript access as contextual provenance.

## Scope and exclusions

**In scope:** `diaries-web` immutable historical-date projection, canonical/legacy routing, templates/CSS/JS, original-scan viewer integration, read-only provenance and tests/documentation.

**Out of scope:** database/JPA or MQTT migration, rewriting retained topic families, changing the actual Page/Diary ownership of DATED fragments, repeating accepted 0054 migration tests, editing/authentication flows and production deployment without explicit authorisation.

## Acceptance criteria

- [ ] Canonical mount-relative year/month/day/dated-fragment and annual-section URLs work and are derived from historical-entry dates only.
- [ ] Calendar index and chronological previous/next navigation cross January–February 1830 without exposing physical-Diary navigation.
- [ ] Same-date multiple entries and cross-Diary overlaps are ordered deterministically and not discarded.
- [ ] A selected entry shows the correct original scanned Page and optional Marquee; provenance is accurate, but canonical URLs remain calendar-based.
- [ ] PREAMBLE/EPILOGUE appears once at year scope in proper order; multiple sections and annual-only years work without invented dates/physical ownership.
- [ ] Legacy physical and fragment links resolve to canonical dates where unambiguous; ambiguous source-page links remain safe and explain their ambiguity.
- [ ] Invalid or missing historical dates are not fabricated from physical Pages. Missing periods return 404; unready returns 503.
- [ ] IMAGE/TEXT, unavailable media, sanitisation, CSP, GET/HEAD, cache/ETag, replay/reconnect and tombstone regression pass.
- [ ] Consolidated Java build/tests and desktop/mobile browser integration evidence recorded under this feature directory; no unapproved production deployment.

## Implementation status

**Step 1 CLOSED** on the accepted Windows baseline and reused 0054 evidence. The earlier **2026-11-28 Step 2 hybrid Reader ZIP is superseded** by this 2026-11-29 decision and **must not be applied** as the implementation of the new design. If it has already been applied, reconcile its changes before implementing the new routing model; do not overwrite unrelated working changes.

**Step 2 OPEN:** implement and build the revised calendar-only Reader workflow. **Step 3 OPEN:** consolidated regression, browser acceptance, explicitly authorised deployment and formal closure.

See [IMPLEMENTATION-STEPS.md](IMPLEMENTATION-STEPS.md).

## Closure outcome — 2026-11-29

**Formal closure approved.** The original implementation-status and unchecked acceptance checklist above describe the historical implementation plan, not the final state. Steps 1–3 are CLOSED. Development regression (152 tests), local published-smoke (5/5 browser checks), production deployment (Reader image 0.0.9-build-13, all five containers healthy) and production browser acceptance (4/4) were completed. See `reports/2026-11-29-formal-closure.md` and the accepted reports and raw evidence in this feature directory.
