#!/usr/bin/env bash
# Read-only check to run before applying the ZIP (extract this script if desired).
# Also useful after applying: check any duplicate number outside the four expected dirs.
root="change-control"
for n in 0055 0056 0057 0058; do
  matches=$(find "$root" -mindepth 2 -maxdepth 2 -type d -name "$n-*" -print 2>/dev/null)
  count=$(printf '%s\n' "$matches" | sed '/^$/d' | wc -l)
  printf '%s: %s\n' "$n" "$matches"
  if [ "$count" -gt 1 ]; then echo "FAIL: duplicate feature number $n"; exit 1; fi
done
echo "Feature IDs checked (inspect output before editing)."
