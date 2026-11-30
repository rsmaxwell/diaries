# 0058-FEAT — Final identity and reference cleanup

## Type

Feature

## Status

In progress (planning; implementation not started)

## Priority

Medium

## Opened

2026-11-29

## Summary

Final identity and reference cleanup as part of the coordinated Diaries Editor/Reader naming programme. Target identities: `diaries-editor` and `diaries-reader`; canonical Editor URL `/diaries-editor/`, canonical Reader URL `/diaries/`.

## Coordination and prerequisites

**Dependency:** accepted closure of 0057-FEAT before implementation.

**Initial state:** In progress — planning only. No application or deployment changes authorised by this package.

Programme order: **0055 -> 0056 -> 0057 -> 0058**. Each feature must be independently testable/deployable and closed only after accepted evidence. Shared contract: [`0055` naming contract](../0055-FEAT - migrate Editor and Reader public URLs/NAMING-CONTRACT.md).

## Baseline and source authority

The November 29 uploaded Diaries and Playbooks source bundles document existing naming but precede the later 0053 Reader production rollout. Before changing code, verify branch, local modifications, `.gitmodules`, submodule status, actual Ansible Controller Playbooks revision, effective inventory and production Compose configurations. Do not overwrite uncommitted work.

## Scope

- Inventory remaining *active* `diaries-client` / `diaries-web` references in application, MQTT clientIds, broker passwd/ACL, service configs, Jenkins, Ansible inventory/roles, monitoring, docs, generated artefacts and operational scripts.
- Rename runtime identities/credentials/ACLs only where necessary and coordinate any planned cutover across MQTT authentication, Reader/Editor and Responder; do not rename retained topic/data namespaces `diaries/#`.
- Remove obsolete compatibility aliases/routes/images/jobs only after usage and recovery needs are checked. Keep historical change-control records, evidence, Git history and old URLs as documented compatibility where necessary.
- Update system overview, operator guides, installation/smoke tests, deployment diagrams, status commands and troubleshooting paths.

## Out of scope

- Renaming `diaries-responder`, the parent project, persisted database schema, historic Diary/Page/Fragment/Marquee IDs, retained `diaries/#` topics or historical change-control evidence.
- Changes belonging to other features in the programme, except necessary, explicitly documented compatibility.
- Destructive snapshot/backup operations; none are needed for renaming.

## Implementation strategy

1. Reconfirm 0055–0057 acceptance and discover residual legacy references, distinguishing historical evidence and deliberate aliases from active dependencies.
2. Complete one coherent credentials/client-identity/ACL and active-reference cleanup (if required), ensuring broker access, publishing and subscription behavior stay correct.
3. Consolidated end-to-end tests of Editor/Reader logins, calendar, images, MQTT snapshots, production Compose/Jenkins workflow, plus backup/rollback validation.
4. Retire only confirmed-unused compatibility; document any old links that must remain permanently supported.

## Acceptance criteria

- [ ] All active applications/build/deployment paths use the target Editor/Reader names, except documented compatibility.
- [ ] MQTT access remains correct; retained `diaries/#` topics, database, historical content and backups are unchanged.
- [ ] Operator documentation, tests and source references reflect final names; old aliases have explicit keep/remove decisions.
- [ ] Integrated test and production acceptance evidence is recorded; no temporary migration code remains in permanent roles.

## Validation and evidence

Record source and submodule revisions, code/build and integration outputs, smoke and browser acceptance, effective production deployment/images, rollback artifacts and acceptance decisions inside this feature's `reports/` and `evidence/`. Classify one-off tools under `tools/` or `tests/`; do not add temporary cleanup to permanent Playbooks roles. Use existing accepted tests instead of repeating expensive unrelated data migrations.

## Git references

Record affected parent, submodule(s), pipeline repo and Playbooks revisions at implementation and closure. Existing Reader production baseline from 0053 is `0.0.9-build-13`, reverify before deployment.

## Completion

Not completed. No implementation or production acceptance evidence yet.
