# 0056-FEAT — Implementation steps

**Status:** Steps 1–3 CLOSED on accepted evidence (2026-11-30); formal feature closure awaiting explicit approval.

## Step 1 — Baseline and design agreement — CLOSED

- Confirm current working tree/submodule revisions, current production configuration and existing local changes before editing.
- Inventory active references within this feature scope; distinguish runtime contract, compatibility routes and historical evidence.
- Confirm contract and deployment/rollback choices, including dependencies on earlier features.

**Gate:** Scoped design and reproducible baseline recorded.

## Step 2 — Coherent implementation — CLOSED

1. Verify working trees, local modifications, Jenkins jobs and current image build provenance/digests; map Docker volumes/networks/upstreams before renaming services.
2. Update both image publication targets, Docker/Compose, Nginx upstreams and local/prod operational scripts in a single coherent integrated increment.
3. Build and publish new images; run one consolidated local-published-smoke integration run, including retained state, Editor/Reader URLs and health.
4. Deploy image/service rename and verify all live services; capture prior image digests/config and rollback commands. Retire old images/services only after acceptance.

**Gate:** Complete functional increment ready, source and deployment changes reconciled.

## Step 3 — Consolidated verification, deployment and acceptance — CLOSED

- Run relevant unit/build and integrated local-published-smoke checks; exercise Editor authentication, Reader calendar deep links, images, and HTTP/MQTT health appropriate to this feature.
- Record before/after Git revisions, image tags/digests and relevant logs inside `evidence/step-03/`.
- Deploy through the established Playbooks workflow only with the required production authority; verify production Editor and Reader along with unaffected Responder/MQTT.
- Record operational rollback and production/browser acceptance before marking Step 3 CLOSED.

**Gate:** Evidence-backed explicit acceptance. Formal feature closure and move to `change-control/complete/` only after approval. Run closure scripts from the repository root/outside the directory being moved; close Windows Explorer windows holding the feature directory.

## 2026-11-30 acceptance evidence and closure disposition

- Step 1: baseline recorded under `evidence/step-01/20261130T083621Z/`; design and rollback contract accepted.
- Step 2: Jenkins Editor build 86 and Reader builds 18 and 19 published; five local published-smoke browser checks accepted; production deployment identities validated.
- Step 3: all four original production browser checks and all three final Reader browser identity checks explicitly passed; final Ansible play recap `ok=51 changed=2 failed=0 unreachable=0`, final production status all five services healthy. See `reports/STEP-03-FINAL-ACCEPTANCE-AND-CLOSURE-READINESS-20261130.md` and `evidence/step-03/`.

**Formal closure:** NOT YET APPROVED. Do not move this directory to `change-control/complete/` until explicit user approval. When approved, run any closure script from the repository root (outside the directory being moved), and close Windows Explorer windows displaying the feature directory.
