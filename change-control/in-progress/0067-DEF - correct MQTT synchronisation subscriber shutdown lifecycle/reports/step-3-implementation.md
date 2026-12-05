# Step 3 — Implementation and validation

Completed 2026-12-05; local acceptance begins in Step 4. Production deployment is not authorised.

## Repository review

Responder baseline `0a1b6d7ff1a43a7ea3d396bc72e421b576fa52ab`; corrected `c652c97e7dd6f226b5bc84bba3d744e01636a1d7`.

| Commit | Purpose |
|---|---|
| e6046c4 | Temporary MQTT client ownership and bounded lifecycle helper |
| d9d00a2 | Integrate helper with synchronisation |
| 969672b | Resource ownership, exception and manifest ordering tests |
| c652c97 | Preserve fatal MQTT exception diagnostics |

Parent `d31d575` records the corrected pin; repository review confirmed clean Responder, baseline ancestry, four expected commits, seven changed files (+1191/-100), no whitespace errors, unchanged Editor/Reader pins. Parent documentation f5c74ed, diagnostics dabe7ea/f46ec40 and whitespace-only e8602df. No push or deployment authorised.

## Approved design and validation

Dedicated six-thread Paho executor and separate single-thread control executor per temporary client; reverse-order try-with-resources cleanup; actual termination before disposal, bounded disconnect and disposal, no competing cleanup after uncertain completion, preserve primary/suppressed failures and interruption. Fatal failure prevents permanent RPC startup. Paho remains 1.2.5; no dependency, schema, Reader, Editor or deployment change. Manifest acknowledgement precedes cleanup; Reader projection eligibility remains distinct from RPC health.

| Test | Recorded result |
|---|---|
| Focused automated tests | 38/38 passed (helper, callback, orchestration, startup diagnostics) |
| Exact retained projection | 10661 broker/database entries, zero missing, extra, different or live entries; Reader manifest schema/counts pass |
| Repeated replay | 50/50 in one JVM; 533050 payload comparisons; zero unexpected errors or surviving temporary workers; 150 cleanup measurements |
| Full corrected startup | 10/10, zero retained corrections, no unexpected exception or temporary worker, expected manifest/RPC order |
| Early connection failure | Actual helper refuses unsafe disposal, primary failure preserved, diagnostic exit 2 |
| Interrupted replay | Real broker relay cut; partial snapshot rejected; both clients closed; zero temporary workers; expected socket error narrowly classified |
| Worker timing | G01–G03 pass using synthetic operations and actual production timing; delayed, stubborn and interrupted worker cases |
| Actual fatal Responder | Early connection failure, exit 1 without watchdog, HTTP released, no permanent RPC, disposable database removed |

Normal cleanup below 250 ms per client. Repeated replay mean cleanup: subscriber 0.04 ms (max 2), publisher 100.74 ms (max 102), manifest 100.72 ms (max 102). Ten corrected startup durations (ms): 18023, 17978, 18024, 17883, 17679, 17506, 17752, 17500, 17649, 17665. Mean 17765.9 ms vs recorded baseline 17956 ms; no observed material degradation. Finite sample, not a claim of statistically established improvement.

## Remaining acceptance and limitations

A02/A04 passed for the actual tested early failure. A03/S08 post-manifest cleanup failure ordering passed at unit level; actual application path outstanding. A01 functional RPC, A05 Docker recovery, A06 incomplete projection readiness, A07 valid post-manifest eligibility, A08 restart manifest replacement, A09 browsers remain Step 4 requirements. Startup harness forcibly stops its own process tree after readiness, not graceful shutdown. Shared mapping code limits independence of projection comparison. Finite tests do not establish race freedom or absence of heap/native leaks. Underlying Paho lifecycle and subscription overload defects remain 0072; production health readiness remains 0073.

Run full relevant Responder and Reader suites; account for skipped tests. RepositoryTest reads ~/.diaries/test.json and commits destructive deleteAll operations: verify a disposable database before enabling it. Environment-controlled destructive MQTT tests require isolated broker, never the shared dataset or production. Use existing local Docker wrappers. Compare with accepted 0064/0066 evidence before acceptance.

## Private evidence gate

268 original files copied and verified (150 investigation, 118 implementation), 76 generated classes excluded. See EVIDENCE-INDEX.md for all run identifiers, failed attempts, missing B01/B02 originals and integrity manifest details. Raw evidence contains private paths and is excluded locally in both in-progress and complete locations; never force-add. The earlier mars snapshot establishes Windows repository collection, not coverage of the new evidence. Verify new evidence hashes in independent local/off-site backups before approved removal of originals. Preserve unrelated build output. Migrate ignored evidence into private change-control repository under 0074. Backup verification and housekeeping are not complete and do not block local acceptance.
