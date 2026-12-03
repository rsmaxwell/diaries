# 0065-FEAT - Investigation steps

**Status:** TODO — deferred. All steps OPEN (BLOCKED) pending owner approval and stable environment. These are investigation gates, not authorisation to implement the proposed architecture.

## Step 1 — Stability and baseline — OPEN (BLOCKED)

Confirm 0064 closure and owner acceptance of the stable development/operational baseline. Record current Git branches, revisions, submodule pins, local modes, published images, deployment configuration, known defects and test coverage. Review actual Responder source and current supporting libraries; avoid reliance on historical snapshots as current source. Record evidence in reports/.

**Gate:** Owner authorises investigation and agrees the baseline.

## Step 2 — Flyway feasibility and baseline design — OPEN (BLOCKED)

Inventory schema and migration history; assess empty database creation, explicit existing-database baseline, verification of schema equivalence, privilege separation, version compatibility, migration ownership, deployment sequence and recovery. Define proposed isolated rehearsal for new databases, existing copies, upgrade, failed migration and repeated startup. Compare Flyway with retaining current manual migration process and other reasonable alternatives. No production changes.

**Gate:** Reviewed Flyway-first design and clear safety/acceptance criteria for a future implementation feature.

## Step 3 — Integration test architecture — OPEN (BLOCKED)

Inventory existing unit, database, broker, RPC and browser tests; distinguish migration-specific tests from routine application tests. Design deterministic fixture generation and disposable Testcontainers infrastructure, with local/Jenkins execution, isolation and cleanup. Identify gaps in after-commit publication, failure recovery, concurrent editing and readiness tests.

**Gate:** Reviewed test strategy and dependency on Flyway established.

## Step 4 — Spring Boot architecture and transition — OPEN (BLOCKED)

Map custom and already Spring-managed infrastructure. Compare alternatives and supported dependency combinations. Plan incremental transition of persistence, transactions, services, MQTT lifecycle, configuration, health, HTTP and packaging. Identify transaction/locking semantics and preserved external contracts. Consider independent rollback milestones and cross-repository impacts. Any prototype requires separate approval and isolated fixtures.

**Gate:** Reviewed target architecture, alternatives and risk register.

## Step 5 — Roadmap and follow-up features — OPEN (BLOCKED)

Present recommended sequence: Flyway first; integration testing modernisation; Spring-managed persistence/transactions; services and MQTT lifecycle; final Spring Boot standardisation. These are candidate work packages, not mandatory features. Reassess boundaries, priority and necessity from findings. With explicit owner approval, allocate then-current next available IDs and create separate TODO records with scope, prerequisites, acceptance tests, deployment and recovery plans. Record links and decisions, including any rejected or deferred work.

**Gate:** Owner agrees roadmap and any actual follow-up records.

## Step 6 — Investigation closure — OPEN (BLOCKED)

Record conclusions, outstanding risks, evidence, source revisions and follow-up identifiers. Classify and archive any approved temporary tooling; verify none remains deployed. Obtain explicit closure approval. Move the feature from outside its directory with Windows Explorer windows on it closed. Closure signifies investigation completion only, not Flyway or Spring Boot implementation.
