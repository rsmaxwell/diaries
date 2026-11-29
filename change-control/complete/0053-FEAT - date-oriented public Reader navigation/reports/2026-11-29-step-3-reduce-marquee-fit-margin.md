# 0053-FEAT Step 3 — Reduce fit-to-marquee margin

The user requested that the surrounding manuscript margin in Show current mode be halved.

Change: reduce `fitSelection()` relative margin from `0.2` to `0.1` per side in `diaries-web/src/main/resources/static/js/diaries.js`.

This affects fit-to-selection framing for the selected marquee. The viewer's existing minimum view dimensions (`page.width / 12` and `page.height / 12`) remain unchanged, as do Show all, marquee overlays, source-page navigation, and other controls.

Verification: JavaScript syntax checked with `node --check`; Windows Reader build and browser confirmation pending.
