# 0053-FEAT — Step 2 test compilation correction (2026-11-29)

## Evidence

Windows Cygwin `./gradlew :diaries-web:test :diaries-web:build --console=plain` reached `:diaries-web:compileTestJava` after successful `compileJava`, `jar` and `shadowJar`, then failed with five test compilation errors.

## Root cause

`ProjectionServiceTest.java` contained two methods with the identical name `indexesYearLevelPreambleAndEpilogueWithoutAFalseMissingPageError`. The obsolete second method still called the pre-0053 `annualFragments(diaryId, year, placement)` API, whereas the calendar-only projection exposes `annualFragments(year, placement)`.

## Correction

Remove only the obsolete duplicate method. Retain the newer annual-ownership test, including its calendar index assertions. No production source changes.

## Verification

Static inspection: one annual test method remains and all obsolete three-argument `annualFragments` calls in this test are removed. Windows Gradle compile/test/build and browser verification remain pending.
