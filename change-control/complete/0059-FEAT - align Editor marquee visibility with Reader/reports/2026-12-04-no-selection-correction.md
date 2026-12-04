# 0059 — No-selection correction (2026-12-04)

Local browser testing identified that the default current-only mode prevents initial marquee selection on a page without a current marquee. User approved automatic effective Show all in this state, retaining the stored preference and disabling the toggle until a marquee is selected.

Implementation: effective mode derived from displayedMarquee; rendering and pointer/keyboard hit testing share visibleOtherMarquees. The disabled button reflects effective mode. No change to session storage on automatic fallback. The existing no-selection clear-page rendering remains. No Reader, Responder or infrastructure changes.

Previous verification: 9 focused tests, 291 full tests and production build passed before this correction. Browser acceptance is not complete; the other seven checks were not individually confirmed by the user. Repeat targeted/full tests, build and browser checks after correction. Production remains unverified.
