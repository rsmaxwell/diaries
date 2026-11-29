# 0055-FEAT — Step 1 initial baseline and URL migration design

**Date:** 2026-11-29  
**Status:** Step 1 OPEN — source analysis complete; live working-tree/deployment capture pending.  
**Scope:** URL migration only; no image/repository/Compose-service/MQTT identity renames.

## Source authority and limitations

Inspected `diaries-sources-20261129-150838.zip` and `playbook-sources-20261129-150833.zip`, uploaded 2026-11-29. These establish source references, not live Git status or effective production configuration. Production 0053 acceptance established Reader build 13, Editor build 83 and Responder build 88; recheck before altering files. Preserve uncommitted changes on Windows and mango.

## Current URL ownership and changed surfaces

| Surface | Current value / dependency | Required 0055 action |
|---|---|---|
| Shared Nginx `roles/diaries/templates/config/nginx/shared/diaries.conf.j2` | `/diaries/` -> `diaries-client:8080`; `/diaries-web` -> `diaries-web:8082` | Move Editor location to `/diaries-editor/`; Reader to `/diaries/`; define legacy redirects and exact-path handling. |
| Alternative Nginx `roles/diaries/files/sync/config/nginx/config/conf.d/locations/diaries.conf` | `/diaries/` Editor location; no Reader route in this file | Determine if this mode is active; keep alternative mode consistent rather than leaving a stale route. |
| Angular `diaries-client/angular.json` | production `baseHref: /diaries/` | Build Editor with `/diaries-editor/`. Do **not** rename Angular project yet (0057). |
| Editor image Dockerfile `diaries-client/scripts/files/Dockerfile` | copied site to `/usr/share/nginx/html/diaries/` | Copy into `/diaries-editor/` while retaining old image repo name for 0055. |
| Editor nginx `diaries-client/scripts/files/nginx.conf` | `/` and `/diaries` redirects, `/diaries/` SPA fallback | Adjust redirect/SPA fallback, prevent Reader-URL conflicts, retain deep editor routes. |
| Production Compose `roles/diaries/templates/compose.yaml.j2` | config mount `/usr/share/nginx/html/diaries/assets/config.json`, Editor health `/diaries/`, Reader health `/diaries-web/health/ready` | Change only paths and health probes; keep service/container names and images unchanged. |
| Reader config `roles/diaries/templates/config/web/diaries-web.json.j2` | `basePath: /diaries-web`; public URL `/diaries-web` | Move to `/diaries`; preserve MQTT `clientId: diaries-web` until 0058. |
| Local Compose published smoke | `/diaries/assets/config.json`, Editor `/diaries/` probe; Reader configuration references | Update local paths, smoke probes and launch assumptions; avoid unintentional source or image renames. |
| Reader Java URL handling | `SiteUrls`, `WebServer` prefix URLs through configured basePath and also serve historical `/diaries/{diaryId}` within Reader | Verify `/diaries/diaries/{id}` legacy routing remains unambiguous after prefix change; preserve calendar canonical URLs. |

## Agreed target and compatibility contract

- Reader canonical: `/diaries/`, `/diaries/{year}`, `/diaries/{year}/{MM}`, `/diaries/{year}/{MM}/{DD}`, `/diaries/{year}/{MM}/{DD}/{fragmentId}`, `/diaries/{year}/preamble`, `/diaries/{year}/epilogue`.
- Editor canonical: `/diaries-editor/` and its authenticated deep links.
- Legacy Reader `/diaries-web/...`: redirect or route to corresponding `/diaries/...`; preserve query parameters, browser history and canonical Location headers.
- Legacy Editor `/diaries/...`: **cannot** globally redirect, because `/diaries/` is now the Reader. Explicitly classify safe editor-only path patterns and ambiguous paths, protecting Reader calendar routes and the Reader's internal legacy URLs.
- On completion, no public root should route users to the wrong application. Base href and resource URLs must survive cache refresh, authentication and deep-link reload.
- Keep Docker image names `diaries-client` and `diaries-web`, Compose service names, GitHub repositories, MQTT credentials and retained topics untouched: these belong to 0056–0058 or stay unchanged.

## Execution approach

1. Run `tools/step1-capture-baseline.sh` from Windows Cygwin **repository root**. Review the generated evidence and working-tree differences; do not overwrite them.
2. Complete an explicit old-Editor-route compatibility matrix, using actual Angular route patterns and Reader route patterns; choose exact redirects only where conflict-free. Capture active production Nginx route config, Compose and public HTTP response headers read-only.
3. Record accepted design and rollback: reinstall previous Editor/Reader images **and** restore their previous Nginx/Compose/Reader-config paths as a consistent bundle. Do not rely on a Reader-only rollback after reassigning `/diaries/`.
4. Keep Step 1 OPEN until live baseline and compatibility decisions are accepted. Then implement all URL changes in a coherent Step 2 increment and perform consolidated verification in Step 3.

## Step 1 acceptance gate (pending)

- [x] Source reference inventory and concrete affected files documented.
- [x] Target public URL namespace and scope boundaries identified.
- [ ] Live Windows parent/submodule revisions, dirty files and mango Controller/Playbooks state recorded.
- [ ] Live production Compose/Nginx/HTTP routing and images recorded.
- [ ] Old Editor bookmarks, Reader historical routes and conflicts classified and approved.
- [ ] Rollback configuration and evidence location agreed.

No application, deployment, GitHub or production modifications performed in this package.
