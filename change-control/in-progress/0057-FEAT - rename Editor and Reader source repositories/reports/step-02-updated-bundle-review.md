# 0057 Step 2 — Updated source-bundle reconciliation (2026-11-30)

Source inputs: `diaries-sources-20261130-143110.zip` and `playbook-sources-20261130-143104.zip`. Step 1 is CLOSED; the 0056 feature is already in complete and is not part of this change.

Both source submodules have been moved and initialised per user logs, and GitHub repositories renamed. The bundled pipeline updater still uses native Windows Git `--show-toplevel` output as a Cygwin shell directory and also changes the reader smoke-test alias. This replacement uses the current Cygwin directory and leaves smoke-test names and MQTT configuration unchanged.

The latest Playbooks bundle contains BOTH old and new Jenkins Job DSL job directories. Do not deploy/reseed Jenkins until an in-place history-preserving job migration is prepared and old definitions removed from active source. Existing Jenkins histories at Step 1: Editor 172, Reader 766.

The updater is deliberately limited to the existing pipeline checkouts. Inspect and commit/push each pipeline independently after applying. The parent and Playbooks remain uncommitted pending integrated verification.
