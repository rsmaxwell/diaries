# Step 2 — Detailed correction design and regression plan

Approved 2026-12-05 (D11–D20), following D01–D10 in `step-1-investigation.md`. Step 1 commit 4390f43; follow-on defects 0072/0073 committed at fd10053; 0074 recorded at 7963f29. Application baseline remains Responder 0a1b6d7ff1a43a7ea3d396bc72e421b576fa52ab. Approval authorises implementation and local validation, not production deployment.

## Approved decisions

| ID | Decision |
|---|---|
| D11 | Package-private TemporaryMqttClient implements AutoCloseable. |
| D12 | Java try-with-resources owns publisher and subscriber; reverse-order independent cleanup. |
| D13 | Each temporary client has a dedicated single-thread control executor in addition to its six-thread scheduled Paho executor. |
| D14 | Bound potentially blocking disconnection and disposal calls. |
| D15 | Exceptional-path waiting allowances: subscriber 7 s, publisher 12 s. |
| D16 | No competing lifecycle calls while prior task completion is uncertain. |
| D17 | Preserve manifest publication ordering and Reader readiness semantics. |
| D18 | Preserve primary and suppressed exceptions and caller interruption. |
| D19 | Four-level regression strategy and acceptance thresholds below. |
| D20 | Restrict production changes to Responder synchronisation and necessary fatal startup diagnostics. |

## Ownership and lifecycle design

Introduce TemporaryMqttClient and MqttLifecycleException in the sync package. Use try-with-resources in Synchronise.perform, with publisher first and subscriber second, so partial construction and subsequent failures clean up acquired resources. The factory must release resources allocated before construction succeeds. Keep MemoryPersistence, unique IDs, clean start, disabled automatic reconnect, existing connect acknowledgement deadlines, QoS 1, Receive Maximum 20 and replay/drain barriers. No shared MQTT RPC change or Paho upgrade. Keep permanent clients isolated.

Use the dedicated control executor for all potentially blocking cleanup operations, including state inspection when it could block. Graceful publisher disconnection may fall back to forced disconnection only after actual completion of the preceding control task and if client state permits. Subscriber retains forced policy. Cancellation or Future.isDone after cancellation does not prove execution has ceased. Do not issue competing calls after uncertain completion; use actual task completion or executor termination evidence. For the successful disposal path, first establish disconnection task completion, then terminate the Paho executor before submitting close on the control executor; subsequently establish control executor termination. For failed or partially connected clients, cancel and establish worker termination before disposal, and do not claim success when safe closure cannot be established. Never dispose while any earlier lifecycle task or Paho worker can still access the client. Report client ID, phase, elapsed time and termination evidence. Avoid logging credentials. Preserve original/suppressed failures; ensure Responder logs suppressed failures even on its special MQTT exception path. Repeated close must not initiate competing calls. On interruption, stop unsafe progression, request cancellation and attempt independent bounded cleanup of the other resource; preserve/restore interrupt status. Design the implementation so an already-set interrupt flag does not prevent even attempting the second cleanup. Test the exact policy. Failure propagates to existing fatal exit mechanism; preserve original exit-code convention (1 or 2). No permanent RPC startup after failed synchronisation/cleanup.

## Timing allowances

| Phase | Subscriber | Publisher |
|---|---:|---:|
| Graceful disconnect | — | 5000 ms |
| Forced disconnect | 2000 ms | 2000 ms |
| Paho termination | 2000 ms | 2000 ms |
| Cancellation escalation | 1000 ms | 1000 ms |
| Client close | 1000 ms | 1000 ms |
| Control executor termination | 1000 ms | 1000 ms |
| Conservative waiting allowance | 7000 ms | 12000 ms |

Use monotonic deadlines and remaining time, not repeated full-duration waits. Avoid additive hidden waits on failed/cancelled tasks; if a previous task cannot be shown complete, omit subsequent competing operations and contain failure. The 19 s combined allowance is not a proven wall-clock bound on the JVM or shutdown hooks; validate actual process exit. Normal cleanup target <250 ms per client. No arbitrary sleeps as a remedy.

## Readiness contract

Preserve old manifest invalidation, retained snapshot, database reconciliation, publication drain, key validation, acknowledged replacement manifest, temporary-client cleanup, then permanent RPC startup. No valid manifest for incomplete reconciliation. Acknowledged valid projection may remain eligible for Reader readiness when cleanup fails; RPC must not start. Existing Reader staging preserves previous active snapshot during rebuilding; READY may temporarily be lost on restart. Manifest acknowledgement timeout may be ambiguous at broker; preserve existing validation/acknowledgement behaviour. No Reader production changes anticipated. Production health-check discrepancy remains 0073; underlying Paho defects remain 0072. Both are independent of closure.

## Regression matrix (proposed test classes; implementation pending)

### Unit tests — TemporaryMqttClientTest

| ID | Scenario / required result |
|---|---|
| U01 | Construction establishes ownership. |
| U02 | Constructor failure releases allocated executors. |
| U03 | Never connected: safe disposal. |
| U04 | Forced disconnect: actual workers terminate before close. |
| U05 | Graceful disconnect: actual workers terminate before close. |
| U06 | Graceful failure: fallback only after task completion and permissible state. |
| U07 | Blocking disconnect: deadline, no competing call or unsafe close. |
| U08 | Delayed worker: wait for actual termination. |
| U09 | Initial wait exceeded: cancellation escalation. |
| U10 | Worker ignores cancellation: fatal lifecycle failure, no close. |
| U11 | Interrupted cleanup: preserve interruption. |
| U12 | Blocking close: bounded failure, no competing disposal. |
| U13 | Repeated close: no duplicate or competing operations. |

Use injectable short test budgets and deterministic latches; release deliberately held tasks in test teardown. Capture asynchronous failures, not just main-thread success.

### Orchestration — SynchroniseLifecycleTest

| ID | Scenario / required result |
|---|---|
| S01 | Publisher construction failure: no subscriber. |
| S02 | Subscriber construction failure: publisher cleanup attempted. |
| S03 | Snapshot failure: both cleanup attempts. |
| S04 | Subscriber cleanup failure: publisher cleanup still attempted (including interruption). |
| S05 | Both cleanups fail: preserve both exceptions. |
| S06 | Body and cleanup fail: primary preserved with suppressed failures. |
| S07 | Failure before manifest: no new valid manifest. |
| S08 | Failure after acknowledged manifest: preserve valid projection, fail startup. |
| S09 | Success: both clients disposed before permanent RPC allowed. |

### Real broker integration

I01 repeated production-sized replay (extend SynchroniseLargeRetainedTreeMqttIntegrationTest); I02 early connection failure (R04); I03 network cut during replay (R05); I04 delayed worker (R06); I05 no unexpected asynchronous pendingFlows exception; I06 no surviving temporary workers after successful cleanup; I07 correct retained payloads, membership and manifest. Reuse existing callback and manifest tests. Destructive fault/reconciliation tests require disposable infrastructure; existing development broker only for non-destructive diagnostics. Deliberate network error narrowly classified and logged; no generic suppression.

### Actual application and deployment

A01 normal RPC health UP; A02 actual Responder fatal connection failure exits nonzero; A03 post-manifest fatal cleanup prevents RPC startup; A04 actual JVM with stuck worker exits including shutdown hooks, without watchdog intervention; A05 Docker restart/recovery after fault cleared; A06 incomplete projection never ready; A07 valid post-manifest projection eligible even if cleanup fails; A08 restart invalidation and replacement; A09 Editor/Reader browser acceptance. Reuse ManifestReadinessTest, ManifestLifecycleMqttIntegrationTest and PrematureReplayReadinessTest. R09 only proves disposable probe JVM termination, not A02/A04/A05.

## Acceptance thresholds

All deterministic tests pass; 50/50 repeated real-broker lifecycle runs; 10/10 full normal startups; zero unexpected asynchronous Paho errors, surviving temporary workers after successful cleanup, unsafe disposal attempts, retained discrepancies or premature readiness. Normal cleanup <250 ms per client. Record timing distributions, revisions, actual test counts and skipped/failed cases. Finite repetitions do not prove race freedom. Actual failure-path and process timing bounds, shutdown-hook behaviour and recovery must be measured before closure. No implementation or production tests claimed complete by this report.
