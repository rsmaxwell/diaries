# 0056-FEAT — Step 2 updated source review (2026-11-30)

Status: **IN PROGRESS**. Source edits only. No Jenkins build, Docker publication, local smoke test or production deployment has been verified.

## Source provenance and conclusions

Reviewed `diaries-sources-20261130-094455.zip` (`SOURCE-REVISIONS.txt`, generated 09:45:28 UTC).

- `diaries` parent `338fdbe0`, worktree modified by the prepared Step 2 local Compose/scripts edits; Editor `2bc3c38c`, Reader `99b56bdc`, Responder `1c9ad84d` submodules.
- `diaries-client-pipeline` `a0247cfd` has the prepared `IMAGE_NAME = 'diaries-editor'` change as a working-tree edit.
- `diaries-web-pipeline` `6bd348a4` is now included, is clean in this snapshot, and still publishes `IMAGE_NAME = 'diaries-web'`. Apply the separate `0056-step-02-reader-pipeline.zip` to that repository to use `IMAGE_NAME = 'diaries-reader'`; update README publication references, but preserve source project/JAR/runtime filenames and MQTT IDs.
- Playbooks source bundle is from 08:30, older than current clean Playbooks `main` commit `686e3c8d`; prepared `0056-step-02-playbooks.zip` is **not yet verified against that commit**. Inspect using Beyond Compare before application. Do not overwrite recent changes silently.

## Checks before publishing or deploying

1. In Windows Cygwin, verify Git status/diff for Diaries parent and both pipeline checkouts, preserving unrelated edits and submodule pins.
2. On mango, verify current `~/ansible-controller/playbooks` HEAD and inspect the six-file Playbooks ZIP comparison. Confirm current inventory/host_var overrides for Editor/Reader image names and tags.
3. Commit/push intended code/pipeline changes before triggering the existing Jenkins jobs. The pipeline jobs may keep their old names. Record new image tags/digests from *successful* builds.
4. Replace old tag values associated with newly named image repositories only with confirmed published tags; do not assume `0.0.9-build-85`/`0.0.9-build-17` exist at the new repositories. Confirm active Nginx upstreams and deployment configuration, then test and deploy in one coordinated operation.
5. Capture console, build, smoke, deployment and rollback evidence in this feature folder. Leave MQTT `diaries-web` and source-directory naming for 0057/0058.

No step is marked CLOSED merely because files were prepared or copied.
