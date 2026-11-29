# 0053-FEAT Step 3 — Month labels on calendar-year page

## Change
The calendar year is already displayed prominently on the year overview. Month buttons now show the month name alone (e.g., **September**) while linking to the same canonical calendar-month URL.

Only the month list built by `WebServer.renderYear` is changed. Other month headings and previous/next labels keep their full month and year so cross-year navigation stays clear. Month names continue to respect the configured site locale.

## Verification
A focused `WebServerTest` assertion checks that the 2026 year page renders `September` for the `/reader/2026/09` link, not `September 2026`. Build and live browser confirmation on Windows pending.

## Scope
No change to Reader date routing, historical data, MQTT, Editor, Responder, or Playbooks. Step 3 remains open.
