# 0060-FEAT — Implementation steps

**Status:** Queued — no steps CLOSED. Begin after 0056 formal closure, to avoid mixing auth changes with the active deployment rename.

## Step 1 — Current baseline and sign-out contract — OPEN
- Verify 0056 closure and check Windows parent checkout/`.gitmodules`/submodule commits/status; compare with current uploaded sources and any mango checkout before running repository tools.
- Identify the actual Editor shell/header/menu, route guard, sign-in and token service implementation; inspect lifecycle for active editing, lock RPCs, token refresh, pending requests, duplicated tabs and session IDs.
- Agree placement/label, unsaved-edit prompt behaviour, lock release strategy, failed unlock handling and whether server-side token revocation exists.
- Record baseline, risk, rollback and acceptance cases in `reports/`.

**Gate:** Current revisions and lifecycle analysed; precise UI and session/locking contract agreed.

## Step 2 — Complete implementation — OPEN
- Add accessible Sign out control and centralised session teardown, including refresh cancellation/late reply protection, credentials/identity clearing, route transition and edit/lock cleanup.
- Add focused tests for signed-in/out state, refresh races, route protection, unsaved editing, locks and independent tab behaviour.
- Keep changes in one coherent functional increment, using existing services rather than parallel auth implementations.

**Gate:** Source reviewed and unit/build tests pass, including race and editing edge cases.

## Step 3 — Consolidated regression and acceptance — OPEN
- Use existing Windows `local-docker-build` and/or `local-published-smoke` wrappers to validate Compose and integrated functionality; do not bypass required environment files.
- Browser test from authenticated Editor with and without an active edit: sign out; confirm credentials removed, sign-in displayed, protected route blocked, subsequent sign-in succeeds and another independent tab/session behaves correctly.
- Capture logs, source revisions, deployed image tags/digests, test results and rollback information in `evidence/` and `reports/`; deploy using mango Playbooks `scripts/diaries.sh` wrapper when appropriate.

**Gate:** User acceptance and evidence recorded. Formal closure requires explicit approval; run closure script from outside moved directory and close Explorer windows on it.
