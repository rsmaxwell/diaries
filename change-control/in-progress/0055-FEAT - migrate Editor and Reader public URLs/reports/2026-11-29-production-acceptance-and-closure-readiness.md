# 0055-FEAT — Production acceptance and closure readiness

**Date:** 2026-11-29  
**Status:** Production acceptance confirmed; formal feature closure awaits explicit approval.

## Scope and outcome

The first stage of the naming programme is operational: Reader owns `/diaries/` and Editor owns `/diaries-editor/`. The old Editor and Reader runtime image *names* remain unchanged; their renaming is reserved for 0056. Git repository and pipeline renaming remains in 0057, and legacy identity cleanup remains in 0058. The Responder, persisted diary identifiers and MQTT topic scheme were not intentionally changed by this feature.

## Revisions and deployed artefacts

| Component | Evidence-backed version |
|---|---|
| Editor source | `diaries-client` commit `2bc3c38` (pushed) |
| Reader source | `diaries-web` commit `99b56bd` (pushed) |
| Diaries parent initial updated pin | `ca73f75` (later parent commit containing 0055 evidence present but commit ID not captured in supplied logs) |
| Playbooks URL and image deployment | `add0980` |
| Playbooks HTTPS relative redirect follow-up | `9f38cb3` (pushed to `origin/main`) |
| Production Editor | `rsmaxwell/diaries-client:0.0.9-build-85`, healthy |
| Production Reader | `rsmaxwell/diaries-web:0.0.9-build-17`, healthy |
| Production Responder | `rsmaxwell/diaries-responder:0.0.9-build-88`, healthy |
| Infrastructure | PostgreSQL 18-alpine and Mosquitto 2, both healthy |

Production Ansible deployed with `./scripts/diaries.sh` from `mango`. Following the redirect fix, the Ansible recap reported `ok=51 changed=2 unreachable=0 failed=0 skipped=13` on `pluto` (template and restart handler). Both pre-existing rollback references (Editor 83 and Reader 13) and the previous active Nginx configuration were captured to `evidence/step-03/` before rollout.

## Consolidated verification

- Editor: 289/289 ChromeHeadless unit tests passed; development and production builds passed. Nonfatal bundle budget and CommonJS warnings noted.
- Reader: Gradle build and tests passed. Local published-smoke: all five containers healthy with Editor build 85, Reader build 17 and Responder build 88.
- Local browser checks: Reader under `/diaries/`, Editor under `/diaries-editor/`, Reader marquee navigation and Editor diary navigation passed.
- Production: `nginx -t` passed. Routes `/diaries/`, `/diaries-editor/` and `/diaries/1830/01` returned HTTP 200. All five Diaries containers reported healthy.
- Production redirects: `/diaries`, `/diaries-editor`, `/diaries-web`, `/diaries-web/1830/01`, `/diaries/signin`, and `/diaries/diary/1/1` returned HTTP 302 and the expected *relative* `Location` values after `absolute_redirect off;` was deployed.
- Production browser: user explicitly confirmed all four browser acceptance checks passed (Reader home/calendar, Reader navigation/marquee, Editor sign-in/diary navigation, Reader **Edit diaries** link).

## Compatibility / limitations recorded

- The old Editor landing path `/diaries/` intentionally becomes Reader home; it cannot simultaneously retain its old Editor meaning.
- Only recognisable old Editor deep links redirect; broad `/diaries/*` redirection would break Reader calendar routes.
- The pre-existing standalone Nginx location file may still mention `/diaries/` Editor, but active shared `infra-nginx` configuration was verified to serve Reader there.
- No explicit production browser evidence for every possible fragment route, browser Back/Forward sequence, authenticated returnUrl round-trip, annual preamble path, or image catalogue entry was supplied. Functional regression, successful navigation, and healthy production systems support acceptance, not an exhaustive state equivalence proof.
- Source bundles uploaded earlier on 2026-11-29 preceded subsequent commits; logged deployment outcomes take precedence over bundled source versions.

## Rollback reference

Restore the previously captured `production-nginx-before-0055.conf` and previous effective Compose/Reader settings through the **normal Playbooks deployment process**, and use Editor build `83` and Reader build `13` together. Preserve Responder build `88`. These are rollback references, **not evidence that rollback was exercised**. Avoid direct ad-hoc production edits. Evidence of pre-deployment versions/checksums is recorded in `evidence/step-03/production-before-0055.txt` and `playbooks-before-0055.txt`.

## Closure decision

The 0055 implementation and Step 1–3 acceptance gates are recorded as satisfied. **Formal closure is pending user approval.** When approved, operate from the Windows Diaries repository root, close any Windows Explorer windows displaying the feature directory, move it to `change-control/complete/`, review the staged rename and commit/push only the 0055 move and evidence. Do not touch the separate 0056–0058 feature directories or unrelated Playbooks work.
