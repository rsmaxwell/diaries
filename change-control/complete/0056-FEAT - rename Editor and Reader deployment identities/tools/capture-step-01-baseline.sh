#!/usr/bin/env bash
# 0056-FEAT Step 1: non-destructive baseline collection from Windows Cygwin.
# Run from the Diaries parent repository root. No sudo, no secret dumps.

FEATURE='change-control/in-progress/0056-FEAT - rename Editor and Reader deployment identities'
if [ ! -f '.gitmodules' ] || [ ! -f "$FEATURE/README.md" ]; then
    echo 'FAIL: Run this script from the Windows Diaries parent repository root.' >&2
    exit 2
fi

ROOT="$(pwd -P)"
EVIDENCE="$ROOT/$FEATURE/evidence/step-01"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
RUN_DIR="$EVIDENCE/$STAMP"
if ! mkdir -p "$EVIDENCE" || ! mkdir "$RUN_DIR"; then
    echo "FAIL: Cannot create a new evidence run directory: $RUN_DIR" >&2
    exit 2
fi

echo "Step 1 evidence: $RUN_DIR"
failed=0

(
    echo "Recorded UTC: $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
    echo "Working dir: $ROOT"
    git_rc=0
    echo '=== Parent Git branch/HEAD/status ==='
    git branch --show-current || git_rc=1
    git rev-parse HEAD || git_rc=1
    git status --short --branch || git_rc=1
    echo '=== Submodule gitlinks and worktrees ==='
    git submodule status || git_rc=1
    echo '=== .gitmodules ==='
    cat .gitmodules
    for module in diaries-client diaries-web diaries-responder; do
        echo "=== $module: branch, HEAD and local status ==="
        if [ -d "$module" ]; then
            git -C "$module" branch --show-current || git_rc=1
            git -C "$module" rev-parse HEAD || git_rc=1
            git -C "$module" status --short --branch || git_rc=1
        else
            echo "MISSING submodule working directory: $module"
            git_rc=1
        fi
    done
    echo '=== 0055 accepted contract location ==='
    if [ -d change-control/complete ]; then
        find change-control/complete -maxdepth 2 -name NAMING-CONTRACT.md -print
    else
        echo 'NOTE: complete/ not present in this working copy'
    fi
    if [ "$git_rc" -ne 0 ]; then echo 'FAIL: one or more Git inspections failed'; fi
    exit "$git_rc"
) > "$RUN_DIR/windows-git.txt" 2>&1
if [ "$?" -ne 0 ]; then echo 'FAIL: Windows Git capture returned error'; failed=1; else echo 'PASS: Windows Git capture'; fi

if ssh -o BatchMode=yes -o ConnectTimeout=10 -T mango 'bash -s' > "$RUN_DIR/mango-git.txt" 2>&1 <<'MANGO'
echo "Recorded UTC: $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
echo "Host: $(hostname)"
found_playbooks=0
rc=0
for repo in "$HOME/ansible-controller" "$HOME/playbooks" "$HOME/ansible-controller/playbooks" "$HOME/diaries"; do
    if [ ! -d "$repo" ]; then continue; fi
    echo "=== $repo ==="
    if git -C "$repo" rev-parse --show-toplevel >/dev/null 2>&1; then
        git -C "$repo" branch --show-current || rc=1
        git -C "$repo" rev-parse HEAD || rc=1
        git -C "$repo" status --short --branch || rc=1
        if [ -f "$repo/.gitmodules" ]; then
            echo 'Submodule state:'
            git -C "$repo" submodule status || rc=1
            cat "$repo/.gitmodules"
        fi
        if [ "$repo" = "$HOME/playbooks" ] || [ "$repo" = "$HOME/ansible-controller/playbooks" ]; then
            found_playbooks=1
        fi
    else
        echo 'Not a checked-out Git repository.'
    fi
done
if [ "$found_playbooks" -ne 1 ]; then
    echo 'FAIL: Neither expected Playbooks checkout was found; locate manually.'
    rc=1
fi
exit "$rc"
MANGO
then echo 'PASS: mango Git capture'; else echo 'FAIL: mango Git capture (see log)'; failed=1; fi

if ssh -o BatchMode=yes -o ConnectTimeout=10 -T pluto 'bash -s' > "$RUN_DIR/pluto-runtime.txt" 2>&1 <<'PLUTO'
rc=0
echo "Recorded UTC: $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
echo "Host: $(hostname)"
project="$HOME/projects/diaries"
if [ ! -f "$project/compose.yaml" ] || [ ! -f "$project/.env" ]; then
    echo "FAIL: Expected deployed Compose files not both present under $project"
    exit 1
fi
if ! command -v docker >/dev/null 2>&1; then echo 'FAIL: Docker CLI not found'; exit 1; fi
cd "$project" || exit 1
for item in '--services' '--images' '--volumes' '--networks'; do
    echo "=== docker compose config $item (no interpolated configuration printed) ==="
    if ! docker compose --file compose.yaml --env-file .env config "$item"; then rc=1; fi
done
echo '=== Container runtime state (name, image, health, ports) ==='
if ! docker ps -a --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'; then rc=1; fi
for service in diaries-client diaries-web diaries-editor diaries-reader diaries-responder infra-nginx; do
    echo "=== Inspect $service (image IDs/health only; no environment or secrets) ==="
    if docker container inspect "$service" >/dev/null 2>&1; then
        docker container inspect --format '{{.Name}} image-ref={{.Config.Image}} image-id={{.Image}} state={{.State.Status}}{{if .State.Health}} health={{.State.Health.Status}}{{end}}' "$service" || rc=1
        docker container inspect --format 'mounts: {{range .Mounts}}{{.Type}}:{{.Name}}=>{{.Destination}}(rw={{.RW}}) {{end}}' "$service" || rc=1
        docker container inspect --format 'networks: {{range $name, $details := .NetworkSettings.Networks}}{{$name}} {{end}}' "$service" || rc=1
    else
        echo 'absent'
    fi
done
echo '=== Repo digest information for active Editor/Reader/Responder images ==='
for service in diaries-client diaries-web diaries-editor diaries-reader diaries-responder; do
    if docker container inspect "$service" >/dev/null 2>&1; then
        img="$(docker container inspect -f '{{.Config.Image}}' "$service")"
        echo "$service image=$img"
        docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$img" || rc=1
    fi
done
echo '=== Diaries-related network and volume names (no volume inspection) ==='
docker network ls --format '{{.Name}}' | grep -Ei 'diaries|shared|infrastructure' || true
docker volume ls --format '{{.Name}}' | grep -Ei 'diaries' || true
echo '=== Shared Nginx route candidates (only location/upstream lines) ==='
for nginxfile in "$HOME/projects/infrastructure/nginx/config/files/diaries.conf" "$HOME/projects/diaries/config/nginx/config/conf.d/locations/diaries.conf"; do
    if [ -f "$nginxfile" ]; then
        echo "$nginxfile"
        grep -E '^[[:space:]]*(location |set \$diaries_.*upstream)' "$nginxfile" || true
    fi
done
for link in "$HOME/projects/infrastructure/nginx/config/conf.d/locations/diaries.conf"; do
    if [ -L "$link" ]; then echo "active symlink: $link -> $(readlink "$link")"; else echo "not symlink: $link"; fi
done
exit "$rc"
PLUTO
then echo 'PASS: pluto runtime capture'; else echo 'FAIL: pluto runtime capture (see log)'; failed=1; fi

(
    http_rc=0
    echo "Recorded UTC: $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
    for path in /diaries/ /diaries-editor/ /diaries-responder/diaries; do
        url="https://pluto.rsmaxwell.co.uk$path"
        echo "=== $url ==="
        if command -v curl >/dev/null 2>&1; then
            curl --max-time 15 --silent --show-error --location --output /dev/null \
                --write-out 'HTTP %{http_code}; final URL %{url_effective}\n' "$url" || http_rc=1
        else
            echo 'curl not installed on Cygwin; skipped'
            http_rc=1
        fi
    done
    exit "$http_rc"
) > "$RUN_DIR/public-url-status.txt" 2>&1
if [ "$?" -ne 0 ]; then echo 'WARN: Public URL capture returned an error'; fi

echo
if [ "$failed" -eq 0 ]; then
    echo "PASS: Read-only baseline capture completed: $RUN_DIR"
else
    echo "FAIL: One or more required captures did not complete. Review logs in $RUN_DIR"
fi
echo 'Do not upload .env, production docker inspect JSON, or Ansible vault plaintext.'
exit "$failed"
