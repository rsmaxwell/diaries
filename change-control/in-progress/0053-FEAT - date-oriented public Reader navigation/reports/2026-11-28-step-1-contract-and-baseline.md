# 0053-FEAT — Step 1 contract and source baseline (28 November 2026)

**State:** Step 1 STARTED, **OPEN**. This report records source inspection and proposed implementation decisions. Live checkout/runtime/retained-data verification remains pending. No production deployment or acceptance is claimed.

## Reviewed inputs and limits

- User-supplied `diaries-sources-20261128-195236.zip` (SHA-256 `ee011c3aeff1d7c144bf728d529fe8f23196b3535d6257453e277dac65e75e07`), extracted for read-only examination.
- Its 0053 README, implementation steps and source review dated 27 November; source for the parent, `diaries-web`, `diaries-client` and `diaries-responder`.
- This ZIP contains **no Git administrative metadata**, so Windows branch, commit, dirty files, superproject submodule pins and controller deployment versions cannot be inferred from it. A new source-hash manifest accompanies this report; compare it with the actual Windows checkout using the provided baseline script.
- The 0054 completion recorded in 0053 documentation is accepted as the prerequisite decision. Source code visibly implements 0054 ownership, but running application and retained-MQTT state have **not** been checked here.

## Post-0054 source-contract confirmation

1. Responder `FragmentOwnership.requireValid` requires DATED Page/Diary and a real date; PREAMBLE and EPILOGUE require a year but **no** Page, Diary, Marquee, month or day. Responder `FragmentPublishDTO` publishes canonical `diaries/fragments/{id}` payloads and also year-specific convenience topics `diaries/years/{year}/{placement}/{id}` for annual fragments (DATED convenience topic `diaries/dates/...`). No source-Diary provenance field is published on annual fragments.
2. `diaries-web.model.FragmentItem` enforces the same year-only annual shape. The Reader's `ProjectionSnapshot` already collects annual fragments by `(year, placement)` using `DiaryYearPlacementKey`; it collects DATED content after resolving `pageId → Page → Diary`. `annualFragments(long diaryId, int year, placement)` retains a misleading unused diaryId parameter: its implementation ignores that ID. Step 2 must make the API year-only and update its callers.
3. Reader `TopicParser.canonicalFilters()` consumes **five** canonical retained entity families: Diary, Page, Fragment, Marquee, Image. It does **not** need to subscribe to the extra annual convenience topic family; do not introduce a new MQTT contract in 0053. The existing staged, atomic replay and readiness lifecycle must remain intact.
4. Reader `WebServer` still routes `/` and `/diaries` to the physical-Diary index; its month view is scoped to one Diary and its Previous/Next month controls use `monthsForDiary(diaryId)`. The missing calendar navigation is therefore a Reader-only projection and HTTP/rendering change.
5. **Important pre-existing mismatch:** physical-month rendering currently obtains global annual fragments via `annualFragments(diaryId, year, ...)` on each Diary's first/last month for a year, and passes a physical Diary to annual HTML sanitisation. Since ownership is now year-only, this can repeat annual content across Diaries and incorrectly imply physical ownership. Step 2 should show annual content on the year overview **once**, and remove the automatic annual insertion from physical-month views, linking those views to the proper year overview instead. No invented physical provenance or Diary-derived base URL is allowed for annual legacy embedded media.
6. No per-fragment Reader publication/visibility boolean exists. A *published month* means a month with valid DATED fragments in the currently ready retained projection. Projection unavailable/replaying = HTTP 503; absent year/month/content = HTTP 404.

## Frozen Reader navigation and display rules for Step 2

| Route | Meaning |
| --- | --- |
| `/` | Main landing page: available calendar years, ascending (oldest to newest) |
| `/years/{year}` | Year overview with annual PREAMBLE(s), month links, annual EPILOGUE(s) in that order; annual-only years exist |
| `/years/{year}/{MM}` | Primary calendar-month Reader across all Diaries; zero-padded 2-digit month in canonical link |
| `/diaries` | Existing physical-Diary index, retained |
| `/diaries/{diaryId}` | Existing physical-Diary overview, retained |
| `/diaries/{diaryId}/{year}/{MM}` | Existing **Diary-scoped** month, including `?fragment=id#fragment-id`, retained without scope-changing redirects |
| `/diaries/{diaryId}/{year}/{MM}/{DD}` | Existing diary-scoped day redirect, retained |
| `/diaries/{diaryId}/pages/{pageId}` | Existing physical source-page view, retained |
| `/fragments/{fragmentId}` | DATED → canonical aggregated calendar month selection; annual → year overview anchor; unresolved → 404 |

The system's configured base path applies to **every** route. Redirect noncanonical month paths to their canonical two-digit form only where that is already the established HTTP behaviour; preserve working deep links and GET/HEAD behaviour. All navigation is GET/HEAD-only; do not introduce write endpoints or editor controls.

### Data selection and ordering

- Year eligibility: any year with at least one **resolved** DATED fragment, or at least one valid calendar-year-owned PREAMBLE/EPILOGUE fragment. Year index sorted ascending.
- Month eligibility: at least one resolved DATED fragment in that calendar `YearMonth` from any Diary. No fabricated empty months; an annual-only year has a year URL but its month URLs return 404.
- Calendar DATED order: `(LocalDate, Diary.sequence, Diary.id, Page.sequence, Page.id, Fragment.sequence, Fragment.id)` with numeric sequence comparison. No deduplication by text or date. Preserve every resolved fragment's actual Diary, Page and optional Marquee, with source page image/Marquee switching as selections change.
- Year PREAMBLE and EPILOGUE: each group `(Fragment.sequence, Fragment.id)` ascending; all preambles before month's entries, all epilogues after them in the **year overview**. No invented month/day, source Page, Marquee or ownership.
- Calendar Previous/Next month: traverse a global ascending list of months with DATED content, including Diary boundaries, skipping missing months. Physical archive Previous/Next stays Diary-scoped.
- Calendar DATED selection URL: `/years/{year}/{MM}?fragment={id}#fragment-{id}`. Preserve browser Back/Forward, query, fragment and source-scan updates. Annual selection URL: `/years/{year}#fragment-{id}` (year anchor, **no** scanned-page viewer selection). If a fragment selected on the wrong calendar month, canonicalise to its actual calendar month; physical route links may retain their original scoped form.
- Show the grounded physical Diary name and source-page link for DATED entries; **do not claim annual source-Diary provenance**, since 0054 retained payload does not record it.
- Annual TEXT/IMAGE: use the established sanitiser, safe catalogue image URL/links, and graceful unavailable-media state. Avoid making up a Diary-specific legacy file base for year-only annual HTML. Continue legacy MARQUEE and unknown type compatibility for DATED entries.
- `ProjectionSnapshot` remains an immutable, ready generation. Calendar index rebuilds on replay, updates and tombstones; 503 during unready, 404 only for truly absent content. Keep ETag/CSP/cache/method semantics and responsive UI.

## Required Windows/runtime evidence before Step 1 closure

1. **Windows checkout:** From the Cygwin terminal in the actual Windows Diaries repository root, run `bash 'change-control/in-progress/0053-FEAT - date-oriented public Reader navigation/tools/step1-capture-windows-baseline.sh'`. It writes one timestamped text log under this feature's `evidence/step-01/`, covering parent and submodule branches, HEAD, status, `.gitmodules`, file hashes, plus an optional non-mutating local Reader readiness request. The script is safe to run in an interactive terminal because its execution is in a child Bash process. Do not run from a directory due to be renamed.
2. **Responder/Reader compatibility:** Record actual running development responder and Reader build revisions/tags. Do **not** assume the current production Reader or responder has already been deployed with 0054. Use the already-proven development stack rather than restarting/disrupting services unnecessarily.
3. **Retained MQTT check:** Using the development broker/MQTT Explorer, inspect canonical `diaries/fragments/+` payloads (and `diaries/pages/+`, `diaries/diaries/+` as needed) for sample 1828/1829 annual fragments and 1830 DATED fragments. Check year-only PREAMBLE/EPILOGUE have `diaryId=null`, `pageId=null`, `marqueeId=null`, `month=null`, `day=null`, `year` and `placement`, and that DATED Page ownership resolves to the expected physical Diary. The responder also emits annual convenience `diaries/years/{year}/{placement}/{id}` topics, but Reader consumes the canonical fragment topics. Record **fragment IDs, placement, year, Page and Diary IDs, and dates only** where possible; there is no need to export private diary texts or MQTT credentials.
4. **1830 split acceptance sample:** Verify January 1830 and February 1830 DATED fragments exist in the *current* development retained projection and identify their originating Diary IDs; if February is absent, record the actual present adjacent months and use synthetic test fixtures for the cross-volume transition. Verify presence/absence of 1828/1829 PREAMBLE/EPILOGUE and an annual-only test fixture.
5. When these outputs are reviewed and the contract accepted, mark Step 1 **CLOSED** in the feature files and proceed directly with the coherent Step 2 Reader implementation. No production deploy, no database migration, no repeated 0054 restore.

## Evidence status

- **PASS (source-only):** 0054 ownership structure aligns across Reader, responder and client; Reader remains read-only and physical-Diary-centric; navigation rules and legacy-route preservation are documented.
- **OPEN:** Windows Git/submodule baseline and actual source-hash correspondence; live development responder/Reader and retained data checks; formal Step 1 acceptance.
- **NOT RUN:** Build/unit/HTTP/MQTT tests, application changes, rollout, rollback, production deployment.
