# 0060-FEAT — Implementation steps

**Status:** All three implementation steps COMPLETE (2026-12-05); awaiting formal closure approval.

## Step 1 — Current baseline and sign-out contract — COMPLETE
- Verify 0056 closure and check Windows parent checkout/`.gitmodules`/submodule commits/status; compare with current uploaded sources and any mango checkout before running repository tools.
- Identify the actual Editor shell/header/menu, route guard, sign-in and token service implementation; inspect lifecycle for active editing, lock RPCs, token refresh, pending requests, duplicated tabs and session IDs.
- Agree placement/label, unsaved-edit prompt behaviour, lock release strategy, failed unlock handling and whether server-side token revocation exists.
- Record baseline, risk, rollback and acceptance cases in `reports/`.
- Record the explicitly requested Reader duplicate-Calendar-link correction and confirm both existing links resolve to the same root URL.

**Gate:** Current revisions and lifecycle analysed; precise UI and session/locking contract agreed.

## Step 2 — Complete implementation — COMPLETE
- Add accessible Sign out control and centralised session teardown, including refresh cancellation/late reply protection, credentials/identity clearing, route transition and edit/lock cleanup.
- Add focused tests for signed-in/out state, refresh races, route protection, unsaved editing, locks and independent tab behaviour.
- Keep changes in one coherent functional increment, using existing services rather than parallel auth implementations.
- In the **separate `diaries-reader` submodule**, remove only the redundant second primary-navigation **Calendar** anchor; add a focused regression test.

**Gate:** Source reviewed and unit/build tests pass, including race and editing edge cases.

## Step 3 — Consolidated regression and acceptance — COMPLETE
- Use existing Windows `local-docker-build` and/or `local-published-smoke` wrappers to validate Compose and integrated functionality; do not bypass required environment files.
- Browser test from authenticated Editor with and without an active edit: sign out; confirm credentials removed, sign-in displayed, protected route blocked, subsequent sign-in succeeds and another independent tab/session behaves correctly.
- Reader browser test at home, year, and month views: exactly one top-right **Calendar** link, linking to the year index, and no change to **About**, **Edit diaries** or historic calendar navigation.
- Capture logs, source revisions, deployed image tags/digests, test results and rollback information in `evidence/` and `reports/`; deploy using mango Playbooks `scripts/diaries.sh` wrapper when appropriate.

**Gate:** User acceptance and evidence recorded. Formal closure requires explicit approval; run closure script from outside moved directory and close Explorer windows on it.
