# 0053-FEAT — Approved calendar-only Reader design (29 November 2026)

## Decision

User approved replacing the mixed calendar/physical-Diary Reader navigation model with a **wholly historical-calendar-driven Reader, including URLs**. “Calendar date” explicitly means **the date of the historical entry**. The Reader keeps source Diary/Page (and Marquee where present) identifiers internally for provenance and links/display of the original manuscript, **without exposing them as primary navigation identifiers**.

## Consequences

- Canonical Reader routes are mount-relative `/`, `/{year}`, `/{year}/{month}`, `/{year}/{month}/{day}`, `/{year}/{month}/{day}/{fragmentId}`, `/{year}/preamble`, `/{year}/epilogue`.
- If the Reader is deployed at `/diaries`, `/1828/06/15` becomes `/diaries/1828/06/15`; that prefix is a mount path, **not** a physical Diary identifier.
- A date is obtained from a DATED fragment's historical entry date, never its physical Page/Diary, import time or display position. Entries sharing a day remain individually addressable, even across physical Diaries.
- Annual PREAMBLE/EPILOGUE are calendar-year-owned per the accepted 0054 contract. They appear once at year scope, without a fabricated day or source Page/Diary.
- Old physical URLs are inbound compatibility links, with date redirects where unambiguous; original manuscript viewing remains contextual provenance rather than a parallel public hierarchy. Ambiguous Page-to-date mappings must not be guessed.
- No database, responder, MQTT or migration changes are implied.

## Change control / package compatibility

Step 1 was closed using the accepted Windows/source baseline and reused 0054 acceptance evidence. That evidence remains valid. This routing decision revises **Step 2** only. The 2026-11-28 package `0053-FEAT-step1-closure-step2-reader-implementation.zip` targeted `/years/{year}` and maintained `/diaries` as physical browsing; it is **superseded and should not be applied**. Its unverified Java code is not acceptance evidence. This 2026-11-29 ZIP updates **feature documentation only**; it does not include replacement application code or claim implementation/test success.

## Implementation choices to validate in Step 2

- Whether the canonical entry path selects/scolls to the entry within a day view or renders a dedicated detail view, while preserving Back/Forward.
- How the existing manuscript image viewer is embedded/linked without making a physical ID path canonical.
- Redirect status codes and the explicit treatment of a legacy source Page containing entries of different dates.

All choices must preserve the approved calendar-only invariant.
