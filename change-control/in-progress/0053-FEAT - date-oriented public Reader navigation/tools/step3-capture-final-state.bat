@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem 0053-FEAT Step 3: capture read-only Windows source state.
rem Run from any Windows Command Prompt directory.
rem This script does not move or rename the feature directory.
for %%I in ("%~dp0..\..\..\..") do set "REPO=%%~fI"
set "FEATURE=%REPO%\change-control\in-progress\0053-FEAT - date-oriented public Reader navigation"
set "EVIDENCE=%FEATURE%\evidence\step-03"
set "LOG=%EVIDENCE%\final-git-state.log"

if not exist "%REPO%\.git" (
  echo FAIL: parent Git checkout not found: "%REPO%"
  exit /b 1
)
if not exist "%REPO%\diaries-web\scripts\windows\regression-tests.bat" (
  echo FAIL: Reader regression-tests.bat not found
  exit /b 1
)
if not exist "%EVIDENCE%" mkdir "%EVIDENCE%"
if errorlevel 1 (
  echo FAIL: could not create evidence directory
  exit /b 1
)

rem A subroutine avoids CMD's nested-parentheses parsing pitfalls in
rem redirected blocks, while propagating individual Git command failures.
call :capture > "%LOG%" 2>&1
if errorlevel 1 (
  type "%LOG%"
  echo FAIL: Git source-state capture encountered an error
  exit /b 1
)
type "%LOG%"
echo.
echo PASS: source-state evidence captured to:
echo "%LOG%"
exit /b 0

:capture
echo 0053-FEAT Step 3 - Windows source state
echo Repo: %REPO%
echo Local date/time: %DATE% %TIME%
echo.
echo === Parent branch and revision ===
git -C "%REPO%" branch --show-current || exit /b 1
git -C "%REPO%" rev-parse HEAD || exit /b 1
echo.
echo === Parent status ===
git -C "%REPO%" status --short || exit /b 1
echo.
echo === Submodule pointers ===
git -C "%REPO%" submodule status || exit /b 1
echo.
echo === Reader revision and status ===
git -C "%REPO%\diaries-web" branch --show-current || exit /b 1
git -C "%REPO%\diaries-web" rev-parse HEAD || exit /b 1
git -C "%REPO%\diaries-web" status --short || exit /b 1
echo.
echo === Client and Responder status ===
git -C "%REPO%\diaries-client" status --short || exit /b 1
git -C "%REPO%\diaries-responder" status --short || exit /b 1
exit /b 0
