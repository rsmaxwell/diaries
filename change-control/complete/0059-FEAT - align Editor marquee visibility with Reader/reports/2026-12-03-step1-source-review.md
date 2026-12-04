# 0059 — Step 1 source review and proposed interaction contract

**Reviewed:** 2026-12-03

**Current status:** Source comparison complete; live Windows Git baseline and prerequisite closure receipts to be captured before Step 1 is CLOSED. No application code has been changed.

## Sources

- Latest uploaded local archive: `diaries-sources-20261203-214542.zip` (preferred over GitHub), `diaries-application/diaries/` source tree.
- Active record: `change-control/in-progress/0059-FEAT - align Editor marquee visibility with Reader/`.
- The source archive excludes `.git` directories and also omits `change-control/complete/`. It **cannot establish branch/HEAD, actual working-tree cleanliness, pinned submodule SHAs or the formal closure receipts** for 0055–0058.
- `.gitmodules` in the bundle uses current `diaries-editor`, `diaries-reader`, `diaries-responder` identities with relative GitHub sibling URLs.
- Feature history and prior acceptance indicate that 0055–0058 have been closed; the live checkout evidence must be checked independently.

## Implementation findings

### Reader — accepted reference

- `diaries-reader/src/main/resources/templates/month-reader.peb` uses **Show all / Show current**, `aria-pressed`, one page-marquee catalogue, SVG masking and a separate `<g data-viewer-marquee-targets>`.
- `diaries-reader/src/main/resources/static/js/diaries.js` maintains `showAllMarquees` in tab-local `sessionStorage` (`diaries-reader-show-all-marquees`), so a new full page load keeps the mode. Toggle changes no selection; switching to Show all calls `fitPage()`.
- In **Show current**, the selected region is cut out from a 65%-opaque dark dimming layer; other region targets are absent.
- In **Show all**, every region on the same page is cut out; the current region remains distinctive and other regions are shown as thin blue-grey dashed outlines, with click and Enter/Space navigation.
- Dimming is active only if a current marquee exists. With no selected marquee, the source page remains clear; Show all can still reveal the other region outlines. The toggle is disabled when the current page has no regions.
- The catalogue is rebuilt for the selected page; no stale targets when the selected page changes.

### Editor — current implementation

- `diaries-editor/src/app/fragment/image-viewer/image-viewer.component.ts`: `MarqueeDisplayMode = 'focus' | 'highlight'`, mode defaults to `focus` and `toggleMarqueeDisplayMode()` only changes that field. `otherMarquees` is defined but not used in its template.
- `image-viewer.component.html` labels button **Use highlight style / Use focus style** and disables it when no marquee is selected, even if other marquees exist.
- `image-viewer.component.scss` gives a 20%-opacity page in focus mode, bright selected window; highlight mode instead makes whole page clear and adds an amber selection highlight. There are no visible secondary outlines.
- Existing pointer hit-testing `marqueeAtPointer()` scans every marquee regardless of displayed mode, so currently invisible other regions can already be selected. `onSelectMarquee()` updates both marquee and fragment IDs and navigates; editing uses fragment-lock service and marquee-version tracking.
- `ModelContext.marquees$` already returns page-scoped marquee records from retained topics and switches subscriptions on `(diaryId,pageId)`. UI must still avoid briefly rendering old selection/regions when page or image changes before new events arrive.

## Proposed Editor interaction contract for Step 2

1. **Show current** is the default when no saved mode exists. The button describes the *next action*: `Show all`, `aria-label="Show all source regions on this page"`, `aria-pressed="false"`.
2. **Show all** displays the selected marquee distinctly and all other *same-page* marquees with subdued blue-grey dashed outlines; the dark mask has clear windows for every region. The button becomes `Show current`, `aria-label="Show only the current source region"`, `aria-pressed="true"`.
3. Dimming is applied only if a current marquee for this page exists. Without a current selection, show the page normally and, in Show all, draw all page region outlines. Disable mode toggle when no valid page image exists or the page has zero marquees; do **not** disable merely because no region is selected.
4. Save mode in tab-local `sessionStorage` with an **Editor-specific** key, following Reader behaviour without sharing two applications' preferences. Preserve mode across page and fragment selection changes, browser navigation and Editor component recreation during the tab session; default to Show current when storage is blocked.
5. Switching modes is purely presentational: never mutate the selected marquee/fragment, edit mode, lock state, URL, retained state or RPCs. Match the Reader's `fitPage()` when switching to Show all; switching back preserves current zoom/pan.
6. Selecting a visible secondary region in Show all reuses the existing Editor selection/navigation path. Do not begin edit or lock acquisition merely because a non-current outline was selected. Keep existing edit/resize priority on the current selected marquee when editing.
7. For parity with the Reader, pointer hit-testing of non-current regions should be limited to Show all, not invisible spots in Show current. This **changes an existing Editor affordance** (invisible regions are currently clickable): explicitly include it in acceptance/regression testing before implementation.
8. Interactive secondary outlines should have keyboard activation (Enter and Space), accessible labels identifying the target, and visible focus styling, without interfering with the SVG's existing keyboard/pointer controls.
9. Filter the rendered overlays and any selected-region geometry by the displayed page ID. Switching pages must remove stale masks/targets immediately, including transient retained-topic states. Ensure updates to marquee rectangles, addition and deletion rerender without changing mode.
10. No Reader, Responder, MQTT contract, schema, repository identity, pipeline or Playbooks code change is anticipated. Release remains subject to existing local build/published-smoke and user-approved production deployment.

## Verification planned

- Focused Angular unit/template tests: button labels/disable/pressed states, two display modes, mask geometry, no/one/many regions, no selection, page changes, retained updates and session persistence/fallback.
- Interaction tests: selection via other marquee, no model/lock/RPC side effects on toggle, current editing/resize with overlaps, keyboard activations.
- Source and container builds: Angular tests/build, `local-docker-build`, published-image smoke; Reader browser parity and Editor production browser checks after authorised release.

## Step 1 pending evidence / gate

Run `tools/0059-step1-baseline.sh` in **Windows 11 Cygwin**, from the current Diaries parent checkout. It checks `git status`, HEAD/branch, pinned submodules and completion folder existence for 0055–0058 without modifying repository state. Review any uncommitted files before applying source changes. The zipped source bundle is not a substitute for that live Git audit.

**Step 1 remains OPEN** pending that output and confirmation of the interaction contract above. Step 2 is not started.
