#!/usr/bin/env bash
# 0055 Step 1. Run on Windows 11 in a Cygwin Bash terminal.
# Captures read-only snapshots locally and by SSH; writes evidence only inside the 0055 feature.
# Does not use set -e in the user's interactive shell or mutate any remote host.

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
feature_dir="$(cd -- "$script_dir/.." && pwd)" || exit 1
repo_root="$(cd -- "$script_dir/../../../.." && pwd)" || exit 1
if [[ ! -f "$repo_root/.gitmodules" || ! -d "$repo_root/diaries-client" ]]; then
  echo "FAIL: repository root could not be verified: $repo_root" >&2
  exit 1
fi
# Git for Windows cannot reliably interpret /cygdrive paths after -C.
# Convert checkout paths while retaining Cygwin paths for Bash operations.
git_at() {
  local checkout="$1"
  shift
  local git_checkout
  git_checkout="$(cygpath -w "$checkout")" || return 1
  git -C "$git_checkout" "$@"
}
if ! git_at "$repo_root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "FAIL: Git cannot access checkout at $repo_root" >&2
  git_at "$repo_root" rev-parse --is-inside-work-tree >&2
  exit 1
fi
run_id="$(date -u '+%Y%m%dT%H%M%SZ')"
out="$feature_dir/evidence/step-01/$run_id"
mkdir -p "$out" || exit 1
failures=0

capture_windows() {
  {
    printf 'Host: Windows Cygwin\nUTC: %s\nRoot: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$repo_root"
    uname -srm
    for dir in "$repo_root" "$repo_root/diaries-client" "$repo_root/diaries-web" "$repo_root/diaries-responder"; do
      printf '\n=== Git checkout: %s ===\n' "$dir"
      if git_at "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git_at "$dir" rev-parse --show-toplevel HEAD
        git_at "$dir" branch --show-current
        git_at "$dir" status --short --branch --untracked-files=normal
        git_at "$dir" diff --stat
      else
        echo 'NOT A LIVE GIT CHECKOUT'
      fi
    done
    printf '\n=== Parent .gitmodules ===\n'
    git_at "$repo_root" config -f .gitmodules --get-regexp 'submodule\..*\.(path|url)'
    printf '\n=== Parent pinned submodule status ===\n'
    git_at "$repo_root" submodule status
  } > "$out/windows-git.txt" 2>&1
  rc=$?
  echo "Windows Git: $( (( rc == 0 )) && echo PASS || echo FAIL ) (rc=$rc)"
  (( rc == 0 )) || failures=$((failures+1))
}

capture_remote() {
  local host="$1" source_script="$2" logfile="$3"
  echo "SSH $host: read-only collection"
  ssh -o BatchMode=yes -o ConnectTimeout=10 "$host" 'bash -s' < "$source_script" > "$out/$logfile" 2>&1
  local rc=$?
  echo "$host: $( (( rc == 0 )) && echo PASS || echo FAIL ) (rc=$rc; $logfile)"
  (( rc == 0 )) || failures=$((failures+1))
}

capture_windows
capture_remote mango "$script_dir/capture-step-01-mango.sh" mango-git-and-inventory.txt
capture_remote pluto "$script_dir/capture-step-01-pluto.sh" pluto-runtime-and-http.txt

{
  printf '0055 Step 1 baseline run: %s\n' "$run_id"
  printf 'Evidence directory: %s\n' "$out"
  printf 'Capture failures: %s\n' "$failures"
  printf 'No application/deployment commands were issued.\n'
  if (( failures == 0 )); then
    echo 'PASS: collectors completed. Review log contents; this does not close Step 1.'
  else
    echo 'FAIL: one or more collectors failed. Review log files before proceeding.'
  fi
} | tee "$out/RESULT.txt"
(( failures == 0 ))
