#!/usr/bin/env bash
# 0058-FEAT: non-destructive source/deployment baseline collector.
# Run from the Windows 11 Cygwin terminal after applying the package to the Diaries root.
# No production changes, no contents of MQTT password files, no Vault plaintext.
set -o pipefail

FEATURE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1
DIARIES_ROOT="$(cd -- "${FEATURE_DIR}/../../.." && pwd)" || exit 1
PARENT_ROOT="$(dirname -- "$DIARIES_ROOT")"
EVIDENCE_DIR="${FEATURE_DIR}/evidence/step-01"
mkdir -p -- "$EVIDENCE_DIR" || exit 1
LOG="${EVIDENCE_DIR}/baseline-$(date -u +%Y%m%d-%H%M%S).log"

dump_git() (
  local name="$1" dir="$2"
  printf '\n=== %s: %s ===\n' "$name" "$dir"
  cd -- "$dir" || return 1
  if [[ ! -e .git ]] || ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'UNAVAILABLE: not a Git checkout at this path\n'
    return 1
  fi
  git status --short --branch &&
  printf 'HEAD: ' && git rev-parse HEAD &&
  printf 'branch: ' && git branch --show-current &&
  git diff --stat && git diff --cached --stat
)

collect() {
  local failures=0
  printf '0058 baseline collected (UTC): %s\n' "$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
  printf 'source: Windows 11 Cygwin + SSH mango/pluto; read-only\n'
  printf 'Diary root: %s\n' "$DIARIES_ROOT"
  dump_git 'Diaries parent' "$DIARIES_ROOT" || failures=$((failures+1))
  printf '\n=== .gitmodules ===\n'
  if [[ -f "$DIARIES_ROOT/.gitmodules" ]]; then
    (cd -- "$DIARIES_ROOT" && git config -f .gitmodules --get-regexp '^submodule\..*\.(path|url)$') || failures=$((failures+1))
  else
    printf 'UNAVAILABLE: .gitmodules missing\n'; failures=$((failures+1))
  fi
  printf '\n=== submodule status ===\n'
  (cd -- "$DIARIES_ROOT" && git submodule status) || failures=$((failures+1))
  for sub in diaries-editor diaries-reader diaries-responder; do
    dump_git "Diaries submodule: $sub" "$DIARIES_ROOT/$sub" || failures=$((failures+1))
  done
  for pipeline in diaries-editor-pipeline diaries-reader-pipeline diaries-responder-pipeline; do
    dump_git "Pipeline: $pipeline" "$PARENT_ROOT/$pipeline" || failures=$((failures+1))
  done

  printf '\n=== mango: Ansible Controller and Diaries checkouts ===\n'
  if ssh -o BatchMode=yes -o ConnectTimeout=12 mango 'bash -s' <<'REMOTE_MANGO'
for dir in "$HOME/ansible-controller" "$HOME/ansible-controller/playbooks" "$HOME/ansible-controller/inventory" "$HOME/playbooks" "$HOME/diaries"; do
  printf '\nrepo candidate: %s\n' "$dir"
  if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C "$dir" status --short --branch
    printf 'HEAD: '; git -C "$dir" rev-parse HEAD
    if test -f "$dir/.gitmodules"; then git -C "$dir" submodule status; fi
    git -C "$dir" diff --stat
  else
    echo 'ABSENT or not Git checkout'
  fi
done
printf '\nInventory files mentioning legacy credential variable names (paths only):\n'
if cd "$HOME/ansible-controller/inventory"; then
  git grep -l -E 'mosquitto_(client|web)_(user|password)|diaries-(client|web)' -- . || test "$?" -eq 1 || exit 1
  printf '\nFully encrypted Vault files (paths only):\n'
  git grep -l '^\$ANSIBLE_VAULT;' -- . || test "$?" -eq 1 || exit 1
else
  exit 1
fi
REMOTE_MANGO
  then
    echo 'PASS: mango SSH/Git inventory'
  else
    echo 'FAIL: mango SSH or Git inventory could not be collected'; failures=$((failures+1))
  fi

  printf '\n=== pluto: Diaries containers and MQTT identity names (never passwords) ===\n'
  if ssh -o BatchMode=yes -o ConnectTimeout=12 pluto 'bash -s' <<'REMOTE_PLUTO'
echo 'Diaries running container names, images and states:'
docker ps --filter name=diaries --format '{{.Names}} | {{.Image}} | {{.Status}}' || exit 1
printf '\nMosquitto mount source and destination paths:\n'
docker inspect --format '{{range .Mounts}}{{println .Source .Destination}}{{end}}' diaries-mosquitto || exit 1
printf '\nEffective MQTT password-file username field only:\n'
docker exec diaries-mosquitto cut -d: -f1 /mosquitto/config/pwfile.txt || exit 1
printf '\nEffective MQTT ACL user stanzas only:\n'
docker exec diaries-mosquitto grep -E '^[[:space:]]*user[[:space:]]' /mosquitto/config/aclfile.txt || exit 1
REMOTE_PLUTO
  then
    echo 'PASS: pluto running-container and MQTT username inventory'
  else
    echo 'FAIL: pluto status could not be collected'; failures=$((failures+1))
  fi

  printf '\n=== finished: %s ===\n' "$(if (( failures == 0 )); then echo PASS; else echo FAIL; fi)"
  printf 'Failed sections: %d\n' "$failures"
  if (( failures == 0 )); then return 0; else return 1; fi
}

collect 2>&1 | tee -- "$LOG"
statuses=("${PIPESTATUS[@]}")
status=${statuses[0]}
if (( statuses[1] != 0 )); then status=1; fi
printf '\nEvidence log: %s\n' "$LOG"
exit "$status"
