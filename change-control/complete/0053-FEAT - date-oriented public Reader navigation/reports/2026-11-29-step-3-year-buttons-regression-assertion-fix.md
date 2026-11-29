# 0053-FEAT Step 3 — Repair overwritten Reader regression assertion

## Failure
The Windows `regression-tests.bat` run of 29 November 2026 at 12:07 compiled successfully but failed one of 152 tests: `WebServerTest.imageAndMarqueeRemainSafeAndSourceIdRemainsAvailable`, line 174.

## Root cause
The year-page month/annual-button change package supplied an older complete `WebServerTest.java` that restored the obsolete expectation that the Reader displays a `Show on source page` link. That visible action was deliberately removed from fragment transcripts earlier in Step 3.

## Correction
Restore the current assertion: the fragment HTML must include the image fallback and actual Page ID, but must **not** contain `Show on source page` or `fragment-provenance`. Preserve the year-page regression assertions added by the latest change packages. No production source change.

## Acceptance
Apply the corrected test file to `diaries-web`, then run `diaries-web/scripts/windows/regression-tests.bat` once. Record its actual result. This report does not mark the test suite passed.
