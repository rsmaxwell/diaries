# 0066-DEF — Correct Fragment page resolution during sequence normalisation publication

## Type
Defect

## Status
In progress — investigation initiated during 0064; implementation not started.

## Priority
High — normal Editor operations may commit changes but fail to publish all affected retained objects. Production occurrence is not yet verified.

## Opened
2026-12-03

## Summary and background
During 0064 full Responder regression testing with disposable PostgreSQL 18 and Mosquitto, two ImageWiringIntegrationTest methods failed when publishing normalised fragments with marquees. The current published-smoke schema was exported without data and restored into disposable databases; synthetic chronology was inserted. No production data was modified. The 0064 manifest cannot establish payload correctness solely from counts, so this defect is relevant to readiness and retained consistency even though it appears to predate 0064.

## Observed behaviour
- `imageFragmentDatabaseLifecycleWithRealRetainedTopics` fails at line 585 during DeleteFragment publication.
- `liveImageFragmentRpcAndRestartReplay` fails at line 218: updateFragment returns status 500 instead of 200 after reordering three affected fragments.
- Both paths throw `IllegalArgumentException: Marquee page must equal its Fragment page` in Marquee.java:46, called by DiaryContext.resolveFragmentState:246 and FragmentSequenceNormaliser.publish:186.
- UpdateFragment:183 and DeleteFragment:110 publish after their database transaction commits. The live RPC trace shows one affected fragment published before the exception, creating a risk of partially updated retained state. Exact final retained/database divergence was not measured in this run.

## Expected behaviour
All affected surviving fragments are reconstructed with the correct Page and associated Marquee, and their committed sequences, versions, dates, image references and ownership are published consistently. Successful operations return success only when their publication contract is satisfied. Invalid ownership remains rejected. Annual fragments without a Page remain supported. Publication failure must not silently advertise a complete consistent state; coordinate with 0064 failure and recovery semantics.

## Analysis
The original source bundle contains the suspected causal path: normaliseDate constructs a Fragment from a DTO, retaining persistedPageId without populating Page. publish passes it to resolveFragmentState, which resolves the Image and obtains a MarqueeDBDTO, then constructs a Marquee using that Fragment. The Marquee constructor checks for a non-null Fragment and Page, rather than comparing two page IDs as its message suggests. Resolve the actual Page from persisted ownership, or reconstruct the committed state through an existing appropriate resolution path; select the smallest coherent design after inspecting all call sites. Do not bypass ownership validation or manufacture a Page. Confirm this is a pre-existing defect using the unchanged baseline before attributing it conclusively to earlier work. Review related annual and creation paths and transaction boundaries; do not introduce a broad persistence rewrite.

## Reproduction
Use the original Responder revision `de71077144539e2002d8f23f525edef4fab611bb` in an isolated checkout or worktree, preserving the active 0064 checkout and uncommitted changes. Verify parent revision, submodule status and branch; parent baseline recorded during 0064 was `cf94c245486270c8752e7b69dc4fdfdf2cd42d53`. Use an independent Gradle output/cache arrangement as necessary. Use disposable PostgreSQL 18 and Mosquitto, random loopback ports, schema-only export from local published-smoke and synthetic data (one diary, page, dated TEXT fragment and marquee; zero images/persons). Never run destructive tests against the published-smoke or production databases. Run the two named methods with existing Gradle tooling and `DIARIES_IMAGE_WIRING_TEST_URL` / `DIARIES_IMAGE_MQTT_TEST_URL`. Capture full exception, database rows and retained topic state. Establish a deterministic regression for mixed IMAGE/TEXT chronology and surviving marquees. The baseline reproduction is outstanding.

## Evidence
See `reports/initial-analysis.md` for the redacted diagnostic extract and provenance. Full terminal transcripts supplied on 2026-12-03: note(20261203-145730).txt and note(20261203-145919).txt. Full suite: 383 tests, 375 passed, 7 failed, 1 skipped. Five failures due to missing mandatory Fragment placement are separate test-maintenance work in 0064; the browser integration skip requires a browser fixture. Do not interpret these as seven failures caused by 0066.

## Scope and dependencies
- Responder FragmentSequenceNormaliser, DiaryContext, Fragment/Marquee model and relevant handlers; inspect repository/DTO resolution and all publication call sites.
- Preserve existing locking, versioning, transaction semantics, canonical/date topics, marquee ownership and image references. Check 0064 manifest counts against actual canonical membership and committed payloads separately.
- Coordinate implementation and regression testing with 0064; keep source changes and evidence attributable to each defect. Do not deploy 0064 until 0066 is resolved and combined validation succeeds.
- No database migration, Editor/Reader contract change, Flyway/Spring Boot conversion (0065), unrelated infrastructure or pipeline changes anticipated. Any scope expansion requires review.

## Implementation steps
See `IMPLEMENTATION-STEPS.md`.

## Acceptance criteria
- [ ] Reproduce the failure against unchanged baseline, or document why that is not possible and provide a deterministic failing regression.
- [ ] Correct Page resolution from authoritative committed ownership; preserve validation and improve exception diagnostic without weakening invariants.
- [ ] Verify create, reorder, move date and delete with surviving TEXT/IMAGE fragments with and without marquees; include multiple pages and annual fragments as appropriate.
- [ ] Verify final DB sequence/version/ownership, canonical and date publications, old-date removal, marquee/image references, and late-subscriber replay; no partial success masked by manifest count equality.
- [ ] Assess failure after commit and recovery with 0064; preserve correct RPC status and explicit recovery behaviour. Document residual limitations and do not claim atomic multi-topic MQTT transactions.
- [ ] Both original failing methods pass without removing assertions; focused regression and full Responder tests pass, with any skips explicitly dispositioned. Coordinate five placement test corrections separately.
- [ ] Combined 0064 local Docker and Editor/Reader acceptance pass; review commits, deployment and rollback, record evidence and obtain approval before production rollout and formal closure.

## Validation and Git references
Pending. No fix commits or production changes authorised by this record. Baseline revision is not a fix revision.

## Deployment and rollback
Coordinate with 0064. Preserve known-good image tags, configuration and recovery point. Roll back using the existing deployment workflow with compatible Reader/Responder/ACL/config combinations. Reconcile retained state after rollback and verify database/Reader consistency. No schema rollback is anticipated for 0066.

## Completion summary
Pending.
