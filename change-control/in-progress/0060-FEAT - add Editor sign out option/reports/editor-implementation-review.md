# 0060 - Consolidated Editor implementation review

Date: 2026-12-04

## Implementation

- Sign out available through both authenticated Editor headers.
- Save, Discard and Cancel confirmation for unsaved edits.
- Transcription, date and annual fragment draft coordination.
- Outstanding save and fragment-lock operation settlement.
- Session-wide fragment-lock tracking and cleanup.
- Conservative handling of uncertain lock acquisitions.
- Authentication teardown protection during sign-out.
- Protection against stale authentication refresh responses.
- Protected-route and sign-in navigation recovery.
- Application input and navigation suspension during sign-out.
- Retained transcription and annual context conflict protection.
- Correct distinction between authentication and application
  errors following RPC retry.

## Automated verification

All 365 Editor regression tests passed.
The application build and Git whitespace checks passed.
The Reader Calendar correction is separately committed and
its automated regression suite has passed.

## Outstanding acceptance

Real browser tests must establish:

- Clean sign-out from both authenticated headers.
- Save, Discard and Cancel behaviour for transcription edits.
- Date-edit and annual fragment sign-out behaviour.
- Persistence of saved content and rejection of discarded content.
- Fragment-lock release and independent session behaviour.
- Browser Back and direct protected-route access.
- Subsequent sign-in without application reload.
- Reader Calendar navigation and remaining header links.

## Known limitations

- Extremely delayed server-side lock acquisition can occur
  after client-side session cleanup has completed.
- Involuntary authentication loss can still destroy an
  unsaved editing buffer following an aborted sign-out.
- Unexpected component destruction or externally initiated
  selection changes are not comprehensively protected.
- Explicit sign-out does not revoke previously issued JWTs
  on the server.
- Simulated MQTT regression tests do not replace integrated
  tests against a running Responder.
- Outstanding asynchronous operations outside the coordinated
  editing components are not comprehensively tracked.

## Proposed follow-on change-control items

1. Server-side session termination and fragment-lock cleanup.
2. Draft recovery and reauthentication.
3. Server-side authentication token revocation.

These are proposed items only. Feature identifiers have not
yet been allocated.

## Rollback

Previous Editor revision:
000372edfe6750fc122ff29a4cb3f9cc86baf841

Previous deployed image references must be recorded before
production deployment.

No database schema, Responder source or Playbooks changes
are included in this implementation.
