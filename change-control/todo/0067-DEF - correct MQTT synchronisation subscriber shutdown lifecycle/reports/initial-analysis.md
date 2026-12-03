# Initial analysis — 2026-12-03

## Current occurrence
Combined 0064/0066 local Docker acceptance, Step 6G.2, development dataset `./data/database/common` / `files-development-common`. Parent baseline `017b7b14a19475d6f3c9c93318c0038043936caa`, Responder baseline `de71077144539e2002d8f23f525edef4fab611bb` with uncommitted 0064/0066 changes. No production changes.

UTC chronology:

| Time | Event |
|---|---|
| 19:35:58.335 | First sampled Reader HTTP 503 |
| 19:36:04.996 | Synchronise: ok; retained and database maps each 10,669 topics |
| 19:36:05.006 | Retained manifest publication logged |
| 19:36:05.018 | Reader publishes recovered projection generation 2 |
| 19:36:05.020 | Temporary synchronisation subscriber exception |
| 19:36:05.049 | First subsequent HTTP 200 sample |
| 19:36:05.110 | Permanent Responder connection initiated |
| 19:36:05.735 | RPC listener subscribed |
| 19:36:11.190 | RPC health returns 200 / UP |

Exception extract:

```text
org.eclipse.paho.mqttv5.client.internal.CommsSender handleRunException
SEVERE: syncronise-sub-b6f400ad-06c3-49fe-be61-d6fa342f6344: exception
java.lang.NullPointerException: Cannot invoke "java.util.Vector.isEmpty()" because "this.pendingFlows" is null
    at org.eclipse.paho.mqttv5.client.internal.ClientState.get(ClientState.java:844)
    at org.eclipse.paho.mqttv5.client.internal.CommsSender.run(CommsSender.java:130)
    at java.base/java.lang.Thread.run(Unknown Source)
```

Reader recovered all 5,382 canonical objects (10 diaries, 683 pages, 2,333 fragments, 2,271 marquees, 85 images); invalid messages and relationship counters zero. Other containers not restarted; all five healthy. Temporary test data subsequently removed through Editor; 5,378 baseline objects restored across database, manifest and Reader. These checks do not establish absence of all resource leaks or other operational consequences.

## Historical evidence
The Step 6G.4 search found three prior occurrences, each with CommsSender and the same pendingFlows exception text. Full historical stack/operational context should be reviewed during Step 1.

| Date | Repository-relative historical evidence | Lines |
|---|---|---|
| 2026-09-27 23:26:41 (log time) | `change-control/complete/0025-FEAT - add responder ImageFragment persistence and RPC/evidence/Step 15/deployment/revalidation-20260928/disabled-responder.log` | 52871–52873 |
| 2026-11-20 14:05:53 (log time) | `change-control/complete/0051-FEAT - extend IMAGE fragments with links and optional marquees/evidence/Step 3/private/integrated-20261120T140504Z-fe13662e/evidence/responder.log` | 110–112 |
| 2026-11-20 15:01:44 (log time) | `change-control/complete/0051-FEAT - extend IMAGE fragments with links and optional marquees/evidence/Step 3/private/integrated-20261120T150113Z-d8ec629c/evidence/responder.log` | 102–104 |

Current full restart evidence at time of recording: `change-control/in-progress/0066-DEF - correct Fragment page resolution during sequence normalisation publication/evidence/step-6/private/20261203-193552/responder-restart.log`, lines 27–32. Directory will move to complete on closure; private evidence may only be available in the original working copy. Related terminal transcripts: note(20261203-193635).txt, note(20261203-193901).txt, note(20261203-194125).txt and cleanup note(20261203-194718).txt. No raw private logs copied into this package.

## Working hypothesis and disposition
The unchanged temporary subscriber shutdown uses forced disconnect then close; a Paho sender may still be running when pendingFlows is cleared. This is a hypothesis, not a proven causal mechanism. The historical signature predates 0064/0066; no observed operational failure in current restart. Defer 0067 until those defects close; reassess if new evidence indicates startup or data integrity impact. Preserve original bounded-cleanup rationale from commit 50ae8b4. Paho version 1.2.5 confirmed by terminal dependency declaration; no upgrade selected.
