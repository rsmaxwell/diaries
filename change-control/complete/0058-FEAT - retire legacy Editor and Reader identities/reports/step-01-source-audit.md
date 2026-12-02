# 0058-FEAT — Step 1 source audit and live-baseline checklist

**Audit date:** 2026-12-02 (UTC). **State:** STATIC SOURCE AUDIT COMPLETE; live Git and production baseline NOT YET VERIFIED. **Step 1 stays OPEN.**

## Authority and prerequisites

Source reviewed:

- `diaries-sources-20261202-084047.zip` (Diaries parent, Editor/Reader/Responder, and their pipeline repositories).
- `playbook-sources-20261202-084041.zip` (Ansible Controller Playbooks).

The source exports omit Git metadata, the private Ansible inventory and complete change-control archive. The exports cannot establish repository HEADs, local modifications, Vault values, effective production settings or the current runtime state. **Do not interpret this audit as live operational evidence.**

Prior accepted programme results: 0055 closed (public paths), 0056 closed (deployment names), and 0057 formally closed on 2026-12-01 (pipeline/source naming). Reported 0057 publication baseline was Editor `0.0.9-build-89`, Reader `0.0.9-build-22`, Responder `0.0.9-build-88`, Playbooks commit `a4901ed`, parent closure commit `8290f70`. Recheck in the live baseline; these are historical references, not proof of present runtime versions.

Naming contract: Editor `diaries-editor`, Reader `diaries-reader`, Responder unchanged; URLs `/diaries-editor/` and `/diaries/`; persisted topics `diaries/#` unchanged.

## Active legacy references found in source

| Category | Source files / concrete finding | Cleanup candidate |
| --- | --- | --- |
| Local ACL | `config/mosquitto/aclfile.txt`: users `diaries-client` and `diaries-web`; narrow read-only Reader access and scoped Editor RPC access | Rename user stanzas to `diaries-editor` and `diaries-reader` in a coordinated credential cutover; preserve topic grants and `topic deny diaries/rpc/#`. |
| Production ACL | Playbooks `roles/diaries/files/sync/config/mosquitto/aclfile.txt`: same old users | Must match production password file and runtime templates; preserve least-privilege grants. |
| Other Mosquitto ACL | Playbooks `roles/mosquitto/files/misc/config/aclfile.txt`: old Editor user | Distinguish whether this generic Mosquitto role is active before making changes. |
| Editor credentials | `diaries-editor/public/assets/config.json` and `config.example.json` contain MQTT username `diaries-client` | Update alongside local/broker credentials; production Editor config is rendered from `roles/diaries/templates/config/client/config.json.j2` using `mosquitto_client_user`. |
| Editor MQTT client ID | Editor config uses `clientId: client`; `mqtt.service.ts` appends a timestamp | Decide to use `diaries-editor` as ID prefix, and verify `%c` reply-pattern behaviour. Do not rename MQTT RPC topics. |
| Reader credentials | Reader Java `ConfigLoader.java`/`MqttCredentials.java` require `DIARIES_WEB_MQTT_USERNAME/PASSWORD`; local Compose, CI smoke and production Compose use the same names | Rename application/environment contract together, adjust tests/scripts, and supply matching broker user. |
| Reader MQTT client ID | Reader Docker/example JSON and production Playbooks `templates/config/web/diaries-web.json.j2` set `clientId: diaries-web`; `MqttProjectionClient` appends a suffix | Rename prefix without altering projection topic subscriptions or ACL scope. |
| Reader config and image internals | `diaries-reader/config/diaries-web.*.json`, Dockerfiles, reader batch scripts, JAR paths and some log messages use `diaries-web` | Align file and runtime presentation names; check all callers and mounts. Java package `com.rsmaxwell.diaries.web` is an internal identifier, not itself a broker identity. |
| Local Compose and wrappers | `compose.local-{docker-build,published-smoke}.yaml` and Windows scripts retain `DIARIES_CLIENT_*`, `DIARIES_WEB_*` port/tag/config aliases or generated-version variable names | Replace active legacy contracts; preserve explicit compatibility only if independently needed. Prefer existing launch wrappers for testing. |
| Pipeline scripts | `diaries-reader-pipeline/KubernetesPod.yaml`, `scripts/smoke.sh`, `scripts/files/Dockerfile`, `scripts/image.sh`, and README retain `diaries-web` names; some README Gradle paths say `:diaries-web` although parent `settings.gradle` includes `diaries-reader` | Update the pipeline's active runtime paths/smoke and documentation; do not break the already-renamed Jenkins job or published image names. |
| Production Playbooks | `roles/diaries/templates/compose.yaml.j2` uses `DIARIES_WEB_*` and `mosquitto_web_*`; `templates/config/client/config.json.j2` uses `mosquitto_client_*`; production Reader config lives in `config/web/diaries-web.json` | Renamed inventory/Vault variable contract must be reconciled with the missing inventory and broker passwd before rollout. |
| Operator/docs/tests | `ARCHITECTURE.md`, `docs/*`, `roles/diaries/README.md`, Reader docs, ACL contract test and Reader integration tests have old names | Update current operator contracts, not old historical evidence. |
| URL redirects | Playbooks nginx template retains `location = /diaries-web` and `/diaries-web/` redirect to `/diaries/`, and old Editor deep-link redirects | Treat as compatibility **to keep unless actual usage/retirement has been accepted**. Canonical `/diaries/` remains Reader, not Editor. |

## Critical cutover facts to confirm

1. **Production password source is not in the provided Diaries Playbooks export.** The generic Playbooks Mosquitto role has a separate `pwfile.source.txt` containing only `admin`, `diaries-client` and `diaries-responder` usernames (values not examined or copied). Do not assume it provisions the Diaries-specific broker. Inspect which file actually supplies `diaries-mqtt`'s `pwfile.txt` on pluto.
2. **Private inventory absent.** Resolve current definitions of `mosquitto_client_user`, `mosquitto_client_password`, `mosquitto_web_user`, `mosquitto_web_password` without emitting secrets. Determine appropriate final variable names and how new credentials are supplied securely. Do not paste or record password values, Vault plaintext or hashed password entries.
3. **Username and ACL changes must be atomic at the operational boundary**: deploy provisioned users, ACL grants, Editor runtime JSON, Reader environment values and Reader client-ID configuration consistently. Recheck effective Compose from the Playbooks wrapper. Broker identity cutover may briefly reconnect the clients; it must not remove `diaries/#` retained messages.
4. **Reader access tests must receive real retained Image metadata.** Mosquitto may silently withhold unauthorized messages even if it accepts the subscription. Verify read-only Reader permissions, denied Reader RPC and correct Editor RPC replies.
5. **0062 mango SSH-key recovery:** verify SSH access before deployment/Ansible work; static 0058 investigation does not require rotating or generating keys.

## Decisions / boundaries for Step 2

- Keep `diaries-responder`, database identifiers, snapshots, NAS content, persisted data and retained `diaries/#` namespaces unchanged.
- Preserve existing least-privilege MQTT grants, including Reader's explicit RPC deny and Editor's `%c`-scoped reply pattern; do not widen to `diaries/#` for Reader.
- Keep historical feature files and evidence untouched, even where they mention legacy names. Preserve `/diaries-web/*` redirects unless retirement is separately justified and accepted.
- Prefer a coherent source + Playbooks + CI rename, with one consolidated local integration verification and production cutover. No temporary rename migration code in permanent roles.
- Do not change private credentials or deploy based on the exported sources alone.

## Next action / evidence required to close Step 1

Run `tools/collect-0058-baseline.sh` from the Windows 11 Cygwin terminal, from the Diaries parent root. It captures local submodules/pipelines, mango checkout revisions and pluto container/image/ACL usernames without printing password values. Save its log under `evidence/step-01/` and review `FAIL`/`UNAVAILABLE` statuses. Separately verify the **names only** of private inventory variables and the live password source path; do not capture the values.

After reviewing the live baseline and reconciling any unstaged local changes, finalise the cutover/rollback sequence, record Step 1 CLOSED with actual evidence, then implement Step 2 as one coherent package. This audit and script are preparation, not completed runtime verification or deployment.
