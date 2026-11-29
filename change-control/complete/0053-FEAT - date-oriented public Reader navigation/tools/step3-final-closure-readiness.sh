#!/usr/bin/env bash
# 0053 final read-only closure readiness. Invoke from Windows Cygwin at Diaries repository root.
# Do not run closure/move from within feature directory. Does not move or commit anything.
FEATURE='change-control/in-progress/0053-FEAT - date-oriented public Reader navigation'
if [[ ! -d "$FEATURE" || ! -d .git ]]; then
  echo 'FAIL: Run this from the Diaries parent repository root.' >&2
  exit 2
fi
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$FEATURE/evidence/step-03/${STAMP}-closure-readiness.log"
mkdir -p "$FEATURE/evidence/step-03" || exit 2
{
  echo '0053-FEAT read-only closure readiness'
  date -u '+UTC: %Y-%m-%dT%H:%M:%SZ'
  echo '=== Parent ==='
  git branch --show-current
  git rev-parse HEAD
  git status --short
  echo '=== Submodule pointers ==='
  git submodule status
  echo '=== Reader ==='
  git -C diaries-web status --short --branch
  git -C diaries-web rev-parse HEAD
  echo '=== Closure reports ==='
  test -f "$FEATURE/reports/2026-11-29-step-3-production-acceptance.md" && echo 'Production acceptance report: PRESENT' || echo 'Production acceptance report: MISSING'
  test -f "$FEATURE/reports/2026-11-29-steps-2-and-3-acceptance-closure-readiness.md" && echo 'Closure-readiness report: PRESENT' || echo 'Closure-readiness report: MISSING'
  echo '=== Production Reader (read-only) ==='
  ssh pluto 'docker inspect diaries-web --format "{{.Config.Image}} | {{.State.Status}} | {{if .State.Health}}{{.State.Health.Status}}{{end}}"'
} 2>&1 | tee "$OUT"
status=${PIPESTATUS[0]}
echo "Evidence: $OUT"
if [[ $status -eq 0 ]]; then echo 'CHECK COMPLETED (review any git changes above)'; else echo "FAIL: readiness commands exited $status" >&2; fi
exit "$status"
