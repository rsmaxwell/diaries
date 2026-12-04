# 0059-FEAT — Implementation steps

**Status:** All steps CLOSED; formal closure approved on 2026-12-04.

## Step 1 — Prerequisite gate, current baseline and design — CLOSED (2026-12-03)

- Verify formal closure of 0055, 0056, 0057 and 0058; record the relevant closure commits.
- Check the Windows Diaries parent checkout, `.gitmodules`, `git submodule status`, independent submodule revisions and uncommitted changes; inspect current Reader and Editor source after naming features.
- Compare Reader's Show all/Show current implementation (page marquee collection, masks/overlay and click targets) with Editor's current viewer toggle, selected marquee state and `otherMarquees` handling.
- Agree exact semantics for no selection, no page image, page changes, selecting an “other” marquee, visual priority, keyboard/accessibility and mode reset/persistence.

**Gate:** Dependency closure verified, current baseline recorded and Editor-specific interaction contract agreed.

## Step 2 — Coherent Editor implementation — CLOSED (2026-12-04)

- Replace Editor highlight/focus toggle with Show all/Show current and implement the Reader-equivalent display of other marquees.
- Keep visibility mode independent from current selection, navigation, drag/resize, edit locks and MQTT/RPC operations; avoid unnecessary Reader/Responder changes.
- Update focused Editor tests for rendering, mode switching, zero/one/multiple marquees, selection and edit-state safety.

**Gate:** Complete, reviewable functional increment and relevant unit/build tests passing.

## Step 3 — Consolidated regression, deployment and acceptance — CLOSED (2026-12-04)

- Run consolidated Editor regression/integration/browser checks and Reader visual/interaction comparison, including zoom/pan, marquee editing/locking and navigation.
- Verify local published-smoke with current named images and services; deploy through the established Playbooks process if authorised.
- Record revisions, tests, health, rollback and production/browser acceptance under `reports/` and `evidence/`.

**Gate:** User acceptance and evidence. Formal feature closure requires explicit approval; move from outside the feature directory with Explorer windows closed.

## Final implementation and acceptance outcome

The Editor implementation and supplementary Reader correction
were completed successfully.

Both applications preserve the preferred visibility mode
when no current marquee is available, display all available
marquees and disable the visibility toggle until selection
is possible.

Local development, local Docker, Jenkins publication,
published-smoke and production acceptance all passed.

Final production browser acceptance: 4/4 passed.

See [Final acceptance report](reports/2026-12-04-final-acceptance.md).

Formal closure approved by the user on 2026-12-04.
