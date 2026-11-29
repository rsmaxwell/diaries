# 0053-FEAT — Development acceptance complete; production release handoff

2026-11-29

**Accepted:** Windows Reader regression, development HTTP smoke (6/6), year-scoped PREAMBLE access, January–February 1830 boundary, single entry ↔ whole month, direct links/Back/Forward, legacy redirects, and previously accepted manuscript viewer usability.

**Current committed source:** Reader `3e40b85a225eb690c4687422fd33e6a934bb84e2`, parent `9d9fae4`. Confirm the current checkout and publication image tags before deployment; do not assume hosts or Jenkins published images reflect these commits.

**Remaining actions:**
1. Commit the live-smoke tool and acceptance evidence under this feature directory.
2. Prepare a production release using existing publication/Jenkins/Playbooks procedures; identify pre-release deployed Reader image and rollback reference.
3. Obtain release authorisation, deploy, verify the production Reader and record resulting versions, tests and rollback evidence.
4. Request explicit formal feature closure before moving the directory to `change-control/complete/`.

**Scope:** No new Reader code or additional 0054 migration work is required by this acceptance note. Production deployment and formal closure remain not yet authorised.
