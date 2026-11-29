# 0053-FEAT Step 3 — synthetic second-page marquee visibility

## Observation

When Show all is active, selecting "A later entry" (2 September) switches from physical page 001 (page ID 22) to page 002 (page ID 23). The previously visible scattered outlines disappear, while the button remains "Show current". This is expected: the button controls all marquees **on the current physical page**, not all marquees from the historical month. In the original synthetic dataset, page 002 contains only the selected marquee.

## Change

Add four additional deterministic, non-overlapping synthetic MARQUEE fragments to physical page 002 (page ID 23), using IDs 81–84 and marquees 181–184, on September 2, 10, 17 and 28. No production code is changed. Page 001 retains its existing distributed examples. No source Diary/Page IDs enter public canonical URLs.

## Expected behaviour

- Show all stays active when selecting fragments on page 001 or page 002, and the button continues to say Show current.
- Only overlays belonging to the currently selected physical page are displayed, with the current marquee predominant.
- When a different physical page is selected, its own overlay set replaces that of the former page; the full historical-month transcript remains visible.
- Show current hides all other overlays and preserves the current focus-style marquee.

## Verification status

Source fixture change prepared. Windows Gradle build and synthetic browser recheck pending; not an acceptance closure.
