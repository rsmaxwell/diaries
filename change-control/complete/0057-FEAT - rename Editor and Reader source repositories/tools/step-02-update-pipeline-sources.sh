#!/usr/bin/env bash
# 0057 Step 2: update an existing pipeline checkout in place. Run from its root.
# No commit, push, deployment, or Jenkins job changes.
set -euo pipefail
repo=$(basename "$(pwd -P)")
case "$repo" in
  diaries-editor-pipeline) expected=60f6aa21315608291a5ad364aad5a76b793d2564 ;;
  diaries-reader-pipeline) expected=6eaf3144a325bff230c6a3568a7cfb9f609565be ;;
  *) printf 'FAIL: run from renamed pipeline checkout (found %s)\n' "$repo" >&2; exit 1 ;;
esac
[[ "$(git rev-parse HEAD)" == "$expected" ]] || { echo 'FAIL: pipeline HEAD differs from Step 1 baseline' >&2; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo 'FAIL: pipeline has uncommitted changes' >&2; exit 1; }
python3 - "$repo" <<'PYINNER'
from pathlib import Path
import sys
repo=sys.argv[1]
if repo == 'diaries-editor-pipeline':
    mapping={'Jenkinsfile':[('diaries-client','diaries-editor')]}
else:
    mapping={
      'Jenkinsfile':[('diaries-web','diaries-reader')],
      'scripts/image.sh':[
        ('diaries-web/build','diaries-reader/build'),
        ('/diaries-web"','/diaries-reader"'),
        ('libs/diaries-web-','libs/diaries-reader-')],
      'scripts/files/Dockerfile':[
        ('COPY diaries-web/build/libs/diaries-web-','COPY diaries-reader/build/libs/diaries-reader-')]
    }
for filename,changes in mapping.items():
    path=Path(filename)
    if not path.is_file(): raise SystemExit('FAIL: missing '+filename)
    original=path.read_bytes()
    # Keep the original line endings, avoiding spurious full-file diffs.
    content=original
    for old,new in changes:
        if old.encode() not in content: raise SystemExit(f'FAIL: expected {old!r} missing from {filename}')
        content=content.replace(old.encode(),new.encode())
    path.write_bytes(content)
    print('UPDATED',filename)
print('NOTE: Reader MQTT credentials, smoke-test broker alias and /config/diaries-web.json are unchanged')
PYINNER
git diff --check
git diff --stat
echo 'PASS: pipeline source edits applied; review the diff before committing'
