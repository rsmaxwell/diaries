# 0056 — Reader browser identity finishing change

## Decision (30 November 2026)

For 0056, Reader uses exactly the same `favicon.ico` bytes as the Editor, and its browser title becomes **Diaries Reader**. This is a temporary shared visual identity, not a permanent branding decision.

## Source change

- Copy the current Editor `diaries-client/public/favicon.ico` into the Reader's packaged resources `diaries-web/src/main/resources/static/favicon.ico`.
- Expose `GET` and `HEAD` on the Reader's own `/{base}/assets/favicon.ico` Javalin endpoint, consistent with existing CSS/JS delivery and deployment under `/diaries/`.
- Add an explicit favicon link in the Reader Pebble layout and retain the `Diaries Reader` title.
- Include the new icon in the static-asset fingerprint and add focused HTTP regression coverage.

## Acceptance and deployment

Do not deploy before the Reader submodule revision is committed, the Diaries parent submodule pointer updated and pushed, and Jenkins publishes a fresh `diaries-reader` image. Update the Reader tag in Playbooks and deploy via `scripts/diaries.sh` on mango. Confirm both the favicon URL returns `200 image/x-icon` and the browser tab says **Diaries Reader**, then recheck reader navigation and health. Formal 0056 closure is still pending.

## Deferred design

A separate future TODO feature, 0061-FEAT, should review visual presentation across the Diaries applications and design complementary but distinct Editor/Reader favicons once the application is functionally mature. Do not perform that redesign within 0056.
