# 0056-FEAT — Step 2 local acceptance and production cutover preparation (2026-11-30)

Status: Local integration accepted; production NOT deployed; Step 2 remains OPEN.

## Accepted results

- Jenkins Editor pipeline main #86 SUCCESS; rsmaxwell/diaries-editor:0.0.9-build-86; manifest sha256:c03082c16e976059e4af216487ca40329da08ac1dca01da2f2479d34a44f30f3; pipeline commit 60f6aa2.
- Jenkins Reader pipeline main #18 SUCCESS, Gradle checks and image smoke; rsmaxwell/diaries-reader:0.0.9-build-18; manifest sha256:3a7699d5497458e804489fc264e6d427c84b424885503ba48533ac0f9189d559; pipeline commit 6eaf314.
- Existing Responder image rsmaxwell/diaries-responder:0.0.9-build-88 unchanged.
- Windows local-published-smoke start.bat: all five containers healthy; existing paired DB/Files dataset validated.
- User explicitly accepted five browser checks: Editor authentication, Editor navigation, Reader calendar/deep links, Reader fragments/Show current/all, MQTT integration.

## Production baseline and rollback

Baseline observed in 0056 Step 1 evidence (reverify immediately before deployment):
- Editor rsmaxwell/diaries-client:0.0.9-build-85
- Reader rsmaxwell/diaries-web:0.0.9-build-17
- Responder rsmaxwell/diaries-responder:0.0.9-build-88
- Shared Nginx upstreams http://diaries-client:8080 and http://diaries-web:8082
- Production Editor /diaries-editor/ and Reader /diaries/ both HTTP 200 before change.

Retain exact old deployed Compose and Nginx configs plus image digests from Step 1; take new pre-deployment copies inside feature evidence. For rollback, revert both deployment identity templates, tag defaults and upstream targets together; redeploy with existing diaries.sh and confirm services, routes and health. Do not delete persistent volumes or backups; no snapshot operation required.

## Pre-cutover checks

1. Windows parent status, .gitmodules, submodule status; commit only 0056 implementation/evidence (and the previously created 0057/0058/0060 directories only on their own terms). Push parent before running against a remote checkout if needed. Preserve separate repo uncommitted work.
2. On mango: verify `~/ansible-controller/playbooks` HEAD, diff and current inventory precedence. Apply production-tags ZIP to *current* Playbooks checkout by Beyond Compare; verify image variables resolve to `diaries-editor:0.0.9-build-86` and `diaries-reader:0.0.9-build-18`. Any inventory overrides of old tags must be checked, not guessed. Keep Responder at 0.0.9-build-88.
3. Record actual pluto live Docker containers/images, shared route file, active symlink and volume references before cutover. Keep credentials out of evidence. Confirm immutable new image digests with registry or pulled images.
4. Run any desired Ansible check using configured inventory and vault, aware that check mode may not model templated symlink restarts. `scripts/diaries.sh` is a **deploying** wrapper, not a configuration-only validator: the Diaries role notifies `Restart diaries stack`, whose handler restarts `diaries-compose.service`.
5. Plan one coordinated production cutover. The installed production `start.sh` uses `docker compose up --detach --remove-orphans --wait`, then tests and reloads shared Nginx. Review generated script and service unit prior to cutover. Do not run a blind `docker compose down -v`.
6. After deploy, verify five services healthy, old stateless Editor/Reader containers removed, public URLs and redirects, Reader MQTT projection, Editor login/images and Reader date/deep links. Capture relevant logs, URLs/status and image digests; user approval needed before formal closure.

## Known unrelated warnings

Editor npm audit warns about dependencies and Angular budgets; Reader build reports Gradle deprecations. These did not fail pipeline or accepted smoke checks. Track separately if desired.
