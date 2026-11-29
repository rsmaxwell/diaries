#!/usr/bin/env bash
# 0053-FEAT live Reader route smoke — read-only; Windows Cygwin Bash.
# Usage: bash "change-control/in-progress/0053-FEAT - date-oriented public Reader navigation/tools/step3-live-calendar-smoke.sh" [base URL]
# Default base URL is the direct Windows development Reader.
BASE="${1:-http://127.0.0.1:8082}"
BASE="${BASE%/}"
FEATURE='change-control/in-progress/0053-FEAT - date-oriented public Reader navigation'
mkdir -p "$FEATURE/evidence/step-03"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOG="$FEATURE/evidence/step-03/${STAMP}-live-calendar-smoke.log"
(
  # Fail-fast stays in a child process; never changes the interactive shell.
  set -euo pipefail
  cd /cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries
  echo "0053-FEAT Reader live calendar smoke"
  echo "UTC: $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
  echo "Base URL: $BASE"
  echo "Git parent: $(git rev-parse --short HEAD)"
  echo "Git Reader: $(git -C diaries-web rev-parse --short HEAD)"
  echo
  for path in '/health/ready' '/' '/1828' '/1829' '/1830/01' '/1830/02'; do
    # Keep response bodies out of evidence (historical transcript text is not needed).
    status="$(curl --connect-timeout 5 --max-time 20 -sS -o /dev/null -w '%{http_code}' "$BASE$path")"
    printf '%-18s HTTP %s\n' "$path" "$status"
    if [[ "$status" != 200 ]]; then
      echo "FAIL: expected HTTP 200 from $path"
      exit 1
    fi
  done
  echo
  echo 'PASS: all six HTTP routes returned 200 (page content and navigation still require browser checks)'
) 2>&1 | tee "$LOG"
result=${PIPESTATUS[0]}
printf 'Evidence: %s\n' "$LOG"
if (( result != 0 )); then echo 'FAIL: live calendar route smoke'; exit "$result"; fi
