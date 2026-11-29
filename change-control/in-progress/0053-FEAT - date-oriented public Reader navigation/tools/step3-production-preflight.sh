#!/usr/bin/env bash
# 0053-FEAT: Read-only production release preflight, launched from Windows Cygwin.
# No Docker pulls, Ansible runs, Git fetches, deployment, or production modifications.

REPO='/cygdrive/c/Users/Richard/git/github.com/rsmaxwell/diaries-application/diaries'
FEATURE='change-control/in-progress/0053-FEAT - date-oriented public Reader navigation'
cd "$REPO" || { echo 'FAIL: Windows Diaries checkout not found'; exit 1; }
mkdir -p "$FEATURE/evidence/step-03" || exit 1
LOG="$FEATURE/evidence/step-03/$(date -u +%Y%m%dT%H%M%SZ)-production-preflight.log"

(
  failed=0
  echo '0053-FEAT production release preflight — READ ONLY'
  echo "UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo
  echo '=== Windows source revisions and uncommitted changes ==='
  git rev-parse --abbrev-ref HEAD || failed=1
  git rev-parse HEAD || failed=1
  git status --short || failed=1
  git submodule status || failed=1
  git -C diaries-web rev-parse HEAD || failed=1
  git -C diaries-web status --short || failed=1
  echo
  echo '=== Production host: actual running Reader image and rollback reference ==='
  ssh pluto 'bash -s' <<'PLUTO_READ_ONLY'
    echo "Host: $(hostname)"
    docker inspect diaries-web --format "Container image reference: {{.Config.Image}}" || exit 1
    docker inspect diaries-web --format "Container image ID: {{.Image}}" || exit 1
    docker inspect diaries-web --format "Container status: {{.State.Status}}; health: {{if .State.Health}}{{.State.Health.Status}}{{else}}not configured{{end}}" || exit 1
    image=$(docker inspect diaries-web --format "{{.Image}}") || exit 1
    docker image inspect "$image" --format "Local image ID: {{.Id}}; repo digests: {{json .RepoDigests}}" || exit 1
    echo "Production Compose image declarations (read only):"
    compose_file=$(docker inspect diaries-web --format '{{index .Config.Labels "com.docker.compose.project.config_files"}}' 2>/dev/null) || exit 1
    if [ -n "$compose_file" ] && [ "$compose_file" != "<no value>" ]; then
      printf 'Compose configuration file recorded by container: %s\n' "$compose_file"
      if [ -f "$compose_file" ]; then
        docker compose -f "$compose_file" config --images || exit 1
      else
        echo 'INFO: Compose configuration file is not readable at its recorded location; image declaration not checked.'
      fi
    else
      echo 'INFO: Container has no Compose file label; image declaration not checked.'
    fi
PLUTO_READ_ONLY
  if [ $? -ne 0 ]; then failed=1; fi
  echo
  echo '=== Mango: current Playbooks checkout, without reading secret inventory ==='
  ssh mango 'bash -s' <<'MANGO_READ_ONLY'
    cd "$HOME/playbooks" || exit 1
    printf "Playbooks branch: "; git branch --show-current || exit 1
    printf "Playbooks HEAD: "; git rev-parse HEAD || exit 1
    echo "Playbooks worktree changes:"
    git status --short || exit 1
    echo "Role defaults for Reader image (inventory may override):"
    grep -nE "^diaries_web_image_(name|tag):" roles/diaries/defaults/main.yaml || exit 1
MANGO_READ_ONLY
  if [ $? -ne 0 ]; then failed=1; fi
  echo
  if [ "$failed" -eq 0 ]; then
    echo 'PASS: production and deployment state captured; NO DEPLOYMENT PERFORMED'
  else
    echo 'FAIL: at least one read-only preflight command failed; inspect diagnostics above'
  fi
  exit "$failed"
) 2>&1 | tee "$LOG"
result=${PIPESTATUS[0]}
echo "Evidence: $LOG"
exit "$result"
