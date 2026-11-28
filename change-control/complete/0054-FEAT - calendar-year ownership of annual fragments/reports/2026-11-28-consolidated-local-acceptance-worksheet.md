# 0054-FEAT — Consolidated local acceptance worksheet (2026-11-28)

## Scope and accepted evidence

Production migration, three released images, DB ownership, five browser checks, nine observed year-topic publications, and the held verified mars recovery point are **already accepted**. Do not rerun these or alter production. The isolated migration-repeatability run also **PASS** on `diaries-published-smoke-db` clone `diaries_0054_verify_15184`: two commits, identical `md5` of fragment rows, nine year-owned PREAMBLE rows, 2,322 DATED rows. The disposable clone remains for explicit later cleanup.

This worksheet addresses only previously unproven **local** functional cases. Do not assert a PASS until the operator observes it. Tests below may make reversible writes to the local published-smoke database. Before executing, confirm any shared mutable files directory and avoid deleting real images or changing existing historical entries. Prefer creating and removing test-only annual TEXT items. The new read-only audit runner may be executed before and after; it does not prove the browser or broker behaviours by itself.

## Environment

Windows 11 Cygwin, Diaries parent checkout; Docker context `desktop-linux`; five running healthy `diaries-published-smoke-*` containers. Production is `pluto` and must not be targeted. Inspect the local published-smoke Editor/Reader URLs from current local settings; do not use production URLs. Never start `development-infrastructure` concurrently with published-smoke because they share dataset settings and port bindings.

## One coherent local browser acceptance session

Record each observation and any test-only fragment IDs/years in a transcript under `evidence/step-3/`. For any case where the UI does not expose the required operation, record **NOT TESTED**, not PASS. Do not invent a successful result.

| Case | Action on local published-smoke | Pass evidence |
| --- | --- | --- |
| Empty physical Diary | Select a genuinely empty Diary; open annual editor and explicitly enter a year | Annual PREAMBLE can be created without a Page; refresh preserves it |
| Annual-only year | Use a year not represented by any DATED row; create annual TEXT PREAMBLE or EPILOGUE if supported | Same object is visible and year-indexed on refresh; no fabricated Page or Diary owner |
| Shared-year entry points | Choose two different physical Diaries that overlap one calendar year; navigate to the same year from both | Both entry points show and edit the **same fragment IDs**, no duplicate annual objects |
| EPILOGUE | Create/edit/reorder/delete a disposable EPILOGUE using the UI | Correct placement and year topic; refresh / Reader behaviour; tombstone after delete |
| Annual IMAGE | If annual IMAGE authoring is available, reference an existing non-critical catalogue image | Correct year ownership, Reader presentation, preservation of referenced image when annual fragment deleted |
| Lock and cross-client | In two browser sessions, attempt concurrent editing of the same disposable annual item | Second session cannot overwrite lock; successful unlock/retry after first session closes |
| Legacy URL | Open an existing physical Reader link from before 0054 | Existing physical DATED route still opens correctly; 0053 routing not implemented |

**Order:** run the read-only audit first; exercise local browser cases; record exact IDs and screenshots; run the audit again. Clean up only disposable fragments through normal Editor UI and verify deleted IDs absent from both the DB and year/index retained tree. Do not delete existing production-derived annual fragment IDs 1,2,3,387,806,1177,1563,1564,1926.

## MQTT restart convergence — separate verification (not yet PASS)

The existing accepted 0054 production screenshot shows nine canonical year-topic payloads, not the *legacy-topic replay and second-restart tombstone* contract. A correct test must start with a known legacy retained topic on an isolated or explicitly disposable **local** broker, restart the matching local Responder, verify canonical topic and old-topic tombstone, restart again, verify no reappearance and unchanged fragment identity/DATE state. This is **not** established by simply restarting the current healthy Responder, whose old topics may already have been removed. Do not publish invented retained legacy payloads or delete live broker topics before establishing exact legacy topic shape/ACL and an isolated test environment. Preserve transcript, topic snapshot and explicit assertions for the test before treating it as PASS.

## Read-only audit command (Cygwin)

```bash
cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
bash 'change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments/tests/verify-local-annual-contract.sh'
```

The audit checks all five published-smoke container health states, lists all annual records, inspects constraints, confirms nine historic IDs remain year-owned, rejects malformed annual/dated ownership, and records the Responder ERROR/FATAL log tail. Output is written under `evidence/step-3/local-annual-contract-<UTC>.txt`.

## Closure rule

Keep Step 3 and feature 0054 **OPEN** until remaining genuinely required criteria are either accepted with test evidence or explicitly waived/descoped through change control. The protected pre-cutover mars snapshot must remain held until formal closure. 0053 remains sequenced after 0054.
