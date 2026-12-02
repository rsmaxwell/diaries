# 0058 Step 2 implementation handoff

Baseline PASS 2026-12-02 09:02:38 UTC; Reader fast-forwarded to 15020e3 (README only). Private inventory keys confirmed 09:06 UTC. No compatibility redirects required. Existing passwords retained.

Source changes prepared; runtime verification and deployment not performed. Apply all three packages before testing. Do not deploy old Reader image with new environment contract. Publish new Editor and Reader images and update private inventory image tags before coordinated deployment. Preserve broker data volumes; never use compose down -v.

The generic roles/mosquitto role is outside the verified Diaries-specific broker path; its legacy account is not changed pending confirmation of consumers. Java package names remain unchanged. Historical change-control evidence is untouched.

ZIP overlays do not delete old files. Remove the exact obsolete paths in the corresponding removal lists after applying the packages. Review git status first. Do not remove other files. Reader README is newer than the export; update it in place rather than overwrite it.

Local ignored config/environments/local.env and external %USERPROFILE%/.diaries/pwfile.source.txt need coordinated name-only migration, with passwords preserved. Regenerate local password file using existing mosquitto-passwd.bat. Stop local stacks before changing credentials.

Production rollback: retain prior image tags and Git revisions (including encrypted inventory). Revert coordinated configuration and credentials together and redeploy using the existing wrapper; never delete persistent volumes. After successful cutover, remove stale rendered config/web/diaries-web.json on pluto only after verifying no container references it.
