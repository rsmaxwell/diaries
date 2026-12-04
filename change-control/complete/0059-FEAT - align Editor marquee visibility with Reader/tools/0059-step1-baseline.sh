#!/usr/bin/env bash
# 0059-FEAT Step 1: read-only Windows Cygwin checkout prerequisite and Git audit.
# Invoke from the Diaries parent repository root. No repository files are modified.
set -uo pipefail

if [[ ! -f .gitmodules || ! -d diaries-editor || ! -d diaries-reader || ! -d diaries-responder ]]; then
  printf 'ERROR: Run this from the diaries parent checkout (not a submodule).\n' >&2
  exit 2
fi

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  printf 'ERROR: This directory is not a Git working tree.\n' >&2
  exit 2
fi

printf '=== 0059 Step 1 baseline (Windows Cygwin) ===\n'
printf 'Working directory: %s\n' "$PWD"
printf 'Bash: %s\n' "$BASH_VERSION"
printf '\n=== Parent checkout / revision ===\n'
git status --short --branch || exit 3
git rev-parse HEAD || exit 3
git log -1 --format='%cI %h %s' || exit 3

printf '\n=== .gitmodules ===\n'
cat .gitmodules || exit 3
printf '\n=== Pinned / checked out submodule revisions ===\n'
git submodule status --recursive || exit 3

printf '\n=== Independent submodule HEADs and working tree status ===\n'
for dir in diaries-editor diaries-reader diaries-responder; do
  printf '\n--- %s ---\n' "$dir"
  if ! git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'ERROR: %s is not an initialized Git submodule\n' "$dir"
    continue
  fi
  git -C "$dir" status --short --branch || true
  git -C "$dir" rev-parse HEAD || true
  git -C "$dir" log -1 --format='%cI %h %s' || true
done

printf '\n=== Prerequisite formal closure folders ===\n'
for id in 0055 0056 0057 0058; do
  if [[ -d change-control/complete ]]; then
    find change-control/complete -mindepth 1 -maxdepth 1 -type d -name "${id}-*" -print
    count=$(find change-control/complete -mindepth 1 -maxdepth 1 -type d -name "${id}-*" | wc -l)
    if [[ "$count" -eq 0 ]]; then
      printf 'CHECK REQUIRED: %s missing from change-control/complete/\n' "$id"
    fi
  else
    printf 'CHECK REQUIRED: change-control/complete not present; cannot validate %s here\n' "$id"
  fi
done

printf '\n=== Prerequisite closure commit candidates (parent history) ===\n'
for id in 0055 0056 0057 0058; do
  printf '%s: ' "$id"
  git log -1 --format='%h %cI %s' --all --grep="$id" || true
done

printf '\n=== Current feature record ===\n'
find change-control/in-progress -mindepth 1 -maxdepth 1 -type d -name '0059-*' -print
printf '\n=== End of read-only baseline ===\n'
