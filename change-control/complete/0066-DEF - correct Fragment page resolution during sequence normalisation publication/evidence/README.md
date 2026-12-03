# Local evidence index — 3 December 2026

Raw diagnostics are retained locally under `private/` and excluded from Git by parent `.gitignore`. They are not included in this package. Do not force-add them; review/redact before sharing. Paths relative to this directory:

| Directory | Contents / result |
|---|---|
| `step-1/private/20261203-150947/` | Baseline two integration failures; revisions, XML and exit code |
| `step-2/private/20261203-183047/` | Correction diff and green focused tests |
| `step-3/private/20261203-183047/` | Independent real DB/MQTT integration success, diff and revisions |
| `step-5/private/20261203-184353/` | Combined interim suite: 389 total, one failure, one skip |
| `step-5/private/20261203-185152/` | Focused lifecycle test maintenance success |
| `step-5/private/20261203-185447/` | Final Responder suite 388 passed, one skipped; revisions, status, diff and XML |
| `step-6/private/20261203-190802/` | Initial four-way consistency |
| `step-6/private/20261203-193145/` | Canonical payload comparisons |
| `step-6/private/20261203-193338/` | Reader restart |
| `step-6/private/20261203-193552/` | Responder restart, readiness transition and Paho exception |
| `step-6/private/20261203-195112/` | Final four-way consistency and topic inventory |

Additional owner terminal transcripts from 3 December record intermediate operations, red unit results, Reader full suite, historical exception search, final cleanup and ignore-rule verification. Not all transcripts were copied into this directory. Local raw evidence is approximately 25 MB; ensure secure retention/backups before closure. Permanent summary: [local acceptance](../reports/local-acceptance.md).
