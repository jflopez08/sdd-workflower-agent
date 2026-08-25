---
name: rotate-phase-sdd
description: >-
  Complete current phase, snapshot documentation, and prepare for next phase in a spec-driven
  development project. Use this skill whenever a SDD phase is finishing and you need to snapshot
  the executed tasks and validation, clear the root specs/ files for the next phase, and update
  the plan, changelog, and phase history. Also trigger for "/rotate-phase-sdd", "complete the
  current phase", "snapshot phase and start next phase", "rotate phase", or "finish phase and
  prepare phase N+1".
metadata:
  user-invocable: true
  disable-model-invocation: false
  author: Product Excellence Office
  version: "1.2.0"
  display_name: Rotate Phase (SDD)
  short_description: Completes the current SDD phase, snapshots specs/ artifacts into phases/phase-XX/, and prepares for the next phase.
  iconName: renew
  example_prompts:
    - "/rotate-phase-sdd"
    - "Complete the current phase and start the next one"
    - "Rotate phase 01 of the SDD project"
    - "/rotate-phase-sdd 02"
    - "Snapshot phase 01 and prepare phase 02"
---

# Rotate Phase (SDD)

Complete the current SDD phase, freeze its artifacts into `specs/phases/phase-XX/`, and
prepare `specs/tasks.md` and `specs/validation.md` for the next phase.

## Usage

```
/rotate-phase-sdd
```

Or with optional phase number:

```
/rotate-phase-sdd 01
```

---

## ⚠️ Mandatory File Placement Rule

**All snapshot files and rotated spec files MUST be written inside `specs/` — never at the project root.**

This rule applies to every file operation performed during a phase rotation:

| Action | Required path | ❌ Never do this |
|--------|--------------|-----------------|
| Phase snapshot folder | `specs/phases/phase-XX/` | `phases/phase-XX/` at project root |
| Frozen plan | `specs/phases/phase-XX/plan.md` | `phases/phase-XX/plan.md` at root |
| Frozen tasks | `specs/phases/phase-XX/tasks.md` | `phases/phase-XX/tasks.md` at root |
| Frozen validation | `specs/phases/phase-XX/validation.md` | `phases/phase-XX/validation.md` at root |
| Phase notes | `specs/phases/phase-XX/notes.md` | `phases/phase-XX/notes.md` at root |
| Phase history index | `specs/phases/README.md` | `phases/README.md` at root |
| Rotated tasks (next phase) | `specs/tasks.md` | `tasks.md` at project root |
| Rotated validation (next phase) | `specs/validation.md` | `validation.md` at project root |

**Before writing any file during this rotation, verify the path starts with `specs/`.** If `specs/phases/` does not yet exist, create it before proceeding.

The only files that legitimately live outside `specs/` during a rotation are: `CHANGELOG.md` (root) and git commands that stage or tag.

---

## Step 0 — Determine the Current Phase Number

1. Read `specs/tasks.md` (or `specs/plan.md` if tasks is empty) to identify the current phase.
2. If the user passed a phase number (e.g. `/rotate-phase-sdd 02`), use that; otherwise infer it
   from the phase heading in `specs/tasks.md`.
3. Determine the next phase number: `current + 1`, zero-padded (e.g. `01` → `02`).

---

## Step 1 — Validate Phase Completion

Before snapshotting, verify the phase is actually done:

1. Read `specs/tasks.md` — confirm every task is marked `[x]` (completed).
   If any task is `[ ]` or `[-]`, list the incomplete tasks and ask the user to confirm
   they want to rotate anyway.
2. Read `specs/validation.md` — confirm exit criteria and merge readiness checklist are checked.
3. Read the current phase section in `specs/plan.md` — verify exit criteria are satisfied.
4. Check `specs/risk-register.md` (if present) — note any 🔴 Open risks that should be
   addressed before rotating.

---

## Step 2 — Update Progress Documents

1. **`CHANGELOG.md`** (root) — prepend a new entry for the phase completion:
   ```markdown
   ## [Phase XX Complete] - YYYY-MM-DD

   ### Phase XX Deliverables
   - <key deliverable from tasks.md>
   - <key deliverable from tasks.md>
   ```
   Insert after the file header, before the first existing `## [` entry.

2. **`specs/plan.md`** — mark the current phase as `✅ Complete` in the phase status table and
   update the phase's section with a completion note.

3. **`specs/phases/README.md`** (create if absent) — append a row to the phase history table:
   ```markdown
   | Phase XX | YYYY-MM-DD | <one-line summary of deliverables> |
   ```

4. **`specs/spec-index.md`** (if present) — update any capabilities introduced in this phase
   from `Planned` to `Implemented`.

5. **`specs/risk-register.md`** (if present) — update risk statuses based on mitigations delivered
   in this phase.

---

## Step 3 — Create Phase Snapshot

1. Create `specs/phases/phase-XX/` (where `XX` = current phase, zero-padded).
2. **Freeze executed artifacts** (copy, do not move — preserve root files until rotation is confirmed):
   - `cp specs/plan.md specs/phases/phase-XX/plan.md` (or the relevant phase section excerpt)
   - `cp specs/tasks.md specs/phases/phase-XX/tasks.md`
   - `cp specs/validation.md specs/phases/phase-XX/validation.md`
3. **Write `specs/phases/phase-XX/notes.md`** capturing:
   - Summary of what was delivered
   - Deviations from the original plan and why
   - Lessons learned
   - Risks discovered or escalated
   - Follow-ups and carryover for the next phase

---

## Step 4 — Rotate Root Files for the Next Phase

After snapshot is confirmed:

1. **Clear `specs/tasks.md`** — replace with a fresh header for phase `NN+1`:
   ```markdown
   # Tasks — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 In Progress

   ## Task List
   <!-- Tasks will be added here as planning for Phase NN+1 proceeds -->
   ```

2. **Clear `specs/validation.md`** — replace with a fresh header for phase `NN+1`:
   ```markdown
   # Validation — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 Pending

   ## Acceptance Criteria
   <!-- Validation criteria will be added here as planning proceeds -->
   ```

3. **Do NOT rotate** `specs/requirements.md`, `specs/constitution.md`, `specs/decisions.md`,
   `specs/risk-register.md`, or `specs/spec-index.md` — these are living documents.

---

## Step 5 — Git Operations

1. Stage all changes:
   ```bash
   git add specs/ CHANGELOG.md
   ```
2. Create a phase completion commit:
   ```bash
   git commit -m "chore(phase-XX): complete phase XX — rotate to phase NN+1"
   ```
3. If this phase corresponds to a version tag (per `specs/plan.md`), tag it:
   ```bash
   git tag -a v<version> -m "Phase XX complete — v<version>"
   git push origin v<version>
   ```
4. Push the commit:
   ```bash
   git push origin <branch>
   ```

---

## Step 6 — Report Summary

Print a summary:
```
✅ Phase XX complete

Snapshot created:  specs/phases/phase-XX/
Frozen:            tasks.md, validation.md, plan.md (phase excerpt), notes.md
Rotated:           specs/tasks.md, specs/validation.md (cleared for Phase NN+1)
Plan updated:      Phase XX marked ✅ Complete
Changelog updated: CHANGELOG.md

Next steps:
  - Populate specs/tasks.md with Phase NN+1 tasks from specs/plan.md
  - Update specs/validation.md with Phase NN+1 acceptance criteria
  - Run /status-sdd when tasks are added
```

---

## Phase Completion Checklist

Before rotating, ensure:

- ✅ All tasks in `specs/tasks.md` marked `[x]`
- ✅ All validation criteria in `specs/validation.md` checked
- ✅ Exit criteria in `specs/plan.md` phase section satisfied
- ✅ `specs/phases/phase-XX/` snapshot created with all four files
- ✅ Root `specs/tasks.md` and `specs/validation.md` cleared for next phase
- ✅ `CHANGELOG.md` updated with phase summary
- ✅ `specs/plan.md` phase status updated to ✅ Complete
- ✅ Phase completion commit pushed
