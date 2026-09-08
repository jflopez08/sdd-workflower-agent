# Current Tasks — SDD Workflow Skills

**Phase:** 17 — `task-implement` Skill Enhancement

**Version:** v1.16.0 → v1.17.0

**Target Release:** `v1.17.0`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> At Phase 17 close, this file will be snapshotted to
> `specs/phases/phase-17/tasks.md` before root rotation.
>
> **Phase 16 tasks** are archived in [`specs/phases/phase-16/tasks.md`](phases/phase-16/tasks.md).

---

## Phase 17 — `task-implement` Skill Enhancement

### Overview

Phase 17 slims `task-implement/SKILL.md` to ≤ 500 lines by extracting supporting content into
companion reference files, following the `external-references/persona-creator/` directory pattern,
adds companion skills cross-references, evaluates existing agent personas for reuse, and adds eval
infrastructure so `task-implement` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite
- **B**: Reference Files
- **C**: Templates
- **D**: Agent Personas
- **E**: Eval Infrastructure
- **F**: SDD Docs Phase 17

### Task Index

Tasks will be fully populated in Workstream F.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T17-01  | Rewrite `task-implement/SKILL.md` (≤ 500 lines) | A | — | [ ] |
| T17-02  | Create Reference Files | B | — | [ ] |
| T17-03  | Create Templates | C | — | [ ] |
| T17-04  | Evaluate agent personas for `task-implement` (DEC-031) | D | — | [ ] |
| T17-05  | Author `agents/task-implement-assistant.yaml` (if needed) | D | T17-04 | [ ] |
| T17-06  | Create `task-implement/evals/evals.json` (6 prompts) | E | — | [ ] |
| T17-07  | Create `task-implement/evals/train.json` (≥ 20 entries) | E | — | [ ] |
| T17-08  | Copy shared `eval-viewer/` pattern into `task-implement/` | E | — | [ ] |
| T17-09  | Create `task-implement/scripts/validate_skill.py` | E | — | [ ] |
| T17-10  | Update `scripts/ci-validate.sh` to include `task-implement` | E | T17-06, T17-07, T17-09 | [ ] |
| T17-11  | Update `specs/tasks.md` (this file) with full tasks | F | — | [ ] |
| T17-12  | Update `specs/validation.md` with Phase 17 gates | F | T17-11 | [ ] |
| T17-13  | Update `specs/spec-index.md` (SPEC-090 – SPEC-094) | F | T17-01 – T17-10 | [ ] |
| T17-14  | Snapshot Phase 17 and cut v1.17.0 | F | All | [ ] |
