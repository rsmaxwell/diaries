# 0053-FEAT — Step 2 calendar-only implementation status

Date: 2026-11-29

**Step 1 CLOSED. Step 2 IN PROGRESS. Step 3 OPEN.**

## Source and change control

Based on the newly uploaded `diaries-sources-20261129-073732.zip`, which contains the calendar-only feature specification. This is a source export, not a verified live Git checkout. The last verified Windows parent/submodule revisions remain in the Step 1 evidence. Operator must inspect Windows branch, revision, dirty changes and submodule pointers before applying.

This package deliberately supersedes the previous 2026-11-28 *hybrid* Reader ZIP. Apply only the calendar-only ZIP. No application files outside `diaries-web` changed; no database, MQTT, Client, Responder or Playbooks changes are required.

## Implementation

- Historical date (`FragmentItem.date()`) determines ordered calendar years, months, days and per-fragment URL; explicit annual PREAMBLE/EPILOGUE fragments belong to their calendar year, including annual-only years.
- Public canonical browse paths under the Reader mount: `/`, `/{YYYY}`, `/{YYYY}/{MM}`, `/{YYYY}/{MM}/{DD}`, `/{YYYY}/{MM}/{DD}/{fragmentId}`, `/{YYYY}/preamble`, `/{YYYY}/epilogue`.
- The projection is rebuilt and published as an immutable `ProjectionSnapshot`; monthly chronology is stable across source Diaries and Pages; dates with multiple sources remain grouped together.
- The original scan viewer retains true Page/Diary IDs as provenance. A dedicated `/source/{diaryId}/{pageId}` link opens original-source context, *not* a public browse hierarchy.
- Legacy physical-Diary month, day, index and fragment routes redirect to the corresponding date-based address when possible. Legacy single-date Page URLs redirect to a calendar fragment; multi-date pages remain a narrow provenance view rather than guessing an entry date.
- Existing sanitisation, source-image controls, image-state handling, readiness, cache and Content Security Policy infrastructure reused.
- Month/day navigation uses normal links across historical dates, ensuring Back/Forward restores the right historical selection. Within a day, fragment changes use browser history without a full reload. Previous/next fragment URLs follow global calendar chronology even across source volumes.
- Updated focused projection and HTTP regression tests cover chronology, annual-only years, date/fragment lookup, source provenance, mixed media, legacy URLs and GET/HEAD/405/404/503 behaviour.

## Verification boundary

Source and package inspection completed; no Gradle build or Java test success is claimed. In this offline execution environment `./gradlew :diaries-web:compileJava --offline` attempted to download Gradle 9.6.1 and failed with `java.net.UnknownHostException: services.gradle.org`. The Windows build and consolidated tests, plus development Reader browser acceptance, must run before Step 2 can be CLOSED. There has been no development or production deployment.

After applying ZIP on the Windows working copy, run from the Diaries root in a **Windows Cygwin Bash terminal**:

```bash
pwd
git branch --show-current
git rev-parse HEAD
git status --short
git submodule status
for sub in diaries-web diaries-client diaries-responder; do
  printf '\n--- %s ---\n' "$sub"
  git -C "$sub" branch --show-current
  git -C "$sub" rev-parse HEAD
  git -C "$sub" status --short
done
./gradlew :diaries-web:test :diaries-web:build --console=plain
```

Capture output and any fixes under `evidence/step-03/`, preserving existing local modifications. Do not deploy to production without authorisation.
