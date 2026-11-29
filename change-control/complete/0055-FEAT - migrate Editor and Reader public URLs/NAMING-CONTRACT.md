# Diaries Editor / Reader renaming programme — naming contract

**Opened:** 2026-11-29. **Status:** 0055 URL component deployed and production accepted 2026-11-29; remaining identity renames belong to 0056–0058. The table describes the overall programme target, not work completed by 0055.

| Identity | Existing | Target |
|---|---|---|
| Editing UI | diaries-client | diaries-editor |
| Public reading UI | diaries-web | diaries-reader |
| Editor URL (production) | /diaries/ | /diaries-editor/ |
| Reader URL (production) | /diaries-web/ | /diaries/ |
| Editor Docker image | rsmaxwell/diaries-client | rsmaxwell/diaries-editor |
| Reader Docker image | rsmaxwell/diaries-web | rsmaxwell/diaries-reader |
| Editor GitHub repository | rsmaxwell/diaries-client | rsmaxwell/diaries-editor |
| Reader GitHub repository | rsmaxwell/diaries-web | rsmaxwell/diaries-reader |
| Editor Jenkins pipeline repository/job | diaries-client-pipeline | diaries-editor-pipeline |
| Reader Jenkins pipeline repository/job | diaries-web-pipeline | diaries-reader-pipeline |

The parent `diaries-application` and `diaries-responder` remain unchanged. The MQTT data topics under `diaries/#`, the PostgreSQL data and historical diary/image IDs retain their meaning; rename only client identities, credentials or ACL entries where necessary in Feature D. Do not rewrite historical feature records solely to match new names.

**Canonical end state:** The public Reader owns `/diaries/`; the authenticated Editor owns `/diaries-editor/`. This creates a real collision with historical Editor bookmarks on `/diaries/`. Preserve compatibility for unambiguous old Reader `/diaries-web/` URLs and old Editor deep links wherever safely distinguishable, but do not hijack canonical Reader URLs. Record explicit behavior for ambiguous Editor paths and avoid unconditional `/diaries/` -> `/diaries-editor/` redirects.

**Sequencing:** 0055 URL migration -> 0056 Docker/deployment -> 0057 repositories/source -> 0058 cleanup. Each feature must be independently releasable, tested and have rollback evidence. Ansible Controller/Playbooks and inventory must be checked for actual checkout/revision/local modifications before changes. The source bundles uploaded 2026-11-29 predate the later 0053 deployment and are *references*, not automatically the live source of truth.

**Known baseline (from accepted 0053 release evidence):** production Reader image `rsmaxwell/diaries-web:0.0.9-build-13` healthy; Editor `0.0.9-build-83`; Responder `0.0.9-build-88`; Reader source `3e40b85a225eb690c4687422fd33e6a934bb84e2`. Reconfirm before implementation.
