# 0056-FEAT — Production acceptance and Reader title follow-up

**Date:** 2026-11-30  
**Status:** Production functional acceptance reported PASS; Reader title correction and final verification pending. This report does **not** formally close any step or the feature.

## Accepted evidence

- Jenkins Editor pipeline `60f6aa2` built and published `rsmaxwell/diaries-editor:0.0.9-build-86` (digest `sha256:c03082c16e976059e4af216487ca40329da08ac1dca01da2f2479d34a44f30f3`).
- Jenkins Reader pipeline `6eaf314` built, tested, and published `rsmaxwell/diaries-reader:0.0.9-build-18` (digest `sha256:3a7699d5497458e804489fc264e6d427c84b424885503ba48533ac0f9189d559`).
- Local published-smoke: all five containers healthy; the operator explicitly accepted five browser checks (Editor authentication/navigation, Reader calendar/deep links, fragments, and MQTT integration).
- Diaries parent implementation committed as `2cd2543` and pushed; Playbooks implementation committed as `70ffb01` and pushed. Existing Editor and Reader pipeline jobs retained their names.
- Production status on pluto showed the Editor (`0.0.9-build-86`), Reader (`0.0.9-build-18`), Responder (`0.0.9-build-88`), PostgreSQL, and Mosquitto healthy; shared Nginx route active.
- Production `docker ps -a` filter showed no obsolete `diaries-client` or `diaries-web` containers.
- Operator explicitly confirmed all four production browser acceptance checks: Editor sign-in/navigation, Reader calendar, text/image content, and MQTT integration — **PASS**.

## Title correction

The operator noticed that the Reader browser tab said **Diaries Browser**, inconsistent with the intended Reader name. The source bundle of 2026-11-30 09:44 identifies the shared Pebble template `diaries-web/src/main/resources/templates/layouts/base.peb` with `<title>Diaries Browser</title>`. Change that line to `<title>Diaries Reader</title>` as part of 0056. No URL, HTTP route, Compose name, credentials, MQTT identity, or other source code is changed by this correction.

## Remaining work before feature closure

1. Commit the one-line Reader source change **inside the diaries-web Git submodule** and push it; commit the updated `diaries-web` gitlink **in the Diaries parent** and push the parent. Preserve all unrelated local changes (0057–0060, etc.).
2. Run the existing Reader Jenkins pipeline against the updated parent pin; record the **actual** new Reader image tag and digest. Do not predict or reuse build 18 for new source.
3. Update the Reader image tag in the Playbooks defaults, commit and push Playbooks, and deploy using the existing mango `scripts/diaries.sh` wrapper. Do not change the Editor or Responder tags.
4. Verify the Reader HTML page title and production `/diaries/` browser tab after deployment; check Reader health and Nginx route and quickly reconfirm navigation/MQTT. Preserve the currently deployed Reader build 18 digest as rollback reference.
5. Store Jenkins/Ansible output, revision and image evidence under `evidence/step-03/`, update implementation step statuses only when supported by evidence, and seek formal acceptance before moving 0056 to `complete/`.

**Scope note:** Reader source repository, Gradle project, jar/config names and MQTT identities remain unchanged for 0057/0058.
