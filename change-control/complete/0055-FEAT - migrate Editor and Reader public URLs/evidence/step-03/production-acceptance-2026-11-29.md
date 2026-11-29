# 0055-FEAT — Acceptance record, 2026-11-29

## Authority and provenance

User confirmation in the Diaries conversation on 2026-11-29: **“All four 0055 production browser acceptance checks passed. Continue with recording acceptance evidence and preparing formal closure.”** This is the authoritative browser acceptance statement. It is not a machine-generated browser trace.

## Browser checks explicitly accepted

1. Reader home: `https://pluto.rsmaxwell.co.uk/diaries/` shows the calendar.
2. Reader navigation: diary and marquee links show expected content.
3. Editor navigation: `https://pluto.rsmaxwell.co.uk/diaries-editor/` sign-in and diary navigation work.
4. Reader **Edit diaries** link opens the Editor under `/diaries-editor/`.

## Operational verification from terminal logs in conversation

- Playbooks commit `9f38cb3` pushed after `add0980`; Ansible run on `pluto`: `ok=51 changed=2 unreachable=0 failed=0 skipped=13`.
- `infra-nginx` validated successfully with `nginx -t` after the HTTPS redirect correction.
- All six checked compatibility redirects were HTTP/2 302 with relative `Location` values (see linked report for mapping).
- Direct Reader root, Editor root and historical calendar paths returned HTTP 200.
- Docker listed `diaries-web` build 17, `diaries-client` build 85, `diaries-responder` build 88, PostgreSQL and Mosquitto as healthy.

The raw terminal logs were supplied as chat attachments, not copied into this package. Prior production rollback captures are already in this directory and should be retained. This file records the observed results and user's explicit acceptance; it does not purport to be a substitute for raw execution logs.
