# 0063-DEF — prepared implementation and verification handoff

**Date:** 2026-12-02. **State:** Step 1 in progress; no deployment or production acceptance claimed.

## Source and baselines

Prepared against the supplied `diaries-sources-20261202-210110.zip` and
`playbook-sources-20261202-210104.zip` snapshots. These snapshots do not
contain `.git` directories, Git refs, current branch state or active cluster
state; actual branch names, commit SHAs, uncommitted changes, deployed job
configuration, PVC backing capacity and Jenkins 89/90 failure evidence must be
captured on the owner's Windows and mango/pluto checkouts before applying.
The supplied source snapshot has 0063 under `change-control/todo/` while the
owner reports having moved it to `in-progress`; this package targets the
current `in-progress` feature folder and must not recreate the `todo` folder.

## Implementation contents

- Reader pipeline: `/home/gradle/.gradle-reader`, branch-scoped persistent
  subdirectories keyed by SHA-256 of `BRANCH_NAME`, managed properties in
  protected branch homes, effective path logged (not credentials).
- Responder pipeline: `/home/gradle/.gradle-responder`, same multibranch
  protection and `disableConcurrentBuilds()` / timestamp logging.
- Existing `gradle-pvc` and pod volumeMounts unchanged. Other Gradle consumers
  continue to use the original `.gradle` without modifications to their jobs.
- Playbooks: permanent `setup-gradle-home.sh` preserves existing cache data,
  creates both additional homes with UID/GID 1000:1000 and 0700 directories,
  and writes the same rendered Archiva `gradle.properties` atomically using
  mode 0600. Original `.gradle` remains present.
- Playbooks: `scripts/provision-gradle-homes.sh` non-destructively starts the
  existing `gradle-helper` only if necessary, installs the managed properties,
  cleans temporary files, and restores the original helper scale. Called by
  both `create.sh` and `upgrade.sh`. It can also be invoked standalone after
  applying the builder role; standalone invocation does **not** require a
  cluster recreation or Helm upgrade.
- Ansible rendering of `files/gradle.properties` hardened from 0664 to 0600;
  the templating task already uses `no_log` / `diff: false`.

## Source-level and sandbox checks performed

`tests/test-gradle-isolation.py` passed against the extracted 2026-12-02
source snapshots (all available test assertions). Checked pipeline paths,
branch isolation, concurrent-build declarations, existing PVC mounts, bash
syntax and repeated isolated provisioning with permissions and retained old
cache. The detailed stdout is in `evidence/2026-12-02-local-sandbox-checks.txt`.

**Not yet verified:** live Jenkinsfile parsing/builds, actual host path and
capacity, Ansible file sync to pluto, live helper/pod ownership, live branch
inventory, concurrent Gradle stage overlap, publications/tags/digests, and
physical rollback baseline. Do not mark Step 1 CLOSED until those are recorded.

## Apply order and operating constraints

1. Record git revisions, status, submodule state and active Jenkins baseline.
   Preserve any uncommitted files; compare each ZIP in Beyond Compare.
2. Apply the Playbooks ZIP to the Playbooks repository and the Diaries
   evidence/test ZIP to the Diaries parent repository. Do **not** publish the
   new Jenkinsfile versions yet: automatic builds may start before provisioning.
3. Run the established mango builder Ansible wrapper to install the updated
   builder scripts and secure rendered properties, without a cluster recreate.
   Confirm the wrapper resolves to the checkout that received the patch.
4. On pluto, run existing
   `~/projects/builder/scripts/provision-gradle-homes.sh` to provision the
   persistent volume non-destructively. Verify 1000:1000, modes 0700 and 0600
   and available backing filesystem capacity. Keep secret values out of logs.
   Then compare/apply/commit/publish the independent Reader and Responder
   pipeline ZIPs to their respective repository roots.
5. Trigger and inspect simultaneous Reader and Responder Jenkins builds,
   verify both Gradle stages overlap and succeed, capture timestamps, build
   numbers, images/digests and error-free journal lock logs. Confirm
   same-component concurrency and branch-scoped Gradle homes.
6. Preserve original `.gradle` and avoid changing production image selections.

## Rollback

Restore previous Reader and Responder pipeline commits, and previous builder
role/scripts through Git. Retain pre-existing `.gradle` and both new cache
homes, with no PVC or pod deletion. No data wipe or production deployment is
necessary. The original home must retain the managed properties (the
provisioning script installs them in all three homes).
