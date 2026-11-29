# 0055-FEAT — Step 1 accepted and Step 2 integrated URL changes

Date: 2026-11-29. Status: **Step 1 baseline captured; compatibility contract accepted; Step 2 implementation package prepared, NOT yet tested or deployed.**

## Accepted Step 1 baseline

- Windows parent `a53054c`, Editor `ea3aed7`, Reader `3e40b85`; parent has new untracked feature directories.
- `mango` Ansible Controller `29c562f` / Playbooks `e1273b4`, with existing uncommitted edits (especially `roles/diaries/defaults/main.yaml`). Preserve those changes.
- `pluto` Editor `0.0.9-build-83`, Reader `0.0.9-build-13`, Responder `0.0.9-build-88`; all running healthy before changes.
- `/diaries/` is Editor; `/diaries-web/` is Reader; `/diaries-editor/` returns 404. Header-only 200 for `/diaries/1830/01` is Editor SPA fallback, **not** Reader acceptance.
- Evidence: `evidence/step-01/20261129T160008Z-*.log` (use actual script-generated filename).

## Agreed URL contract

- Canonical Reader: `/diaries/`, `/diaries/1830/01`, `/diaries/1828/preamble`, etc.
- Canonical Editor: `/diaries-editor/`, `/diaries-editor/signin`, `/diaries-editor/diary/...`.
- Legacy Reader `/diaries-web/...` redirects temporarily (302) to `/diaries/...`, preserving path and query.
- Recognisable legacy Editor `/diaries/signin`, `/diaries/register`, `/diaries/diaries` and `/diaries/diary/...` redirect temporarily (302) to corresponding Editor routes.
- `/diaries/` is ambiguous historically; it is the Reader home and cannot preserve old Editor landing-page semantics. Reader header provides **Edit diaries** link.
- Do not redirect arbitrary `/diaries/*` to Editor; calendar routes belong to Reader.

## Package coverage

- **Diaries parent checkout package** includes changes in `diaries-client/` submodule (Angular base href, Docker image asset path, internal Nginx), parent local Docker Compose health/assets and `diaries-web/` submodule (navigation link).
- **Playbooks package** includes Reader basePath/publicBaseUrl, production Compose Editor config mount and health probes, and the shared Nginx routing/compatibility policy.
- MQTT topics/credentials, database, images, repository and Docker names unchanged.

## Build and release ordering — critical

1. Review Git status and submodule pointers before applying each ZIP. Apply Diaries and Playbooks ZIPs **separately** via Beyond Compare; do not overwrite `mango`'s modified defaults or scripts.
2. Build/test the updated Editor and Reader locally. Publish **new versioned** Editor and Reader images (Reader changes include navigation link). Verify their source commits and image tags.
3. Update the existing uncommitted `roles/diaries/defaults/main.yaml` *only* for the new image tags. Update Windows published-smoke tags. Do not start published-smoke with new health probes against old Editor build 83.
4. Run the consolidated local-published-smoke acceptance. The standalone Reader's Docker config still mounts at `/` for direct-port test compatibility; exercise the production `/diaries/` mount using an explicit equivalent config or production staging test before rollout.
5. Deploy Playbooks, confirm rendered Nginx config, Compose paths, Reader canonical URLs, Editor authentication/sign-in, browser Back/Forward, assets, redirects and health of all five production containers. Preserve old image tags and Nginx config for rollback.
6. Collect results under this feature; close Step 2 only on accepted evidence. No changes to permanent Playbooks for one-off tests.

## Remaining verification risks

- Production Nginx uses `roles/diaries/templates/config/nginx/shared/diaries.conf.j2`; the separate static synced `roles/diaries/files/sync/config/nginx/config/conf.d/locations/diaries.conf` was not changed because it belongs to a different frontend arrangement. Confirm effective shared-mode ownership after deployment.
- Existing Reader direct-port local Docker config stays rooted at `/`, by design for legacy standalone validation. Test canonical mount explicitly.
- For old Editor deep links, distinguish `diary/{id}/...` from Reader legacy paths `diaries/{id}/...`; only the accepted unambiguous patterns are redirected.
- Nginx regex locations and `proxy_pass` variable expansion require an `nginx -t` and live route check; static source validation is not sufficient.
- Existing app tests may assert old paths; adjust affected assertions during consolidated regression rather than altering unrelated test histories.
