# 0055 Step 2 — Reader local URL correction

The 2026-11-29 source bundle predates the applied 0055 Step 2 edits. This package therefore ships a **guarded one-off editing tool** rather than overwriting current tracked source files. It edits only expected patterns and preserves existing changes. Run from the Diaries repository root in **Windows Cygwin Bash**:

```bash
cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
python3 'change-control/in-progress/0055-FEAT - migrate Editor and Reader public URLs/tools/step2-fix-local-reader-routing.py'
git diff --check
git -C diaries-web diff --check
git diff -- compose.local-published-smoke.yaml compose.local-docker-build.yaml
git -C diaries-web diff -- config/diaries-web.docker.json src/main/java/com/rsmaxwell/diaries/web/http/WebServer.java src/main/resources/templates/layouts/base.peb
```

Effect: Reader Docker basePath `/diaries`; same internal health paths in both Compose files; absolute Editor link for local 8082->8080 through `DIARIES_EDITOR_PUBLIC_URL` environment variable, with production default `/diaries-editor/`. The Reader `publicBaseUrl` stays `http://localhost:8082` to avoid duplicating `/diaries` in canonical URLs. Production Playbooks unchanged.

**Important:** `WebServer.java` and Pebble template modifications require a **new Reader Docker image** from a newly pinned, pushed Reader submodule/parent revision. Merely restarting published-smoke with image 16 will not show the link fix. The Docker config and Compose edits apply on stack restart. Do not rebuild Editor.

Marquee: the current `diaries.js` already renders clickable targets and derives canonical fragment URLs using `SiteUrls` basePath. First retest after correcting `/diaries`; if the problem persists, capture the target's `data-fragment-url` and browser Console errors before changing unrelated pointer/selection behaviour.

Test local stack after new Reader publication: Editor `http://localhost:8080/diaries-editor/diaries`; Reader `http://localhost:8082/diaries/`; Reader 'Edit diaries' link should point to Editor port 8080; cross-day 'other' marquee should navigate to `/diaries/YYYY/MM/DD/fragmentId`.

No changes to production until integrated browser acceptance and the production Nginx contract have passed.
