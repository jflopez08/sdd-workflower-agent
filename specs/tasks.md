# Current Tasks — SDD Workflow Skills

**Phase:** 19 — `sdd-docs` Skill Enhancement

**Version:** v1.18.0 → v1.18.1

**Target Release:** `v1.18.1`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> At Phase 19 close, this file will be snapshotted to
> `specs/phases/phase-19/tasks.md` before root rotation.
>
> **Phase 18 tasks** are archived in [`specs/phases/phase-18/tasks.md`](phases/phase-18/tasks.md).

---

## Phase 19 — `sdd-docs` Skill Enhancement

### Overview

Phase 19 enriches `sdd-docs/SKILL.md` with supporting files and directories following the
`external-references/persona-creator/` pattern, adds companion skills cross-references (`git-workflows`,
`github-cli`, `git-workflows-runner`, `gh-workflows-runner`), enforces the dependency-order rule
for task generation, and adds eval infrastructure so `sdd-docs` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 3 tasks
- **C**: Templates — 2 tasks
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 19 — 6 tasks

### Task Index

Tasks are ordered by dependency depth: no-dependency tasks first, then tasks grouped by increasing
number of internal dependencies.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T19-01 | Create `sdd-docs/references/task-ordering-guide.md` | B | — | [ ] |
| T19-02 | Create `sdd-docs/references/companion-skills.md` | B | — | [ ] |
| T19-03 | Create `sdd-docs/references/troubleshooting.md` | B | — | [ ] |
| T19-04 | Create `sdd-docs/templates/tasks-ordered.md` | C | — | [ ] |
| T19-05 | Create `sdd-docs/templates/phase-notes.md` | C | — | [ ] |
| T19-06 | Create `sdd-docs/evals/train.json` (≥ 20 entries) | E | — | [ ] |
| T19-07 | Copy shared `eval-viewer/` pattern into `sdd-docs/eval-viewer/` | E | — | [ ] |
| T19-08 | Create `sdd-docs/scripts/validate_skill.py` | E | — | [ ] |
| T19-09 | Update `specs/tasks.md` (this file) | F | — | [ ] |
| T19-10 | Record DEC-033 in `specs/decisions.md` | F | — | [ ] |
| T19-11 | Evaluate existing personas for `sdd-docs` reuse (DEC-033) | D | T19-10 | [ ] |
| T19-12 | Update `specs/validation.md` with Phase 19 gates | F | T19-09 | [ ] |
| T19-13 | Rewrite `sdd-docs/SKILL.md` (v1.18.1) | A | T19-01, T19-02, T19-03 | [ ] |
| T19-14 | Create `sdd-docs/evals/evals.json` (6 prompts) | E | T19-13 | [ ] |
| T19-15 | Author `agents/sdd-docs-coordinator.yaml` (if DEC-033 warrants) | D | T19-11 | [ ] |
| T19-16 | Update `scripts/ci-validate.sh` to include `sdd-docs` | E | T19-06, T19-08, T19-14 | [ ] |
| T19-17 | Update `specs/spec-index.md` (SPEC-100 – SPEC-104) | F | T19-01 – T19-16 | [ ] |
| T19-18 | Snapshot Phase 19 → `specs/phases/phase-19/` and cut `v1.18.1` release | F | T19-01 – T19-17 | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 19**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agents/*.yaml`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
