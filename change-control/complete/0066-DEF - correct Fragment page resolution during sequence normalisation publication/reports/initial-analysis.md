# Initial analysis — 2026-12-03

## Evidence provenance
Terminal transcripts note(20261203-145730).txt (full regression, lines 235–312) and note(20261203-145919).txt (stack traces lines 35–42 and 89–94; RPC diagnostic lines 698–729). Source: diaries-sources-20261203-085844.zip, original Responder source; active baseline revision reported as de71077144539e2002d8f23f525edef4fab611bb. Source observations are not a completed baseline execution.

## Redacted stack extract
```text
java.lang.IllegalArgumentException: Marquee page must equal its Fragment page
  at model.Marquee.<init>(Marquee.java:46)
  at utilities.DiaryContext.resolveFragmentState(DiaryContext.java:246)
  at utilities.FragmentSequenceNormaliser.publish(FragmentSequenceNormaliser.java:186)
  at handlers.DeleteFragment.handleRequest(DeleteFragment.java:110)
  at ImageWiringIntegrationTest.imageFragmentDatabaseLifecycleWithRealRetainedTopics(ImageWiringIntegrationTest.java:585)
```
The live RPC path substitutes UpdateFragment.handleRequest:183; the test assertion at line 218 receives 500 instead of 200. Logs show an update and three updateSequence calls, followed by publication of one survivor and then the exception. The original handlers commit before publishing. Actual final retained snapshot was not captured.

## Source findings
- FragmentSequenceNormaliser.publish resolves each Fragment through DiaryContext.resolveFragmentState before publishing a FragmentPublishDTO.
- normaliseDate builds Fragment from DTO; persisted Page ID does not imply a populated Page object.
- resolveFragmentState resolves Image, obtains a marquee by fragment and constructs Marquee from Fragment and DTO.
- Marquee constructor requires populated Fragment Page; the message suggests a comparison not performed by that check.

Hypothesis: missing Page hydration in reconstructed normalised survivors. Confirm on unmodified baseline and determine correct resolution method. Do not infer corrupt database ownership from this exception alone.

## Separate failures
Five test builders omit placement; PostgreSQL correctly rejects NULL placement. Repair test construction in 0064, not database constraints. Browser test skipped because fixture disabled. Full regression 383/375 passed/7 failed/1 skipped; only two failures presently attributed to 0066. No production reproduction, fix or deployment yet.
