# 0053-FEAT Step 3 – Dimmed background with clear marquee interiors

## Reason for change
On real historical pages the dashed secondary marquee outlines remained hard to see against yellowed manuscript paper. The requested refinement is to dim the page background slightly in **Show all** mode while keeping the inside of every marquee clear.

## Implementation
- `month-reader.peb`
  - Extend the existing SVG mask with a `data-viewer-mask-others` group so extra clear regions can be cut out dynamically.
- `diaries.js`
  - Populate the new mask group with black rectangles for every non-selected marquee on the current physical page when **Show all** is active.
  - Clear those extra cut-outs when **Show current** is active.
- `diaries.css`
  - Keep the existing stronger dimming for current-only focus mode.
  - In **Show all** mode, apply a lighter dimming overlay (`rgba(28,28,28,.28)`) so the manuscript remains readable but the clear marquee interiors stand out.

## Resulting behaviour
- **Show current**: current marquee remains in focus style; the rest of the page is dimmed as before.
- **Show all**: the page is lightly dimmed, the current marquee remains predominant, and the other marquees appear as dashed outlines with clear interiors.

## Verification status
- Static source inspection completed.
- JavaScript remains syntactically simple and uses the same SVG namespace pattern as the existing overlay logic.
- Windows Gradle build and browser verification pending.
