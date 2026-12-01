# 0057-FEAT — Step 1 acceptance record

**Decision:** APPROVED by feature owner on 2026-11-30. **Step 1:** CLOSED (acceptance decision recorded).

## Evidence and results

- Windows, submodule, mango and production baseline: `evidence/step-01/baseline-20261130-123026.log` — PASS. Earlier `baseline-20261130-122852.log` retained as diagnostic evidence of the Cygwin/Windows Git path handling error.
- GitHub verification: four public, unarchived repositories with default `main` and administrator permission: `diaries-client` (`2bc3c38c`), `diaries-web` (`78af4ee7`), `diaries-client-pipeline` (`60f6aa21`), `diaries-web-pipeline` (`6eaf3144`). See `reports/step-01-github-verification.md`.
- Jenkins live inspection: `evidence/step-01/jenkins-20261130-123755.log` — PASS. One ready replica; `diaries-client-pipeline` SCM correct, 1 branch directory, 172 build record directories; `diaries-web-pipeline` SCM correct, 1 branch directory, 766 build record directories. Earlier `jenkins-20261130-123536.log` retained as incomplete-check diagnostic.
- Production baseline: editor `rsmaxwell/diaries-editor:0.0.9-build-86`, reader `rsmaxwell/diaries-reader:0.0.9-build-19`, responder `rsmaxwell/diaries-responder:0.0.9-build-88`; all Diaries containers healthy at capture.
- Windows parent `45eda42a`, Editor `2bc3c38c`, Reader `78af4ee7`, Responder `1c9ad84d`; mango Playbooks `1e8b4a8e`. Existing modified controller/inventory files must be preserved.

## Accepted design boundary

Rename the Editor and Reader source and pipeline repositories, update parent submodules, build identities and Jenkins references as one coherent implementation. Preserve the `/diaries-editor/` and `/diaries/` public URLs and existing production image names. Preserve Jenkins history and existing local modifications. Do not rename `diaries-responder`, persisted entities or retained MQTT topics.

## Step 2 handoff

Step 2 remains OPEN; no repository rename or production change has yet been performed. Revalidate live revision state before applying changes. Follow existing Windows and mango wrappers for builds and deployment. Complete integrated tests and production acceptance before formal closure of 0057.
