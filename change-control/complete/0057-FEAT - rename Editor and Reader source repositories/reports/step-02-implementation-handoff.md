# 0057 Step 2 implementation — controlled handoff

Prepared from uploaded 2026-11-30 Diaries and Playbooks source archives and the successful 12:50 Step 2 preflight. **Do not rename GitHub repositories yet.**

The ZIPs are proposed source edits, not proof of tested builds. Apply using Beyond Compare, review and commit the Editor and Reader submodule changes **before** moving submodule directories. Preserve current working-tree state.

## Sequence

1. On Windows, apply `0057-step-02-diaries-source.zip` to the Diaries repository root. This package edits the existing `diaries-client/` and `diaries-web/` paths. Review changes (especially local unpublished files) and run source/unit tests using the established Windows wrappers, then commit each submodule separately. Do not push to renamed GitHub URLs yet.
2. On mango, apply `0057-step-02-playbooks-source.zip` to `/home/richard/ansible-controller/playbooks`, reviewing existing changes. Do not run builder deployment yet.
3. Before the handoff, ensure both pipeline repositories are cloned locally and their HEADs match the GitHub baseline. At the coordinated handoff, rename four GitHub repositories in the web GUI: `diaries-client` → `diaries-editor`; `diaries-web` → `diaries-reader`; `diaries-client-pipeline` → `diaries-editor-pipeline`; `diaries-web-pipeline` → `diaries-reader-pipeline`. Confirm new URLs and Git histories.
4. In each pipeline checkout run the feature tool `step-02-update-pipeline-sources.sh` using its absolute path, then review, commit and push pipeline updates to renamed URLs. On Windows, from Diaries root run the standalone `tools/step-02-migrate-submodules.sh` script. It requires clean committed submodules, performs `git mv` on both paths and updates `.gitmodules` URLs. Inspect and commit parent gitlinks and references, then push branch revisions to the new upstream URLs. The script uses an isolated Bash process and leaves the interactive terminal untouched on failure.
5. On mango, move the Playbooks Jenkins Job DSL directories from old to new names and the builder template directory (`git mv`); do not simply copy because orphaned jobs might be recreated. Update or safely rename the existing Jenkins jobs preserving the verified 172/766 build history before seed jobs are reapplied. Verify effective Jenkins source URLs after deployment. No automatic destructive Jenkins job deletion is authorised.
6. Run consolidated Gradle/npm and Compose wrapper tests, Jenkins build/publish and production checks per Step 2/3 gates. Do not change MQTT credential or deployed config identities, Docker image names or canonical URLs. Save outputs under this feature's `evidence/step-02/`.

## Deliberately unchanged runtime references

- `DIARIES_WEB_*` and `DIARIES_CLIENT_*` compatibility environment variables; `diaries-web.json` config, MQTT user `diaries-web` and application setting values remain for 0058.
- Reader Java namespace `com.rsmaxwell.diaries.web` (source package rename is deferred pending targeted review; changing it is not necessary for the Gradle project rename).
- `/diaries-editor/` and `/diaries/`; DockerHub image identities `rsmaxwell/diaries-editor` and `rsmaxwell/diaries-reader`.
- Existing Jenkins job histories require controlled rename; the Playbooks ZIP alone does not migrate history.

## Rollback

Before first production deployment, restore Git references to baseline, reverse the `git mv` paths and reset the reviewed source commits; on GitHub, rename repositories back through Settings only if necessary. Preserve historical build directories and verify Jenkins before any job deletion. Do not destructively reset preexisting unrelated changes.

**Important:** This is not a completed implementation or test result. Obtain on-host evidence before advancing acceptance.
