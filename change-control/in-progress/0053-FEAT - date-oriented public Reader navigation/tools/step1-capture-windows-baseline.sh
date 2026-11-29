#!/usr/bin/env bash
# 0053 Step 1: read-only Windows Cygwin baseline capture.
# Run with 'bash <feature>/tools/step1-capture-windows-baseline.sh' FROM the Windows Diaries repo root.
# Script is a separate process: no interactive shell flags are changed.

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1
repo_root="$(cd -- "$script_dir/../../../.." && pwd -P)" || exit 1
feature_rel='change-control/in-progress/0053-FEAT - date-oriented public Reader navigation'
manifest_rel="$feature_rel/reports/2026-11-28-step-1-source-hashes.sha256"
evidence_dir="$repo_root/$feature_rel/evidence/step-01"
mkdir -p -- "$evidence_dir" || exit 1
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
log="$evidence_dir/${stamp}-windows-baseline.log"
reader_url="${1:-http://localhost:8082}"
reader_url="${reader_url%/}"

capture() {
  local failed=0
  cd -- "$repo_root" || return 1
  printf '%s\n' '=== 0053-FEAT Step 1 — Windows baseline ==='
  printf 'UTC: '; date -u '+%Y-%m-%d %H:%M:%S UTC'
  printf 'CWD: %s\n' "$PWD"
  printf '\n--- Parent Git branch, HEAD and status ---\n'
  if ! git rev-parse --show-toplevel; then echo 'FAIL: no Git parent checkout'; return 1; fi
  git branch --show-current || failed=1
  git rev-parse HEAD || failed=1
  git status --short --branch --ignore-submodules=none || failed=1
  printf '\n--- .gitmodules ---\n'
  if test -f .gitmodules; then cat .gitmodules; else echo 'FAIL: .gitmodules missing'; failed=1; fi
  printf '\n--- Git submodule status / pointers ---\n'
  git submodule status || failed=1
  git ls-tree HEAD diaries-client diaries-responder diaries-web || failed=1

  for module in diaries-client diaries-responder diaries-web; do
    printf '\n--- %s checkout ---\n' "$module"
    if ! test -d "$module"; then echo "FAIL: missing $module"; failed=1; continue; fi
    if ! git -C "$module" rev-parse --show-toplevel; then
      echo "FAIL: not a Git submodule checkout: $module"; failed=1; continue
    fi
    git -C "$module" branch --show-current || failed=1
    git -C "$module" rev-parse HEAD || failed=1
    git -C "$module" status --short --branch || failed=1
  done

  printf '\n--- Source correspondence with supplied 2026-11-28 ZIP ---\n'
  printf 'Manifest: %s\n' "$manifest_rel"
  if sha256sum -c -- "$manifest_rel"; then
    echo 'PASS: source files correspond byte-for-byte to supplied 2026-11-28 ZIP'
  else
    echo 'ATTENTION: source files differ from supplied ZIP (inspect; do not overwrite local work)'
    # Not necessarily an error: the ZIP can be older than current local work.
  fi

  printf '\n--- Optional non-mutating development Reader readiness ---\n'
  printf 'URL: %s/health/ready\n' "$reader_url"
  if command -v curl >/dev/null 2>&1; then
    curl --silent --show-error --max-time 6 \
      --write-out '\nHTTP_STATUS=%{http_code}\n' \
      "$reader_url/health/ready" \
      || echo 'UNVERIFIED: Reader not reachable at specified URL (not treated as failure)'
  else
    echo 'UNVERIFIED: curl not installed'
  fi

  printf '\n--- Summary ---\n'
  if ((failed == 0)); then
    echo 'PASS: Git metadata commands completed (review any dirty state/submodule differences above)'
  else
    echo 'FAIL: one or more Git baseline commands failed'
  fi
  echo 'PENDING: live retained MQTT and 1828/1829/1830 historical sample verification'
  return "$failed"
}

# Keep output visible; when a command fails, preserve all diagnostics and the terminal.
capture 2>&1 | tee -- "$log"
result=${PIPESTATUS[0]}
printf 'Baseline evidence: %s\n' "$log"
if ((result == 0)); then echo 'Script result: PASS (metadata collected, Step 1 still OPEN)'; else echo 'Script result: FAIL'; fi
exit "$result"
