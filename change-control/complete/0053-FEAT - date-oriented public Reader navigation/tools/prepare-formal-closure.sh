#!/usr/bin/env bash
# 0053 formal closure preparation. Run from Diaries repository root; exits before directory move.
# No fail-fast shell options are set in the caller's interactive terminal.
set -euo pipefail
feature='0053-FEAT - date-oriented public Reader navigation'
source_dir="change-control/in-progress/$feature"
dest_dir="change-control/complete/$feature"
if [[ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" != "true" || -n "$(git rev-parse --show-prefix 2>/dev/null)" ]]; then
  printf 'FAIL: run from the Diaries repository root.\n' >&2; exit 1
fi
if [[ ! -f "$source_dir/README.md" || ! -f "$source_dir/IMPLEMENTATION-STEPS.md" ]]; then
  printf 'FAIL: feature files missing: %s\n' "$source_dir" >&2; exit 1
fi
if [[ -e "$dest_dir" ]]; then
  printf 'FAIL: complete destination already exists: %s\n' "$dest_dir" >&2; exit 1
fi
if [[ "$(git branch --show-current)" != 'main' ]]; then
  printf 'FAIL: expected parent main branch.\n' >&2; exit 1
fi
printf 'Current parent HEAD: '; git rev-parse --short HEAD
printf 'Current submodule revisions:\n'; git submodule status
printf '\nPreparing 0053 status documentation...\n'
readme="$source_dir/README.md"
steps="$source_dir/IMPLEMENTATION-STEPS.md"
# Guard before changing files; allow either original or already-updated status.
grep -q '^\- \*\*Status:\*\*' "$readme" || { echo 'FAIL: README status line not found' >&2; exit 1; }
grep -q '^\*\*Feature status:\*\*' "$steps" || { echo 'FAIL: steps status line not found' >&2; exit 1; }
sed -i -E 's|^- \*\*Status:\*\*.*|- **Status:** COMPLETE — formally approved 2026-11-29; Steps 1–3 CLOSED.|' "$readme"
sed -i -E 's|^\*\*Feature status:\*\*.*|**Feature status:** COMPLETE — Steps 1, 2 and 3 CLOSED; formal closure approved 2026-11-29.|' "$steps"
# Supersede older progress/checkbox sections without destroying their historical detail.
if ! grep -q '^## Closure outcome — 2026-11-29$' "$readme"; then
 cat >> "$readme" <<'EOF'

## Closure outcome — 2026-11-29

**Formal closure approved.** The original implementation-status and unchecked acceptance checklist above describe the historical implementation plan, not the final state. Steps 1–3 are CLOSED. Development regression (152 tests), local published-smoke (5/5 browser checks), production deployment (Reader image 0.0.9-build-13, all five containers healthy) and production browser acceptance (4/4) were completed. See `reports/2026-11-29-formal-closure.md` and the accepted reports and raw evidence in this feature directory.
EOF
fi
if ! grep -q '^## Final closure reconciliation — 2026-11-29$' "$steps"; then
 cat >> "$steps" <<'EOF'

## Final closure reconciliation — 2026-11-29

- **Step 1 CLOSED** — baseline, historical-date contract and accepted 0054 annual ownership.
- **Step 2 CLOSED** — integrated calendar-only Reader implementation, supporting regression and browser acceptance.
- **Step 3 CLOSED** — 152 regression tests; local published-image smoke; production build 13 deployment and all four production browser checks accepted; release/rollback evidence recorded.

The earlier OPEN headings and plan text are retained above as historical implementation records. See `reports/2026-11-29-formal-closure.md` for the approved closure decision. The directory move and Git push remain separate operations to verify from actual command output.
EOF
fi
printf 'PASS: closure text prepared. Review git diff, close Explorer windows, then run git mv FROM THIS REPOSITORY ROOT in a separate command.\n'
