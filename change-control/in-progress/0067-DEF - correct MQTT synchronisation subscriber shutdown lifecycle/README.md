# 0067-DEF — Correct MQTT synchronisation subscriber shutdown lifecycle

## Type
Defect

## Status
In progress — Steps 1–3 complete; reduced Step 4 browser acceptance passed on 2026-12-05; Step 5 deployment preparation in progress. Design decisions D01–D20 approved on 2026-12-05.

## Priority
Medium — recurring severe exception during temporary MQTT client shutdown; no operational failure observed in the December acceptance run.

## Opened
2026-12-03

## Summary and background
During Step 6G.2 of combined 0064/0066 local acceptance, the Responder successfully reconciled the retained MQTT tree and published its replacement manifest. The temporary synchronisation subscriber then emitted a Paho internal NullPointerException. Historical evidence from 0025 and 0051 establishes that this exception predates both current defects. It is not a blocker to their closure on the evidence available, subject to reassessment if operational impact emerges.

## Observed behaviour
The client `syncronise-sub-b6f400ad-06c3-49fe-be61-d6fa342f6344` reported `CommsSender.handleRunException` and `Cannot invoke "java.util.Vector.isEmpty()" because "this.pendingFlows" is null`, at `ClientState.get(ClientState.java:844)` and `CommsSender.run(CommsSender.java:130)`. Reconciliation, manifest publication, Reader recovery and subsequent RPC health all succeeded. All five local containers remained healthy. See `reports/initial-analysis.md` for exact chronology and historical evidence references.

## Expected behaviour
Temporary snapshot subscriber resources and threads are released safely after replay has drained, without internal exceptions or leaks. Cleanup is bounded and preserves the existing retained replay barrier, reconciliation correctness, startup performance and readiness semantics. Permanent publisher and RPC listener remain unaffected. Failure handling is explicit; do not mask errors by suppressing Paho logging.

## Analysis
`Synchronise.closeSnapshotClient()` uses `disconnectForcibly(0,1000,false)` followed by `close()` in finally. The same implementation exists at pre-0064 Responder revision `de71077144539e2002d8f23f525edef4fab611bb`. Git history locates introduction of the forced disconnect in `50ae8b4` (Step 15 — Development deployment, controlled validation and close-out). The source comment explicitly intends to prevent cleanup from becoming another readiness dependency while Paho unwinds large inbound replay. The suspected race is resource disposal while the sending thread still accesses `pendingFlows`; this mechanism is not yet proven. The extra manifest operations may influence timing, but causation or frequency change is not established. Current dependency is Eclipse Paho MQTT v5 1.2.5, as declared in the parent `gradle/libs.versions.toml`.

## Scope and dependencies
- Responder startup synchronisation, temporary subscriber lifecycle, shared shutdown helpers where demonstrably relevant, and Paho dependency investigation.
- Start after formal closure of 0064 and 0066; use their accepted implementation as the working baseline. Preserve 0064 manifest publication/invalidation and Reader recovery; preserve 0066 Fragment resolution.
- Evaluate a bounded graceful shutdown and safe fallback, or a verified compatible library fix. Do not prescribe an unbounded wait, arbitrary sleep, log suppression, or dependency upgrade without evidence. If a shared dependency change is needed, assess Reader and MQTT RPC consumers and coordinate repositories.
- No schema migration, UI changes, broad framework upgrade or unrelated infrastructure/pipeline changes anticipated. Coordinate with deferred 0065 only if actual dependencies warrant it.

## Reproduction
Step 1 used the existing local development broker with read-only replay of 10,661 retained application topics, non-retained drain markers and disposable diagnostic JVMs. Reserve synthetic fixtures and isolated infrastructure for destructive tests. Capture full Paho stack traces, client identifiers, thread termination, readiness timings and retained state. Compare pre-0064 baseline and accepted post-0064 implementation as useful. Do not restart production solely to reproduce. Record reproduction frequency and distinguish absence of a race in finite runs from proof of correction.

## Implementation steps
See `IMPLEMENTATION-STEPS.md`.

## Acceptance criteria
- [x] Confirm causal lifecycle mechanism or document remaining uncertainty with a reproducible failing regression and evidence-based correction.
- [x] No observed pendingFlows exception or other shutdown failure across a documented repeated real-broker test matrix; verify temporary client threads/resources are released.
- [x] Bounded cleanup under normal and adverse conditions, without reintroducing large-tree startup hangs; agree timing budget from measured baseline before implementing.
- [ ] Retained reconciliation, canonical payloads and membership, manifest invalidation/publication ordering, Reader readiness and permanent RPC health remain correct.
- [ ] Focused and full relevant regression suites pass; skipped cases explicitly dispositioned; independent Reader/Responder restart and local Docker acceptance pass.
- [ ] Review dependency impact, separate commits, production deployment/rollback and evidence; obtain explicit closure approval.

## Validation and Git references
Step 1 investigation and diagnostic evidence: `reports/step-1-investigation.md`. Approved design decisions and remaining integration requirements: `reports/step-1-investigation.md`. Detailed correction design and regression matrix: `reports/step-2-design.md`. Implementation report: `reports/step-3-implementation.md`. Evidence index: `reports/EVIDENCE-INDEX.md`. Corrected Responder c652c97e7dd6f226b5bc84bba3d744e01636a1d7 pinned by parent d31d575. Local browser acceptance: `reports/step-4-local-acceptance.md`. Production rollout not authorised.

## Deployment and rollback
Use existing local wrappers and approved coordinated deployment workflow. Preserve known-good image/config versions; verify compatibility of any dependency change. Roll back if startup hangs, readiness fails, retained reconciliation diverges or RPC health fails. No schema rollback anticipated.

## Completion summary
Implementation-level acceptance and reduced local browser acceptance (4/4) passed on 2026-12-05. Extended regression and restart/fault scenarios were not repeated; see `reports/step-4-local-acceptance.md` for the scope decision and residual risks. Production deployment approval, independent private evidence backup verification and formal closure remain pending.
