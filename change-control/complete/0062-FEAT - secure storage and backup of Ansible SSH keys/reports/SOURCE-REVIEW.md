# Source review — 2026-12-01

- `roles/builder/templates/files/jenkins.yaml.j2`: file lookup for two administrator public keys and Jenkins private key. Vault-aware lookup is retained.
- `roles/ssh-access/tasks/main.yaml`: authorized_key lookup and copy of configured outbound files; copy decrypts Vault source by default; copy already no_log. Actual target SSH keys must be plaintext for OpenSSH.
- `scripts/setup.sh`, `scripts/bootstrap.sh`: no vault option in supplied baseline; candidate adds existing password file.
- `roles/builder/tasks/copy.yaml`: generated Jenkins YAML contains passwords/private key and mode 0664; candidate changes to 0600 and suppresses template loop logging/diffs. `files/sync/scripts/create.sh` uses kubectl cp; verify owner can read before actual deployment.
- `roles/backup-collection/templates/backup/home/backup.sh.j2`: local mars home source; machine/home source /root. Empty includes do not imply exclusion. No verified mango home backup include file supplied. Do not modify unrelated filters.
- Source bundles do not include live private inventory or keys. Live audit and real Ansible tests remain necessary. No production deployment performed.
