# 0056-FEAT — Docker and deployment naming

## Type

Feature

## Status

In progress — accepted implementation and production verification; formal closure approval pending

## Priority

Medium

## Opened

2026-11-29

## Summary

Docker and deployment naming as part of the coordinated Diaries Editor/Reader naming programme. Target identities: `diaries-editor` and `diaries-reader`; canonical Editor URL `/diaries-editor/`, canonical Reader URL `/diaries/`.

## Coordination and prerequisites

**Dependency:** accepted closure of 0055-FEAT before implementation.

**Initial state:** In progress — planning only. No application or deployment changes authorised by this package.

Programme order: **0055 -> 0056 -> 0057 -> 0058**. Each feature must be independently testable/deployable and closed only after accepted evidence. Shared contract: [`0055` naming contract](../0055-FEAT - migrate Editor and Reader public URLs/NAMING-CONTRACT.md).

## Baseline and source authority

The November 29 uploaded Diaries and Playbooks source bundles document existing naming but precede the later 0053 Reader production rollout. Before changing code, verify branch, local modifications, `.gitmodules`, submodule status, actual Ansible Controller Playbooks revision, effective inventory and production Compose configurations. Do not overwrite uncommitted work.

## Scope

- Publish images `rsmaxwell/diaries-editor` and `rsmaxwell/diaries-reader` through Jenkins while preserving the exact source functionality and previously accepted URL paths from 0055.
- Rename Compose service/container identities and references in Playbooks role defaults, `compose.yaml.j2`, service dependencies, nginx upstreams, healthchecks, operational start/status/logs scripts, local-published-smoke and other local Docker modes.
- Update image-tag variables, Jenkins build/push publication targets, deployment smoke checks, automated assertions and monitoring. Preserve the working Editor/Reader/Responder interaction.
- Plan broker/client connection behavior if service/container IDs appear as MQTT clientIds; leave credential and ACL renaming to 0058 unless operationally required here.
- This feature deliberately leaves GitHub repository, project directory, source package and pipeline repository names unchanged; pipeline definitions may be edited in-place to publish the new images.

## Out of scope

- Renaming `diaries-responder`, the parent project, persisted database schema, historic Diary/Page/Fragment/Marquee IDs, retained `diaries/#` topics or historical change-control evidence.
- Changes belonging to other features in the programme, except necessary, explicitly documented compatibility.
- Destructive snapshot/backup operations; none are needed for renaming.

## Implementation strategy

1. Verify working trees, local modifications, Jenkins jobs and current image build provenance/digests; map Docker volumes/networks/upstreams before renaming services.
2. Update both image publication targets, Docker/Compose, Nginx upstreams and local/prod operational scripts in a single coherent integrated increment.
3. Build and publish new images; run one consolidated local-published-smoke integration run, including retained state, Editor/Reader URLs and health.
4. Deploy image/service rename and verify all live services; capture prior image digests/config and rollback commands. Retire old images/services only after acceptance.

## Acceptance criteria

- [x] Editor and Reader use the target Docker image names and operational service names in development, published smoke and production.
- [x] Jenkins builds both new images from known commits; unchanged Responder and data remain healthy.
- [x] Nginx and Compose dependency/service references resolve correctly; no duplicate containers or abandoned stateful volumes.
- [x] Existing functional URL/browser acceptance remains passing and rollback to previous image versions is recorded.

## Validation and evidence

Record source and submodule revisions, code/build and integration outputs, smoke and browser acceptance, effective production deployment/images, rollback artifacts and acceptance decisions inside this feature's `reports/` and `evidence/`. Classify one-off tools under `tools/` or `tests/`; do not add temporary cleanup to permanent Playbooks roles. Use existing accepted tests instead of repeating expensive unrelated data migrations.

## Git references

Record affected parent, submodule(s), pipeline repo and Playbooks revisions at implementation and closure. Existing Reader production baseline from 0053 is `0.0.9-build-13`, reverify before deployment.

## Completion

Implementation and production functional acceptance complete on 2026-11-30. Final Reader browser title **Diaries Reader**, same favicon as Editor, and Reader navigation/content were explicitly accepted. Step 1, 2 and 3 gates are CLOSED on existing acceptance evidence; formal feature closure remains pending explicit approval. The actual latest Reader digest is not established by the available build-19 excerpt; retain the versioned immutable tag `0.0.9-build-19` and captured previous build-18 digest for rollback, and record build-19 digest if needed for release audit. See final acceptance report.
