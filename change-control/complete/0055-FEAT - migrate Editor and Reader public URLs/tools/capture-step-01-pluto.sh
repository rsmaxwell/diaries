#!/usr/bin/env bash
# Read-only script; streamed from Windows via ssh pluto 'bash -s'.
printf 'Host: %s\nUTC: %s\n' "$(hostname)" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'User: %s\n' "$(id -un)"
errors=0
if ! command -v docker >/dev/null 2>&1; then
  echo 'FAIL: Docker command missing'
  exit 1
fi
printf '\n=== Live container names, images, status (no environment secrets) ===\n'
docker ps --format '{{.Names}} | {{.Image}} | {{.Status}}' | grep -E '(diaries|infra-nginx)' || true
for name in infra-nginx diaries-client diaries-web diaries-responder diaries-mqtt; do
  printf '\n=== Container: %s ===\n' "$name"
  docker inspect --format '{{.Name}} | image={{.Config.Image}} | imageID={{.Image}} | state={{.State.Status}} | health={{if .State.Health}}{{.State.Health.Status}}{{else}}n/a{{end}}' "$name" 2>&1 || { echo "FAIL: Not inspectable: $name"; errors=$((errors+1)); }
done
printf '\n=== Effective infra-nginx Diaries location and upstream lines ===\n'
if docker inspect infra-nginx >/dev/null 2>&1; then
  # Deliberately do not save full nginx -T or Compose config: may contain secrets.
  docker exec infra-nginx nginx -T 2>&1 | awk '
    /^[[:space:]]*location[[:space:]]/ {
      active = ($0 ~ /\/diaries/)
    }
    active && /(location[[:space:]]|proxy_pass|rewrite|return[[:space:]])/ { print }
    active && /^[[:space:]]*}[[:space:]]*$/ { active=0 }
  '
  rc=${PIPESTATUS[0]}
  if (( rc != 0 )); then echo "FAIL: nginx -T rc=$rc"; errors=$((errors+1)); fi
else
  echo 'FAIL: infra-nginx not available'
  errors=$((errors+1))
fi
printf '\n=== Public URL baseline (GET; no redirects followed, no response bodies) ===\n'
base='https://pluto.rsmaxwell.co.uk'
for path in   /diaries /diaries/ /diaries/signin /diaries/diaries /diaries/diary/1/1   /diaries-web /diaries-web/ /diaries-web/1830/01 /diaries-web/1828/preamble   /diaries-web/health/ready /diaries-editor/ /diaries-responder/diaries; do
  printf '%s | ' "$path"
  curl --silent --show-error --max-time 12 --output /dev/null     --write-out 'HTTP=%{http_code} Location=%{redirect_url} ContentType=%{content_type}\n'     "$base$path" || { echo 'FAIL: HTTP request failed'; errors=$((errors+1)); }
done

printf '\nPluto critical errors: %s\n' "$errors"
(( errors == 0 ))
