# 0060-FEAT — Add Editor sign-out option

## Type
Feature (new user-visible capability, not a proven regression)

## Status
In progress — Step 1 OPEN (commenced 2026-12-04); implementation not started.

## Priority
Medium. Implement after **0056-FEAT is formally closed**; coordinate with 0057/0058 naming work, but do not couple sign-out to deployment/repository renames.

## Opened
2026-11-30

## Summary
Add an obvious **Sign out** action to the Diaries Editor, accessible from its normal authenticated UI, which safely ends the current editor session and returns the user to the sign-in screen.

## Motivation
During 0056 local published-smoke browser acceptance, the user needed to sign out to exercise password saving and discovered that the Editor has no readily accessible sign-out action. Having to close the tab or manipulate browser storage is unsuitable.

## Historical source observations (2026-11-30 bundle; paths updated to current repository name; re-verify during Step 1)
- `diaries-editor/src/app/user/signin/signin.component.ts` sets access and refresh tokens, user/session identity and starts the periodic `TokenRequestor` refresh on sign-in.
- `diaries-editor/src/app/user/token/tokenService.ts` stores tokens in `sessionStorage` and exposes `clearToken()`.
- `diaries-editor/src/app/user/token/accessTokenService.ts` restores identity/session metadata and coordinates duplicated-tab lock-session handling.
- `diaries-editor/src/app/user/tokenRequestor.ts` provides `stop()` for periodic refresh.
- `diaries-editor/src/app/auth.guard.ts` redirects an unauthenticated user to `/signin`.
- `diaries-editor/src/app/headers/fullheader/fullheader.component.html` has a currently nonfunctional-looking menu button; UI entry point should be agreed in Step 1, not presumed.
- `diaries-editor/src/app/fragment/fragment-lock.service.ts` supports unlock RPCs; active fragment editing must be handled before authentication is cleared.

## Intended behaviour
- Visible, keyboard-accessible **Sign out** command in the authenticated Editor (prefer the established application menu/header if suitable).
- Exit/finish active edit safely using existing save/cancel/lock-release rules; define behaviour for unsaved changes and unlock failure explicitly. Never silently discard unsaved edits.
- Stop token refresh; clear both access and refresh credentials **and** cached user/session identity; prevent queued or in-flight refresh activity from re-authenticating after sign-out.
- Return to sign-in via normal Angular routing, with protected pages inaccessible until another successful sign-in. Do not automatically return the just-signed-out session to the protected page.
- Preserve support for multiple tabs/sessions: only intended session is signed out, without breaking independent edit locks.
- Validate the effect of server-side session/refresh-token invalidation: implement it if already supported, otherwise document residual server-side validity and decide whether a Responder RPC is needed rather than claiming server revocation.
- Preserve Editor/Reader URLs, image names, source paths, MQTT identity and database contracts covered by other features.

## In scope
Editor UI, authentication/session lifecycle, refresh handling, navigation, active edit/lock cleanup and focused regression tests; Responder changes only if genuinely necessary for secure sign-out and specifically reviewed.

### Small Reader navigation correction (added 2026-12-04)
The user reported two identical clickable **Calendar** labels at the top right of the Reader. The 2026-12-04 17:47 source bundle confirms that `diaries-reader/src/main/resources/templates/layouts/base.peb` renders both `yearsUrl` and `diariesUrl` as **Calendar**. The current `WebServer.commonModel()` sets both URLs to the Reader root. Remove only the redundant second link, keeping the calendar-year navigation, **About**, and **Edit diaries**.

This is an explicitly agreed, narrowly scoped Reader presentation correction within 0060. Keep the Reader submodule change separate from Editor and parent change-control commits. Do not change Reader routes, calendar semantics or legacy URL compatibility.

## Out of scope
Edge password-manager behaviour; user registration; redesign of sign-in; Reader sign-out; 0056–0058 identity renames; wholesale authentication replacement.

## Acceptance criteria
- [ ] Sign out is visible and accessible for authenticated Editor users, and not misleadingly available on sign-in screens.
- [ ] Active/unsaved edit handling and fragment-lock release are correct; failures give sensible feedback.
- [ ] Periodic and in-flight refresh cannot restore authentication after sign-out.
- [ ] Access token, refresh token and user/session metadata are cleared from the relevant client state and session storage.
- [ ] Protected routes require fresh authentication; a new sign-in works with appropriate navigation.
- [ ] Two-tab and duplicated-tab/session scenarios do not leak locks or unexpectedly sign out unrelated sessions.
- [ ] Local browser acceptance checks pass under `local-published-smoke`, using the existing Windows wrapper scripts.
- [ ] Reader primary navigation contains exactly one **Calendar** link to the calendar-year index on the Reader home/year/month pages; **About** and **Edit diaries** remain functional.
- [ ] Git revisions, tests, production state (if deployed), rollback and browser evidence are filed within this feature directory.
- [ ] User explicitly accepts the feature before formal closure.

## Change-control rules
Place all reports, test evidence and one-off scripts inside this feature directory. Do not close a step without verified evidence; perform closure directory move from outside the directory and close any Windows Explorer windows displaying it.
