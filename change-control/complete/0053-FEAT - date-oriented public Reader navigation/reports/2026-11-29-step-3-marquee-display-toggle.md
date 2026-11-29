# Step 3 — Source-marquee display toggle (2026-11-29)

## Requested change
Replace the Reader viewer control “Use highlight style / Use focus style” with:

- **Show all** (default label): display all other available marquees on the selected physical Page faintly; selected marquee remains in focus style.
- **Show current** (label when all are shown): hide the other marquees; selected marquee remains in focus style.

The current source Page is determined using the source Page ID retained internally, not the historical calendar URL. Full Page-region data is obtained from the Reader projection, not merely from fragments already displayed for the current calendar month/day. This ensures that regions dated in a different calendar period on the same source Page are included. Clicking another region selects its fragment locally if rendered, otherwise navigates to its canonical historical-date URL.

## Scope and verification
Changes only `diaries-web` Java model generation, viewer template, JavaScript, CSS and a focused HTTP test. No Responder, Client, MQTT schema or Playbooks changes.

The updated JavaScript passed `node --check` in the packaging environment. Java/Gradle tests and browser acceptance **remain pending** on Windows; do not mark Step 3 CLOSED based on this report.

Acceptance: default viewer shows only current region in focus style; Show all reveals every page region faintly with current predominant; Show current restores single region; switching historical fragments/pages updates the region set; non-Marquee fragment selection never inherits a stale highlight; links and Back/Forward continue to behave.
