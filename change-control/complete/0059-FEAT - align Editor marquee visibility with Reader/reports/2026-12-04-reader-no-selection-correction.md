# Reader no-selection correction — 2026-12-04

User approved matching Editor and Reader behaviour. Reader now derives effective Show all from absence of a current marquee, without overwriting session-storage preference. The display toggle is disabled without a current marquee; existing page-catalogue availability guard is retained. Mouse/keyboard selection and normal navigation continue to use existing handlers. No Editor files replaced.

Verification: JavaScript syntax checked with Node. Standalone browser regression fixture added under src/test/browser; it loads actual Reader JavaScript and checks nine conditions. Run over local HTTP to exercise native session storage. Container browser navigation is blocked by policy; native storage and full Reader regression/build remain to be verified on Windows. The fixture is not wired into Gradle. No production deployment performed.
