# 0060-FEAT — Editor sign-out contract

Approved by the user: 2026-12-04

## User interface

- Add Sign out to the existing Editor Menu.
- Sign out immediately if there are no unsaved edits.
- Offer Save, Discard or Cancel for unsaved edits.
- Cover both page transcription and annual fragments.

## Editing and locking

- Resolve outstanding editing operations before
  clearing authentication credentials.
- Release locks belonging to the current session.
- On save or unlock failure, remain authenticated,
  preserve outstanding edits and report the failure.
- Cancel leaves the existing editing session intact.

## Authentication lifecycle

- Stop periodic token refresh.
- Reject stale authentication responses after sign-out.
- Clear access token, refresh token and user identity.
- Navigate to Sign in.
- Prevent access to protected routes after sign-out.
- Allow subsequent sign-in without reloading.
- Preserve independent authenticated sessions.
- Handle duplicated browser tabs safely.

## Security boundary

Server-side JWT revocation is outside the scope of
0060. Browser sign-out does not immediately invalidate
copies of previously issued tokens held elsewhere.

## Reader correction

The duplicate Calendar link correction remains in scope.

Reader implementation: 7714fb7
Parent checkpoint: 8881746

Automated Reader regression tests passed.
Local and production browser acceptance remain pending.

## Approval

The user approved this contract on 2026-12-04.
