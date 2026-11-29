# 0053-FEAT Step 3 — Keep marquee display mode when selecting another marquee

## Observation
A click on a secondary marquee may navigate to another canonical historical-entry URL when that fragment is not in the currently rendered transcript. This recreates the Reader and previously initialised the view in **Show current** mode regardless of the user's prior choice.

## Correction
Preserve the user-selected **Show all** / **Show current** mode in tab-scoped `sessionStorage`. Restore the stored mode, viewer CSS class, toggle label, accessible name and pressed state together whenever a Reader page is initialised. Only explicit use of the display-mode button changes the stored preference. Storage access is guarded so private/restricted browsing still works with the original default.

## Behaviour
- Selecting a marquee/fragment already in the month transcript updates the current selection without changing the mode.
- Navigating to an entry outside the rendered transcript retains the mode on the newly loaded page.
- On a new tab with no stored preference the initial mode is Show current.
- The month transcript and the page-specific list of marquee cut-outs remain unchanged.

## Verification
- `node --check` passed for `diaries.js`.
- Windows Gradle build and live Reader browser acceptance pending.
