# 0053-FEAT — Step 2 HTTP/MQTT test regression correction (29 November 2026)

## Evidence received

Windows Gradle `:diaries-web:test :diaries-web:build` compiled production and test Java, then ran 151 tests: 142 passed, 9 failed. The previously reported duplicate test-method compile error is resolved.

## Faults addressed

1. Specific HTTP routes were registered after generic `/{year}` or `/{year}/{month}` routes, permitting calendar handlers to intercept readiness, annual sections, and legacy provenance URLs. Register specific operational, compatibility, and provenance paths before the calendar patterns.
2. Two existing MQTT integration test classes still requested physical-Diary URLs and asserted a rendered body, despite the approved calendar-only canonical URL contract in which those URLs redirect. Point the content assertions at the historical entry date and preserve legacy redirect coverage in `WebServerTest`.
3. Keep production routes and HTTP readiness semantics unchanged except for fixing the registration precedence. No database, MQTT, Responder, Client or Playbooks changes.

## Validation and acceptance

Static route-order and fixture-date checks completed. Full Gradle runtime verification is **PENDING** on Windows. These changes are a reasoned correction based on the failing test names/lines and the source, not evidence that all nine tests have passed. Capture the full test report if anything remains failing.

## Command — Windows Cygwin

```bash
cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
./gradlew :diaries-web:test :diaries-web:build --console=plain
```
