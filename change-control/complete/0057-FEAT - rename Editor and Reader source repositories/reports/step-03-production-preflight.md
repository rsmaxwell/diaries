# 0057-FEAT — Step 3 production preflight and acceptance plan

**Status:** OPEN — no 0057 production deployment or acceptance asserted here.

## Deployment policy and invariant

- Require explicit production deployment approval before making production changes.
- Use existing `mango` controller wrapper `/home/richard/ansible-controller/playbooks/scripts/diaries.sh` for application Ansible deployment; it targets `pluto`, sets inventory and vault password appropriately.
- Preserve public URL contract: Editor `/diaries-editor/`; Reader `/diaries/`.
- Do not change the Responder version (`0.0.9-build-88` at local-smoke verification) or the database, MQTT topics, NAS dataset or persistent state as part of this rename.
- No need to rerun accepted Jenkins builds #89/#22 or repeat accepted local-published-smoke checks.

## Read-only preflight (collect in evidence/step-03)

1. On **Windows Cygwin** record Diaries parent branch/revision, worktree, `.gitmodules`, submodule revisions and the 0057 Step 2 report. Check uncommitted 0057 records before any commit.
2. On **mango** record Ansible-controller, Playbooks and Inventory branch/revision/status and the effective Editor/Reader/Responder image variables; do not presume the November 30 source-bundle defaults are the active deployed inventory.
3. On **pluto** record current production containers, effective Compose images, health, and relevant versions; confirm current public URLs and create a clear no-data-loss rollback plan.
4. Verify new Docker Hub tags/digests `rsmaxwell/diaries-editor:0.0.9-build-89`, `rsmaxwell/diaries-reader:0.0.9-build-22` and currently deployed production image digest references; ensure image tags have not changed unexpectedly.
5. Evaluate any ordinary full-builder deployment blocker involving missing Jenkins key source paths separately. Step 2 `builder-jobs` targeted deployment passed, but normal builder regeneration was previously blocked. Do not silently equate this with a failure of the Diaries application production wrapper.

## Controlled rollout (after explicit approval)

- Update only the required Editor/Reader image references in the *active* Playbooks/inventory source, preserving unrelated local modifications. Confirm image source and deployed effective settings, then use the `diaries.sh` wrapper from mango.
- Verify pluto containers/images and HTTP/MQTT health, then public Editor authentication/navigation, Reader calendar/deep-link and image/marquee behaviour. Record before/after status, logs and observed image digests under `evidence/step-03/`.
- Document exact rollback image tags/digests and how to restore them using the same deployment wrapper, without changing persistent data.
- Seek explicit acceptance before marking Step 3 CLOSED or moving the feature from `in-progress` to `complete`.

## Existing accepted results

Step 2 Jenkins integration, local-published-smoke health and all four user browser checks passed; these count as accepted pre-production correctness evidence and need not be repeated without cause.
