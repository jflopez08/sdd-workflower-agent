# Current Tasks — SDD Workflow Skills

**Phase:** 18 — `task-verify` Skill Enhancement

**Version:** v1.17.0 → v1.18.0

**Target Release:** `v1.18.0`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> At Phase 18 close, this file will be snapshotted to
> `specs/phases/phase-18/tasks.md` before root rotation.
>
> **Phase 17 tasks** are archived in [`specs/phases/phase-17/tasks.md`](phases/phase-17/tasks.md).

---

## Phase 18 — `task-verify` Skill Enhancement

### Overview

Phase 18 slims `task-verify/SKILL.md` to ≤ 500 lines by extracting supporting content into
companion reference files, following the `external-references/persona-creator/` directory pattern,
adds companion skills cross-references, evaluates existing agent personas for reuse, and adds eval
infrastructure so `task-verify` participates in the CI eval gate.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 1 task
- **D**: Agent Personas — 2 tasks
- **E**: Eval Infrastructure — 5 tasks
- **F**: SDD Docs Phase 18 — 6 tasks

### Task Index

> ⚠️ Tasks will be populated by `sdd-populate-tasks` at Phase 18 start.

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T18-01 | TBD | B | — | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 18**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> - **Any SKILL.md in a managed skill directory that is created or modified** — activate
>   `skill-creator` first:
>   ```
>   use_skill("skill-creator")
>   ```
>
> - **Any agent persona YAML file in `agents/` that is created or modified** — activate
>   `persona-creator` first:
>   ```
>   use_skill("persona-creator")
>   ```
>
> A task that modifies both a SKILL.md and an `agents/` file must activate **both** skills
> before proceeding.

---

## Upcoming Phases

| Phase | Title | Target Release |
|-------|-------|----------------|
| Phase 19 | TBD | v1.19.0 |
