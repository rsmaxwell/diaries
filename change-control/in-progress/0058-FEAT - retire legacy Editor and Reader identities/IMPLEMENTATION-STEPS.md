# 0058-FEAT — Implementation steps

**Status:** In progress — Live baseline PASS; local build and seven functional browser checks PASS; final naming cleanup and targeted cache/URL checks pending. No steps CLOSED.

## Step 1 — Baseline and design agreement — OPEN (live baseline PASS; formal acceptance pending)

- Confirm current working tree/submodule revisions, current production configuration and existing local changes before editing.
- Inventory active references within this feature scope; distinguish runtime contract, legacy routes to remove and historical evidence.
- Confirm contract and deployment/rollback choices, including dependencies on earlier features.

**Evidence so far:** `reports/step-01-source-audit.md` and `tools/collect-0058-baseline.sh` (the source export audit is not live verification).

**Gate:** Scoped design and reproducible live baseline recorded.

## Step 2 — Coherent implementation — OPEN

1. Reconfirm 0055–0057 acceptance and discover residual legacy references, distinguishing historical evidence from active dependencies.
2. Complete one coherent credentials/client-identity/ACL and active-reference cleanup (if required), ensuring broker access, publishing and subscription behavior stay correct.
3. Consolidated end-to-end tests of Editor/Reader logins, calendar, images, MQTT snapshots, production Compose/Jenkins workflow, plus backup/rollback validation.
4. Remove legacy compatibility routes and aliases, including `/diaries-web/`; verify they no longer redirect to the applications (user decision, 2026-12-02).

**Gate:** Complete functional increment ready, source and deployment changes reconciled.

## Step 3 — Consolidated verification, deployment and acceptance — OPEN

- Run relevant unit/build and integrated local-published-smoke checks; exercise Editor authentication, Reader calendar deep links, images, and HTTP/MQTT health appropriate to this feature.
- Record before/after Git revisions, image tags/digests and relevant logs inside `evidence/step-03/`.
- Deploy through the established Playbooks workflow only with the required production authority; verify production Editor and Reader along with unaffected Responder/MQTT.
- Record operational rollback and production/browser acceptance before marking Step 3 CLOSED.

**Gate:** Evidence-backed explicit acceptance. Formal feature closure and move to `change-control/complete/` only after approval. Run closure scripts from the repository root/outside the directory being moved; close Windows Explorer windows holding the feature directory.
