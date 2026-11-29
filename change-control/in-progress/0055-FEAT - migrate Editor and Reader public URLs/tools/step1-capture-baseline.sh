#!/usr/bin/env bash
# 0055 Step 1 — read-only source and deployment baseline. Run from Windows Cygwin repo root.
# No set -e in interactive shell; script itself runs in a child Bash process.
set -uo pipefail
feature='change-control/in-progress/0055-FEAT - migrate Editor and Reader public URLs'
if [[ $(git rev-parse --is-inside-work-tree 2>/dev/null) != true ]] || [[ -n $(git rev-parse --show-prefix 2>/dev/null) ]]; then
  printf 'FAIL: run from Diaries parent repository root (Windows Cygwin).\n' >&2; exit 1
fi
mkdir -p "$feature/evidence/step-01" || exit 1
stamp=$(date -u +%Y%m%dT%H%M%SZ)
log="$feature/evidence/step-01/${stamp}-url-migration-baseline.log"
failed=0
capture() { printf '\n=== %s ===\n' "$1"; shift; "$@" || { rc=$?; printf 'FAIL: section exit=%s\n' "$rc"; failed=1; }; }
{
  printf '0055-FEAT Step 1 read-only baseline UTC=%s\n' "$stamp"
  capture 'Windows parent branch/revision/status' bash -c 'git branch --show-current; git rev-parse HEAD; git status --short; git remote -v'
  capture 'Submodules' git submodule status
  capture 'Reader state' bash -c 'git -C diaries-web status -sb; git -C diaries-web rev-parse HEAD'
  capture 'Editor state' bash -c 'git -C diaries-client status -sb; git -C diaries-client rev-parse HEAD'
  capture 'Windows URL references (scoped)' bash -c 'grep -n "baseHref" diaries-client/angular.json; grep -nE "/diaries(/|\x22)|/diaries-web" diaries-client/scripts/files/nginx.conf diaries-client/scripts/files/Dockerfile compose.local-published-smoke.yaml diaries-web/config/diaries-web.docker.json 2>/dev/null || true'
  capture 'mango Ansible controller and Playbooks (read only)' ssh mango 'bash -s' <<'REMOTE'
cd /home/richard/ansible-controller || exit 1
printf 'Controller: '; git rev-parse HEAD
git status --short
git submodule status
printf 'Playbooks: '; git -C playbooks rev-parse HEAD
git -C playbooks status --short
printf 'Configured images and URL-related templates:\n'
grep -nE 'diaries_(client|web)_image_tag' playbooks/roles/diaries/defaults/main.yaml || true
grep -nE 'location /diaries|location /diaries-web|basePath|publicBaseUrl' playbooks/roles/diaries/templates/config/nginx/shared/diaries.conf.j2 playbooks/roles/diaries/templates/config/web/diaries-web.json.j2 || true
REMOTE
  capture 'pluto running images / Compose / HTTP (read only)' ssh pluto 'bash -s' <<'REMOTE'
cd /home/richard/projects/diaries || exit 1
printf 'Compose service images:\n'
docker compose --file compose.yaml --env-file .env config --images || exit 1
printf 'Running service state:\n'
docker compose --file compose.yaml --env-file .env ps || exit 1
printf 'Reader container:\n'
docker inspect diaries-web --format '{{.Config.Image}} | {{.State.Status}} | {{if .State.Health}}{{.State.Health.Status}}{{end}}' || exit 1
printf 'Editor container:\n'
docker inspect diaries-client --format '{{.Config.Image}} | {{.State.Status}} | {{if .State.Health}}{{.State.Health.Status}}{{end}}' || exit 1
printf 'Public HTTP headers (not assertions):\n'
for path in /diaries/ /diaries-web/ /diaries/1830/01 /diaries-web/1830/01 /diaries-editor/; do
  printf 'URL %s\n' "$path"
  curl --silent --show-error --max-time 10 -I "https://pluto.rsmaxwell.co.uk${path}" | head -n 12 || true
done
REMOTE
  if ((failed)); then printf '\nRESULT: FAIL — see sections above\n'; else printf '\nRESULT: PASS — source/state capture successful; Step 1 design gate still OPEN\n'; fi
} > "$log" 2>&1
cat "$log"
if ((failed)); then exit 1; fi
