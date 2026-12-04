#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
[[ -f .gitmodules && -d diaries-reader && -d diaries-editor && -d change-control ]] || { echo 'Run from Diaries parent checkout' >&2; exit 1; }
printf '\n=== Parent ===\n'
git status --short --branch
git log -1 --format='%H %s'
cat .gitmodules
git submodule status
printf '\n=== Feature numbering ===\n'
find change-control -mindepth 2 -maxdepth 2 -type d -name '006[5-9]-*' -print
printf '\n=== Submodules ===\n'
for repo in diaries-editor diaries-reader diaries-responder; do
  (cd "$repo" || exit 1; printf '\n--- %s ---\n' "$repo"; git status --short --branch; git log -1 --format='%H %s'; git diff --stat; git diff --check)
done
printf '\n=== Personal configuration existence only ===\n'
if [[ -n ${USERPROFILE:-} ]]; then
  profile=$(cygpath -u "$USERPROFILE")
  if [[ -f "$profile/.diaries/diaries-reader.json" ]]; then echo 'Reader external configuration exists'; else echo 'Reader external configuration missing'; fi
fi
printf '\n=== End of read-only baseline (no credential values inspected) ===\n'
