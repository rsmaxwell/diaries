# Step 5 — Production acceptance and closure preparation

2026-12-05. User explicitly approved production deployment and confirmed all four production browser checks. No additional application tests proposed.

## Git and deployment references

| Component | Reference |
|---|---|
| Diaries parent acceptance checkpoint | d7a1522 |
| Responder source | c652c97e7dd6f226b5bc84bba3d744e01636a1d7 |
| Editor pin | 2335b918c88445029d1d7014a0cb79204dfe245e |
| Reader pin | 7714fb7a484ef13fb836cdd586f28d4e81a3db8e |
| Playbooks | ccc4d28, main synchronized with origin/main |
| Responder pipeline metadata | 9918c3a6ef0565d53333c95f27786ea93486e7fe |
| Production Responder | docker.io/rsmaxwell/diaries-responder:0.0.9-build-95 |
| Production Editor / Reader | 0.0.9-build-93 / 0.0.9-build-29 |

Responder pushed before parent. Pipeline metadata is not the application source revision; independent Jenkins source checkout/final success transcript not supplied. Running build 95 confirmed by container status and RPC version. Local set-env.bat updated but intentionally Git-ignored. Previous configured rollback build 94 reported; actual pre-deployment running image not captured. No schema or dependency change. Playbooks has unrelated untracked scripts/{; not included in commit.

## Deployment and acceptance

Ansible repeat run: ok=51 changed=0 unreachable=0 failed=0 skipped=13 rescued=0 ignored=0. Production status confirmed all five containers healthy and shared Nginx running. Startup static HTTP server at 19:40:55 UTC; all nine snapshot branches drained; retained tree initially empty, database projection 10663. Reconstruction began 19:41:13.379; manifest published 19:41:22.710 with diaries=10, pages=683, fragments=2331, marquees=2270, images=85. Temporary subscriber cleanup completed 19:41:22.736 (25 ms), publisher 19:41:22.845 (108 ms), both below 250 ms target. Permanent RPC subscribed 19:41:23.498, connection complete 19:41:23.500. getVersion request at 19:48:11.489 returned status 200 and build 95 at 19:48:11.540. No pendingFlows exception or other exception observed in filtered excerpt. Initial empty tree not investigated further; no independent full production payload comparison claimed.

All four user-confirmed production browser checks passed: Editor sign-in, Editor image/transcription, Reader calendar navigation, Reader image/transcription. Reduced local acceptance and Step 3 diagnostic evidence remain the basis for closure. Full suites and additional restart/fault tests were not undertaken; see Step 4 report. No claim of exhaustive race freedom or leak proof.

## Evidence preservation and agreed transfer

268 private raw evidence files copied and SHA-256 verified locally; originals retained, evidence Git-excluded. User agreed to transfer independent backup verification, redundant build artifact removal and private repository migration to 0074. On mars, manual backup command output only showed log/backup/stdout update. Manual Btrfs snapshot 20261205-195630Z created at /media/usb/@snapshots/@data/20261205-195630Z, COMPLETE; 91 complete sets, zero incomplete, qgroups OK. Verified production manifest 20261205-003108Z is distinct from Windows evidence coverage. Actual 268-file snapshot coverage and off-site replication not verified. Preserve all originals until independent checksum verification and explicit cleanup approval. Follow-ons 0072 (Paho defects), 0073 (production health readiness), 0074 (private change-control migration and housekeeping) remain open.

Formal closure approval pending. Close Explorer windows displaying the feature and execute move from outside the feature directory; preserve ignored evidence and verify exclusion at destination before staging. No further deployment required.
