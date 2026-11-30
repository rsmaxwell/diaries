# 0056-FEAT — Final acceptance and formal-closure readiness

**Date:** 2026-11-30  
**Disposition:** Steps 1–3 accepted / CLOSED; **feature still IN PROGRESS**, awaiting explicit formal closure approval.

## Contract delivered

- Editor: `rsmaxwell/diaries-editor:0.0.9-build-86`, Compose service/container `diaries-editor`, canonical URL `/diaries-editor/`.
- Reader: `rsmaxwell/diaries-reader:0.0.9-build-19`, Compose service/container `diaries-reader`, canonical URL `/diaries/`.
- Responder unchanged: `rsmaxwell/diaries-responder:0.0.9-build-88`.
- Reader HTML browser tab title **Diaries Reader**; Reader favicon temporarily identical to the Editor favicon, with route and regression test.
- Source repo names, Jenkins job names and MQTT identities remain unchanged for 0057/0058. Cosmetic identity redesign is deferred to TODO feature 0061.

## Recorded acceptance (operator-confirmed)

1. Jenkins Editor build 86 published image `0.0.9-build-86`; Reader build 18 published `0.0.9-build-18`. Reader build 19 publication excerpt reports `IMAGE_REPO=docker.io/rsmaxwell/diaries-reader` and `IMAGE_TAG=0.0.9-build-19`. A complete build-19 Jenkins log/final `SUCCESS` marker was not supplied; no such claim is made here.
2. Five local published-smoke browser checks explicitly PASSED: Editor authentication, Editor navigation, Reader calendar/deep links, Reader fragments, MQTT integration. All five local containers reported healthy.
3. Four production browser checks explicitly PASSED: Editor sign-in/navigation; Reader calendar; text/image content; MQTT integration. No obsolete `diaries-client` or `diaries-web` containers were found on pluto.
4. Three final Reader checks explicitly PASSED following final deployment: browser title **Diaries Reader**, favicon matches Editor, Reader navigation/content continues working.
5. Final `scripts/diaries.sh` Ansible run on mango targeted `pluto`: `ok=51 changed=2 unreachable=0 failed=0 skipped=13`. Final `pluto:~/projects/diaries/scripts/status.sh` reports all five containers healthy, shared frontend active and Reader image build 19.

## Git and build identifiers

| Component | Revision / tag |
|---|---|
| Diaries parent, final browser-identity pin | `31e459e` |
| Reader source submodule | `78af4ee` |
| Editor Jenkins pipeline | `60f6aa2` |
| Reader Jenkins pipeline | `6eaf314` |
| Playbooks initial identity cutover | `70ffb01` |
| Playbooks final Reader update | `1e8b4a8` |
| Editor registry manifest digest (build 86) | `sha256:c03082c16e976059e4af216487ca40329da08ac1dca01da2f2479d34a44f30f3` |
| Reader registry manifest digest (build 18) | `sha256:3a7699d5497458e804489fc264e6d427c84b424885503ba48533ac0f9189d559` |
| Reader registry digest (build 19) | Not in supplied evidence; do not invent |

## Rollback posture

Step-01 runtime evidence records the pre-cutover production identities and digests; first deployment's preexisting images were `rsmaxwell/diaries-client:0.0.9-build-85`, `rsmaxwell/diaries-web:0.0.9-build-17`, and unchanged responder `0.0.9-build-88`. For the final Reader-only adjustment, `rsmaxwell/diaries-reader:0.0.9-build-18` is the immediate prior version. Restore the corresponding versioned Playbooks configuration and run the normal `scripts/diaries.sh` wrapper if rollback becomes necessary. No database restore or volume deletion is authorised or required by 0056.

## Attached evidence

- `evidence/step-01/20261130T083621Z/` — captured baseline (already present in repository).
- `evidence/step-03/20261130-final/` — copies of the submitted final deployment and status terminal logs, the reader-image publication excerpt, and an acceptance summary referencing user confirmations.
- Earlier `reports/STEP-03-PRODUCTION-ACCEPTANCE-20261130.md` documents first production acceptance.

## Formal closure procedure (approval required)

1. Apply this package using Beyond Compare; preserve newer local changes. Verify Git diff, feature reports and evidence paths.
2. Commit the feature-specific documentation/evidence in the Diaries parent. Preserve 0057/0058 and TODO 0059–0061 outside that commit.
3. Seek **explicit formal closure approval**. Do not move the feature solely because the technical gates passed.
4. Following approval, close Explorer windows holding the directory; execute closure from the repository root, outside the directory being renamed; move `in-progress/0056-...` to `complete/0056-...`, commit/push, and record closure receipt.

**Recommendation:** Approve formal 0056 closure once this evidence is committed and reviewed.
