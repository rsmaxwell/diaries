# 0053-FEAT Step 3 — Equal background opacity in both marquee modes

## Change
The Show all and Show current modes now use the same manuscript dimming: `rgba(40, 40, 40, .65)`.

- Show current: only the selected focus marquee is a clear cut-out.
- Show all: all marquees on the current physical page are clear cut-outs; the selected marquee remains the prominent focus outline.
- No JavaScript, template, data model, or transcript changes.

## Verification
Source-level CSS change checked. Windows Gradle and live browser verification pending. This package assumes that the preceding dimmed-background-with-clear-marquees package has been applied.
