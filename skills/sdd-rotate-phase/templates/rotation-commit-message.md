# Rotation Commit Message Template — `sdd-rotate-phase`

> **Upstream source:** Aligned with
> [`task-commit/templates/commit-message.md`](../../task-commit/templates/commit-message.md)
> and the Conventional Commits specification.
> For full phase-rotation context see
> [`sdd-rotate-phase/references/rotation-checklist.md`](../references/rotation-checklist.md).

---

## Template

```text
chore(sdd): snapshot phase-<XX> and rotate root docs
# ^ Required subject line. Use exactly this form unless scope differs.
# type    — chore (housekeeping / documentation rotation, no production behaviour change)
# scope   — sdd  (spec-driven development namespace)
# subject — imperative mood, ≤ 72 chars total, no trailing period
#           Replace <XX> with the zero-padded phase number (e.g. 07, 16).
#           Example: chore(sdd): snapshot phase-16 and rotate root docs

Snapshotted to specs/phases/phase-<XX>/:
  - plan.md       (frozen copy of specs/plan.md at phase close)
  - tasks.md      (frozen copy of specs/tasks.md at phase close)
  - validation.md (frozen copy of specs/validation.md at phase close)
  - notes.md      (post-phase learnings: deviations, lessons, risks, follow-ups)
# ^ Body — REQUIRED for phase-rotation commits.
# List every file written into specs/phases/phase-<XX>/.
# Replace <XX> with the actual phase number throughout.
# Wrap lines at 72 characters.

Rotated root docs for phase-<YY>:
  - specs/plan.md       (updated: phase-<YY> section added, prior phases pruned)
  - specs/tasks.md      (updated: phase-<YY> tasks populated)
  - specs/validation.md (updated: phase-<YY> criteria populated)
# ^ Second body paragraph — list every root doc mutated.
# Replace <YY> with the NEXT (incoming) phase number.
# If a root doc was not changed, omit that line.

Refs <TASK-ID>
Phase <XX>
# ^ Footer trailers (each on its own line, no leading spaces):
# Refs <TASK-ID>   — required; the task ID that drove this rotation (e.g. Refs T24-16)
# Phase <XX>       — the phase being CLOSED (e.g. Phase 16, or Phase 16 (v1.18.6))
# Closes #<issue>  — optional; closes a linked GitHub issue if applicable
```

---

## Annotated Examples

### Standard Rotation (phase closes, next phase opens)

```text
chore(sdd): snapshot phase-16 and rotate root docs

Snapshotted to specs/phases/phase-16/:
  - plan.md       (frozen copy of specs/plan.md at phase close)
  - tasks.md      (frozen copy of specs/tasks.md at phase close)
  - validation.md (frozen copy of specs/validation.md at phase close)
  - notes.md      (post-phase learnings: deviations, lessons, risks,
                   follow-ups)

Rotated root docs for phase-17:
  - specs/plan.md       (phase-17 section added, phase-15 rows pruned)
  - specs/tasks.md      (phase-17 tasks populated)
  - specs/validation.md (phase-17 criteria populated)

Refs T16-21
Phase 16
```

---

### Rotation with a Linked Issue

```text
chore(sdd): snapshot phase-07 and rotate root docs

Snapshotted to specs/phases/phase-07/:
  - plan.md
  - tasks.md
  - validation.md
  - notes.md

Rotated root docs for phase-08:
  - specs/plan.md
  - specs/tasks.md

Refs T07-14
Phase 07
Closes #42
```

---

### Partial Rotation (only snapshot, no root-doc mutation yet)

```text
chore(sdd): snapshot phase-04 docs before rotation

Snapshotted to specs/phases/phase-04/:
  - plan.md
  - tasks.md
  - validation.md
  - notes.md

Root docs not yet rotated — phase-05 planning still in progress.

Refs T04-09
Phase 04
```

---

## Quick Checklist

Before committing a phase rotation, confirm:

- [ ] `chore(sdd):` subject prefix used (unless a different type/scope is justified)
- [ ] Phase number is zero-padded to two digits (e.g. `07`, `16`)
- [ ] Subject ≤ 72 characters total, no trailing period, imperative mood
- [ ] Body lists every file written to `specs/phases/phase-<XX>/`
- [ ] Body lists every root doc mutated for the incoming phase
- [ ] `Refs <TASK-ID>` trailer present with the exact task ID
- [ ] `Phase <XX>` trailer references the phase being **closed**
- [ ] One blank line separates subject from body; no blank line before trailers
- [ ] Lines wrapped at 72 characters
