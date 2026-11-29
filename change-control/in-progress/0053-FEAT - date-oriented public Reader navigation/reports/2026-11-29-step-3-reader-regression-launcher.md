# 0053-FEAT — Windows Reader regression launcher

## Purpose
Align the Reader Windows developer workflow with the existing `diaries-client/scripts/windows/regression-tests.bat`.

## Implementation
Added `diaries-web/scripts/windows/regression-tests.bat`. The new script:

- Locates the Diaries parent checkout independently of the invoking current directory.
- Requires `gradlew.bat` in the parent project.
- Runs `:diaries-web:test :diaries-web:build --console=plain` in one Gradle invocation, without an unnecessary clean.
- Displays a clear PASS or FAIL message and preserves Gradle's nonzero exit status.
- Does not start the Reader or require the MQTT runtime credentials.

`run-web.bat` remains unchanged: its `installDist` task builds and starts the Reader but does **not** run regression tests.

## Invocation
From Windows Command Prompt:

```bat
cd /d C:\Users\Richard\git\github.com\rsmaxwell\diaries-application\diaries\diaries-web\scripts\windows
regression-tests.bat
```

## Verification
Static review completed. Actual Windows execution pending. Record terminal output in the feature's `evidence/step-03` directory if needed for final feature acceptance.
