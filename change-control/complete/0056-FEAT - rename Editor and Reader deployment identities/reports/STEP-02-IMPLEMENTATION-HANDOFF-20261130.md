# Step 2 — implementation handoff (2026-11-30)

Status: **prepared, not applied or deployed**. Based on 2026-11-30 08:30 source bundles; Playbooks tidy-up commit `686e3c8d` is newer than the bundle. Reconcile changes with actual clean checkout before applying.

## Contract

Images: `rsmaxwell/diaries-editor` and `rsmaxwell/diaries-reader`. Compose services and containers: `diaries-editor` and `diaries-reader`. URLs remain `/diaries-editor/` and `/diaries/`. Preserve source directories, pipeline job names and MQTT credentials/IDs until 0057/0058. Responder, PostgreSQL and Mosquitto untouched.

## Implementation files

Three independent ZIPs: Diaries parent checkout, Playbooks checkout, and client pipeline checkout. Apply by comparison using Beyond Compare. Files not included are unchanged. In particular local-published-smoke `set-env.bat` is site-specific and deliberately not overwritten; scripts accept both new and existing tag variables. Do not apply old image tags to new image names: publish new image tags before enabling production deployment.

**Reader pipeline source is absent from the uploaded bundle.** Its Jenkinsfile must be inspected and changed to publish `rsmaxwell/diaries-reader` before either production or published-smoke transition. The existing reader pipeline job name stays unchanged. No new reader artifact is claimed as built.

## Critical deployment preconditions

1. Verify Windows parent and submodule Git status; Playbooks HEAD `686e3c8d`, `git status --short`, deployment inventory overrides, and Jenkins publisher jobs. Source bundle may be older than HEAD.
2. Ensure both newly named images exist and record immutable digests. Do not change production image defaults/tags to an old image version unless that exact tag has been pushed under the new repository.
3. For deployment, remove/recreate only former stateless Editor/Reader Compose services via the standard stack workflow; preserve database, broker, responder and volume names. Confirm Nginx upstream changes activate in the same maintenance operation (start/reload nginx after services are healthy).
4. Validate both HTTP URLs, browser calendar/deep links and MQTT Reader projection; compare container count and volume mounts before/after. Capture rollback Compose/Nginx/image references in feature evidence.
5. Run consolidated regression after changes are applied, not before; report actual outcomes.

## Follow-up

The step is **OPEN**, and there has been no build, publication or deployment. Obtain current reader-pipeline Jenkinsfile and current Git/Playbooks state before finalizing the integrated change.
