# 0063-DEF — Isolate Reader and Responder Gradle working directories

## Status
Closed with explicitly approved acceptance exception on 2026-12-03. Opened 2026-12-02. Owner approved formal closure and referral of the concurrent Reader integration test failure to 0064-DEF.

## Priority and dependencies
Implement after formal closure of 0058-FEAT, before starting 0059-FEAT. This is a separate build-infrastructure defect; it does not reopen accepted production functionality.

## Problem
During 0058, concurrent Reader and Responder Jenkins builds contended for the Gradle cache journal lock. Responder build 89 failed; a sequential rerun (90) succeeded. Reader build 23 succeeded. Independent Gradle user homes should eliminate cross-component contention without serialising the two pipelines.

## Source observations (2026-12-02 uploaded bundles)
- `diaries-reader-pipeline/Jenkinsfile` and `diaries-responder-pipeline/Jenkinsfile` both set `GRADLE_USER_HOME = '/home/gradle/.gradle'`.
- Both `KubernetesPod.yaml` files mount `gradle-pvc` at `/home/gradle`. Reader has `disableConcurrentBuilds()`; Responder does not.
- Playbooks `roles/builder/files/sync/files/setup-gradle-home.sh` creates `.gradle` with UID/GID 1000:1000. `roles/builder/files/sync/scripts/create.sh` installs `gradle.properties` there and sets ownership 1000:1000 and mode 0600. The properties source is rendered from `roles/builder/templates/files/gradle.properties.j2`.
- The builder PV/PVC declares 1 GiB and ReadWriteMany, with hostPath `/mnt/gradle-data`. Check actual backing filesystem capacity and free space; the declared capacity is not proof of a filesystem quota.

## Intended correction
- Retain existing PVC and existing `.gradle` directory for other consumers and rollback. Allocate persistent `.gradle-reader` and `.gradle-responder` directories under `/home/gradle` and configure the corresponding Jenkinsfiles to use them.
- Extend permanent builder provisioning to initialise both directories idempotently with correct ownership and permissions, and install the same managed Gradle properties (including Archiva configuration) securely. Verify fresh provisioning and upgrade of the existing builder without recreating the cluster or deleting the PVC. Identify an appropriate existing non-destructive installation path; do not run a destructive create/recreate workflow just to provision directories.
- Add `disableConcurrentBuilds()` to Responder to match Reader. Note that this applies per Jenkins job, not across branches; inspect all jobs/branches sharing these homes and ensure concurrent same-component consumers cannot contend (use per-job isolation or a component-scoped lock if needed).
- Check other Gradle invocations, caches, daemon settings and configuration consumers; preserve unrelated pipelines. Do not copy live cache lock files. Keep credentials out of logs and Git.

## Acceptance criteria
- [x] Both build jobs demonstrably use distinct writable persistent Gradle user homes, with correct ownership and managed properties.
- [x] Provisioning is repeatable (local test) and retains existing caches and unrelated jobs. Capacity was adequate at live provisioning. Fresh-cluster creation not exercised live.
- [ ] Reader and Responder builds overlap in their Gradle execution stages and both complete successfully, with no cache journal lock timeout. **Accepted exception:** overlap and absence of reported lock failure verified; Responder #92 succeeded, Reader #25 failed one MQTT integration test. Full successful concurrent regression transferred to 0064-DEF.
- [x] Same-component concurrency safeguards implemented; branch isolation tested locally, not with live non-main branch builds. Unrelated Gradle users retain their configuration.
- [x] No production Diaries deployment, database changes, PVC deletion or backup dataset changes are required. Existing deployed image selections remain unchanged.
- [x] Record revisions, test evidence and rollback instructions in this defect directory; obtain formal closure approval.

## Scope and rollback
Pipeline repositories and permanent Playbooks builder configuration only. No Java application changes, new PVCs, global cache cleanup or production deployment expected. Roll back by restoring the previous pipeline revisions and builder configuration, keeping the original `.gradle` home intact; retain new caches unless separately authorised to remove them. Record actual pre-change revisions and deployed builder state before implementation.

## Closure evidence
See `reports/2026-12-03-consolidated-acceptance.md` for exact revisions, results and rollback, and `reports/2026-12-03-formal-closure.md` for the approved exception.
