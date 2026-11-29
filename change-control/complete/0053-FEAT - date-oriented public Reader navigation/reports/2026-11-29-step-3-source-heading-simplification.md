# 0053-FEAT Step 3 — Reader source heading simplification

## Requested behaviour
- Remove the Source metadata row and Original page action from the right-hand fragment cards.
- Remove other dedicated Show on source page links from IMAGE fragment cards.
- Replace the Original source label above the manuscript viewer with the actual physical Diary name.
- Update that heading when selecting a fragment from a different physical Diary, without changing date-driven URLs or internal provenance.

## Implementation
- `month-reader.peb`: source metadata/action removed; add `data-diary-name` to each displayed fragment and selected viewer heading.
- `diaries.js`: read the fragment's diary name from its data attributes and update the viewer heading on selection.
- `WebServerTest.java`: check rendered diary-name attributes and absence of source action rows.

## Verification
- Patch assembled from current Step 3 template and the later preserved-toggle JavaScript package.
- JavaScript syntax and ZIP inspection performed locally; Windows regression and browser acceptance pending.
