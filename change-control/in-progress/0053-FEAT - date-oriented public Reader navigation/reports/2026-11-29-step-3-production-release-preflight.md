# 0053-FEAT — Production release preflight (not a deployment)

Date: 2026-11-29. Status: **Production release pending authorisation**.

## Accepted development evidence

- Reader revision: `3e40b85a225eb690c4687422fd33e6a934bb84e2`; parent evidence revision: `636405c`.
- Windows Reader regression: PASS, 2026-11-29.
- Development live HTTP smoke: PASS, all six routes.
- User accepted all four final historical-navigation browser tests, including January–February 1830, individual entries, browser history, and legacy links.

## Grounded production deployment facts (2026-11-29 uploaded Playbooks source)

- Production Reader: `diaries-web` Compose service/container.
- Public route: `/diaries-web`, via shared Nginx proxy to `diaries-web:8082`.
- Container HTTP configuration: port 8082, basePath `/diaries-web`.
- Role default image: `rsmaxwell/diaries-web:0.0.9-build-12`; **this is only a source-bundle default, not evidence of the current running image or effective inventory setting**.
- Jenkins job DSL refers to `diaries-web-pipeline` in separate repository `https://github.com/rsmaxwell/diaries-web-pipeline.git`; the exact image tag and source commit produced by the next Jenkins run must be checked in the job output.
- Role's `start.sh` runs Docker Compose `pull` and `up --detach --remove-orphans --wait`; that is stack-wide. Before deployment, prefer a controlled Reader-only operation if compatible with existing production management, to avoid unintended replacement of other services. Do not execute until the operational release method is agreed.

## Preflight

Run `tools/step3-production-preflight.sh` from **Windows Cygwin**. It uses read-only `ssh pluto` and `ssh mango` operations and writes its log to `evidence/step-03/`.

Verify actual deployed image reference, digest and health; Playbooks checkout/branch/dirty state; effective image tag (inventory overrides defaults); Jenkins artifact provenance and new image tag.

## Release plan to prepare after preflight

1. Verify Jenkins pipeline builds Reader revision `3e40b85` and produces a new immutable tag, with build evidence.
2. Capture production pre-release container reference and image digest as rollback reference.
3. Update only the correct effective `diaries_web_image_tag` setting in Playbooks/inventory, after locating actual override. Avoid changes to Client/Responder tags.
4. Obtain explicit production deployment approval, then apply the supported production rollout method.
5. Verify Reader health, calendar/year/month routes and representative user journeys through `/diaries-web` in production. Preserve post-release image/tag and rollback evidence.
6. Seek explicit formal feature closure only after production acceptance. For Windows feature-directory rename, close Explorer windows displaying it and run closure script from outside the directory.

No production changes or formal feature closure are authorised by this report.
