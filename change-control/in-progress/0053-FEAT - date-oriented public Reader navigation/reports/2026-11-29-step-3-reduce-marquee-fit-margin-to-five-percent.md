# 0053-FEAT — Step 3: Further reduce marquee framing margin

Requested refinement: halve the Show current / Fit selection framing margin again.

`diaries-web/src/main/resources/static/js/diaries.js` changes only `fitSelection` margin from `0.10` to `0.05`, i.e. 5% of the marquee dimensions on each side (originally 20%). Show all, focus styling and selection logic are unchanged.

The pre-existing `page.width / 12` and `page.height / 12` minimum view dimensions still apply; these can produce visually larger margins for small regions.

Verification: JavaScript `node --check` passed; Windows Reader launch and visual acceptance pending.
