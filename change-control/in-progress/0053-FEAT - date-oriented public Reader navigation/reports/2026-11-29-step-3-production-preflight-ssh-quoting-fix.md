# 0053-FEAT — Production preflight SSH quoting correction

The 2026-11-29 12:25 UTC preflight did not inspect `pluto`. Broken nested shell quoting caused a local `bash -c: option requires an argument` failure followed by Docker checks on `RICHARD-PC`. This is a tooling error, not evidence of a production failure.

The corrected script invokes `ssh pluto 'bash -s'` and `ssh mango 'bash -s'` using quoted Bash here-documents, so commands run on the specified remote hosts. The Compose configuration file is discovered using the running container's Compose label rather than assuming a fixed remote directory.

No deployment, pull, restart or other remote mutation is performed. The local preflight evidence log is retained. The preflight must be rerun to establish actual production state.
