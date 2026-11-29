# 0053-FEAT — Step 3 live historical navigation acceptance

Date: 2026-11-29
Status: **Development browser navigation accepted; production release and formal feature closure pending.**

## Evidence already accepted

- Calendar-year ownership and migration correctness: reused accepted 0054-FEAT closure evidence, without repeating migration tests.
- `diaries-web/scripts/windows/regression-tests.bat`: **PASS**, `BUILD SUCCESSFUL`, 2026-11-29 12:13:26 log; regression passed following the latest year-page label/button changes.
- Development Reader startup: HTTP listener on port **8080**, connected to local MQTT broker; retained projection replay completed.
- Calendar smoke at 2026-11-29 11:45 UTC: six of six endpoints returned HTTP 200 (`/health/ready`, `/`, `/1828`, `/1829`, `/1830/01`, `/1830/02`). Evidence: `evidence/step-03/20261129T114500Z-live-calendar-smoke.log`.
- The user confirmed year-scoped PREAMBLE content is visible for 1828 and 1829, accessed from year pages. EPILOGUE buttons are conditional on corresponding content; actual epilogue content was not separately confirmed.

## Live browser acceptance — user confirmation

The user explicitly confirmed on 2026-11-29 that **all four final Reader browser tests passed**:

1. January–February 1830 historical-date navigation across the physical Diary boundary.
2. Opening an individual historical entry and returning to the complete month.
3. Direct individual-entry URL reload and browser Back/Forward navigation.
4. Legacy physical-Diary URL redirect/compatibility behaviour.

Additional manuscript viewer and month selection usability had previously been accepted in this feature conversation. No additional live browser checks are required simply to restate these accepted findings.

## Revision evidence

- Latest committed Reader revision reported: `3e40b85a225eb690c4687422fd33e6a934bb84e2`.
- Latest committed parent revision reported: `9d9fae4`.
- Client and Responder unchanged in this increment.
- The two files originally provided with this acceptance step (`tools/step3-live-calendar-smoke.sh` and this report) remained untracked after the parent commit; stage them as part of the final evidence commit.

## Outstanding release/closure

- Capture any deployment-specific target/version/rollback information and perform production release only with approval.
- Verify production deployment and capture evidence before seeking formal feature closure.
- Do not mark the complete Step 3 or feature CLOSED based solely on the development-browser acceptance.
