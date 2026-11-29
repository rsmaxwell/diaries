# 0053-FEAT Step 3 — Month transcript independent scrolling (2026-11-29)

## Requirement
When paging through a historical calendar month, retain the calendar breadcrumbs, heading, adjacent-month/year links and original manuscript viewer on-screen. Scroll only the transcript at the right. This change must not alter which fragments are visible or the Show all / Show current marquee modes.

## Changes
- The right-hand month transcript is a labelled, keyboard-focusable scroll region.
- On desktop/tablet widths above 48rem, the Reader's viewport uses a vertical flex layout; its manuscript and navigation remain visible and the transcript scrolls independently. The source viewer itself can scroll if the window is too short.
- Page Up/Down outside interactive controls scrolls the transcript even before it receives keyboard focus. When the transcript has focus, its native Page Up/Down functionality applies.
- On narrow screens at or below 48rem, retain existing single-column, full-document scrolling so that neither image nor text is trapped in a short scroll region.
- Other Reader pages are unaffected; the layout is scoped to pages containing `.month-reader`.

## Acceptance
1. On `/2026/09`, use wheel, scrollbar and Page Down through all synthetic fragments. Calendar header/navigation and source viewer stay in view.
2. Page Up scrolls the transcript back. The previous/next month and calendar year links remain accessible.
3. Select a fragment and confirm correct manuscript focus; Show all / Show current still controls overlays only.
4. Resize to a narrow/mobile viewport and confirm ordinary single-column scrolling.
5. `./gradlew :diaries-web:test :diaries-web:build --console=plain` passes on Windows.

Status: implementation prepared, Windows build and browser acceptance pending. No new production-data or MQTT checks required.
