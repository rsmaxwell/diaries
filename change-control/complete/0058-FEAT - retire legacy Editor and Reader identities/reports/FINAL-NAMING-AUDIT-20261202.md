# Final naming cleanup, 2026-12-02

Based on the 11:46 source exports. Local baseline and functional acceptance passed; cache/URL rebuild passed, targeted browser and header checks pending.

Rename production config/client and config/web to config/editor and config/reader, with matching template paths and Compose mounts. Rename shell-prompt helpers and update managed-script protection and tests. Remove superseded source paths after ZIP overlay. Preserve old deployed config directories until successful cutover and rollback review; do not delete data volumes.

Private inventory and encrypted Vault migration remains pending. Inspect standalone mosquitto playbook host group before changing its separate credential store. No secrets included in this package. Historical 0051 image reference and fixture provenance retained; MQTT clientId and Java package names are not deployment identities. No formal step closure claimed.
