# 0053-FEAT — Step 3 month selection versus individual entry

## Requirement

On the whole-month Reader, clicking a transcript fragment selects its manuscript page and current marquee without changing the calendar month URL or replacing the month transcript. An explicit **Open entry** link navigates to the canonical historical-date-and-fragment URL. The date-based individual-entry page shows only that fragment, while the separate day URL continues to show all entries for the historical day. In all views, source Diary and Page IDs are provenance, not calendar navigation keys.

## Implementation

- `month-reader.peb` identifies the full-month transcript and provides an explicit per-fragment Open entry link (not on the individual-entry page).
- `diaries.js` selects entries in-place on month routes without changing the URL or browser history; it preserves the existing behaviour on other routes. Previous/next links between fragments in the loaded month also select in-place.
- `WebServer.java` filters a canonical `/year/month/day/fragmentId` response to the requested fragment only; previous/next on that route still follow the complete historical chronology.
- `diaries.css` styles the separate link without changing the clickable transcription area.
- `WebServerTest.java` checks the month affordance and distinguishes full-day and individual-entry responses.

## Verification

Source patch and JavaScript syntax checked in the packaging environment. The complete Gradle regression and synthetic/live browser acceptance have **not** been run here. Step 3 remains OPEN pending Windows verification.

## Acceptance

1. Month view: click a fragment (including one on another historical day). URL remains the month URL; full-month right-hand transcript and its independent scroll position remain available; selected fragment and manuscript focus change.
2. Click **Open entry**: the canonical historical-date/fragment URL opens, showing that entry only, with Back to full month available.
3. Day route continues to show all fragments for that historical date.
4. Show all/Show current controls still affect only manuscript marquees.
5. Browser Back returns from the individual-entry view to the month URL.
