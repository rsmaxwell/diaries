# 0058 local functional acceptance — 2026-12-02

## Evidence accepted from operator reports

- Local Docker build succeeded for Editor, Reader and Responder; Reader Gradle test task completed.
- All five containers reported healthy in status.bat output (11:09).
- Local broker uses diaries-editor and diaries-reader accounts; Editor source, running container and HTTP-served configuration agree on renamed username and client ID.
- Initial browser MQTT connections rejected with reason code 135. InPrivate sign-in succeeded; disabling cache and refreshing normal Edge resolved the issue independently on 127.0.0.1 and localhost. Operator confirmed both fixes. Disable cache was unticked for normal operation.
- Operator explicitly confirmed all seven remaining browser checks passed: Editor fragment editing and saving; fragment unlocking; Reader calendar navigation; text and image display; Editor changes reflected in Reader; original fragment content restored; obsolete /diaries-web/ URL rejected.

## Follow-up before publication

Add no-store to the exact Editor runtime configuration route in the shared Editor image. Use a fresh query parameter for initial runtime configuration fetch to bypass previously cached copies; preserve in-memory caching and pending request deduplication. Standardise local Docker public Editor, Reader and responder URLs on 127.0.0.1; leave internal container hostnames and health checks alone. Production reverse proxy forwards upstream responses and does not require a duplicate header in the inspected template; verify actual production headers after deployment.

Targeted acceptance still required: rebuild via normal wrapper; verify runtime config response Cache-Control: no-store; confirm normal browser sign-in and Reader Edit diaries link uses 127.0.0.1, and Reader images display. Verify the published image and production response after deployment. No full repeat of the accepted functional checks unless a regression is discovered.

The failed MQTT client reconnection lifecycle is a separate defect candidate. No change to credentials, database or MQTT storage is included in the follow-up.

Step 3 remains OPEN: publication, published-image smoke, production deployment and acceptance are outstanding. This report records operator-confirmed results, not independent execution by the assistant.
