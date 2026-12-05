# 0074-FEAT — Establish an independent software development change-control repository

Status: TODO
Created: 2026-12-05
Priority: Medium (proposed)
Origin: 0067-DEF Step 2 review and user request

## Background

The Diaries change-control scheme has proved useful for managing features, defects, investigations, approvals, testing and closure. Its scope now extends beyond Diaries to shared libraries, infrastructure and other software development under Git. Items 0072 and 0073 illustrate this wider scope.

## Objective

Establish a single independent change-control repository for the user's software development, preserving the existing records, workflow and history without coupling management activity to application builds.

Proposed authoritative Windows working copy:

`C:\Users\Richard\git\github.com\rsmaxwell\change-control`

Proposed private GitHub repository: `https://github.com/rsmaxwell/change-control`.

## Requirements

- Preserve all existing identifiers, records, status directories (`todo`, `in-progress`, `complete`, `will-not-fix`), reports, implementation steps, approvals and relevant tools. Do not renumber records.
- Extract the historical `change-control/` directory from the Diaries parent Git history into the new repository root. Evaluate `git subtree split` and `git filter-repo` in a disposable checkout; retain authors, dates and historical content where possible. Record original-to-extracted revision references where useful; extracted commits will have new hashes. Do not rewrite existing Diaries history.
- Keep the new repository independent, not a Diaries submodule. Use global four-digit identifiers, FEAT/DEF classifications, project and affected-repository metadata, repository URLs, commit references and related-item links. Consider standard priority, dependency and creation/completion metadata without introducing a database or mandatory bulk rewriting of historical records.
- Preserve the simple Markdown README and implementation-step workflow, significant design approvals, evidence recording and explicit closure approval. Define reusable templates and numbering/status validation as appropriate.
- Inventory scripts, closure tools, diagnostic harnesses, wrappers and documentation that assume the old location. Make application-specific tools locate their target checkout explicitly; avoid implicit working-directory assumptions. Preserve evidence links or document their relocation. Distinguish permanent evidence from generated output; review historical content for credentials and sensitive material before remote publication.
- Update backup/restore coverage, source-bundle generation, ZIP delivery conventions and ChatGPT project instructions. Keep management changes separate from application, pipeline and Playbooks changes; verify any required changes in their own repositories.
- Verify routine change-control commits do not trigger Diaries application builds. Preserve existing application build/deployment behaviour and submodule pins.
- Establish one authoritative working copy and remote, with an agreed cutover and rollback procedure. Remove the old tracked directory from the current Diaries tree only after successful migration verification and explicit cutover approval; leave a concise pointer to the new location if appropriate.

## Additional evidence migration requirements (0067)

- Explicitly inventory and migrate private untracked/Git-ignored 0067 evidence, including all 268 original files and integrity manifests. History extraction alone cannot recover these files. Verify SHA-256 after migration and fresh private clone; do not publish raw evidence through the public Diaries repository.
- Confirm Windows backup collection and mars/off-site backup coverage of the new authoritative working copy, including ignored evidence where applicable; verify actual file content, not only production dataset manifest identity.
- Review historical build artifacts by owning change-control item; retain valuable evidence privately, exclude credentials and generated binaries, and remove only explicitly approved artifacts after verification. Preserve unrelated runtime state.

## Explicit 0067 closure handover (2026-12-05)

User agreed to transfer independent backup verification of the 268 original evidence files, removal of redundant 0067 build artifacts after verification, private evidence migration and historical build review to 0074. Manual mars snapshot `20261205-195630Z` is COMPLETE, but Windows evidence content and off-site replication remain unverified. Preserve the original build artifacts and ignored evidence through closure; verify SHA-256 against actual independent local/off-site copies and obtain explicit approval before removing originals. See 0067 `reports/step-5-production-acceptance.md` (in the completed record after closure).

## Dependencies and scheduling

Complete 0067 before starting the migration. Keep 0074 in todo until then. Preserve 0072, 0073 and the remaining backlog. Prefer completing this migration before resuming the other backlog items. Coordinate with any work that changes source-bundle or backup scripts.

## Scope

Change-control management across all the user's Git projects, including Diaries, shared libraries, infrastructure, Ledger and other development repositories. No relocation of unrelated working copies, application feature changes, dependency upgrades or production redeployment is implied. Migration method, remote setup and exact metadata/template conventions are subject to design review.

## Acceptance criteria

- [ ] All existing records (including 0074) and statuses are accounted for; file inventories and historical samples match the agreed baseline, with intentional changes documented.
- [ ] Independent repository history, private remote, fresh clone and authoritative Windows working copy are verified; original Diaries history remains intact.
- [ ] A representative create, start, evidence-update and closure workflow succeeds across repository boundaries; use disposable test records rather than consuming real identifiers unnecessarily.
- [ ] Relevant diagnostic tools work with explicit target checkouts; source bundles and backup/restore coverage are verified.
- [ ] Application and pipeline behaviour remains unaffected by management-only commits; no unintended submodule or infrastructure changes.
- [ ] Cutover and rollback procedures, repository references and updated operating instructions are recorded; obtain explicit cutover and final closure approval.

## Deployment and rollback

No application deployment is expected. Stage and verify the independent repository before cutover. Preserve the old checkout/history and a recoverable migration baseline; if cutover fails, halt new management changes, reconcile any new records, and restore the prior authoritative workflow through ordinary commits rather than history rewriting. Close 0074 in the new repository after successful acceptance.
