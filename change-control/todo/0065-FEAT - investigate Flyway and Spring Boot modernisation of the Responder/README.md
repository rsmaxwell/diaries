# 0065-FEAT - Investigate Flyway and Spring Boot modernisation of the Responder

## Type

Feature — architectural investigation and roadmap, not implementation.

## Status

To do — deferred until the development and operational environments are stable and the owner explicitly authorises starting this investigation.

## Priority

Low (proposed; revisit at scheduling). No target date.

## Opened

2026-12-03

## Summary

Consider a staged modernisation of diaries-responder, beginning with Flyway-managed database schema migrations and subsequently moving towards a conventional Spring Boot application. Produce an evidence-based architecture proposal and, if justified, separate actionable change-control features. The owner agreed to consider this direction, not to implement it now.

## Background

During 0064-DEF (prevent premature Reader projection readiness), the fixture-independent Responder tests (342) and MQTT integration tests (3) passed, as did 169 Reader tests. Another 36 database-dependent Responder tests remained outstanding at the time of this request. Preparing their temporary database exposed the burden of restoring historical backups and applying successive schema migrations. The existing validation script `scripts/windows/validation/test-image-catalogue.ps1` was reported to apply 0024 and 0025, but not subsequent 0051 and 0054 migrations. The available local dump did not match the previously accepted frozen fixture checksum. No defect in the current production schema was established. 0064 remains independent and must not be delayed by this proposal.

The Responder already uses JPA/Hibernate; the source bundle of 2026-12-03 shows a Gradle application/shadow packaging configuration and explicit Responder main class. Audit the actual current Spring dependencies, bootstrap, persistence and lifecycle at the time of investigation rather than assuming the extent of existing Spring usage. Flyway applies reviewed migrations, not automatically inferred entity changes.

## Expected outcome

A reviewed architectural decision, including alternatives, risks, sequencing, prerequisites, costs and an incremental roadmap. Create separately numbered implementation features only if supported by the investigation and approved by the owner. A decision to defer or reject part of the proposal is an acceptable outcome with rationale.

## Prerequisites / scheduling gate

- Complete and formally close 0064; do not change its scope or interrupt its verification.
- Owner confirms that normal development, local Docker builds, published-smoke, deployment and regression workflows are sufficiently stable. Resolve or explicitly accept relevant outstanding defects and test limitations; record evidence and current versions. No fixed date or assumption that all unrelated TODOs must close.
- Owner explicitly authorises moving 0065 to in-progress. Recheck current source, dependencies, branches, revisions, submodule pins and outstanding work then.

## Scope

### Flyway first

Inventory actual PostgreSQL schema, constraints, indexes, sequences, functions, extensions, roles and historical migrations. Compare a reviewed current-schema baseline for empty databases with explicit baselining of existing databases. Investigate versioned migration ownership in diaries-responder, checksum validation, repeatability, failure handling, concurrency, PostgreSQL/Java/Gradle compatibility and licensing. Prefer explicit verified baseline registration over blind baseline-on-migrate. Compare startup migration in development/test with separately authorised deployment migration in production using least-privilege accounts. Keep Hibernate schema validation distinct from migration execution; avoid uncontrolled schema auto-update. Examine backup/restore, schema drift, backward compatibility and recovery after failed or irreversible migrations. Do not rewrite historical evidence.

### Integration testing

Assess Spring Boot Test and Testcontainers, including whether fixture modernisation can precede the full Spring conversion. Establish a proposal for disposable loopback-only PostgreSQL/Mosquitto, Flyway-created schema, deterministic synthetic data, test isolation, automatic cleanup and Jenkins execution. Preserve historical migration/recovery tests that genuinely need old schemas. Examine all existing tests and external fixture requirements; avoid simply deleting regression coverage or depending on production data.

### Spring Boot second

Map actual bootstrap, configuration, dependency injection, DataSource, connection pooling, EntityManagerFactory, JPA repositories, explicit transactions, authentication, locking, HTTP/static file serving, health and shutdown. Evaluate incremental adoption of Spring-managed persistence, Spring Data JPA where beneficial, @Transactional, configuration properties and Actuator. Retain specialised queries/locking and the existing MQTT RPC library where appropriate. Inspect mqtt-rpc and related library compatibility. Compare retaining current architecture plus Flyway against partial and fuller Spring Boot adoption; choose supported versions at investigation time, not now.

### External contracts and lifecycle

Preserve Editor and Reader MQTT RPC payloads, errors, authentication, ACLs, retained topic contracts (including 0064 manifest), HTTP paths, static content and deployment identities. Preserve committed database state as authority, after-commit publication, tombstones, recovery after publication failure, image/file compensation, fragment locks and concurrency. Specify startup ordering: schema prepared and validated before reconciliation, manifest publication and RPC readiness; preserve health/readiness semantics and orderly shutdown. Investigate transaction proxy boundaries and failure modes; do not assume annotations alone ensure correct behaviour.

### Build, configuration and deployment

Review the Diaries parent and Responder, Editor/Reader contract impact, independent pipeline repositories and Playbooks at `/home/richard/ansible-controller/playbooks` (inventory separately). Use current repository identities. Assess development-infrastructure, local-docker-build, local-published-smoke, production standalone/shared frontend, Jenkins on pluto, Ansible on mango, secrets, image versioning, packaging and rollout/rollback order. Keep eventual change packages separate by repository and use existing wrappers.

## Out of scope

No application, migration, infrastructure, dependency, production or database changes authorised by this TODO. No production access or destructive operation is needed to create this record. No automatic creation or scheduling of implementation features, no commitment to a particular Spring version, no wholesale rewrite. Experimental work when scheduled must be explicitly scoped and isolated; no sensitive data or credentials in evidence.

## Acceptance criteria

- [ ] Stability gate and owner authorisation recorded.
- [ ] Current architecture and repository/version inventory established from actual source and deployment evidence.
- [ ] Flyway-first baseline/adoption options, migration validation, privilege separation and recovery strategy reviewed.
- [ ] Repeatable test fixture strategy and preservation of regression coverage reviewed.
- [ ] Incremental Spring Boot options evaluated, including retaining current persistence where appropriate.
- [ ] External contract, transaction, readiness, data safety and operational risks addressed with proposed acceptance tests.
- [ ] Roadmap includes dependencies, independently verifiable milestones, rollback boundaries and affected repositories.
- [ ] Owner approves the architectural recommendation and any follow-up feature definitions, or records deferral/rejection rationale.
- [ ] Formal closure approved; investigation evidence and decision retained without claiming implementation success.

## Git references / validation / completion

Only the parent change-control record is affected by creation of this TODO. Record actual revisions, evidence, decisions and any approved follow-up identifiers when scheduled. No application tests or deployments performed for this record. No completion date.
