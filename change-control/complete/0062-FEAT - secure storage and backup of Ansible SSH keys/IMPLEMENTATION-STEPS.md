# 0062-FEAT — Implementation steps

Implementation and backup steps CLOSED; cleanup accepted and formal closure approved 2026-12-02. Repository move and publication remain to be executed. See the acceptance report for evidence and agreed limitations.

## 1 — Baseline and coherent implementation — CLOSED
- Record controller/playbooks/inventory/Diaries revisions and working changes. Audit key tree using tools/vault-keys.py audit; unknown types, symlinks, tracked or unignored files fail closed.
- Review live key consumers (including external scripts and inventory); ordinary ssh cannot read Vault ciphertext. Source review found builder lookup and ssh-access copy (automatic decrypt); setup/bootstrap wrappers need vault password. Apply separate Playbooks ZIP; review changes before deployment.
- Independently save existing vault password in Keeper and confirm retrieval, without logging it. Confirm ordinary backup excludes password before including key tree. Pause overlapping controller backup/config deployments during conversion.
- Run tool encrypt; stages ciphertext, validates byte-exact decrypt before replacing individual files atomically. Interrupted conversion may leave mixed state; rerun safely. No plaintext staging or rollback archive. Historical originals remain available until closure.
- Run tool verify and actual Ansible lookup/copy checks. Verify Jenkins render path and deployed file mode; test GitHub credential via protected temporary key in tmpfs or real Jenkins checkout. Do not deploy unused identities. Do not use --diff for secret tasks.

## 2 — Backup integration and consolidated verification — CLOSED
- Locate actual mango backup include/exclude files and execution/restore workflow; supplied mars role is not evidence of mango collection. Add exact keys directory to existing backup if required; exclude .vault_pass.txt and any other plaintext copies of password/keys. Check effective precedence and actual destination. Do not change unrelated mars backup rules.
- Verify encrypted tree on an independently restored backup with tool compare-backup PATH; use password recovered from Keeper (secure temporary password file, not evidence). Confirm all bytes match, private files encrypted and permissions safe. Record only counts/results, revisions and paths, never secrets. Audit existing snapshots/old plaintext copies; no deletion of established recovery points without separate approval.
- Verify real Jenkins Git checkout and relevant SSH deployment (safe local copy test plus appropriate live acceptance), record results. Review actual Jenkins config permissions and runtime consumers before applying builder role.

## 3 — Housekeeping and formal closure — CLOSED
- After accepted backup restore, remove only C:\HyperV-Recovery\mango-20260826 and C:\HyperV-Recovery\mango-recovery-vm; verify no attached disk refers to either path and original four checkpoints retained. Ordinary deletion is not forensic erasure. Record cleanup and reclaim ~63 GiB. Do not remove original checkpoints.
- Document recovery procedure and any residual plaintext risks. Obtain closure approval and move feature from outside feature directory with Explorer windows closed. Resume 0058 after repository publication.
