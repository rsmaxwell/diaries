# 0057-FEAT — Step 3 production deployment and browser acceptance

**Date:** 2026-12-01  
**Status:** Production rollout and browser acceptance PASS; Step 3 closure pending evidence reconciliation and explicit acceptance.

## Approved scope and baseline

The user explicitly approved production deployment of the renamed Editor and Reader on 2026-12-01. The production baseline on `pluto` before deployment was:

| Container | Before | After |
|---|---|---|
| Editor | `rsmaxwell/diaries-editor:0.0.9-build-86` | `rsmaxwell/diaries-editor:0.0.9-build-89` |
| Reader | `rsmaxwell/diaries-reader:0.0.9-build-19` | `rsmaxwell/diaries-reader:0.0.9-build-22` |
| Responder | `rsmaxwell/diaries-responder:0.0.9-build-88` | unchanged |
| PostgreSQL | `postgres:18-alpine` | unchanged |
| Mosquitto | `eclipse-mosquitto:2` | unchanged |

**Before-deployment source:** `evidence/step-03/predeployment-playbooks-diff.txt` and previously recorded baseline report. There were no image-tag overrides found in inventory.  
**Git at baseline:** Diaries parent `14a34ee` (pushed to origin/main); Editor `1a8a57e`; Reader pinned `0f806bd`; Responder `1c9ad84`; Editor pipeline `b0471b0`; Reader pipeline `dc8e022`. Playbooks working tree remained uncommitted at the time of deployment; exact Playbooks and inventory revisions must be captured before final closure.

## Production deployment — PASS

- Run from existing SSH terminal on **mango**: `/home/richard/ansible-controller/playbooks/./scripts/diaries.sh`.
- Target: `pluto`; result: `ok=51 changed=3 unreachable=0 failed=0 skipped=13 rescued=0 ignored=0`; process exit code `0`.
- Three changed tasks: managed scripts sync, generated `compose.yaml`, and compose-stack restart handler.
- Generated Compose validates the selected images. No production dataset restore or deletion was authorised or reported.
- Evidence: `evidence/step-03/ansible-deployment-20261201.log`.

## Postdeployment infrastructure — PASS

- `diaries-editor`: build 89, healthy.
- `diaries-reader`: build 22, healthy.
- `diaries-responder`: build 88, healthy.
- `diaries-postgres`: PostgreSQL 18 Alpine, healthy.
- `diaries-mosquitto`: Mosquitto 2, healthy.
- `diaries-compose.service`: `active`.
- Generated `compose.yaml` lists Editor 89, Reader 22, Responder 88.
- Evidence: `evidence/step-03/production-container-health-20261201.log`.

## Browser acceptance — PASS (user confirmation, 2026-12-01)

The user confirmed **all four** production browser acceptance checks passed:

1. Editor sign-in and diary/page navigation.
2. Editor images and marquee display.
3. Reader calendar navigation and diary deep links.
4. Reader images and marquee display.

Existing public Editor and Reader URL contract remains unchanged. This is user-reported browser acceptance, not an independently automated test.

## Rollback and outstanding closure items

Rollback is to restore only Editor `0.0.9-build-86` and Reader `0.0.9-build-19` in `playbooks/roles/diaries/defaults/main.yaml`, then deploy with the established `./scripts/diaries.sh` wrapper on mango. Responder, database and MQTT versions remain untouched. **Rollback was not executed, and is not needed on current evidence.**

Before marking Step 3 CLOSED or requesting formal feature closure:

- Capture live production image IDs/digests and final Git/submodule revisions, with source attribution; no digest values are fabricated here.
- Reconcile and commit the already-deployed 0057 builder changes and the two production image-tag edits in Playbooks; exclude the untracked `__pycache__` and preserve unrelated inventory changes.
- Record Playbooks commit and final evidence in the parent Diaries feature directory.
- Obtain explicit Step 3 acceptance/feature closure approval; then move feature only using a closure script run outside the feature directory, with Windows Explorer windows displaying the directory closed.


### Final source-control reconciliation — 1 December 2026

The 0057 Playbooks changes were committed and published to `origin/main` in two commits:

- `4528bb2` — Reconcile renamed Jenkins pipelines and production image tags.
- `a4901ed` — Complete Jenkins migration and production image configuration.

The remaining untracked Playbooks `__pycache__` directory contains generated Python bytecode and is excluded from acceptance evidence.

The production deployment succeeded, all five production containers were healthy, and all four production browser checks were confirmed as passed.

Rollback was not required. The previously deployed Editor build 86 and Reader build 19 remain the documented rollback versions.

**Step 3 technical acceptance: PASS.** Formal feature closure remains subject to approval.