# 0053-FEAT — Step 3 final acceptance handoff (29 November 2026)

## Scope and decision

The canonical Reader navigation is driven by the **date of the historical entry**, not physical Diary or Page IDs. Source Diary/Page/Marquee IDs remain internal metadata needed to render the real manuscript. 0054's accepted data ownership evidence is reused; do not repeat the migration.

## Evidence already reported and accepted

- `regression-tests.bat` ran from `diaries-web/scripts/windows`, with **BUILD SUCCESSFUL**, 15 tasks, and `PASS: All Diaries Reader regression checks` (user log `note(20261129-105436).txt`). That evidence predates subsequent presentation changes, notably the two marquee fit-margin adjustments.
- Synthetic browser workflow and page-aware Show all / Show current marquee behaviour were accepted by the user.
- Live Reader visual usability was accepted after revised marquee opacity, mode retention, removal of fragment source line, and heading changes, subject to confirming the most recent **5% fit margin**.
- Do not claim the post-5%-margin build/tests or remaining historical navigation checks passed until actually evidenced.

## Final outstanding checks

1. Confirm that **Show current** uses approximately 5% margin per side around the selected marquee, subject to the existing minimum zoom limit. **Show all** retains the prior all-page view and mode persists when selecting other regions.
2. Run the installed `diaries-web/scripts/windows/regression-tests.bat` once on the final source state. Save its output with the other Step 3 evidence. Do not confuse `run-web.bat`'s `installDist` build with the test suite.
3. Confirm the live calendar-year PREAMBLE/EPILOGUE for 1828 and 1829 and calendar traversal across January–February 1830, correct scanned Page when switching physical Diaries, and Open entry / Back to full month. Check direct entry URLs, browser Back/Forward, and one unambiguous legacy redirect. No 0054 MQTT migration retest required.
4. Run `tools/step3-capture-final-state.bat` from Windows Command Prompt to capture parent/submodule Git revisions and dirty-state evidence in `evidence/step-03/final-git-state.log`.
5. Record the final tests and user's explicit acceptance in this feature directory. Keep production deployment and formal closure as **separate approvals**. Do not move to `complete/` before formal closure.

## Status

Step 1 CLOSED. Step 2 implemented and previously tested. Step 3 **IN PROGRESS** until final regression and historical navigation acceptance. Production not approved. Formal feature closure not approved.
