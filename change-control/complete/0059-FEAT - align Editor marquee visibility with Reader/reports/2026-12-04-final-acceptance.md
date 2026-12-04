# 0059-FEAT - Final acceptance report

Date: 2026-12-04

## Implementation outcome

The Editor marquee visibility controls have been aligned with
the Reader.

Both applications now distinguish the preferred visibility
mode from the effective visibility mode.

When no current marquee is available:

- All available marquees are displayed and selectable.
- The visibility toggle is disabled.
- The preferred visibility mode is preserved.
- Selecting a marquee restores the preferred mode.

## Acceptance results

- Editor targeted automated tests: 11/11 passed.
- Editor full automated test suite: 293/293 passed.
- Reader automated regression suite: passed.
- Reader standalone browser tests: 9/9 passed.
- Editor development browser tests: 9/9 passed.
- Reader development browser tests: 5/5 passed.
- Local Docker browser tests: 6/6 passed.
- Published-smoke browser tests: 4/4 passed.
- Production browser tests: 4/4 passed.

All browser acceptance results were confirmed by the operator.

## Source revisions

- Diaries parent: 6d54e60
- Editor: 000372e
- Reader: d3ac67e
- Responder: 0a1b6d7 (unchanged)
- Editor pipeline: ba63ebe
- Reader pipeline: 2a929f3

## Jenkins publication

Editor build 92 and Reader build 28 both completed with SUCCESS.

Both builds checked out Diaries parent revision 6d54e60.

Reader regression tests and container smoke testing passed.
The Editor production Angular build passed.

Both images were published successfully to DockerHub.

Editor:
  rsmaxwell/diaries-editor:0.0.9-build-92
  sha256:81ba4994e33e52f3362e798c1ac43f1e092417e81c6e70633d5dfca9e369ab00

Reader:
  rsmaxwell/diaries-reader:0.0.9-build-28
  sha256:33fdedead20956fb092aa7708446d6c641e863d3909e00dea135de6f58dc7513

Responder:
  rsmaxwell/diaries-responder:0.0.9-build-93
  Unchanged.

## Production deployment

Host: pluto
Deployment date: 2026-12-04
Deployment mechanism: Playbooks scripts/diaries.sh

Ansible result:
  ok=52 changed=3 unreachable=0 failed=0
  skipped=13 rescued=0 ignored=0

All five Diaries containers were verified as healthy.

The Diaries systemd service was active.
The shared Nginx frontend and Diaries routes were operational.

HTTPS endpoint checks:

- /diaries-editor/: HTTP 200
- /diaries/: HTTP 200

## Production browser acceptance

P1: Editor visibility modes - PASS.
P2: Editor without a current marquee - PASS.
P3: Reader visibility modes - PASS.
P4: Reader without a current marquee - PASS.

All four tests confirmed passed by the operator.

## Deployment repository revisions

- Playbooks: 9f40cf0
- Ansible controller: 2156456
- Private inventory: 8509551 (unchanged)

## Rollback baseline

Previous production image versions:

- Editor: 0.0.9-build-90
- Reader: 0.0.9-build-26
- Responder: 0.0.9-build-93

Rollback was not required.

## Outstanding observations outside feature scope

The Editor npm audit reported 57 dependency vulnerabilities,
including 35 high and 3 critical. Runtime exposure has not
been established. A separate security review is recommended.

Existing Angular bundle budget and CommonJS warnings remain.

Build metadata should distinguish pipeline, parent repository
and application source revisions more explicitly.

These observations were not introduced as part of the marquee
visibility implementation and require separate consideration.

## Closure recommendation

All implementation, publication, deployment and acceptance
activities have completed successfully.

No outstanding 0059 acceptance failures remain.

Recommended disposition: CLOSED, subject to formal operator
approval.
