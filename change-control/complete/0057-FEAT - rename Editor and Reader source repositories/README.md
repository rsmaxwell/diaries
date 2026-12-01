# 0057-FEAT — Git repositories and source projects

## Type

Feature

## Status

In progress (Step 1 approved and CLOSED; Step 2 OPEN; implementation not started)

## Priority

Medium

## Opened

2026-11-29

## Summary

Git repositories and source projects as part of the coordinated Diaries Editor/Reader naming programme. Target identities: `diaries-editor` and `diaries-reader`; canonical Editor URL `/diaries-editor/`, canonical Reader URL `/diaries/`.

## Coordination and prerequisites

**Dependency:** accepted closure of 0056-FEAT before implementation.

**Initial state:** In progress — planning only. No application or deployment changes authorised by this package.

Programme order: **0055 -> 0056 -> 0057 -> 0058**. Each feature must be independently testable/deployable and closed only after accepted evidence. Shared contract: [`0055` naming contract](../0055-FEAT - migrate Editor and Reader public URLs/NAMING-CONTRACT.md).

## Baseline and source authority

The November 29 uploaded Diaries and Playbooks source bundles document existing naming but precede the later 0053 Reader production rollout. Before changing code, verify branch, local modifications, `.gitmodules`, submodule status, actual Ansible Controller Playbooks revision, effective inventory and production Compose configurations. Do not overwrite uncommitted work.

## Scope

- Rename GitHub repositories `rsmaxwell/diaries-client` -> `rsmaxwell/diaries-editor` and `rsmaxwell/diaries-web` -> `rsmaxwell/diaries-reader`; preserve history, access, branches, tags and workflow metadata.
- Rename Jenkins pipeline repositories and job names `diaries-client-pipeline` -> `diaries-editor-pipeline` and `diaries-web-pipeline` -> `diaries-reader-pipeline` where verified to exist. Check jobs' SCM, webhooks, credentials and release build tags.
- Update Diaries parent `.gitmodules`, checked-out submodule directory names/pointers and nested references; change Windows and mango local checkouts carefully without losing uncommitted work. The parent repository itself remains `diaries-application`.
- Rename Angular workspace/app/module package names and Java Gradle project/source/package identifiers where appropriate and safe; update imports, service names, scripts, Dockerfile paths, unit-test references, CI paths, documentation and IDE configuration.
- Keep public URLs and production image names fixed at the Feature 0055/0056 accepted targets. GitHub redirects are only transitional; update actual remotes and all active consumers.

## Out of scope

- Renaming `diaries-responder`, the parent project, persisted database schema, historic Diary/Page/Fragment/Marquee IDs, retained `diaries/#` topics or historical change-control evidence.
- Changes belonging to other features in the programme, except necessary, explicitly documented compatibility.
- Destructive snapshot/backup operations; none are needed for renaming.

## Implementation strategy

1. Capture exact Git/submodule state and all live Jenkins/job source references. Map repository dependencies including the separate pipeline SCM repositories.
2. Rename the two upstream repositories and pipeline repos, then update all submodule and CI references; verify GitHub redirects but do not rely on them long-term.
3. Rename local source projects/directories and build identifiers, coordinate Windows and mango sync, preserving source changes.
4. Run consolidated source build/test, Jenkins publishing and local-published-smoke run; validate production rollout without changing the accepted public URL contract.

## Acceptance criteria

- [ ] Both repos and applicable pipeline repositories have the target GitHub names; history, branches/tags and permissions preserved.
- [ ] Parent `.gitmodules` and committed submodule gitlinks resolve cleanly on a fresh clone; Windows/mango checkouts and Jenkins build/publish correctly.
- [ ] Angular and Reader Java project names and active source references use target names where appropriate, with no obsolete path dependency.
- [ ] Published application behavior remains accepted; rollback of repo/CI configuration is documented.

## Validation and evidence

Record source and submodule revisions, code/build and integration outputs, smoke and browser acceptance, effective production deployment/images, rollback artifacts and acceptance decisions inside this feature's `reports/` and `evidence/`. Classify one-off tools under `tools/` or `tests/`; do not add temporary cleanup to permanent Playbooks roles. Use existing accepted tests instead of repeating expensive unrelated data migrations.

## Git references

Record affected parent, submodule(s), pipeline repo and Playbooks revisions at implementation and closure. Existing Reader production baseline from 0053 is `0.0.9-build-13`, reverify before deployment.

## Completion

Not completed. No implementation or production acceptance evidence yet.
