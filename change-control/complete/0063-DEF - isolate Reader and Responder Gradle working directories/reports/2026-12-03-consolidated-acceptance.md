# 0063-DEF — Consolidated acceptance and closure proposal

Date: 2026-12-03. Status: CLOSED with owner-approved exception (2026-12-03).

## Revision register

| Repository | Baseline | Published implementation |
|---|---|---|
| Playbooks | 0c1b944 | 5122733 |
| Reader pipeline | 8e978b7 | 6915fe2 |
| Responder pipeline | cd07317 | 9918c3a |

Application parent used by concurrent jobs: cb8f625fa744a27ba84a5bc0b97c1c5714caea90. Later independent shell-prompt maintenance commit 9fb544c is outside 0063. No application code change or production Diaries deployment was required by this implementation. Existing controller parent inventory and Playbooks pointer differences are not reconciled here.

## Results

- Windows and mango baseline/package checks passed; four shell scripts syntax checked and executable. Local sandbox provisioning repeatability and branch isolation checks previously passed (see existing prepared implementation report and local sandbox evidence). Live non-main branch concurrency and full fresh cluster creation were not exercised.
- Builder wrapper on mango deployed to pluto: ok=26 changed=2 failed=0 unreachable=0. Standalone provisioning completed without PVC replacement; helper returned to 0/0. Original cache retained at reported 1.4G; new homes initially 8K each, owner 1000:1000, directory mode 0700, properties mode 0600. Actual backing storage 21G available at provisioning. No credentials intentionally displayed.
- Sequential Responder #91 and Reader #24 reported successful by owner; image tags 0.0.9-build-91 and 0.0.9-build-24. Caches grew independently to 279M and 295M respectively; original cache remained 1.4G in reported size.
- Concurrent Reader #25 used /home/gradle/.gradle-reader from 21:56:35 to 22:01:00 UTC on 2026-12-02; Responder #92 used /home/gradle/.gradle-responder from 21:56:56 to 21:59:11. Approximate overlapping Gradle activity window 2m15s (includes short gaps between Responder invocations). No cache journal lock failure reported in either console. Both agents cleaned up; reported cache sizes unchanged.
- Responder #92 SUCCESS: dependency insight and publish completed, JARs uploaded to Archiva, Docker image and integration tag pushed. Image manifest sha256:57dcbfd96a6627a193e2f49d63ce3d339a2e071c548696f3b598e7085616f42a. Reader #25 FAILURE: 152/153 tests passed; image stage skipped. No new Reader image from #25.

## Owner-approved exception

Original acceptance explicitly requires both overlapping builds to succeed. That criterion is NOT fully met. Reader #25 failed MqttReaderAclIntegrationTest.actualProjectionStoresValidImagesAndRejectsMalformedRetainedMetadata at line 190, expected 1 actual 0. Log shows empty snapshot published at 21:59:24.631 and malformed retained image rejected at 21:59:25.979. Evidence supports premature projection readiness, but exact root cause and independence from build load remain to be investigated. Separate defect 0064-DEF - prevent premature Reader projection readiness has been prepared in todo. Recommend accepting the Gradle isolation result with an explicit exception for the concurrent Reader failure, and carrying the full successful concurrent build regression into 0064. Do not mark original criterion as passed or close without owner approval. No rollback recommended on current evidence.

## Rollback

If required, coordinate an idle Jenkins window and revert the three implementation commits in their respective repositories (Reader 6915fe2, Responder 9918c3a, Playbooks 5122733), review and publish reversions, and synchronise builder files via ~/ansible-controller/playbooks/scripts/builder.sh on mango. Original .gradle remains available. Do not remove new caches or recreate the PVC; reverting pipelines restores the original shared-cache contention risk, so avoid overlapping builds after rollback. Do not reset unrelated controller pointers or deploy application images solely for this defect.

## Closure decision

Accept scoped isolation with the explicit exception above, preserve 0064 as a separate open defect, and record owner approval before marking steps closed and moving the directory. Run closure outside the moved directory and close Explorer windows displaying it. No live repository changes made by this evidence package.

Owner explicitly approved formal closure on 2026-12-03. The full successful concurrent-build criterion remains unmet and is carried forward to 0064.
