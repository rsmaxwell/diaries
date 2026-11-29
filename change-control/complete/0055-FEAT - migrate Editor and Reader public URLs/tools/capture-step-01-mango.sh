#!/usr/bin/env bash
# Read-only script; streamed from Windows via ssh mango 'bash -s'.
printf 'Host: %s\nUTC: %s\n' "$(hostname)" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
printf 'User: %s\n' "$(id -un)"
errors=0
found_diaries=0
found_playbooks=0
for dir in "$HOME/diaries" "$HOME/playbooks" "$HOME/ansible-controller" "$HOME/ansible-controller/playbooks" "$HOME/ansible-controller/inventory" "$HOME/inventory"; do
  printf '\n=== Candidate checkout: %s ===\n' "$dir"
  if [[ -d "$dir" ]] && git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if [[ "$dir" == "$HOME/diaries" ]]; then found_diaries=1; fi
    if [[ "$dir" == "$HOME/playbooks" || "$dir" == "$HOME/ansible-controller/playbooks" ]]; then found_playbooks=1; fi
    git -C "$dir" rev-parse --show-toplevel HEAD
    git -C "$dir" branch --show-current
    git -C "$dir" status --short --branch --untracked-files=normal
    git -C "$dir" diff --stat
    if [[ -f "$dir/.gitmodules" ]]; then
      printf '%s\n' '--- submodules ---'
      git -C "$dir" submodule status
    fi
  elif [[ -d "$dir" ]]; then
    echo 'Directory exists but is not a Git checkout'
  else
    echo 'Missing'
  fi
done
if (( found_diaries == 0 )); then echo 'FAIL: mango Diaries Git checkout not found'; errors=$((errors+1)); fi
if (( found_playbooks == 0 )); then echo 'FAIL: mango Playbooks Git checkout not found'; errors=$((errors+1)); fi
printf '\n=== Default Ansible inventory (hostnames only; not var values) ===\n'
if command -v ansible-inventory >/dev/null 2>&1; then
  if [[ -f "$HOME/.vault_pass.txt" ]]; then
    ansible-inventory --graph --vault-password-file "$HOME/.vault_pass.txt"
  else
    ansible-inventory --graph
  fi
  rc=$?
  printf 'ansible-inventory rc: %s\n' "$rc"
  if (( rc != 0 )); then errors=$((errors+1)); fi
else
  echo 'FAIL: ansible-inventory not available'
  errors=$((errors+1))
fi
printf '\n=== Default inventory file paths (not contents) ===\n'
if [[ -d /etc/ansible ]]; then
  find /etc/ansible -maxdepth 3 -type f -print | sort
else
  echo '/etc/ansible not found'
fi

printf '\nMango critical errors: %s\n' "$errors"
(( errors == 0 ))
