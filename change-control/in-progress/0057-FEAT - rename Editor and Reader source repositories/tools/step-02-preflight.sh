#!/usr/bin/env bash
# 0057 Step 2 preflight, non-destructive. Windows Cygwin terminal.
# Run from Diaries parent working copy. Avoid fail-fast shell changes.
feature='change-control/in-progress/0057-FEAT - rename Editor and Reader source repositories'
if [[ ! -f "$feature/IMPLEMENTATION-STEPS.md" || ! -d diaries-client || ! -d diaries-web ]]; then
  echo 'FAIL: expected Diaries parent root with current (old-named) submodules' >&2
  exit 1
fi
if ! grep -q 'Step 1 — Baseline and design agreement — CLOSED' "$feature/IMPLEMENTATION-STEPS.md"; then
  echo 'FAIL: Step 1 formal acceptance has not been recorded; run step-01-record-acceptance.sh first' >&2
  exit 1
fi
mkdir -p "$feature/evidence/step-02"
stamp=$(date -u +%Y%m%d-%H%M%S)
log="$feature/evidence/step-02/preflight-$stamp.log"
(
  printf '%s\n' '0057 Step 2 read-only preflight' "UTC: $(date -u '+%Y-%m-%d %H:%M:%S')" "Host: $(hostname)" "PWD: $PWD"
  failures=0
  for pair in 'parent|.|45eda42a95c3776c64570afb02f1fb7ff1c461a0' 'Editor|diaries-client|2bc3c38c34c4173dc5d650605eb8a7c4e01b7ab3' 'Reader|diaries-web|78af4ee72809dc2972f828a2458006ccfafa521d' 'Responder|diaries-responder|1c9ad84ddeb48857b03664f265fc212450c4090d'; do
    label=${pair%%|*}; rest=${pair#*|}; dir=${rest%%|*}; expected=${rest#*|}
    echo "--- $label: $dir ---"
    if ! ( cd "$dir" && git rev-parse --is-inside-work-tree >/dev/null 2>&1 ); then
      echo 'FAIL: not a Git working copy'; failures=$((failures+1)); continue
    fi
    actual=$(cd "$dir" && git rev-parse HEAD)
    echo "HEAD: $actual; baseline: $expected"
    if [[ "$actual" != "$expected" ]]; then echo 'WARN: revision differs from approved baseline; review before migration'; fi
    if [[ "$dir" != '.' ]]; then
      dirty=$(cd "$dir" && git status --porcelain)
      if [[ -n "$dirty" ]]; then echo "FAIL: existing local changes in $label:"; printf '%s\n' "$dirty"; failures=$((failures+1)); else echo 'PASS: worktree clean'; fi
    else
      echo 'Parent changes (expected 0057 files only):'
      (git status --short || true)
    fi
    (cd "$dir" && git remote -v | sed -E 's#(https?://)[^/@ ]+@#\1[REDACTED]@#g')
  done
  echo '--- Submodule state ---'
  git submodule status || failures=$((failures+1))
  echo '--- Existing step 1 evidence ---'
  for pattern in 'evidence/step-01/baseline-*.log' 'evidence/step-01/jenkins-*.log' 'reports/step-01-acceptance.md'; do
    compgen -G "$feature/$pattern" >/dev/null && echo "PASS: $pattern" || { echo "FAIL: $pattern missing"; failures=$((failures+1)); }
  done
  echo '--- Remote repository head check (GitHub SSH access) ---'
  for name in diaries-client diaries-web diaries-client-pipeline diaries-web-pipeline; do
    remote="git@github.com:rsmaxwell/$name.git"
    head=$(GIT_TERMINAL_PROMPT=0 git ls-remote "$remote" 'refs/heads/main' 2>&1)
    if [[ "$head" == *$'\trefs/heads/main' ]]; then
      printf 'PASS: %s main %s\n' "$name" "${head%%$'\t'*}"
    else
      echo "WARN: $name could not verify old upstream (may already be renamed or SSH unavailable): $head"
    fi
  done
  if [[ "$failures" -eq 0 ]]; then echo 'PASS: preflight checks complete; review warnings and apply ordered Step 2 instructions'; else echo "FAIL: $failures preflight check(s)"; fi
  exit "$((failures>0))"
) >"$log" 2>&1
result=$?
cat "$log"
echo "Evidence: $log"
exit "$result"
