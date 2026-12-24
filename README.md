# ansible-playbooks

## Btrfs snapshots

`mars` and `backup` use the shared `roles/snapshots` role. New snapshots are native read-only Btrfs subvolume snapshots named with UTC timestamps (`YYYYMMDD-HHmmssZ`) under a dedicated `@snapshots` subvolume. The role installs separate systemd timers for hourly creation and retention pruning.

During migration from Snapper, new Snapper timeline/boot creation is disabled while `snapper-cleanup.timer` is deliberately left active so legacy numeric-ID snapshots can age out naturally. See `roles/snapshots/README.md` for the layout, retention policy, commands and safety boundaries.

## Line endings

All Diaries repositories (this one, its three submodules and the three pipeline repositories) store text files with
LF line endings, and check them out with LF on every platform. Windows batch files (`*.bat`, `*.cmd`) are the only
exception: they are checked out with CRLF. This is set in each repository's `.gitattributes`
(`* text=auto eol=lf`) and `.editorconfig` (`end_of_line = lf`), so it does not depend on local Git settings.

Recommended settings on Windows:

- Git: `git config --global core.autocrlf false` (the Git for Windows installer sets `true` at system level).
- VS Code: `Files: Eol` = `\n`.
- Eclipse: Window > Preferences > General > Workspace, "New text file line delimiter" = Unix.

Checking a working copy: `git ls-files --eol` should show `i/lf` for every text file, and `w/crlf` only for batch
files. Introduced by 0097-CHG.

