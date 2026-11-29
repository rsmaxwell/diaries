# 0053-FEAT — Step 3 production release and acceptance (2026-11-29)

**Status:** Production acceptance PASSED; formal feature closure **not yet approved**. Remain under `in-progress`.

## Release identifiers

- Reader Git revision: `3e40b85a225eb690c4687422fd33e6a934bb84e2` (published to GitHub `main`).
- Diaries parent publication: `9714ce3` (GitHub `main`, including earlier preflight evidence).
- Production Reader image: `rsmaxwell/diaries-web:0.0.9-build-13`.
- Previous production Reader image / rollback tag: `rsmaxwell/diaries-web:0.0.9-build-12`.
- Production host: `pluto`, Compose file `/home/richard/projects/diaries/compose.yaml`; Ansible controller `mango`, `/home/richard/ansible-controller/playbooks`.

## Accepted pre-production verification

- Windows Reader consolidated regression/build: PASS (152 tests, per earlier accepted Step 3 results).
- Development Reader HTTP smoke: PASS (six routes, accepted earlier).
- `local-published-smoke` pulled the published `0.0.9-build-13` image; database, MQTT, Editor, Responder, and Reader all reported healthy.
- User accepted **all five local published-smoke Reader browser tests**: cross-Diary historical calendar; month selection/manuscript highlighting; entry/back/forward; annual PREAMBLE; and Show all / Show current overlays.

## Production deployment evidence

- User executed `./diaries.sh` from the Playbooks `scripts` directory on `mango`.
- Ansible recap for `pluto`: `ok=51 changed=3 unreachable=0 failed=0 skipped=13 rescued=0 ignored=0`.
- Changes included managed script synchronization, rendered Compose update, and Compose stack start handler.
- `docker compose --file compose.yaml --env-file .env config --images` included:
  - `rsmaxwell/diaries-web:0.0.9-build-13`
  - `rsmaxwell/diaries-client:0.0.9-build-83`
  - `rsmaxwell/diaries-responder:0.0.9-build-88`
- `docker compose ... ps` reported healthy Reader, Editor, Responder, PostgreSQL and MQTT.
- `docker inspect diaries-web` reported `rsmaxwell/diaries-web:0.0.9-build-13 | running | healthy`.

## Production browser acceptance — PASS (user-confirmed)

The user confirmed **all four** Reader checks against the public production Reader passed:

1. January–February 1830 navigation across the physical Diary boundary.
2. Month-view fragment selection with corresponding manuscript highlighting and Show all / Show current overlays.
3. Individual-entry navigation followed by return to full month.
4. The 1828 and 1829 PREAMBLE buttons and their content.

This is explicit production browser acceptance, not a claim that automated browser tests ran on `pluto`.

## Residual release / closure work

- Preserve the terminal deployment and production-inspection logs as raw evidence under `evidence/step-03/` where practical. The above report records the outputs supplied in the conversation, but does not itself contain an archival copy of the raw terminal files.
- Confirm final Git/submodule state and any intended outstanding local changes before formal closure; do not overwrite Playbooks local modifications.
- Record closure decision and move the feature directory to `change-control/complete/` **only with explicit user approval**.
- For closure rename: launch closure tooling from **outside** the feature directory and close any Windows Explorer windows displaying the directory first.
- Keep rollback tag `0.0.9-build-12` and previously captured image ID/digest available in retained Step 3 preflight evidence.

**Gate conclusion:** Production deployment and production browser acceptance PASS; feature is **ready for formal closure review**, not closed.
