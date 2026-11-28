# 0054-FEAT — Formal feature closure decision

**Decision date:** 2026-11-28  
**Decision:** **APPROVED — formally close 0054-FEAT and unblock 0053-FEAT.**  
**Approved by:** Feature owner in the Diaries project conversation, following the separate Step 3 closure approval.  
**Disposition:** Move the entire 0054 directory to `change-control/complete/`; preserve all implementation, test, report and evidence files. 0053 remains `in-progress` with its own implementation gates OPEN.

## Accepted outcome

- **Step 1 CLOSED:** baseline and ownership/retained-topic contract.
- **Step 2 CLOSED:** integrated development implementation; 289/289 Angular tests and accepted browser checks.
- **Step 3 CLOSED:** production schema migration (nine year-owned PREAMBLE records, 2,322 unchanged DATED records), coordinated Client `0.0.9-build-83`, Responder `0.0.9-build-88`, Reader `0.0.9-build-12`; verified healthy deployment and ownership constraints; five production browser checks; six local special-case browser checks; repeatable migration on isolated local database; retained MQTT canonical publication, legacy-topic removal and second-restart convergence.
- **Rollback protection:** complete schema-2 backup `20261128-161628Z` verified in Btrfs snapshot `20261128-162013Z` on `mars`, held against pruning. The hold remains in effect following closure until a separately approved release decision.

## Explicitly accepted exception

A reverse rollback exercise using the old Responder against a restored pre-migration database was **NOT TESTED**. The owner accepted deferral as non-blocking. Do not claim an exercised restore or reverse MQTT reconciliation. A historical Paho shutdown exception was not established as fixed merely because the accepted runs had no reported errors.

## Retained records and housekeeping

Keep all 0054 source-migration tools, acceptance reports, evidence captures and local test scripts in this completed feature directory. The disposable local database `diaries_0054_verify_15184` can be removed separately after verifying preservation of its transcript; do not touch the primary `diaries` database or production. A repository-root `0054-closure-source-review.zip` was observed untracked in a previous inventory and should not be committed accidentally.

## 0053 handoff

0054's accepted contract is calendar-year ownership of annual `PREAMBLE`/`EPILOGUE` fragments, with no Diary/Page owner and with canonical retained topics `diaries/years/{year}/{placement-lowercase}/{fragmentId}`. DATED fragments retain physical Page/Diary provenance. The independent **0053-FEAT — date-oriented public Reader navigation** can now begin Step 1 baseline, route/ordering contract, and then implementation. Do not mark any 0053 Step complete on account of 0054 closure, and do not deploy 0053 without separate authorisation.

## Execution status

This document is the owner-approved decision. A separate local application of the closure package is needed to perform the actual repository move and update the 0053 status. The closure script reports its result; **do not claim that the move has been performed until that output is checked**. The package does not run remote commands, release the recovery hold or commit to Git.
