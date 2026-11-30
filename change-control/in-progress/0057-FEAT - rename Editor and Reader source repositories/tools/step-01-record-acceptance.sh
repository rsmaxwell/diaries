#!/usr/bin/env bash
# Run from Diaries repository root. No interactive fail-fast settings.
feature='change-control/in-progress/0057-FEAT - rename Editor and Reader source repositories'
steps="$feature/IMPLEMENTATION-STEPS.md"
readme="$feature/README.md"
if [[ ! -f "$steps" || ! -f "$readme" || ! -f "$feature/reports/step-01-acceptance.md" ]]; then
  echo 'FAIL: run from Diaries repo root after applying the Step 1 acceptance ZIP' >&2
  exit 1
fi
python3 - "$steps" "$readme" <<'PYCODE'
from pathlib import Path
import sys
steps, readme=map(Path,sys.argv[1:])
a=steps.read_text(encoding='utf-8')
old='**Status:** In progress — PLANNED only. No steps CLOSED.'
new='**Status:** In progress — Step 1 CLOSED (approved 2026-11-30); Steps 2 and 3 OPEN.'
heading_old='## Step 1 — Baseline and design agreement — OPEN'
heading_new='## Step 1 — Baseline and design agreement — CLOSED (approved 2026-11-30)'
b=readme.read_text(encoding='utf-8')
oldstatus='In progress (planning; implementation not started)'
newstatus='In progress (Step 1 approved and CLOSED; Step 2 OPEN; implementation not started)'
for target, original, replacement, text in [(steps,old,new,a),(steps,heading_old,heading_new,a),(readme,oldstatus,newstatus,b)]:
    if original not in text and replacement not in text:
        raise SystemExit(f'FAIL: unexpected content in {target}: {original}')
a=a.replace(old,new).replace(heading_old,heading_new)
b=b.replace(oldstatus,newstatus)
steps.write_text(a,encoding='utf-8')
readme.write_text(b,encoding='utf-8')
print('PASS: Step 1 recorded CLOSED; Step 2 remains OPEN')
PYCODE
