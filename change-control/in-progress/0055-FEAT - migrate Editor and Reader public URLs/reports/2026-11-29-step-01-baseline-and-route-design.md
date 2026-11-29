# 0055-FEAT — Step 1 baseline and public URL design

**Status:** OPEN — source-archive inspection complete; live checkout and runtime evidence outstanding.  
**Date:** 2026-11-29. **Change type:** design/evidence only; no deployed or application changes.

## Authority and dependency

The input `diaries-sources-20261129-143730.zip` and `playbook-sources-20261129-143725.zip` contain files but no `.git` directories or Gitlink commit metadata. Their contents cannot establish branch, clean/dirty status, effective inventory, or currently deployed Nginx/Compose state. Furthermore, 0055 explicitly warns these bundles may predate the accepted 0053 deployment. Capture these facts from Windows, mango and pluto with the read-only Step 1 tools before any Step 2 edits. Do **not** replace newer local source with these snapshots.

Documented **0053 accepted release reference**, not reverified from production: Reader `rsmaxwell/diaries-web:0.0.9-build-13`; Editor `rsmaxwell/diaries-client:0.0.9-build-83`; Responder `rsmaxwell/diaries-responder:0.0.9-build-88`. Reader source `3e40b85a225eb690c4687422fd33e6a934bb84e2`. 0055 must follow accepted 0053; 0056/0057/0058 remain separate.

## Active-reference inventory (source bundle)

| Area | Present active contract | 0055 action (Step 2) |
|---|---|---|
| `diaries-client/angular.json` | Angular production `baseHref: /diaries/` | `/diaries-editor/`; keep Angular router internal `/diaries` list route unchanged |
| `diaries-client/scripts/files/Dockerfile`, `scripts/files/nginx.conf` | Build is served under `/diaries/`; internal port 8080 | Change output mount and SPA fallback to `/diaries-editor/` |
| `diaries-client` sign-in/auth/startup code | Relative internal `/signin`, `/diary/:id/...` and `returnUrl` | Verify redirects/deep links under new base; do not rename internal model/MQTT topics |
| `diaries-web/src/main/java/.../http/SiteUrls.java`, `WebServer.java` | Reader URLs derive from configured `basePath`; canonical links from `publicBaseUrl` | New production Reader base `/diaries`; ensure canonical and Location headers |
| Playbooks `roles/diaries/templates/config/web/diaries-web.json.j2` | Reader `basePath: /diaries-web`, `publicBaseUrl: .../diaries-web` | `/diaries`, `.../diaries` |
| Playbooks `roles/diaries/templates/config/nginx/shared/diaries.conf.j2` | Shared ingress `/diaries/` -> `diaries-client:8080`; `/diaries-web` -> `diaries-web:8082` | Editor -> `/diaries-editor/`; Reader -> `/diaries/`; retain selective legacy routes |
| Playbooks `roles/diaries/templates/compose.yaml.j2` | Client config volume and health under `/diaries`; Reader health under `/diaries-web` | Adjust internal paths and health checks; service and image names unchanged |
| `diaries-client` and Reader tests plus local Windows Docker/published-smoke tooling | Some hard-coded paths | Update affected URL tests and local modes only, not unrelated data-path/MQTT tests |
| Playbooks `roles/diaries/files/sync/config/nginx/config/conf.d/locations/diaries.conf` | Older standalone Nginx route, no Reader entry | Verify whether deployed or legacy before editing; do not assume it is the effective shared route |

**Do not blanket-replace `/diaries`**: the same text appears in MQTT topic `diaries/#`, responder `/diaries`, archived evidence, NAS storage and domain data; these must remain untouched.

## Proposed routing and compatibility contract

All examples include the public origin `https://pluto.rsmaxwell.co.uk`. Use an **integrated release** so the Editor moves first in the effective configuration and the Reader immediately claims `/diaries/`, with no public interval where either application silently renders in the wrong place.

| Request | Intended result | Policy |
|---|---|---|
| `GET /diaries/` | Reader home/calendar | Canonical; **no** Editor redirect |
| `GET /diaries/1830/01`, `/diaries/1828/preamble`, `/diaries/1830/01/01/<fragmentId>` | Reader historical routes | Canonical Reader; preserve direct link, Back/Forward and rendering |
| `GET /diaries-editor/` | Editor homepage/sign-in workflow | Canonical Editor (authentication preserved) |
| `GET /diaries-editor/diary/<diaryId>/<pageId>[/<fragmentId>]` | Editor deep link | Canonical Editor; SPA fallback, auth returnUrl and assets must work |
| `GET /diaries-web[/...]` | Temporary redirect to matching `/diaries[/...]` | Safe old Reader link; preserve path/query; use **302 during transition** for rollback flexibility |
| `GET /diaries/diary/<diaryId>[/...]`, `/diaries/signin`, `/diaries/register` | Temporary redirect to matching `/diaries-editor/...` | Old Editor-only route shapes, pending live verification; keep query strings |
| `GET /diaries/diaries` | Reader legacy-diaries route | **No** old Editor redirect: collision with Reader route `/diaries/diaries` |
| `GET /diaries` (without slash) | Reader canonical entry | Redirect to `/diaries/`, not Editor |
| `GET /diaries-responder/...`, `/mosquitto/...` | Existing Responder and MQTT | No changes |

Nginx must use exact or segment-boundary matches for compatibility handling. Never match unrelated paths such as `/diaries-webhook` or `/diaries-editorial`. Use temporary redirects until production/browser acceptance and document any bookmarks that cannot be preserved. Browser URL fragments (`#...`) are not sent to the server; check fragment link behaviour in browser acceptance. Distinguish 301/302 cache implications and do not introduce an unconditional `/diaries/` -> `/diaries-editor/` redirect.

Potentially ambiguous old Editor routes (`/diaries/`, `/diaries/diaries`) cannot be preserved by URL alone; the Reader contract wins. Users of old Editor root/list bookmarks must update them. Never infer the application from user cookies or query strings.

## Step 2 change boundary and rollback

- **0055 only:** public URL routing, client build/mount/base href, Reader base/public URLs, canonical/legacy redirects, local/prod checks and corresponding tests.
- **Not 0055:** Docker image/repository/service renames (0056/0057); MQTT client/ACL identities (0058), persisted data, responder content paths or historical evidence.
- Roll back as one matched set: previously published Editor/Reader image versions **and** old ingress, Compose health/mounts, Reader config. Verify rollback restores `/diaries/` Editor and `/diaries-web/` Reader without altering database, retained MQTT, NAS content or backup snapshots.
- Record live effective image IDs/digests, Git revisions, URL response status/location, ingress routes and any local changes before creating implementation patches.

## Step 1 gate checklist

- [x] Archive-based source reference inventory and conflicting URL shapes documented.
- [x] Proposed URL, compatibility and deployment/rollback policy recorded for review.
- [ ] Windows parent + submodule revisions/branches and uncommitted changes captured.
- [ ] Mango Diaries, Playbooks, Ansible Controller and inventory checkout revisions/changes identified.
- [ ] Pluto actual ingress, service image IDs, running health and HTTP route baseline captured.
- [ ] Compare live findings with these assumptions; agree bookmark handling and confirm 0053 baseline before marking **Step 1 CLOSED**.

Run `tools/capture-step-01-baseline.sh` from a **Windows Cygwin terminal** (script resolves the repo root itself) after applying the feature-only ZIP with Beyond Compare. It streams read-only Bash commands over SSH to mango/pluto and writes outputs only into this feature's `evidence/step-01/` on Windows. It neither executes Ansible nor reads Compose secrets. Inspect and share resulting logs; failed SSH/availability checks remain FAILED, not implicitly accepted.
