# 0057 Step 2 — Portable Jenkins job creation and numbering

Status: implementation prepared, not deployed or accepted.

## Design

`create-jobs.sh` seeds Job DSL definitions without removing existing jobs. Branch-specific `job.json` files describe either one Maven artifact source (existing schema) or one Docker Hub image. The reusable helper restores `nextBuildNumber` to the maximum of the current value, highest retained Jenkins build plus one, and highest published image build plus one. The Docker resolver scans every page of public tags and refuses partial results or missing matches. Existing Maven logic is preserved. Failure of configured number recovery stops job seeding.

The separate one-time 0057 Jenkins job rename must occur *before* the new Job DSL definitions are seeded. The feature-specific Groovy script checks both old job objects exist and target names are unused, then performs `renameTo` and compares historical counts. Default is read-only; `--apply` explicitly enables the operation. It is not part of permanent Playbooks roles.

## Deployment ordering and safeguards

1. Preserve baseline evidence: Jenkins job list, branch/build counts, snapshots/backups, source Git revisions. The historical 172/766 counts are only a baseline and may have changed.
2. Apply permanent Playbooks source changes, and remove *both* old Job DSL source directories from Playbooks (`git rm -r roles/builder/files/sync/jobs/diaries-client-pipeline roles/builder/files/sync/jobs/diaries-web-pipeline`). New definitions must be exclusive before deployment. Do not deploy new DSL yet.
3. Deliver the feature-specific rename script to pluto or execute it through an existing SSH command with stdin; verify dry-run first, then explicitly apply. Rename in place, do not delete/copy jobs.
4. Apply the builder role using the existing `~/ansible-controller/playbooks/scripts/builder.sh` wrapper on mango. Source sync does not delete obsolete deployed directories. Remove only the two obsolete deployed Job DSL directories via a feature-specific cleanup after verifying paths and after in-place renames, then run job seeding. Never change the general sync to `--delete` just for 0057.
5. `create-jobs.sh` will fail closed if numbering restoration cannot verify published Docker tags or if branch indexing fails; do not suppress errors. Re-run after correcting the cause.
6. Verify job names, SCM URLs, branch build history and next build numbers. Commit/push the parent `df789be` after builder readiness, then run consolidated application integration tests and prepare Step 3 evidence.

## Boundaries

- Docker build-number lookup requires public Docker Hub tags and Python 3 on the builder host. If pagination API fails/rate-limits, seeding stops (does not guess).
- Recreating jobs on a fresh Jenkins controller continues numbering, but **does not restore historical logs or artifacts**. Restoring Jenkins storage is a separate recovery procedure.
- No production Jenkins or Playbooks state has been modified by these ZIPs.
