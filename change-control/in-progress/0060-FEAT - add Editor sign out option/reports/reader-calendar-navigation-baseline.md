# 0060-FEAT — Reader duplicate Calendar navigation baseline

**Source inspected:** `diaries-sources-20261204-174740.zip` supplied on 2026-12-04.

**User observation:** Two clickable **Calendar** text links in the Reader's top-right navigation.

**Root cause (source review):** `diaries-reader/src/main/resources/templates/layouts/base.peb` includes a `{{ yearsUrl }}` Calendar anchor immediately followed by a `{{ diariesUrl }}` Calendar anchor. `WebServer.commonModel()` currently assigns both properties the Reader root path (`urls.path("/")`, `urls.diaries()`), making the second link redundant.

**Minimal correction:** Remove only `<a href="{{ diariesUrl }}">Calendar</a>` from the shared layout. Keep the `yearsUrl` Calendar anchor; preserve About and Edit diaries; do not change HTTP routes or backend state.

**Regression check added:** Reader `WebServerTest` asserts exactly one primary-navigation Calendar anchor at the Reader index, year, and month paths, with About and Edit diaries still present.

**Rollback:** Reapply the single deleted template anchor and revert the new regression test, if needed; the patch is isolated to `diaries-reader`.

**Verification outstanding:** Check actual Windows checkout revisions and dirty state before applying. Execute `:diaries-reader:test` using the parent Gradle wrapper, and browser-check local published-smoke and production after deployment. This source-bundle review does **not** assert that tests, deployment or browser verification have occurred.
