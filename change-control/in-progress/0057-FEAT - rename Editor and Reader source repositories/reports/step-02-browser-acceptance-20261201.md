# 0057-FEAT — Step 2 browser acceptance and integration gate

**Acceptance reported:** 2026-12-01 (Europe/London)  
**Decision:** Step 2 technical acceptance PASS; preparation for Step 3 authorised by the user.  
**Feature:** Rename Editor and Reader source repositories; no change to public URL contract.

## Successful Jenkins builds

- Editor `diaries-editor-pipeline/main` build **#89** — **SUCCESS**, Jenkins CLI status **0**.
- Reader `diaries-reader-pipeline/main` build **#22** — **SUCCESS**, Jenkins CLI status **0**.
- Editor build-script shebang corrected to LF, `.gitattributes` enforces LF, executable Git mode `100755` verified.
- Reader Docker smoke context fixed in pipeline commit `dc8e022`.
- Renamed job history and numbering preserved, Job DSL seeding passed; obsolete jobs and temporary SEED absent; built-in executors zero after seeding.

## Local published-smoke deployment

Windows wrapper `scripts/windows/local-published-smoke/pull.bat` exited **0** and `start.bat` exited **0** on 2026-11-30. The subsequent `status.bat` showed all five containers healthy:

| Service | Image |
| --- | --- |
| Editor | `rsmaxwell/diaries-editor:0.0.9-build-89` |
| Reader | `rsmaxwell/diaries-reader:0.0.9-build-22` |
| Responder | `rsmaxwell/diaries-responder:0.0.9-build-88` |
| Database | `postgres:18-alpine` |
| MQTT | `eclipse-mosquitto:2` |

Existing dataset pairing preserved: `./data/database/common` and `files-development-common`; diary source mounted read-only. No database restore or destructive snapshot operation performed.

## Browser acceptance (user confirmed 2026-12-01)

The user explicitly confirmed **all four** local-published-smoke checks PASS:

1. Editor sign-in and navigation.
2. Editor images and marquees.
3. Reader calendar and deep links.
4. Reader images and marquees.

URLs exercised/identified for this test:

- Editor: `http://127.0.0.1:8080/diaries-editor/diaries`
- Reader: `http://localhost:8082/diaries`

No change to the established external Editor/Reader URL contract is authorised by this acceptance.

## Source revisions evidenced

- Diaries parent feature reconciliation: `f80dc36` (the log showed the parent synchronized with `origin/main`).
- Editor source: `1a8a57e`.
- Reader source pinned in parent: `0f806bd` (remote-only `15020e3` affects README only; intentionally not advanced).
- Responder source: `1c9ad84`.
- Editor pipeline: `b0471b0`.
- Reader pipeline: `dc8e022`.

## Evidence provenance and outstanding formalities

Findings above are transcribed from successful Jenkins, Git and Windows published-smoke terminal outputs supplied in the 0057 conversation, plus explicit user browser acceptance. Raw command outputs supplied in chat are not asserted to have been copied into this feature's local evidence directory. Previously created evidence includes `evidence/step-02/git-reconciliation.txt` and the Step 2 preflight log.

**Step 2 technical gate:** **PASS**. Formal CLOSED status and source-control commit require reconciliation with the current working-copy implementation plan, existing uncommitted work and evidence. **Step 3 remains OPEN** until production deployment, observed image digest/tag, runtime/browser verification and rollback/acceptance evidence are completed. Do not describe local smoke acceptance as production acceptance.
