# 0053-FEAT — Step 3: secondary marquee contrast on original manuscript

Date: 2026-11-29
Status: IMPLEMENTED; Windows build and live-browser acceptance pending

## Observation

On the live March 1828 manuscript, the previous pale-yellow filled marquee overlays are difficult to distinguish from the yellow original pages. The current marquee must continue to be predominant and use focus style in both display modes.

## Change

- Replace the translucent yellow secondary-marquee fill with no fill (`fill: none`).
- Use thin blue-grey dashed strokes (`#52748a`, 1.5 px non-scaling, 5/4 dash pattern, 0.78 opacity) for the other marquees.
- Preserve a more visible blue outline when hovered or keyboard-focused.
- Leave the selected marquee's existing solid blue focus style unchanged.
- Do not change viewer selection, current physical-page filtering, Show all / Show current state, manuscript dimming, monthly transcript, or calendar navigation.

## Evidence and acceptance

Local source inspection: CSS change only; no JavaScript, Java or templates modified.

Pending, on Windows: `./gradlew :diaries-web:test :diaries-web:build --console=plain`, restart live Reader, then check Show all on a yellowed manuscript page. Verify the secondary outlines are visible but unobtrusive, handwriting remains readable, selected focus marquee stays visually predominant and Show current hides all secondary outlines. Also verify that clicking a secondary region still selects/opens the appropriate historical entry.
