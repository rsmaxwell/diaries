# Production acceptance — 0066-DEF

Date: 2026-12-03
Production host: pluto

## Implementation

Correct Fragment page resolution during sequence
normalisation publication.

Independent Responder correction: f284356
Combined Responder revision: 0a1b6d7
Published Responder image: 0.0.9-build-93

## Acceptance evidence

- Defect independently reproduced against the baseline.
- Isolated regression validation passed: 22 tests.
- Combined Responder regression validation:
  388 passed, one browser-dependent test skipped.
- Local fragment creation, reordering, date changes,
  deletion and restart acceptance passed.
- Temporary test fragments and marquees removed.
- Local canonical object counts restored to baseline.
- Local published-image acceptance passed.
- Production Editor and Reader browser acceptance passed.

Production deployment was coordinated with 0064.

The initial deployment encountered a Mosquitto ACL
file-permission problem, unrelated to the Fragment correction.
The permissions were corrected on pluto and mango.

All five production containers subsequently became healthy,
and all four production browser acceptance checks passed.

See the 0064 production acceptance report for the shared
deployment revisions, incident details and recovery evidence.

## Qualifications

No synthetic fragment mutations were performed in production.
Mutation regression evidence was obtained in the local
development environment.

Historical MQTT aliases were not independently checked
during live local acceptance.

## Disposition

Production acceptance passed.

Formal closure approved by the owner on 2026-12-03.
