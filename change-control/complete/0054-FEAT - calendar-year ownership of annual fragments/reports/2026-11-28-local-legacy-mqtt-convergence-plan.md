# 0054 — Legacy retained-topic cleanup and restart convergence test

Status: **PREPARED / NOT EXECUTED**. This test is limited to the Windows local-published-smoke broker and Responder; no production or normal development stack is accessed.

## Source basis

The pre-0054 `FragmentPublishDTO.getTopics()` (2026-11-27 source bundle) used `diaries/years/{diaryId}/{year}/{placement-lowercase}/{fragmentId}`. The accepted 0054 implementation emits `diaries/years/{year}/{placement-lowercase}/{fragmentId}`. `Synchronise.removeOrphanEntries()` identifies MQTT retained topics absent from the database-derived topic map and publishes a zero-byte QoS-1 retained tombstone. The local Mosquitto ACL grants `diaries-responder` read/write access to `diaries/years/#`.

## Test procedure

1. Require the local `diaries-published-smoke-mqtt` and `diaries-published-smoke-responder` containers, and exact Responder image tag `0.0.9-build-88`.
2. Authenticate to localhost's published-smoke broker using the **existing local responder configuration**, without recording credentials.
3. Check `diaries/years/1828/preamble/1` is retained, has the expected 0054 payload and `diaries/years/1/1828/preamble/1` is absent. Abort without modifying MQTT if the legacy topic is already present.
4. Publish one synthetic legacy retained copy, then verify that it exists.
5. Restart **only** the local Responder. Require healthy state, evidence of `removeOrphanEntries` for that exact topic, zero retained legacy topic and canonical retained payload still present.
6. Restart the local Responder a second time. Require healthy state, legacy still absent, canonical still retained and no ERROR/FATAL log lines for either restart.
7. Save transcript in `evidence/step-3/`. On failed assertions after seeding, attempt to remove only the one synthetic topic and report the test as FAIL; do not silently pass cleanup as acceptance.

## Execution

Windows 11 Cygwin terminal, from the Diaries parent repository root:

```bash
node 'change-control/in-progress/0054-FEAT - calendar-year ownership of annual fragments/tests/verify-local-legacy-mqtt-convergence.cjs'
```

Prerequisite: `diaries-client/node_modules/mqtt` must exist from the existing Angular project installation and Docker Desktop must be on the intended local context. No `npm install` or new credentials are required.

**Acceptance:** `PASS: local legacy-topic tombstone and second-restart convergence verified`. Distinguish this targeted synthetic legacy-topic case from a comprehensive restoration of a historical legacy retained tree. Existing approved production tests and backups are not repeated.
