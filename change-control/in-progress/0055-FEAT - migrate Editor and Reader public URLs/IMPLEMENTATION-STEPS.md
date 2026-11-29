# 0055-FEAT — Implementation steps

**Status:** In progress — implementation and production acceptance complete; formal closure approval pending. Steps 1–3 acceptance evidence recorded below.

## Step 1 — Baseline and design agreement — CLOSED (accepted evidence)

- Confirm current working tree/submodule revisions, current production configuration and existing local changes before editing.
- Inventory active references within this feature scope; distinguish runtime contract, compatibility routes and historical evidence.
- Confirm contract and deployment/rollback choices, including dependencies on earlier features.

**Gate:** Scoped design and reproducible baseline recorded.

## Step 2 — Coherent implementation — CLOSED (integrated implementation accepted)

1. Record current Windows and mango Git state, current production Nginx/Compose effective routing and known bookmarks.
2. Implement both URL changes together as one coherent release (Editor first in configuration, Reader thereafter); add narrowly scoped compatibility/redirect handling and automated URL tests.
3. Run consolidated local application and local-published-smoke tests of Editor and Reader; check live MQTT/responder health without data migration.
4. Deploy via the normal Playbooks workflow, validate both public URLs and deep links and record rollback to previous Nginx/Compose/app configs.

**Gate:** Complete functional increment ready, source and deployment changes reconciled.

## Step 3 — Consolidated verification, deployment and acceptance — CLOSED (production acceptance confirmed)

- Run relevant unit/build and integrated local-published-smoke checks; exercise Editor authentication, Reader calendar deep links, images, and HTTP/MQTT health appropriate to this feature.
- Record before/after Git revisions, image tags/digests and relevant logs inside `evidence/step-03/`.
- Deploy through the established Playbooks workflow only with the required production authority; verify production Editor and Reader along with unaffected Responder/MQTT.
- Record operational rollback and production/browser acceptance before marking Step 3 CLOSED.

**Gate:** Evidence-backed explicit acceptance. Formal feature closure and move to `change-control/complete/` only after approval. Run closure scripts from the repository root/outside the directory being moved; close Windows Explorer windows holding the feature directory.

## Closure readiness — awaiting explicit approval

- Production acceptance: four browser checks explicitly confirmed by the user on 2026-11-29. Infrastructure and redirect checks passed.
- Evidence and outstanding distinctions: `reports/2026-11-29-production-acceptance-and-closure-readiness.md`.
- **Do not move to `complete` yet.** Formal closure requires user approval, a repository-root closure operation (never run a script inside the directory being moved), closure of any Explorer windows holding the feature directory, and post-move Git verification.
- 0056, 0057 and 0058 remain untouched and in progress independently.
