# Migration dependency register — 2026-11-29

- **0055:** URLs first. `/diaries/` is currently Editor and will become Reader; no unconditional redirect of old Editor root. Unambiguous old deep links only.
- **0056:** Docker images, Compose runtime service identities, Jenkins image publication; keep source repository names until 0057.
- **0057:** GitHub and pipeline repository names, `.gitmodules`/submodule directories and source project/build identifiers; keep production URLs and images unchanged.
- **0058:** Residual active references, MQTT client identity/ACL changes if required, documentation, compatible legacy routes.

The whole programme does **not** rename `diaries/#`, data entities or the Responder. Each stage is separately deployable and uses its predecessor's accepted state. Do not start dependent work while the previous feature is unaccepted.
