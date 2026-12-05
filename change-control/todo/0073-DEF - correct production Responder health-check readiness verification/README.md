# 0073-DEF — Correct production Responder health-check readiness verification

Status: TODO
Created: 2026-12-05
Priority: Medium
Origin: 0067-DEF, approved decision D10

## Background

The 0067 source review identified a discrepancy between the
local Docker build and published smoke MQTT RPC health checks
and the production Playbooks Compose template, which uses an
HTTP curl check against localhost:8081/diaries without --fail.

The static HTTP server can start before MQTT synchronisation
and permanent RPC service readiness. The template is evidence
of a potential discrepancy, not confirmation of the effective
deployed configuration on pluto.

## Objective

Verify and, if necessary, correct production Responder health
checks so that health reflects operational RPC readiness rather
than merely availability of the static HTTP server.

## Requirements

- Inspect the effective running configuration and health status
  on pluto, without disrupting production.
- Compare production template, generated Compose configuration
  and local health-check implementations.
- Evaluate the existing ResponderHealthCheck RPC mechanism,
  including authentication, permissions, timeouts, startup grace
  period, retries and probe resource overhead.
- Distinguish Reader retained projection readiness from
  Responder RPC readiness, preserving the 0064 and 0067 contracts.
- Test startup before synchronisation, successful RPC readiness,
  broker interruption, failed synchronisation and recovery in
  local or isolated infrastructure before deployment.
- Do not assume that an unhealthy Docker status automatically
  triggers a restart; verify the actual supervision behaviour.
- Avoid exposing MQTT credentials in logs, command lines or
  committed configuration.
- Use the existing deployment wrappers and document rollback.

## Dependencies

Coordinate with 0064 and 0067; not a prerequisite for 0067
closure. Confirm whether the reported discrepancy exists before
implementing any correction.

## Scope

Production Playbooks and Responder health-check configuration,
with application or pipeline changes only if justified by review.
Keep repository changes separate and coordinated.

Authoritative Playbooks checkout on mango:
`/home/richard/ansible-controller/playbooks`.
