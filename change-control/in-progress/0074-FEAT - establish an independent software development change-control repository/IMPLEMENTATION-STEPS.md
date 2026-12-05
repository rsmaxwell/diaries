# 0074-FEAT — Implementation steps

**Status:** TODO

## Step 1 — Baseline and migration inventory — OPEN

After 0067 closes, verify the Diaries parent branch, revision, status, submodules and remote synchronization. Inventory all change-control records and history, scripts, generated evidence, source-bundle and backup mechanisms, and references to the old path across relevant repositories. Preserve uncommitted work. Identify sensitive historical material and agree publication safeguards.

**Acceptance:** Recorded baseline, inventory and dependency map; no migration performed.

## Step 2 — Migration and workflow design — OPEN

Compare history extraction methods in a disposable checkout. Agree independent repository structure, global numbering, metadata, templates, tool checkout resolution, remote visibility, evidence handling, backup coverage, cutover and rollback. Decide which existing references require updating and how to retain historical commit traceability. Obtain design approval.

**Acceptance:** Reviewed migration plan with verification criteria and explicit repository boundaries.

## Step 3 — Prepare independent repository — OPEN

Extract the agreed history with the old change-control directory as the new root. Verify content and identifiers against the baseline, inspect representative historical changes and record revision mapping. Prepare templates, scripts and instructions as agreed. Create the private remote after checking its name and access; publish only after reviewing sensitive content. Verify a fresh clone at the intended Windows location. Do not remove the original tracked directory yet.

**Acceptance:** Verified candidate repository and recoverable baseline; original Diaries history unchanged.

## Step 4 — Adapt and validate supporting workflows — OPEN

Update affected diagnostic/closure scripts, backup and source-bundle tooling, documentation and ChatGPT project instructions. Test explicit target checkout resolution and a representative cross-repository change-control workflow. Check backup and restoration, ZIP extraction targets, and build-trigger isolation. Keep changes and commits separate by repository. Verify no unwanted changes to application or pipeline operation.

**Acceptance:** Supporting workflows verified and cutover approval obtained.

## Step 5 — Controlled cutover and formal closure — OPEN

Freeze changes to the old authoritative location briefly and reconcile any changes since extraction. Verify all records, commits and remote state. Establish the new independent repository as authoritative. Remove the old tracked directory via a normal Diaries commit, retaining an agreed pointer if appropriate. Confirm clean checkouts, backup coverage and rollback readiness. Obtain explicit closure approval and move 0074 into complete in the new repository. Run closure scripts from outside the directory being moved and close Windows Explorer windows displaying it before renaming.

**Acceptance:** One authoritative change-control repository, verified history and workflows, recorded migration evidence and approved closure.
