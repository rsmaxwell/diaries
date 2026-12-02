# Implementation and acceptance report — 2 December 2026

Status: acceptance and cleanup complete; formal closure approved by user on 2 December 2026. Repository move and publication pending execution.

## Results
- 55 recovered files audited, 19 private keys encrypted in place with byte-exact round-trip validation; 31 public keys and 5 metadata files unchanged. Git exclusion and restrictive modes checked by tool.
- Ansible lookup and builder/setup/bootstrap syntax checks passed. GitHub accepted decrypted ledger-jenkins identity. Builder copy deployment passed (12 OK, 2 changed, 0 failed); generated Jenkins YAML mode 0600, secret task logging/diffs suppressed. Jenkins service and pod healthy; user confirmed all five browser/job checks on 1 December. Fresh Jenkins configuration reload and separate ssh-access copy deployment not tested; unused historical identities not deployed.
- Mango home backup excludes `/.vault_pass.txt` in `/home/richard/scripts/backup/home/excludes-1`; original cron entry removed, `backup.timer` enabled and active. Existing rsync includes key store by default and deletes excluded password from live destination. No change to Btrfs retention.
- Mars live backup: 55 files, 19 encrypted, no plaintext private-key headers or password file. Independent rsync restore into protected tmpfs and `compare-backup` using Keeper password passed; file set and bytes identical and decryption successful.
- Remote received snapshot `20261202-030012Z`: privileged verification passed (55 files, 19 encrypted, 0 plaintext headers, password absent). Unprivileged checks initially failed due to directory ownership/permissions; remote displays bootstrap ownership whereas mars displays richard. No snapshot changes made. Remote verification counts/header checks, not a second full restore.
- Playbooks commit `8a09c0cdf7ec99bc6bcfd0f010975d80b25d640e` pushed; controller feature commit `4f7f0ac`; final controller housekeeping `6857917`, inventory `46b28eb`, clean parent status. Earlier Playbooks revisions also incorporated in parent pointer.

## Limitations and deferred work
- Historical snapshots and legacy Windows/Cygwin controller provisioning source may contain plaintext keys and password copies. Current protection applies only to the central mango key store, not every operational .ssh key. No historical snapshot deletion or key rotation approved. Ordinary deletion is not forensic erasure.
- Legacy Cygwin Ansible bootstraps mango; modernise separately for new repository structure, restore encrypted keys without decrypting during provisioning, recover password from Keeper and review legacy copies. Live mango backup changes verified but original provisioning source not updated.
- Fresh Jenkins configuration load not independently tested; current service and actual job accepted. Separate SSH copy deployment not exercised; syntax and lookup tests passed. These limitations are recorded rather than claiming full testing.

## Hyper-V cleanup — PASS
On 2 December 2026 the administrator PowerShell cleanup inspected all registered VM and checkpoint virtual disk parent chains, found no references to either temporary recovery directory, and deleted only `C:\HyperV-Recovery\mango-20260826` and `C:\HyperV-Recovery\mango-recovery-vm`. Acorn, bob, mango and snowy remained running; all four original mango checkpoint IDs were preserved. Free space reported before 2412.90 GiB, after 2476.49 GiB, reclaimed 63.60 GiB (rounded independently). Evidence: `evidence/terminal/note(20261202-083423).txt`; preliminary inspection: `note(20261202-083148).txt`. No forensic erasure claimed.

## Formal acceptance
User explicitly approved formal closure on 2 December 2026 after review of cleanup results and recorded limitations. All agreed gates accepted; separate SSH copy test and fresh Jenkins reload remain documented exceptions, not claimed as passed. Legacy controller provisioning modernisation deferred. Move feature to complete from outside its directory, commit and push only feature paths; verify resulting repository state. Resume 0058 after publication.
