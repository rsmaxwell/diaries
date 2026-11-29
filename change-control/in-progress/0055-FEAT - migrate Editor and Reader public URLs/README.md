# 0055-FEAT — Public URL migration

## Type

Feature

## Status

In progress — production accepted; formal closure awaiting approval

## Priority

Medium

## Opened

2026-11-29

## Summary

Public URL migration as part of the coordinated Diaries Editor/Reader naming programme. Target identities: `diaries-editor` and `diaries-reader`; canonical Editor URL `/diaries-editor/`, canonical Reader URL `/diaries/`.

## Coordination and prerequisites

**Dependency:** existing 0053-FEAT production Reader release baseline; URL namespace must be migrated before other identities.

**Implementation state (2026-11-29):** URL migration deployed and verified. Production browser acceptance explicitly confirmed. The feature remains in progress pending review and formal closure approval; 0056–0058 are independent follow-on features.

Programme order: **0055 -> 0056 -> 0057 -> 0058**. Each feature must be independently testable/deployable and closed only after accepted evidence. Shared contract: [NAMING-CONTRACT.md](NAMING-CONTRACT.md).

## Baseline and source authority

The November 29 uploaded Diaries and Playbooks source bundles document existing naming but precede the later 0053 Reader production rollout. Before changing code, verify branch, local modifications, `.gitmodules`, submodule status, actual Ansible Controller Playbooks revision, effective inventory and production Compose configurations. Do not overwrite uncommitted work.

## Scope

- Separate the currently occupied `/diaries/` Editor mount from the desired Reader canonical mount. First make Editor available under `/diaries-editor/`; then move Reader `/diaries-web/` -> `/diaries/` within the same integrated deployment. Ensure the transition cannot route readers to an editor or break editor authentication.
- Update Angular base href, router, login returnUrl handling, generated assets, the Reader `basePath`/`publicBaseUrl`, Reader canonical links/redirect Location headers, nginx ingress and health probes, Compose config and local development/published smoke tests.
- Keep component source-repository names, Docker image names, Compose service/container names and MQTT credentials unchanged for this feature.
- Validate historical calendar paths including `/diaries/1830/01` and annual `/diaries/1828/preamble`, browser Back/Forward, fragment deep links, original images, editor sign-in and login redirects, legacy Reader redirects and old Editor bookmarks. Address URL ambiguities explicitly.

## Out of scope

- Renaming `diaries-responder`, the parent project, persisted database schema, historic Diary/Page/Fragment/Marquee IDs, retained `diaries/#` topics or historical change-control evidence.
- Changes belonging to other features in the programme, except necessary, explicitly documented compatibility.
- Destructive snapshot/backup operations; none are needed for renaming.

## Implementation strategy

1. Record current Windows and mango Git state, current production Nginx/Compose effective routing and known bookmarks.
2. Implement both URL changes together as one coherent release (Editor first in configuration, Reader thereafter); add narrowly scoped compatibility/redirect handling and automated URL tests.
3. Run consolidated local application and local-published-smoke tests of Editor and Reader; check live MQTT/responder health without data migration.
4. Deploy via the normal Playbooks workflow, validate both public URLs and deep links and record rollback to previous Nginx/Compose/app configs.

## Acceptance criteria

- [x] `/diaries/` resolves to the public calendar Reader, not the Editor; `/diaries-editor/` resolves to authenticated Editor.
- [x] Reader canonical/legacy routing, local published-smoke navigation and public Editor sign-in/diary navigation accepted. Authentication return-URL behaviour was covered by application regression rather than a separately logged production sign-in round-trip.
- [x] No incorrect redirects from ambiguous old Editor `/diaries/` URLs; compatibility policy recorded.
- [x] URL migration made no intentional database, MQTT-topic, image-catalogue or Responder changes; all five production containers healthy, rollback references captured. This is not a full database/MQTT state diff.

## Validation and evidence

Record source and submodule revisions, code/build and integration outputs, smoke and browser acceptance, effective production deployment/images, rollback artifacts and acceptance decisions inside this feature's `reports/` and `evidence/`. Classify one-off tools under `tools/` or `tests/`; do not add temporary cleanup to permanent Playbooks roles. Use existing accepted tests instead of repeating expensive unrelated data migrations.

## Git references

Record affected parent, submodule(s), pipeline repo and Playbooks revisions at implementation and closure. Existing Reader production baseline from 0053 is `0.0.9-build-13`, reverify before deployment.

## Completion

Production implementation and browser acceptance completed 2026-11-29. Formal feature closure **not yet approved**. See `reports/2026-11-29-production-acceptance-and-closure-readiness.md` and `evidence/step-03/production-acceptance-2026-11-29.md`.
