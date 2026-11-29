# 0053-FEAT Step 3 — month return and synthetic marquee acceptance improvement

Status: IMPLEMENTED; Windows build and browser acceptance pending.

## User-observed issues

- Canonical fragment URLs navigate to a historical day, so the right-hand transcript becomes day-scoped; there was no obvious return to the complete month.
- The synthetic data had too few spatially separated source marquees to demonstrate Show all.
- The former Use highlight style / Use focus style controls were sometimes observed after updating the Reader.

## Changes

- All day and dated-fragment reader pages now have an explicit **Back to full month** link in the month navigation bar. Month URLs show the whole month's fragments on the right; day/fragment URLs show only the corresponding day's entries, intentionally. Month views retain their year navigation link.
- The synthetic-only `SyntheticSiteMain` now adds seven deterministic, scattered MARQUEE fixtures to page 22, with historical dates across September 2026. It does not change production data or test fixture `TestData` used by the main suite.
- `WebServerTest` checks month-return navigation and that the obsolete style-toggle text is not emitted.
- The current Reader continues using **Show all / Show current** for manuscript overlay visibility only. All selected overlays use focus style; the transcript panel is unaffected by this control.

## Existing browser cache behaviour

Reader asset links include a build-version query parameter. A still-running older synthetic Reader process, cached HTML in a browser tab, or a browser page left open across restarts may show older controls. Restart `runSyntheticSite` (stop with Ctrl+C) and reload with Ctrl+F5. Verify the page is served by the new process on port 18082. The source-page provenance view is a separate screen and has no Show all/current toggle.

## Verification required

1. Build `./gradlew :diaries-web:test :diaries-web:build --console=plain` from the Windows Diaries parent repository.
2. Restart `./gradlew :diaries-web:runSyntheticSite --console=plain` in the Windows Cygwin terminal.
3. Open `/2026/09` on port 18082. All September fragment transcripts must remain visible while Show all/current modifies only manuscript overlays. With page 22 selected, Show all should reveal widely distributed faint marquees.
4. Select an entry on the right. Confirm URL is day-scoped; use **Back to full month** to return to all September entries.
5. Confirm there is no Use highlight style / Use focus style button, including on direct fragment URLs and after reload.

Step 3 remains OPEN pending browser acceptance.
