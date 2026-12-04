# 0059-FEAT — Align Editor marquee visibility with Reader

## Type

Feature

## Status

CLOSED — 2026-12-04 (formal closure approved by user).

## Priority

Medium (scheduled after 0058)

## Opened

2026-11-29

## Summary

Bring the **Diaries Editor** source-image marquee display into line with the **Reader**: replace the Editor's current **Use highlight style / Use focus style** toggle with the Reader's **Show all / Show current** interaction, and display other marquees on the same source page using the Reader's approach.

## Background and source baseline

The uploaded 2026-11-29 source bundle shows the Reader's `month-reader.peb` with a **Show all** control, a page-marquee catalogue, dimming/mask behaviour and a separate group of other-marquee targets. In the Editor, `image-viewer.component.html` exposes **Use highlight style / Use focus style** and `image-viewer.component.ts` defines `MarqueeDisplayMode = 'focus' | 'highlight'`, `toggleMarqueeDisplayMode()` and `otherMarquees`. These references are a starting point, **not** an implementation baseline: recheck sources and revisions when the feature starts.

## Coordination and prerequisites

- **Mandatory sequence:** 0055 (URL migration) → 0056 (deployment identities) → 0057 (repository identities) → 0058 (legacy identity retirement) → **0059**.
- The prerequisite is **formal closure of all four earlier features**, not merely successful deployment.
- Start Step 1 only after verifying those closure records and the current Windows parent/submodule and Playbooks revisions.
- No application, deployment, repository, MQTT or database changes are authorised by creation of this feature record.

## Intended behaviour

- The Editor offers the same user-facing **Show all / Show current** control language and display semantics as the Reader, including the treatment of other marquees belonging to the displayed source page.
- **Show current** emphasises the selected/current marquee, matching Reader behaviour.
- **Show all** reveals the other marquees using the Reader's established, visually subdued presentation while keeping the current marquee distinct and identifiable.
- A mode change changes *visibility/presentation only*: it must not change the selected marquee, fragment, URL, edit state or lock ownership.
- Clicking an existing selectable marquee retains the Editor's established navigation/selection behaviour; moving/resizing, lock acquisition/release, drag/zoom/pan, keyboard and touch interactions are preserved.
- Handle pages with zero, one or many marquees; distinguish absent current selection from no image. Agree precise button availability and persistence rules against the Reader's current implementation during Step 1.

## Scope

- Editor Angular source-image viewer UI, SVG overlays/masking, display-mode state, CSS and associated tests.
- Alignment with Reader marquee visibility, opacity, current-selection treatment, accessible names and control state.
- Regression coverage for Editor interaction: selection, edit/move/resize, fragment locking, zoom/pan, route navigation and updates from retained marquee lists.
- Reader behaviour is the **reference**; change Reader only if a demonstrable shared contract defect requires it and is recorded/approved within this feature.

## Out of scope

- Renaming URLs, Docker images, Compose services, GitHub repositories, Jenkins jobs or MQTT identities (0055–0058).
- Responder RPC, PostgreSQL, MQTT retained-topic schemas, image catalogue or persistence changes unless investigation proves an essential defect; document scope changes before proceeding.
- Rewriting already accepted Reader interactions or historical change-control records.

## Acceptance criteria

- [x] All 0055–0058 feature directories are formally CLOSED before implementation begins.
- [x] Editor control uses **Show all / Show current** with the intended state, accessible name and consistent Reader semantics.
- [x] Other marquees on the same page appear with the agreed subdued treatment in **Show all** and are handled correctly in **Show current**; selected marquee remains clear.
- [x] Switching the display mode does not select, deselect, edit or lock a marquee, navigate, or issue unwanted RPCs.
- [x] Selecting another marquee and editing the current one still work; drag/resize, locks, zoom/pan and state refresh regressions pass.
- [x] Zero/one/many marquee cases and no-selected-marquee cases are covered; no stale overlays on page changes.
- [x] Relevant Angular unit/build and consolidated integration/browser checks pass, including Reader consistency and unchanged production routes.
- [x] Source revisions, test results, deployment state, rollback references and user acceptance are retained under this feature.

## Verification and evidence

Maintain implementation notes in `reports/`, logs and receipts in `evidence/`, one-off tools in `tools/` and tests in `tests/` as needed. Use the current source and selected revision at implementation time. Mark steps CLOSED only on accepted evidence; move to `change-control/complete/` only after explicit formal closure approval. Run any closure tooling from outside the moved directory and close Windows Explorer windows holding it.

## Formal closure

- Closure date: 2026-12-04.
- Formal closure explicitly approved by the user.
- All implementation and acceptance activities completed.
- Supplementary Reader no-selection correction implemented
  and accepted.
- Production Editor: 0.0.9-build-92.
- Production Reader: 0.0.9-build-28.
- Production Responder: 0.0.9-build-93 (unchanged).
- Production browser acceptance: 4/4 passed.
- No outstanding acceptance failures.

See [Final acceptance report](reports/2026-12-04-final-acceptance.md)
for revisions, verification evidence, deployment details,
rollback references and observations outside feature scope.
