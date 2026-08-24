# Phase History — SDD Workflow Skills

This document records the snapshot policy and phase history for the `sdd-workflow` repository.

---

## Snapshot Policy

At the close of each phase:

1. A folder is created here: `specs/phases/phase-XX/`
2. The following files are frozen (copied from root `specs/`):
   - `plan.md` — the phase-relevant sections of the roadmap
   - `tasks.md` — all tasks with final checkbox states
   - `validation.md` — all gates with final `✅ PASS` / `❌ FAIL` states
3. An optional `notes.md` is added capturing:
   - Deviations from the plan
   - Lessons learned
   - Risks discovered
   - Follow-ups for the next phase
4. Root `specs/tasks.md` and `specs/validation.md` are replaced with fresh files for the
   next phase.
5. Root `specs/plan.md` is updated to mark the phase status (e.g. `✅ Complete`).
6. `CHANGELOG.md` is updated with the phase summary.

---

## Rotation Matrix

| Document | Rotate? | Snapshot? |
|----------|---------|-----------|
| `specs/requirements.md` | ❌ No | Optional at major scope changes |
| `specs/plan.md` | ❌ No | ✅ Each phase |
| `specs/tasks.md` | ✅ Yes | ✅ `phases/phase-xx/tasks.md` |
| `specs/validation.md` | ✅ Yes | ✅ `phases/phase-xx/validation.md` |
| `specs/constitution.md` | ❌ No | Rare (audits or major policy changes only) |
| `specs/decisions.md` | ❌ No (append-only) | ❌ No |
| `specs/risk-register.md` | ❌ No (update in place) | ❌ No |
| `specs/spec-index.md` | ❌ No (append) | ❌ No |

---

## Phase History

| Phase | Title | Status | Version | Snapshot |
|-------|-------|--------|---------|---------|
| Phase 1 | Skill Metadata Audit & Version Automation | 🔧 In Progress | v1.0.0 → v1.1.0 | Not yet created |

---

## Frozen Snapshots

*No snapshots yet. The first snapshot will be created at Phase 1 close.*
