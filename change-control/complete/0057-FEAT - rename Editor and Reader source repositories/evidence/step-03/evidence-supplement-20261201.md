# 0057 Step 3 — supplementary evidence (2026-12-01)

The original terminal logs were provided by the user. They are preserved verbatim in this directory:

- `ansible-deployment-20261201.log`: mango Ansible deployment, recap failed=0, exit status 0.
- `production-container-health-20261201.log`: pluto all five healthy, rendered Compose tags, systemd active.
- `production-image-identities-20261201.log`: pluto Docker inspect values for Editor 89, Reader 22 and Responder 88, including local immutable image IDs. These are image IDs, **not registry manifest digests**.
- `playbooks-source-reconciliation-20261201.log`: mango Playbooks baseline 1e8b4a8 and outstanding tracked and untracked 0057 changes. This log predates the final Playbooks commit.

The previously supplied `predeployment-playbooks-diff.txt` and acceptance report remain authoritative for the original assessment. Record final Playbooks commit separately after it is made.
