# Production acceptance — 0064-DEF

Date: 2026-12-03
Production host: pluto

## Release revisions

| Repository | Revision |
|---|---|
| Diaries Reader | 42c865b |
| Diaries Responder | 0a1b6d7 |
| Diaries parent | c950517 |
| Reader pipeline | 2a929f3 |
| Responder pipeline | 9918c3a |
| Playbooks | a39126b |
| Ansible controller | 04debe4 |

## Published and deployed images

| Component | Version |
|---|---|
| Editor | 0.0.9-build-90 |
| Reader | 0.0.9-build-26 |
| Responder | 0.0.9-build-93 |

## Acceptance evidence

- Reader automated regression tests: 169 passed.
- Responder automated regression tests: 388 passed,
  one browser-dependent test skipped.
- No automated test failures.
- Local application acceptance passed.
- Reader pipeline smoke fixture updated for manifest readiness.
- Actual pipeline smoke test passed locally in 17 seconds.
- Reader Jenkins build 26 published the required image.
- Responder Jenkins build 93 published the required image.
- All three local published-image browser checks passed.
- Local Reader projection contained 5378 canonical objects.
- All five production containers healthy after recovery.
- All four production browser checks passed.

## Production deployment incident

The initial Ansible deployment installed the new configuration
but failed to start the Diaries Compose service.

The Mosquitto ACL file had mode 0600 and was owned by richard.
Mosquitto could not read the ACL while running as its own user.

The startup failure cleanup stopped the Diaries containers
and deactivated the public Diaries routes.

Recovery:

- Corrected the deployed ACL file to mode 0644 on pluto.
- Restarted the Diaries Compose service successfully.
- Confirmed all five production containers healthy.
- Confirmed the shared Nginx service remained running.
- Confirmed Diaries routes were active.
- Corrected the Playbooks source ACL to mode 0644 on mango.
- Completed all four production browser acceptance checks.

No application rollback or image rebuild was required.

Git does not distinguish mode 0600 from 0644 for ordinary
non-executable files. Future source package extraction must
preserve appropriate file permissions.

## Qualifications and deferred work

- Manifest completeness is based on canonical object counts,
  not identity or content fingerprints.
- The previously documented manifest publication failure
  qualifications remain applicable.
- The browser-dependent automated test was not executed.
- Historical MQTT aliases were not independently verified
  during live local acceptance.
- Gradle concurrency isolation was previously validated
  under 0063 and was not repeated as a separate acceptance test.
- Flyway and Spring Boot investigation is deferred to 0065.
- Historical MQTT subscriber shutdown exception is deferred
  to 0067.

## Disposition

Production acceptance passed.

Formal closure approved by the owner on 2026-12-03.
