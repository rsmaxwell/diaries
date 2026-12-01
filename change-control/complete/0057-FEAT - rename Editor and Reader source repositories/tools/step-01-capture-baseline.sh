#!/usr/bin/env bash
# 0057 Step 1: READ-ONLY baseline capture. Invoke with bash, never source.
# Run from the Windows 11 Cygwin terminal, in the Diaries parent repository.
# Evidence is written only inside the 0057 feature directory.

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
feature_dir="$(cd -- "$script_dir/.." && pwd)"
repo_dir="$(cd -- "$script_dir/../../../.." && pwd)"
evidence_dir="$feature_dir/evidence/step-01"
mkdir -p "$evidence_dir" || { printf 'FAIL: cannot create %s\n' "$evidence_dir" >&2; exit 1; }
log="$evidence_dir/baseline-$(date -u +%Y%m%d-%H%M%S).log"

# Never emit raw .env, inventory variable values, container environment,
# MQTT passwd files, Jenkins credentials or arbitrary file contents.
git_at() {
  local directory="$1"
  shift
  ( cd -- "$directory" && git "$@" )
}

print_sanitized_remotes() {
  git_at "$1" remote -v 2>&1 | sed -E 's#(https?://)[^/@[:space:]]+@#\1[REDACTED]@#g'
}

snapshot_git() {
  local label="$1" path="$2"
  printf '\n--- %s : %s ---\n' "$label" "$path"
  if ! git_at "$path" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'FAIL: Git checkout not available at %s\n' "$path"
    return 1
  fi
  printf 'branch: '; git_at "$path" branch --show-current
  printf 'HEAD:   '; git_at "$path" rev-parse HEAD
  printf 'status --short (empty = clean):\n'; git_at "$path" status --short
  printf 'remotes (URL credentials redacted):\n'; print_sanitized_remotes "$path"
}

collect() {
  local bad=0
  printf '0057-FEAT / Step 1 READ-ONLY baseline\n'
  printf 'UTC time: %s\n' "$(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  printf 'Windows Cygwin terminal / host: %s\n' "$(hostname)"
  printf 'Diaries directory: %s\n' "$repo_dir"
  printf 'Output: %s\n' "$log"
  snapshot_git 'Diaries parent' "$repo_dir" || bad=1
  printf '\n--- Submodule declarations (.gitmodules, no secrets) ---\n'
  if [ -f "$repo_dir/.gitmodules" ]; then cat "$repo_dir/.gitmodules"; else echo 'FAIL: missing .gitmodules'; bad=1; fi
  printf '\n--- Parent submodule status ---\n'
  git_at "$repo_dir" submodule status || bad=1
  for module in diaries-client diaries-web diaries-responder diaries-editor diaries-reader; do
    if [ -d "$repo_dir/$module" ]; then
      snapshot_git "local $module" "$repo_dir/$module" || bad=1
    fi
  done
  printf '\n--- Legacy names in active tracked source (filenames only) ---\n'
  for module in diaries-client diaries-web diaries-responder; do
    if git_at "$repo_dir/$module" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      printf '[%s]\n' "$module"
      git_at "$repo_dir/$module" grep -l -E 'diaries-(client|web)' -- ':!AGENTS.md' ':!README.md' 2>/dev/null || true
    fi
  done
  printf '\n--- SSH mango: Ansible-controller + Playbooks + inventory Git state ---\n'
  if ssh -o BatchMode=yes -o ConnectTimeout=10 mango 'bash -s' <<'MANGO'
print_repo() {
  name="$1"; dir="$2"
  echo "--- $name: $dir ---"
  if ! git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "FAIL: checkout unavailable at $dir"
    return 1
  fi
  printf 'branch: '; git -C "$dir" branch --show-current
  printf 'HEAD:   '; git -C "$dir" rev-parse HEAD
  echo 'status --short:'; git -C "$dir" status --short
  echo 'remotes (URL credentials redacted):'
  git -C "$dir" remote -v | sed -E 's#(https?://)[^/@[:space:]]+@#\1[REDACTED]@#g'
}
echo "mango / host: $(hostname)"
controller="$HOME/ansible-controller"
errors=0
print_repo 'Controller' "$controller" || errors=1
if [ -f "$controller/.gitmodules" ]; then
  echo 'Controller .gitmodules:'; cat "$controller/.gitmodules"
fi
if [ -d "$controller/.git" ] || git -C "$controller" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo 'Controller submodule status:'; git -C "$controller" submodule status || errors=1
fi
print_repo 'Playbooks submodule' "$controller/playbooks" || errors=1
if [ -d "$controller/inventory" ]; then
  print_repo 'Inventory submodule (metadata only, no variable values)' "$controller/inventory" || errors=1
else
  echo 'NOTE: inventory path not present in controller clone; verify effective inventory separately'
fi
echo 'Jenkins job seed definitions (no credentials):'
for name in diaries-client-pipeline diaries-web-pipeline diaries-editor-pipeline diaries-reader-pipeline; do
  f="$controller/playbooks/roles/builder/files/sync/jobs/$name/job.groovy"
  if [ -f "$f" ]; then
    echo "FOUND $f"; grep -E 'multibranchPipelineJob|remote\(' "$f" || true
  fi
done
exit "$errors"
MANGO
  then echo 'PASS: mango Git metadata captured'; else echo 'FAIL: mango baseline unavailable or incomplete'; bad=1; fi
  printf '\n--- SSH pluto: production container names/images/status (no secrets) ---\n'
  if ssh -o BatchMode=yes -o ConnectTimeout=10 pluto 'bash -s' <<'PLUTO'
echo "pluto / host: $(hostname)"
if ! docker ps -a --format '{{.Names}} | {{.Image}} | {{.Status}}' >/dev/null; then
  echo 'FAIL: Docker daemon/container-list access unavailable'
  exit 1
fi
echo 'diaries-related containers / image tags / status:'
docker ps -a --format '{{.Names}} | {{.Image}} | {{.Status}}' | grep -Ei 'diaries|reader|editor' || echo 'NOTE: no matching containers'
PLUTO
  then echo 'PASS: pluto container metadata captured'; else echo 'FAIL: pluto baseline unavailable or incomplete'; bad=1; fi
  printf '\nNOTE: live GitHub repository rename rights and Jenkins UI job state must also be checked; not inferred from source.\n'
  printf 'NOTE: actual Ansible inventory overrides and image digests need separate authorized/redacted checks if the container listing is insufficient.\n'
  if [ "$bad" -eq 0 ]; then
    echo 'PASS: available read-only baseline checks completed (manual checks still outstanding)'
  else
    echo 'FAIL: one or more read-only baseline checks were incomplete; review errors above'
  fi
  return "$bad"
}

collect 2>&1 | tee "$log"
rc=${PIPESTATUS[0]}
printf '\nBaseline log: %s\n' "$log"
exit "$rc"
