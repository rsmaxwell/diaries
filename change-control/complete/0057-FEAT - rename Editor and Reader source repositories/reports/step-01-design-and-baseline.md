# 0057-FEAT — Step 1 baseline and proposed design

**Status:** Step 1 OPEN — source-bundle inventory complete; live Git/Jenkins/production baseline still to be captured and reviewed. **No rename performed.**

## Authority and scope of this report

- Diaries source: `diaries-sources-20261130-120648.zip` (30 November 2026).
- Playbooks/controller source: `playbook-sources-20261130-120641.zip` (30 November 2026).
- These ZIPs contain source files but **do not supply authoritative live Git branch, SHA, dirty-state, submodule gitlink or deployment inventory values**. Do not present inferred values as actual.
- 0056-FEAT was accepted/closed immediately before 0057 was started. Its accepted checks are prerequisites; do not repeat those tests just for baseline capture.
- Excluded historical/complete change-control material is not a reliable indicator of missing source history. Preserve those records.

## Names and invariants

| Area | Existing source identity | Agreed target | Step 1 decision |
| --- | --- | --- | --- |
| Editor GitHub repository | `rsmaxwell/diaries-client` | `rsmaxwell/diaries-editor` | Rename in Step 2; preserve Git history |
| Reader GitHub repository | `rsmaxwell/diaries-web` | `rsmaxwell/diaries-reader` | Rename in Step 2; preserve Git history |
| Editor pipeline GitHub repo + Jenkins job | `diaries-client-pipeline` | `diaries-editor-pipeline` | Rename both; confirm live pipeline SCM and preserve job history |
| Reader pipeline GitHub repo + Jenkins job | `diaries-web-pipeline` | `diaries-reader-pipeline` | Rename both; confirm live pipeline SCM and preserve job history |
| Parent repo | `diaries-application` | unchanged | Do not rename |
| Responder | `diaries-responder` | unchanged | Do not rename |
| Editor public URL | `/diaries-editor/` | unchanged | 0055 contract; never substitute a source path for public URL |
| Reader public URL | `/diaries/` | unchanged | 0055 contract |
| Published image repositories | `rsmaxwell/diaries-editor`, `rsmaxwell/diaries-reader` | unchanged | Already use final identities; keep tags/digests traceable |
| MQTT usernames/ACLs/`diaries/#` | `diaries-client`, `diaries-web` etc. | no change in 0057 | Credential/retained topic cleanup is 0058, not an incidental source rename |

## Observed source/deployment dependencies (bundle evidence)

| Active source | Finding | Action in Step 2 |
| --- | --- | --- |
| `diaries/.gitmodules` | Paths/remotes are `diaries-client`, `diaries-web`; sibling GitHub remotes end in `.git` | Update two entries, reinitialize/sync submodule remotes correctly and commit new gitlinks |
| `diaries/settings.gradle` | Includes `diaries-web` | Rename Gradle project include to `diaries-reader` |
| `diaries-client/angular.json`, `package.json`, `package-lock.json` | Angular project/package and dist tree use `diaries-client` | Rename project/package/build targets and preserve `baseHref=/diaries-editor/` |
| `diaries-client/scripts/files/Dockerfile` | Copies `/app/dist/diaries-client/browser/` to `/usr/share/nginx/html/diaries-editor/` | Update source dist path, preserve destination URL path |
| `diaries-web/build.gradle` | `diaries-web` jar, generated build info, application main class `com.rsmaxwell.diaries.web.DiariesWeb` | Rename build artifact/Gradle entry and update Java package/class/tests as warranted by dependency scan |
| `diaries-web/Dockerfile` | Copies `diaries-web` source and `diaries-web-*-fat.jar`, runtime location | Update build and jar paths together; preserve port 8082 and `/health/ready` |
| `compose.local-docker-build.yaml` | Build contexts include `./diaries-client` and `diaries-web/Dockerfile`; services/images are already editor/reader | Update source-only paths; preserve services, ports, URLs and data volumes |
| `compose.local-published-smoke.yaml` | Uses final images but still binds config from `diaries-client`/`diaries-web` source locations | Update bind source paths; keep published image names and public URL contract |
| `scripts/windows/` | Build/start/validation scripts refer to old directories, Gradle targets and node_modules paths | Update active scripts in one coherent edit; use their existing environment-loading wrappers |
| `playbooks/roles/builder/files/sync/jobs/diaries-client-pipeline/job.groovy` | Old job and SCM repo URL both hard-coded | Migrate job definition and on-disk path; coordinate live Jenkins job rename |
| `playbooks/roles/builder/files/sync/jobs/diaries-web-pipeline/job.groovy` | Old job and SCM repo URL both hard-coded | Same for Reader |
| `playbooks/roles/builder/tasks/copy.yaml`, `templates/images/diaries-client/build.sh.j2` | Builder filesystem still uses `images/diaries-client` while Docker publishing uses `rsmaxwell/diaries-editor` | Rename builder directory references, retain final published image name |
| `playbooks/roles/diaries/templates/compose.yaml.j2`, `defaults/main.yaml` | Services/images already editor/reader; Reader config mount is named `diaries-web.json` | Preserve service/image names; decide source/config file name changes only with matching mount updates |
| `playbooks/roles/diaries/templates/config/nginx/shared/diaries.conf.j2` | Final public URLs plus historic redirects are present | Preserve accepted URLs and defer compatibility redirect retirement to 0058 |
| `playbooks/roles/mosquitto/`, `roles/diaries/files/sync/config/mosquitto/` | Legacy identities/ACL/password sources | Do **not** print credentials or change identities during 0057 |

## Production-version discrepancy requiring live verification

The 0057 README quotes Reader `0.0.9-build-13` as a historical production baseline; the uploaded Playbooks **defaults** specify `diaries-reader:0.0.9-build-19`, `diaries-editor:0.0.9-build-86` and `diaries-responder:0.0.9-build-88`. These are **not verified effective production tags**: inventory may override defaults. Capture actual pluto container images (and effective inventory configuration, without secrets) before any deployment.

## Implementation design — proposed for acceptance

1. **Pre-cutover freeze/records:** Preserve exact branches, SHAs, dirty changes, old remotes, annotated tags, GitHub repo settings and Jenkins job SCM/build history. Inspect parent gitlinks and actual checked-out revisions on Windows and mango. Inspect effective production containers and Ansible inventory from the controller. Do not use the ZIP as a replacement for live state.
2. **GitHub:** Rename the four existing repos *in place* via GitHub repository settings so history, issues, PRs, tags, permissions and webhooks are preserved as applicable. Verify redirects but explicitly update every consumed URL and local origin remote. Do not delete/recreate repositories.
3. **Jenkins:** Check the live pipeline-job names, SCM URLs, branch sources, credentials and webhooks first. Rename existing jobs (instead of creating unrelated new ones and losing histories), then update Job DSL paths/identifiers. Preserve credentials and history; verify published image identity and tagging.
4. **Submodules:** Update `.gitmodules`, physical folders/workspaces and gitlinks as one coordinated parent change, keeping each submodule's independent working tree and history. Avoid ad-hoc `rm -rf`/recloning dirty trees. Verify fresh recursive clone and both Windows/mango checkouts. Preserve Responder gitlink.
5. **Projects and builds:** Rename Angular project/package/dist and Java Reader Gradle/artifact/class/package references coherently. Update Docker contexts, config mounts, build scripts, tests, CI and developer docs where active. Keep public URLs, service names and Docker repository names fixed. Leave operational MQTT username/ACL/secret changes for 0058.
6. **Validation and rollback:** In Step 2/3 build once as a coherent increment, then run consolidated source, Jenkins, local-published-smoke and accepted production checks. Retain old names, original gitlinks/revisions, SCM/Job DSL and container image tags in rollback evidence. Restore by reversing names/config references and redeploying previous published tags if needed; no database rollback is expected.

## Step 1 live evidence to collect

Use `tools/step-01-capture-baseline.sh` from the **Windows 11 Cygwin terminal**, with the repository root as the working directory. The script captures sanitized remote URLs, branch/HEAD/status, `.gitmodules`/submodule status, a *filename-only* scan of active legacy names, mango/controller/playbooks/inventory Git state, and pluto container images/status. It writes timestamped evidence under `evidence/step-01/` and does not alter any repo, service, GitHub repo or Jenkins job. Unreachable hosts or missing worktrees appear as errors, not false PASS results.

Remaining manually checked live data: GitHub existence/rights for all four old repositories, pipeline repository branches/tags and active Jenkins job SCM/credentials/webhooks/history; actual effective inventory overrides and deployed image digests as necessary. Record findings in `evidence/step-01/` **without credentials**, or provide redacted logs for incorporation into the report.

## Step 1 gate

**OPEN / not yet accepted.** Source-bundle inspection and proposed design recorded. Require live baseline output, resolution of discrepancies, and design agreement before marking Step 1 CLOSED and beginning coordinated renames. **No destructive, deployment or GitHub rename action is part of Step 1.**
