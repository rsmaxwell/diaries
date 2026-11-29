# 0053-FEAT — Step 3: synthetic Reader toggle and overlay correction

## Observed browser evidence

29 November 2026 screenshots: On the September 2026 synthetic month view, pressing **Show all** did not clearly expose other regions, and subsequent presses changed the control to the retired **Use focus style / Use highlight style** labels. These are acceptance defects; the synthetic browser acceptance is not yet complete.

## Cause

The synthetic harness passes stable `BuildInfo` strings across rebuilds. Reader JS/CSS asset URLs were versioned only from that metadata and served with `Cache-Control: public, max-age=3600`. A newly rendered page could therefore load a cached, older `diaries.js`, whose obsolete button-handler continued to replace the button text. This is consistent with the screenshots. Additionally, Show all retained the focus dimming layer, making off-selection regions harder to see; zooming could put other physical-page regions outside the viewport.

## Correction

- `WebServer.java`: derive the representation/asset URL version from actual CSS and JavaScript bytes (CRC32), in addition to build metadata. The synthetic and production Reader therefore change asset URLs when either asset changes. Keep existing cache behaviour for correctly fingerprinted assets.
- `diaries.js`: on entering Show all, fit the complete source page into the viewport; toggle labels remain strictly Show all / Show current. Display control remains independent of right-hand transcript selection.
- `diaries.css`: suppress the focus dimming layer **only while Show all is selected**, making the lightly rendered other-page regions visible over the manuscript. The selected marquee retains the existing focus-style outline in both modes.

## Verification / acceptance

Static JavaScript syntax check passed using `node --check`. Zip integrity and file hashes verified. Java/Gradle build not run in this environment; Windows build and browser verification are pending.

After application: stop the old synthetic process, rerun Reader build and `runSyntheticSite`, then visit `/2026/09` using Ctrl+F5. Press Show all / Show current multiple times. Expected labels alternate **only** between those two states; Show all reveals scattered regions across the complete source page, with selected region predominant. Right-hand month's fragments remain visible and unchanged. Test switching fragments and Back/Forward, and then the real development Reader.
