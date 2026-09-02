# Current Tasks — SDD Workflow Skills

**Phase:** 12 — `python-qa` Skill Enhancement

**Version:** v1.11.0 → v1.12.0

**Target Release:** `v1.12.0`

**Status:** 🔲 Planned

---

> **Lifecycle notice**
>
> **At Phase 12 close:** This file will be snapshotted verbatim to `specs/phases/phase-12/tasks.md`
> before any changes are made to the root file.
>
> **Phase 11 tasks** are archived in [`specs/phases/phase-11/tasks.md`](phases/phase-11/tasks.md).

---

## Phase 12 — `python-qa` Skill Enhancement

### Overview

Phase 12 slims `python-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
companion files under `references/`, `templates/`, and `scripts/`. Workstream A rewrites
`SKILL.md` with version bumped to `"1.12.0"`. Workstream B adds four reference files
(`testing-patterns.md`, `linting-config.md`, `ci-templates.md`, `type-annotation-guide.md`).
Workstream C adds four templates (`test_module.py`, `ruff.toml`, `mypy.ini`,
`pre-commit-config.yaml`). Workstream D creates `bootstrap_qa.sh` and `run_checks.sh` scripts.
Workstream E creates the `python-qa-runner.yaml` headless agent persona. Workstream F
adds full eval infrastructure. Workstream G closes the phase with SDD docs updates and the
v1.12.0 release.

**Workstreams:**
- **A**: SKILL.md Rewrite — 1 task
- **B**: Reference Files — 4 tasks
- **C**: Templates — 4 tasks
- **D**: Scripts — 2 tasks
- **E**: Agent Persona — 1 task
- **F**: Eval Infrastructure — 5 tasks
- **G**: SDD Docs & Phase Close — 2 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T12-01 | Rewrite `python-qa/SKILL.md` (≤ 500 lines, version 1.12.0) | A | [ ] |
| T12-02 | Create `python-qa/references/testing-patterns.md` | B | [ ] |
| T12-03 | Create `python-qa/references/linting-config.md` | B | [ ] |
| T12-04 | Create `python-qa/references/ci-templates.md` | B | [ ] |
| T12-05 | Create `python-qa/references/type-annotation-guide.md` | B | [ ] |
| T12-06 | Create `python-qa/templates/test_module.py` | C | [ ] |
| T12-07 | Create `python-qa/templates/ruff.toml` | C | [ ] |
| T12-08 | Create `python-qa/templates/mypy.ini` | C | [ ] |
| T12-09 | Create `python-qa/templates/pre-commit-config.yaml` | C | [ ] |
| T12-10 | Create `python-qa/scripts/bootstrap_qa.sh` | D | [ ] |
| T12-11 | Create `python-qa/scripts/run_checks.sh` | D | [ ] |
| T12-12 | Create `agents/python-qa-runner.yaml` | E | [ ] |
| T12-13 | Create `python-qa/evals/evals.json` | F | [ ] |
| T12-14 | Create `python-qa/evals/train.json` | F | [ ] |
| T12-15 | Copy eval-viewer into `python-qa/eval-viewer/` | F | [ ] |
| T12-16 | Create `python-qa/scripts/validate_skill.py` | F | [ ] |
| T12-17 | Update `scripts/ci-validate.sh` to include `python-qa` | F | [ ] |
| T12-18 | Update SDD docs and spec-index | G | [ ] |
| T12-19 | Cut Release `v1.12.0` | G | [ ] |

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 12**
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
| Phase 13 | `git-workflows` Skill Enhancement | **v1.13.0** |

> Phase 13 scope is defined in [`plan.md §Phase 13`](plan.md).

---

> **Note:** Full task details for Phase 12 will be populated when Phase 12 begins.
> See [`plan.md §Phase 12`](plan.md) for the full deliverable scope.
