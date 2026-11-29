#!/usr/bin/env python3
"""0055 one-off guarded correction; run from the Diaries parent repository root."""
from pathlib import Path
import json
import sys

root = Path.cwd()
required = [root / '.gitmodules', root / 'diaries-web/src/main/java/com/rsmaxwell/diaries/web/http/WebServer.java']
if not all(p.is_file() for p in required):
    sys.exit('FAIL: run from the Diaries parent repository root')

changes = []
def replace_once(relative, old, new):
    path = root / relative
    s = path.read_bytes().decode('utf-8')
    if new in s:
        print('ALREADY:', relative)
        return
    if s.count(old) != 1:
        sys.exit(f'FAIL: expected one known pattern in {relative}; found {s.count(old)}. No file written for this step.')
    changes.append((path, s.replace(old, new.replace('\n', '\r\n' if '\r\n' in s else '\n'))))

# Reader local Docker config: make its canonical mount point /diaries.
conf = root / 'diaries-web/config/diaries-web.docker.json'
data = json.loads(conf.read_text(encoding='utf-8'))
assert data['http']['port'] == 8082, 'Unexpected Reader HTTP port'
assert data['http']['basePath'] in ('/', '/diaries'), 'Unexpected Reader basePath'
if data['http']['basePath'] != '/diaries':
    s = conf.read_bytes().decode('utf-8')
    if s.count('"basePath": "/"') != 1:
        sys.exit('FAIL: config basePath pattern changed')
    changes.append((conf, s.replace('"basePath": "/"', '"basePath": "/diaries"')))

# Template was updated during the earlier 0055 increment; preserve all other changes.
replace_once('diaries-web/src/main/resources/templates/layouts/base.peb',
             'href="/diaries-editor/"', 'href="{{ editorUrl }}"')

# Production remains root-relative; smoke stack sets an absolute Editor URL.
replace_once('diaries-web/src/main/java/com/rsmaxwell/diaries/web/http/WebServer.java',
             'model.put("siteTitle", config.site().title());',
             'model.put("editorUrl", System.getenv().getOrDefault("DIARIES_EDITOR_PUBLIC_URL", "/diaries-editor/"));\n        model.put("siteTitle", config.site().title());')

for file in ['compose.local-published-smoke.yaml', 'compose.local-docker-build.yaml']:
    p = root / file
    s = p.read_bytes().decode('utf-8')
    # Apply within the Reader service alone, never to Editor/Responder.
    a = s.index('  diaries-web:\n')
    b = s.index('\n  diaries-client:', a)
    block = s[a:b]
    if 'DIARIES_EDITOR_PUBLIC_URL:' not in block:
        anchor = '      DIARIES_WEB_MQTT_PASSWORD: ${DIARIES_WEB_MQTT_PASSWORD}'
        if block.count(anchor) != 1:
            sys.exit(f'FAIL: Reader env anchor missing from {file}')
        block = block.replace(anchor, anchor + ('\r\n' if '\r\n' in s else '\n') + ('      DIARIES_EDITOR_PUBLIC_URL: http://localhost:${DIARIES_CLIENT_HTTP_HOST_PORT:-8080}/diaries-editor/' if 'published' in file else '      DIARIES_EDITOR_PUBLIC_URL: http://localhost:${DIARIES_CLIENT_PORT:-8080}/diaries-editor/'))
    block = block.replace('http://localhost:8082/health/ready', 'http://localhost:8082/diaries/health/ready')
    new = s[:a] + block + s[b:]
    if new != s: changes.append((p, new))

# No files are written before every guard passes.
for path, value in changes:
    path.write_bytes(value.encode('utf-8'))
    print('UPDATED:', path.relative_to(root))
print('PASS: guarded 0055 Reader local URL correction; check Git diff before commit')
