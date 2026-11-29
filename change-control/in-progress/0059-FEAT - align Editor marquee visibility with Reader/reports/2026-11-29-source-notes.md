# 0059 planning source notes — 2026-11-29

**Source:** `diaries-sources-20261129-171639.zip`, supplied 2026-11-29. This predates later changes and is not necessarily the implementation-time revision.

- Reader: `diaries-web/src/main/resources/templates/month-reader.peb` defines `data-viewer-action="toggle-display"` initially labelled **Show all**, a hidden `data-page-marquee-catalogue`, an SVG mask with `data-viewer-mask-others`, and a group `data-viewer-marquee-targets` for other passages. Review its active JavaScript/CSS before duplicating behaviour.
- Editor: `diaries-client/src/app/fragment/image-viewer/image-viewer.component.html` has a toggle labelled **Use highlight style / Use focus style** and an SVG selected-marquee outline. `image-viewer.component.ts` defines `'focus' | 'highlight'`, `toggleMarqueeDisplayMode()`, `otherMarquees`, selectable marquee hit-testing and separate edit/lock interactions.
- The Editor must not adopt Reader-only read-only assumptions; overlay click/selection and current marquee editing need explicit regression coverage.
- No code changes are included in the feature-creation package.
