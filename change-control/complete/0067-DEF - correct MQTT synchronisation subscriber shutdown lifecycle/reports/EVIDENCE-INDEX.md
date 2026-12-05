# 0067 — Evidence index (2026-12-05)

This index is public-safe technical documentation; raw diagnostic evidence is private and must not be staged in the Diaries parent repository. Paths below are relative to the local feature `evidence/` directory. Original sources were under `build/development-infrastructure/`. On 2026-12-05, 268 files were copied and SHA-256 verified (150 investigation, 118 implementation); 76 generated class files were excluded. `EVIDENCE-MANIFEST.csv` records relative paths, bytes and hashes; `SHA256SUMS.txt` records original hashes. Directory-scoped `.gitattributes` disables text conversion. The original build files remain until independent backup verification and approved cleanup.

## Step 1 — Investigation

| Directory under `step-01-investigation/` | Outcome |
|---|---|
| 0067-baseline-20261205-090437 | B03 passed |
| 0067-baseline-20261205-090624 | B04–B10 passed |
| 0067-lifecycle-R01-20261205-094029-203 | Original pendingFlows NPE reproduced |
| 0067-lifecycle-R03-20261205-094343-366 | Initial experimental replay passed |
| 0067-lifecycle-R03-20261205-094550-473 | Batch 50/50 passed |
| 0067-lifecycle-R03-20261205-101803-801 | Final replay passed; cumulative 52/52 |
| 0067-lifecycle-R04-20261205-095732-874 | Non-terminating connection worker reproduced |
| 0067-lifecycle-R04-20261205-095939-092 | Repeated reproduction with diagnostic stack |
| 0067-lifecycle-R05-20261205-100236-436 | Snapshot rejection; initial assertion rejected expected socket error |
| 0067-lifecycle-R05-20261205-101538-730 | Java pass; runner still rejected expected severe log |
| 0067-lifecycle-R05-20261205-101757-216 | Final pass; narrow expected-error classification |
| 0067-lifecycle-R06-20261205-100452-471 | Held worker terminated after bounded wait |
| 0067-lifecycle-R07-20261205-100622-947 | Stubborn synthetic worker; no unsafe close |
| 0067-lifecycle-R08-20261205-100836-528 | Interrupt preserved; no unsafe close |
| 0067-lifecycle-R09-20261205-105908-683 | Disposable JVM intentionally exited 2; not actual Responder |

Also retained: `0067-paho-1.2.5-disassembly.txt`, `0067-paho-worker-disassembly.txt`. Four keyword matches in the former were method references, not credential values. Baseline report records ten successful startups; only B03–B10 raw files were located in this inventory. B01/B02 raw logs absent; do not claim complete original baseline archive. See step-1-investigation.md for original transcript references. R02 not executed.

## Step 3 — Implementation

| Directory under `step-03-implementation/` | Outcome |
|---|---|
| 0067-corrected-startup-20261205-122731-880 | Initial corrected startup passed |
| 0067-projection-20261205-123521-824 | Data comparison passed; manifest read failed using write-only responder ACL |
| 0067-projection-20261205-132311-799 | Manifest subscribe overload threw IndexOutOfBoundsException; see 0072 |
| 0067-projection-20261205-161841-350 | Intermediate projection run retained; final acceptance uses next run |
| 0067-projection-20261205-162036-639 | Exact 10,661 payloads, no missing/extra/different/live entries; Reader manifest passed |
| 0067-lifecycle-EARLYCUT-20261205-162536-234 | Actual helper rejected unsafe disposal, preserved primary exception; diagnostic exit 2 |
| 0067-lifecycle-REPLAYCUT-20261205-162905-790 | Real broker relay cut; partial snapshot rejected, both clients closed, no surviving temporary workers |
| 0067-lifecycle-WORKERS-20261205-163323-185 | G01–G03 passed, synthetic operations with production timing |
| 0067-lifecycle-FATALRESPONDER-20261205-164658-354 | Actual Responder early failure exit 1, no permanent RPC, HTTP released, disposable DB removed |
| 0067-repeated-replay-20261205-170215-331 | 50/50 cycles, 533,050 payload comparisons, no unexpected errors or surviving temporary workers |
| 0067-corrected-startup-20261205-170845-967 | 10/10 complete startups; mean 17.766 s vs baseline 17.956 s; all temporary client cleanup within normal 250 ms target |

Finite diagnostics do not prove absence of races or heap/native resource leaks. Projection uses shared mapping code. Repeated startup harness stops its owned process tree after readiness, not graceful shutdown. Fatal integration failure occurs before manifest publication; post-manifest failure, Docker recovery, Reader readiness transitions and functional RPC/browser acceptance remain outstanding. Full local acceptance and production approval remain separate.

## Private retention and backup gate

Representative stdout review found personal and private storage paths; do not publish raw logs. Keyword screening is not exhaustive. Local Git exclusion protects in-progress evidence from ordinary staging. Actual status directory is `complete` (not `completed`); ensure the exclusion also covers the real closure destination before moving. Never force-add raw evidence. Keep index in `reports/` so it can be committed separately. On mars the 17:00 UTC snapshot contained the earlier Windows feature tree, but predates evidence copying. Production backup status is healthy on mars and backup; this is not proof of evidence coverage. Confirm new evidence files and hashes in independent snapshots, including off-site replication, before deleting originals. Do not remove unrelated build output or effective runtime configuration. Carry untracked evidence and hash manifests into private 0074 repository, verify byte identity and backup/restore coverage. Historical build cleanup belongs in 0074 inventory; ordinary-user backup status invalid JSON is separate from 0067.
