# Implementation steps

## Step 1 — Establish baseline and reproduce — COMPLETE
Check Windows parent and relevant submodule branch, revision, status and pins. Preserve existing uncommitted 0064 work and 0065 record. Establish isolated baseline checkout and disposable fixtures. Reproduce both named failures; inspect actual committed database rows and retained messages, including whether RPC returned failure after commit. Record test commands, fixture schema provenance and redacted results. Add deterministic red regression for a normalised survivor with a marquee.

**Acceptance:** Baseline evidence distinguishes pre-existing defect from 0064 regression and fixture/test issues; scope and proposed correction reviewed.

## Step 2 — Implement narrow resolution correction — COMPLETE
Inspect Fragment DTO constructors, Page/Diary resolution, repository methods, Marquee constructors and normalisation publication paths. Resolve Page using authoritative persisted ownership; preserve valid page-less annual fragments and reject unresolved/invalid dated ownership appropriately. Improve misleading diagnostic. Avoid relaxing constraints or inventing ownership. Review after-commit failure behaviour with 0064; keep any additional recovery work explicitly scoped and approved. Preserve existing publication contracts.

**Acceptance:** Deterministic red test turns green; both original tests pass; invalid ownership remains rejected.

## Step 3 — Verify database and retained contracts — VALIDATED; documented qualifications remain
Exercise fragment creation, reorder, date moves and deletion with affected survivors on same and different pages, mixed TEXT/IMAGE, optional marquees, and annual chronology. Assert committed sequences and versions, correct page/diary ownership and unchanged unrelated rows, retained canonical/date payloads and stale date tombstones, marquee/image references, and restart/late-subscriber consistency. Check RPC responses and publication failure/recovery with 0064 manifest. Verify per-family membership counts and payload correctness independently.

**Acceptance:** Relevant focused tests and actual PostgreSQL/MQTT integration tests pass; no known inconsistent successful publication; residual failure windows documented.

## Step 4 — Consolidated regression and coordinated deployment — COMPLETE
Coordinate five outdated placement test fixture corrections under 0064. Run full Responder and applicable Reader regression, local Docker build using established wrappers and integrated Editor/Reader checks. Record exact revisions, image identities, results and any skipped browser test disposition. Review separate attributable commits and coordinated publication/deployment/rollback with 0064. Obtain production approval; perform safe acceptance without synthetic production writes.

**Acceptance:** Required combined checks pass, deployment and rollback accepted; evidence recorded and no unexplained failures.

## Step 5 — Formal closure — COMPLETE
Record final diagnosis, changed files, test evidence, Git references, deployment results and outstanding limitations. Obtain explicit closure approval. Move the whole defect directory to complete using a script launched outside the directory; close Explorer windows displaying it before the move.

**Acceptance:** Approved closure, clean and correctly pinned repositories, permanent evidence retained.

## Progress record — 2026-12-03

See [local acceptance report](reports/local-acceptance.md) for verified results and remaining checks. Production deployment was approved and completed on 2026-12-03. Local published-image and production browser acceptance passed. See the [production acceptance report](reports/production-acceptance.md) for final evidence, deployment recovery and residual qualifications. Formal closure approved by the owner on 2026-12-03.
