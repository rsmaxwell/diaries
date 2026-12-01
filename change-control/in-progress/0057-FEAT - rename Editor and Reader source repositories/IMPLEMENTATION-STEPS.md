# 0057-FEAT — Implementation steps

**Status:** In progress — Steps 1 and 2 CLOSED (Step 1 approved 2026-11-30; Step 2 accepted 2026-12-01); Step 3 OPEN.

## Step 1 — Baseline and design agreement — CLOSED (approved 2026-11-30)

- Confirm current working tree/submodule revisions, current production configuration and existing local changes before editing.
- Inventory active references within this feature scope; distinguish runtime contract, compatibility routes and historical evidence.
- Confirm contract and deployment/rollback choices, including dependencies on earlier features.

**Gate:** Scoped design and reproducible baseline recorded.

## Step 2 — Coherent implementation — CLOSED (accepted 2026-12-01)

1. Capture exact Git/submodule state and all live Jenkins/job source references. Map repository dependencies including the separate pipeline SCM repositories.
2. Rename the two upstream repositories and pipeline repos, then update all submodule and CI references; verify GitHub redirects but do not rely on them long-term.
3. Rename local source projects/directories and build identifiers, coordinate Windows and mango sync, preserving source changes.
4. Run consolidated source build/test, Jenkins publishing and local-published-smoke run; validate production rollout without changing the accepted public URL contract.

**Gate:** Complete functional increment ready, source and deployment changes reconciled.

## Step 3 — Consolidated verification, deployment and acceptance — OPEN

- Run relevant unit/build and integrated local-published-smoke checks; exercise Editor authentication, Reader calendar deep links, images, and HTTP/MQTT health appropriate to this feature.
- Record before/after Git revisions, image tags/digests and relevant logs inside `evidence/step-03/`.
- Deploy through the established Playbooks workflow only with the required production authority; verify production Editor and Reader along with unaffected Responder/MQTT.
- Record operational rollback and production/browser acceptance before marking Step 3 CLOSED.

**Gate:** Evidence-backed explicit acceptance. Formal feature closure and move to `change-control/complete/` only after approval. Run closure scripts from the repository root/outside the directory being moved; close Windows Explorer windows holding the feature directory.
