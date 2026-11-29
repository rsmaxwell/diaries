# 0053-FEAT — Step 3 Windows final-state evidence capture fix (29 November 2026)

## Evidence reviewed

- `note(20261129-112903).txt`: `regression-tests.bat` passed; Gradle build successful, 15 tasks, no failed tests.
- `note(20261129-113256).txt`: `step3-capture-final-state.bat` failed before writing the intended Git-state record with `: was unexpected at this time.`

## Cause

The original script used a parenthesised CMD output-redirection block containing an unescaped parenthesis in `echo Date/time (local): ...`. CMD parsed this as a block terminator.

## Correction

Use `call :capture` with redirection on the call rather than redirecting a parenthesised block. The subroutine runs each Git command with explicit error propagation, prints the captured output when successful or failing, and preserves the same output location under this feature's `evidence/step-03` directory. No application changes are included.

## Verification required

Run the corrected script in Windows Command Prompt. Record PASS and review the resulting Git statuses and submodule pointers. Do not repeat the successful Reader regression run solely for this script fix. Historical-navigation acceptance and any production/closure authorisation remain separate.
