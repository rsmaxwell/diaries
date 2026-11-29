#!/usr/bin/env bash
# 0055 Step 2 static source-contract checks. Run from Diaries repository root.
# This checks the local source and the supplied Playbooks checkout (optional argument).
PREFIX="$(git rev-parse --show-prefix 2>/dev/null)" || exit 1
if [ -n "$PREFIX" ]; then echo "FAIL: run from the Diaries repository root"; exit 1; fi
fail=0
check() { if grep -Fq -- "$2" "$1"; then printf 'PASS %s : %s\n' "$1" "$2"; else printf 'FAIL %s : missing %s\n' "$1" "$2"; fail=1; fi; }
check diaries-client/angular.json '"baseHref": "/diaries-editor/"'
check diaries-client/scripts/files/Dockerfile '/usr/share/nginx/html/diaries-editor/'
check diaries-client/scripts/files/nginx.conf 'location /diaries-editor/'
check compose.local-published-smoke.yaml 'http://localhost:8080/diaries-editor/'
check diaries-web/src/main/resources/templates/layouts/base.peb 'href="/diaries-editor/"'
if [ -n "${1:-}" ]; then
  PB="$1"
  check "$PB/roles/diaries/templates/config/web/diaries-web.json.j2" '"basePath": "/diaries"'
  check "$PB/roles/diaries/templates/compose.yaml.j2" 'http://localhost:8082/diaries/health/ready'
  check "$PB/roles/diaries/templates/config/nginx/shared/diaries.conf.j2" 'location /diaries-editor/'
  check "$PB/roles/diaries/templates/config/nginx/shared/diaries.conf.j2" 'location /diaries/'
fi
if [ "$fail" -ne 0 ]; then echo 'FAIL: source contract'; exit 1; fi
echo 'PASS: source contract (not a substitute for builds, nginx -t or browser tests)'
