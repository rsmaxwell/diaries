# 0060-FEAT - Formal closure report

Prepared: 2026-12-05

Status: CLOSED (2026-12-05).

## Implemented scope

- Added Sign out to both authenticated Editor header menus.
- Added coordinated Save, Discard and Cancel handling.
- Integrated transcription and date editing.
- Integrated new and existing annual fragment editing.
- Coordinated pending editing and fragment-lock operations.
- Released locks belonging to the signing-out session.
- Protected authentication against stale token refresh responses.
- Cleared authentication credentials on successful sign-out.
- Prevented unauthenticated access to protected routes.
- Supported subsequent sign-in without application reload.
- Preserved independent authenticated sessions.
- Removed the duplicate Reader Calendar navigation link.

## Verification

All functional acceptance gates passed.

| Verification | Result |
|---|---|
| Editor automated regression | 365/365 PASS |
| Reader automated regression | PASS |
| Local source-build browser acceptance | 14/14 PASS |
| Published-image smoke tests | 6/6 PASS |
| Production browser acceptance | 6/6 PASS |
| Production registry digest comparison | 3/3 MATCH |
| Production container health | 5/5 HEALTHY |

Original local diary content was restored.
No temporary production diary content persisted.

## Production deployment

Deployment completed on 2026-12-05.

| Application | Previous image | Deployed image |
|---|---|---|
| Editor | 0.0.9-build-92 | 0.0.9-build-93 |
| Reader | 0.0.9-build-28 | 0.0.9-build-29 |
| Responder | 0.0.9-build-93 | 0.0.9-build-94 |

All three deployed registry digests match the locally
tested published images.

PostgreSQL and Mosquitto image identities remain unchanged.

The user approved retaining floating infrastructure image
tags and the existing Compose pull behaviour.

## Repository revisions

| Repository | Revision |
|---|---|
| Editor | 2335b91 |
| Reader | 7714fb7 |
| Responder | 0a1b6d7 (unchanged) |
| Playbooks | 281fa9d |
| Ansible controller | 1cf840a |
| Private inventory | 8509551 (unchanged) |

Application and deployment changes were committed
and published separately in their respective repositories.

## Known implementation limitations

The implementation coordinates client-side sign-out and
lock cleanup but does not provide a complete server-side
session termination protocol.

Exceptionally delayed server-side lock acquisition may
complete after client-side cleanup.

Involuntary authentication loss may still result in loss
of unsaved drafts outside the coordinated sign-out path.

Draft recovery across arbitrary component destruction,
context changes and browser reloads is not comprehensive.

Previously issued JWT copies are not immediately revoked
on explicit sign-out.

These limitations are assigned to separate follow-on
features:

- 0069-FEAT - Server-side session termination and
  fragment-lock cleanup.
- 0070-FEAT - Editor draft recovery and reauthentication.
- 0071-FEAT - Server-side authentication token revocation.

## Evidence limitations

The complete Ansible deployment transcript and final play
recap were not supplied.

Independent Jenkins source checkout provenance was not
supplied for the three published builds.

These limitations are explicitly recorded rather than
represented as completed verification activities.

Running production image identities, matching registry
digests, container health and browser acceptance provide
the available deployment verification.

## Rollback

See evidence/2026-12-04-production-rollback-baseline.txt
for previous production image tags and registry digests.

Restore the previous application image selections and
redeploy using the established Ansible wrapper.

No database schema changes were introduced by 0060.

## Supporting evidence

- evidence/2026-12-04-step1-baseline.txt
- evidence/2026-12-04-reader-regression.txt
- evidence/2026-12-04-editor-regression.txt
- evidence/2026-12-04-local-acceptance.txt
- evidence/2026-12-04-published-image-acceptance.txt
- evidence/2026-12-04-production-rollback-baseline.txt
- evidence/2026-12-05-production-acceptance.txt
- reports/editor-sign-out-contract.md
- reports/editor-implementation-review.md
- reports/reader-calendar-navigation-baseline.md

## Closure recommendation

Close 0060 as successfully implemented, deployed and
functionally accepted, subject to explicit user approval
of closure and the documented evidence limitations.

No further implementation work is proposed within 0060.

## Formal closure approval

Approved: 2026-12-05

The user explicitly stated:

> I approve the formal closure of 0060-FEAT, including the
> documented implementation and evidence limitations.

All three implementation steps are complete.
All functional acceptance gates have passed.
Production deployment has been verified.

The documented implementation limitations remain assigned
to follow-on features 0069, 0070 and 0071.

The documented evidence limitations have been accepted.

Final disposition: COMPLETE.
