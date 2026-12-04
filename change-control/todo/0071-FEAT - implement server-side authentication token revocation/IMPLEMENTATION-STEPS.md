# 0071-FEAT — Implementation steps

**Status:** TODO

## Step 1 — Analyse and agree revocation architecture — OPEN

Review token issuance, validation, refresh, persistence and
session identity. Agree session-scoped revocation semantics
and coordinate with 0069.

## Step 2 — Implement and regression test — OPEN

Implement server-enforced revocation and Editor integration.
Test revoked credentials, refresh races, concurrent requests,
independent sessions and server restart behaviour.

## Step 3 — Integrated acceptance and closure — OPEN

Verify revocation against running infrastructure.
Confirm terminated credentials cannot be reused and unrelated
sessions remain authenticated.
Record evidence and rollback instructions.
Obtain explicit closure approval.
