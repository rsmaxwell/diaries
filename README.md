# Diaries

Diaries is a personal diary transcription and image-annotation application. It has three application components:

| Component | Repository | Purpose |
| --- | --- | --- |
| `diaries-editor` | `rsmaxwell/diaries-editor` | Angular/TypeScript editor for signed-in users: diaries, pages, fragments, marquees, images and files |
| `diaries-responder` | `rsmaxwell/diaries-responder` | Java service: MQTT RPC, authentication, persistence, locking and retained topic-tree publication |
| `diaries-reader` | `rsmaxwell/diaries-reader` | Java server-rendered, read-only public reader with calendar navigation |

The editor and the reader never change durable state themselves: the editor asks the responder over MQTT RPC, and the
reader only reads the retained topic tree. The responder is authoritative.

Production paths: Editor `/diaries-editor`, Reader `/diaries`, Responder `/diaries-responder`, MQTT over WebSockets
`/mosquitto`.

## Repository layout

This parent repository pins the three components as Git submodules and holds what they share:

```text
diaries/
  README.md                 this file
  ARCHITECTURE.md           system architecture
  docs/                     cross-component design notes
  diaries-editor/           submodule (Angular; built with npm, not Gradle)
  diaries-responder/        submodule and Gradle subproject
  diaries-reader/           submodule and Gradle subproject
  build.gradle, settings.gradle, gradlew, gradlew.bat, gradle/ (versions in gradle/libs.versions.toml)
  compose.development-infrastructure.yaml
  compose.local-docker-build.yaml
  compose.local-published-smoke.yaml
  config/environments/      committed environment files for the local modes (+ local.env.example)
  config/mosquitto/         local broker configuration and helpers
  scripts/windows/          local operating scripts (see scripts/windows/README.md)
  test/
```

Each submodule has its own history; this repository records which revision of each is used together. A component
change is committed and pushed in its own repository first, then the new revision is pinned here.

The Jenkins pipelines live in separate repositories: `diaries-editor-pipeline`, `diaries-reader-pipeline` and
`diaries-responder-pipeline`. Each builds from this repository's `main` (with its submodules) and publishes a
container image `rsmaxwell/diaries-editor`, `rsmaxwell/diaries-reader` or `rsmaxwell/diaries-responder`.
Production image tags are set in the Playbooks repository (`roles/diaries`) and deployed from there.

Change-control records are kept outside the Git repositories, in a separate change-control directory.

## System overview

```text
diaries-editor (browser)                      diaries-reader (Java)
   |  MQTT RPC requests                          ^  retained topics (read-only)
   |  ^ retained topic-tree updates              |  |
   v  |                                          |  v server-rendered pages
MQTT broker  <------------------------------------+  public browser
   ^  |
   |  | RPC requests
   |  v
diaries-responder (Java) --JPA/Hibernate--> PostgreSQL database
   publishes retained topics after committed changes

Static file server: page scans, images and uploaded files (by URL, not over MQTT)
```

The main architectural idea is:

```text
RPC requests express intent.
Retained MQTT topics publish reality.
The database is the durable source of truth.
```

The editor normally updates what it shows from the retained live objects rather than from RPC replies alone.
See `ARCHITECTURE.md` for detail.

## Main components

### diaries-editor

Angular application for signed-in users. It handles sign-in and token refresh, sends MQTT RPC requests (create,
update, delete, lock, unlock), subscribes to retained live objects, keeps selection and editing state (including
unsaved drafts), and shows images from the static file server. See `diaries-editor/README.md`.

### diaries-responder

The authoritative server process. It authenticates and authorises RPC requests, enforces locking and idempotency,
manages JPA/Hibernate persistence, publishes the retained topic tree after committed changes, and reconciles
database and file state on startup. See `diaries-responder/README.md`.

### diaries-reader

A sibling Java process and read-only projection. It subscribes to the canonical retained Diary, Page, Fragment,
Marquee and Image topics, rebuilds an in-memory model, and serves HTML pages. It has no database, no MQTT publish
or RPC, and no content-changing route. See `diaries-reader/README.md`.

### MQTT broker

Carries both the RPC traffic between the editor and the responder and the retained live-object topics read by the
editor and the reader.

### PostgreSQL database

Stores the durable application state. The retained topic tree is a live distribution layer derived from it.

### Static file server

Serves large binary content (page scans, images, uploaded files). MQTT messages carry references and metadata,
never file contents.

## Durable dataset and mutable Files storage

PostgreSQL and the mutable uploaded-file tree are one durable dataset. The operating invariant is:

```text
one effective database dataset <-> one effective mutable Files root
```

`DIARIES_FILES_DIR` is the local/runtime selector for the mutable Files **leaf directory**. It is a directory name such as `files-development-infrastructure` or `files-development-common`, not an absolute path. Docker combines it with `DIARIES_NAS_CONTENT_PATH` and mounts the selected physical tree at the stable responder path `/data/files`. The original diary-page scans remain under the separate shared `diaries` tree and are mounted read-only.

The three committed local environment files contain isolated defaults:

| Mode | Database default | Files default |
| --- | --- | --- |
| `development-infrastructure` | `./data/database/development-infrastructure` | `files-development-infrastructure` |
| `local-docker-build` | `./data/database/local-docker-build` | `files-local-docker-build` |
| `local-published-smoke` | `./data/database/local-published-smoke` | `files-local-published-smoke` |

Local scripts load the mode-specific environment first and ignored `config/environments/local.env` second. The normal developer configuration may deliberately override **both** selectors so all three modes use the same pair:

```text
DIARIES_DB_DATA_DIR=./data/database/common
DIARIES_FILES_DIR=files-development-common
```

That sharing is intentional only because both durable sides are shared together. A database-only or Files-only override is invalid and the Windows launch tooling rejects it. To return to the isolated committed defaults, remove/comment both common overrides from `local.env`, or replace both with another valid matched pair; do not change only one selector.

Direct Windows responder startup follows the same rule. `scripts/windows/development-infrastructure/prepare-responder-config.bat` loads the two environment files in the same order, validates the pair, and generates an ignored effective responder JSON from the developer-owned base configuration. Only `diaries.files` is replaced with the effective `DIARIES_FILES_DIR`, so direct development and Docker do not acquire separate storage-selection rules.

The physical directory name is deliberately not part of the application data contract. Browser URLs remain `/files/...`, and persisted `Image.relativePath` values remain relative to the selected Files root with no environment prefix.

Before an upload/delete/reconciliation test, database restore, or other destructive operation, identify the **effective** database and Files root after overrides. On Windows, the launch/maintenance scripts validate and report that pair; the reusable helpers are under `scripts/windows/common/`.

Use the backup type deliberately:

- **database-only** (`backup-db-to-binary` / `backup-db-to-sql`) for database-focused inspection, migration or rollback work where the operator is separately managing the matching Files state;
- **complete-dataset** (`backup-dataset`) for disaster recovery, durable rollback points and any backup expected to recover the complete mutable Diaries dataset.

A complete backup contains both PostgreSQL representations, the exact durable mutable Files snapshot, a schema-2 manifest and checksum/inventory evidence captured while mutable writers are quiesced. A complete restore consumes one such directory, creates a mandatory verified pre-restore safety backup, replaces rather than merges the Files tree, restores the custom PostgreSQL dump, and returns writers only after database/Files/catalogue/replay postflight succeeds. The shared read-only original diary scan tree, MQTT retained topics, application images/binaries, credentials and platform/NAS backups are deliberately outside this application-dataset backup.

Never temporarily point independently changed databases back at one shared mutable Files tree merely to simplify rollback. Once roots have diverged, automatic re-sharing can make one dataset delete or overwrite bytes belonging to another. Preserve isolated copies and reconcile explicitly instead.

See `scripts/windows/README.md` for the complete local backup/restore procedure and the Playbooks `roles/diaries/README.md` / deployed `scripts/README.md` for the production procedure.

## Typical development workflow

Clone with submodules (or initialise them in an existing clone):

```bash
git clone --recurse-submodules <repository-url>
git submodule update --init --recursive
```

On Windows, start the local infrastructure (PostgreSQL and Mosquitto in Docker), then the components:

```bat
scripts\windows\development-infrastructure\start.bat
diaries-responder\scripts\windows\run-responder.bat
diaries-reader\scripts\windows\run-reader.bat

cd diaries-editor
npm ci
npm start
```

Build and test:

```bat
.\gradlew.bat :diaries-responder:build
.\gradlew.bat :diaries-reader:build
cd diaries-editor && npm test -- --watch=false
```

See `scripts\windows\README.md` for the other local modes (`local-docker-build`, `local-published-smoke`) and
the backup and restore scripts.

## Design principles

* The responder is server-authoritative.
* The editor presents and edits state but does not own persistence rules.
* Database updates should happen inside well-defined transactions.
* Retained MQTT messages should reflect committed state.
* Operations such as unlock and delete should be safe and idempotent where practical.
* Images and large files should be served by the static file server, not embedded in MQTT messages.
* Editor and responder behaviour should be kept consistent, especially around locking, deletion, and retained topic updates.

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

## Related documentation

* `ARCHITECTURE.md`: system architecture, retained topic tree, locking and fragment ownership.
* `docs/IMAGE-FRAGMENT-AUTHORING.md`: ImageFragment authoring and operations.
* `docs/IMPLEMENTATION.md`: editor footer version display.
* `scripts/windows/README.md`: local modes, environment precedence, backup and restore.
* `config/mosquitto/README.md`: local broker configuration.
* `diaries-editor/README.md`, `diaries-responder/README.md`, `diaries-reader/README.md`: component notes.
