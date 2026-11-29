# 0055-FEAT — Implementation steps

**Status:** In progress — PLANNED only. No steps CLOSED.

## Step 1 — Baseline and design agreement — OPEN

- Confirm current working tree/submodule revisions, current production configuration and existing local changes before editing.
- Inventory active references within this feature scope; distinguish runtime contract, compatibility routes and historical evidence.
- Confirm contract and deployment/rollback choices, including dependencies on earlier features.

**Gate:** Scoped design and reproducible baseline recorded.

## Step 2 — Coherent implementation — OPEN

1. Record current Windows and mango Git state, current production Nginx/Compose effective routing and known bookmarks.
2. Implement both URL changes together as one coherent release (Editor first in configuration, Reader thereafter); add narrowly scoped compatibility/redirect handling and automated URL tests.
3. Run consolidated local application and local-published-smoke tests of Editor and Reader; check live MQTT/responder health without data migration.
4. Deploy via the normal Playbooks workflow, validate both public URLs and deep links and record rollback to previous Nginx/Compose/app configs.

**Gate:** Complete functional increment ready, source and deployment changes reconciled.

## Step 3 — Consolidated verification, deployment and acceptance — OPEN

- Run relevant unit/build and integrated local-published-smoke checks; exercise Editor authentication, Reader calendar deep links, images, and HTTP/MQTT health appropriate to this feature.
- Record before/after Git revisions, image tags/digests and relevant logs inside `evidence/step-03/`.
- Deploy through the established Playbooks workflow only with the required production authority; verify production Editor and Reader along with unaffected Responder/MQTT.
- Record operational rollback and production/browser acceptance before marking Step 3 CLOSED.

**Gate:** Evidence-backed explicit acceptance. Formal feature closure and move to `change-control/complete/` only after approval. Run closure scripts from the repository root/outside the directory being moved; close Windows Explorer windows holding the feature directory.
