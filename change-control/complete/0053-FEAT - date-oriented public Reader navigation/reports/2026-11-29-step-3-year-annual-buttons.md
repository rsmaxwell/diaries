# 0053-FEAT Step 3 — Annual-section buttons on year view

## Request
On year pages, show Preamble and Epilogue as buttons visually matching the month buttons, and label them simply **Preamble** and **Epilogue**.

## Source verification
`WebServer.renderYear` already supplies `hasPreamble` and `hasEpilogue`, each calculated from `snapshot.annualFragments(year, placement)`. The year template renders an annual-section link only when its corresponding flag is true. Thus an **Epilogue** button is shown whenever the Reader projection has at least one EPILOGUE for that calendar year; it is omitted otherwise.

## Changes
- `year.peb`: render the conditional Preamble/Epilogue links as `card-list` / `card-link`, the same classes as the month buttons. Preserve their positions before and after the months section.
- `WebServerTest.java`: assert button labels, styling class, URLs, and absence of annual-section buttons for years without the matching fragments.

No changes to year/month routing, annual ownership or Reader projection.

## Verification
Package entries and source substitutions checked. Windows Reader regression and visual acceptance are pending.
