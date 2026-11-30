# 0056-FEAT — Step 1 baseline and design record

**Prepared:** 2026-11-30  
**Step:** 1 — Baseline and design agreement  
**Status:** IN PROGRESS — live baseline and gate not yet verified

## Authority and boundaries

This inspection used the **2026-11-30 08:30 Diaries** and **08:30 Playbooks** uploaded source bundles, not an authenticated checkout or an effective production inventory. The bundles contain source files but no reliable Git HEAD/status, production image digests, or live Jenkins job state. **Do not infer runtime acceptance from a source archive.** User confirms 0055 was formally closed; verify the committed naming contract and live URL behavior using the capture procedure below. The Step 1 acceptance gate stays OPEN until evidence is reviewed.

Contract from 0055 / feature brief:

| Concern | Existing | 0056 target |
| --- | --- | --- |
| Editor image | `rsmaxwell/diaries-client` | `rsmaxwell/diaries-editor` |
| Reader image | `rsmaxwell/diaries-web` | `rsmaxwell/diaries-reader` |
| Editor Compose service/container | `diaries-client` | `diaries-editor` |
| Reader Compose service/container | `diaries-web` | `diaries-reader` |
| Editor public URL | `/diaries-editor/` | unchanged |
| Reader public URL | `/diaries/` | unchanged |
| Responder / DB / MQTT | existing identities | unchanged |

**Scope discipline:** 0057 owns source repository names, submodule paths, Jenkins job/pipeline repository names, Angular and Gradle project names. 0058 owns MQTT usernames, ACL credentials/client IDs, and retirement of historical aliases where approved. Changes to deployment images and *existing* pipeline build/publish steps are in 0056; do not rename the pipeline/job SCM repository itself. No database, volumes, snapshot, retained-topic or backup modifications.

## Source-only reference inventory

### Diaries parent/source bundle

| File(s) | Current use / 0056 intent |
| --- | --- |
| `compose.local-docker-build.yaml` | `diaries-client` and `diaries-web` services/containers, local image names. Rename runtime identities; **leave build contexts** `./diaries-client` and `./diaries-web` through 0057. |
| `compose.local-published-smoke.yaml` | Old published image repositories, service/container names, tags. Update to the new repos/identities and `DIARIES_EDITOR_IMAGE_TAG` / `DIARIES_READER_IMAGE_TAG` (with explicit compatibility handling if needed). |
| `scripts/windows/local-published-smoke/{start,pull,set-env.example,shell-prompt-client,logs}.bat` | Publish tag choices, user-facing image/service names and command arguments. Update existing script paths in place; do not rename source directory paths in 0056. Review `set-env.bat` locally: it contains machine-specific tag overrides and must **not** be overwritten by a package. |
| `scripts/windows/local-docker-build/{start,build,shell-prompt-client}.bat` | Some `diaries-client` occurrences are source directory paths, not deployment identities; retain those through 0057. Update only `docker compose exec` service references as needed. |
| `diaries-client/scripts/files/Dockerfile`, `diaries-web/Dockerfile` | Build contexts remain in their current directories, but published image targets change. Check output URL path and image build metadata. |
| `diaries-web/config/diaries-web.docker.json`, `diaries-client/public/assets/config.json`, `config/mosquitto/aclfile.txt` | MQTT IDs/usernames remain **unchanged** until 0058. Public Reader base path stays `/diaries`. |

### Playbooks/controller source bundle

| File(s) | Current use / 0056 intent |
| --- | --- |
| `roles/diaries/defaults/main.yaml` | Current images `rsmaxwell/diaries-client:0.0.9-build-85` and `rsmaxwell/diaries-web:0.0.9-build-17`; source-only defaults, **not proof of current production tags**. Set new `diaries_editor_*` / `diaries_reader_*` defaults and new tags from published Jenkins builds. Responder default: `rsmaxwell/diaries-responder:0.0.9-build-88`, unchanged. |
| `roles/diaries/templates/compose.yaml.j2` | Old service/container names and variable references, plus standalone Nginx `depends_on: diaries-client`. Update service names, dependencies, containers; preserve mounts and named volumes. |
| `roles/diaries/templates/config/nginx/shared/diaries.conf.j2` | Public paths already 0055-aligned; upstreams `diaries-client:8080` and `diaries-web:8082` require service DNS rename. Preserve 0055 redirects, especially temporary `/diaries-web/` compatibility route. |
| `roles/diaries/files/sync/config/nginx/config/conf.d/locations/diaries.conf` | **Second, legacy-looking** location config still sends `/diaries/` to `diaries-client:8080`, inconsistent with 0055; determine whether installed/active before deciding update or removal. Do not blindly replace active shared routing. |
| `roles/diaries/templates/scripts/shell-prompt-client.sh.j2` | Explicit `SERVICE=diaries-client`; update command's service target. `start.sh.j2` uses `up --detach --remove-orphans --wait` and activates shared Nginx route after services are healthy; preserve this behavior and handle stale upstream transition. |
| `roles/builder/files/sync/jobs/diaries-{client,web}-pipeline/job.groovy` | SCM/job names remain unchanged **during 0056**; pipeline code in separate repositories must be inspected for image publication targets. |
| `roles/builder/templates/images/diaries-client/build.sh.j2` | Older manual builder publishes `rsmaxwell/diaries-client`, and build directories are separate. Determine current usage; change publication target only if active, preserving source path until 0057. |
| `roles/diaries/templates/config/web/diaries-web.json.j2`, mosquitto ACLs | Broker client ID `diaries-web`, username `diaries-web`, and Reader config filename stay in place through 0056, to avoid breaking MQTT. |

## Proposed integrated Step 2 design

1. Keep canonical **URLs and ports** identical (`/diaries-editor/` on port 8080, `/diaries/` on port 8082); only deployment images/services/containers change.
2. Build/push images named `rsmaxwell/diaries-editor` and `rsmaxwell/diaries-reader` from current `diaries-client`/`diaries-web` source and existing pipeline jobs. Capture source commit, build tag, pushed digest; avoid guessing tag equality across repositories.
3. In one coherent increment update production Compose template, shared Nginx upstreams, standalone dependency, local Compose modes, tag selectors, operator scripts and active tests. Do not rename source paths or Jenkins job repositories yet.
4. Avoid restarting or deleting stateful DB/MQTT volumes; maintain Compose project identity and named volume names. Treat renaming the service key as replacement of the two frontend containers, not of the whole project. Ensure any temporary cutover aliases for shared Nginx are documented and retired in 0058 if retained.
5. Update deployment through the existing Playbooks workflow after local published smoke succeeds. The deployed shared Nginx route and Compose service DNS must switch together; check Nginx before and after. Keep prior images/digests and prior deployment files for rollback; never run `down --volumes` or destructive prune commands for this feature.
6. Leave MQTT broker accounts and `diaries-web` client ID unchanged. No credentials/ACL edits in 0056. Preserve `diaries/#` topics.

### Unresolved evidence/decisions before Step 1 closure

- Exact Windows parent/submodule Git revisions and dirty worktrees, and the actual mango Playbooks checkout/revision (inventory moved under ansible-controller in some environments).
- Live `pluto` Compose config, container image tags and immutable digests, networks, frontend mode, shared Nginx route/link and volume names.
- Build provenance and active publication logic from **actual** Jenkins job definitions and pipeline SCM repositories (`diaries-client-pipeline`, `diaries-web-pipeline`); these source repos are not included in the uploaded archives. Pipeline repository/job rename is intentionally deferred to 0057.
- Local `set-env.bat` / inventory overrides may supersede bundled defaults; inspect **variable names and effective tag values**, without copying credentials into feature evidence.
- Whether the old static Nginx location file is inactive; distinguish active runtime contract from compatibility/historical source.
- Confirm the archived relative link to 0055 `NAMING-CONTRACT.md`: 0055 now lives under `change-control/complete/`, not alongside `in-progress/0056`.

## Read-only Step 1 evidence collection

From **Windows 11 Cygwin**, with the working directory set to the **Diaries parent repository root**, run:

```bash
cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
bash 'change-control/in-progress/0056-FEAT - rename Editor and Reader deployment identities/tools/capture-step-01-baseline.sh'
```

The script writes timestamped logs under this feature's `evidence/step-01/`. It reads Git state on Windows and mango, production service/image/network details on pluto, and public URL HTTP statuses. It does **not** create/stop containers, modify code, expose `.env`, inspect credentials, use `docker compose config` without restricted selectors, or change deployments. No interactive `set -e` is used.

**Remaining manual read-only checks**, after collecting the logs:

- Inspect live Jenkins UI for both job source URLs, latest accepted build numbers, SCM commits, image registry destinations/digests. Save non-secret evidence in `evidence/step-01/`.
- Check current production Ansible inventory image overrides against effective runtime values; **do not publish vault plaintext**.
- Read the final 0055 naming contract in `change-control/complete/` and confirm any expected aliases.

**Gate:** Record actual evidence; then reconcile discrepancies, document final deployment/rollback choices and mark Step 1 CLOSED only after review/acceptance. There is no claim of Step 1 completion in this report.
