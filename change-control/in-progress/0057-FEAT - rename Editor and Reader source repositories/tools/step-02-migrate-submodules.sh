#!/usr/bin/env bash
# 0057 one-time Git submodule directory migration, run from Diaries repository root.
# GitHub repositories must already have been renamed through the GUI.
set -euo pipefail
root=$(git rev-parse --show-toplevel)
cd "$root"
[[ -f .gitmodules && -d diaries-client && -d diaries-web ]] || { echo 'FAIL: expected legacy submodule layout not found'; exit 1; }
for item in 'diaries-client diaries-editor' 'diaries-web diaries-reader'; do
  read -r old new <<< "$item"
  [[ ! -e "$new" ]] || { echo "FAIL: $new already exists"; exit 1; }
  [[ -z $(git -C "$old" status --porcelain) ]] || { echo "FAIL: $old contains uncommitted changes; commit source updates FIRST"; exit 1; }
done
for item in 'diaries-client diaries-editor' 'diaries-web diaries-reader'; do
  read -r old new <<< "$item"
  git mv "$old" "$new"
  git config -f .gitmodules --replace-all "submodule.$old.path" "$new"
  git config -f .gitmodules --replace-all "submodule.$old.url" "../$new.git"
  # retain the section name as the historical git submodule identity; Git uses path and URL
  git -C "$new" remote set-url origin "git@github.com:rsmaxwell/$new.git"
done
git submodule sync
git submodule status
printf '%s\n' 'PASS: source directories moved and submodule URLs synced; inspect git status and commit parent changes.'
