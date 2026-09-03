# Current Tasks — SDD Workflow Skills

**Phase:** 12 — `python-qa` Skill Enhancement

**Version:** v1.11.0 → v1.12.0

**Target Release:** `v1.12.0`

**Status:** ✅ Complete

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
- **G**: SDD Docs & Phase Close — 3 tasks

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|------------|--------|
| T12-01 | Rewrite `python-qa/SKILL.md` (≤ 500 lines, version 1.12.0) | A | [x] |
| T12-02 | Create `python-qa/references/testing-patterns.md` | B | [x] |
| T12-03 | Create `python-qa/references/linting-config.md` | B | [x] |
| T12-04 | Create `python-qa/references/ci-templates.md` | B | [x] |
| T12-05 | Create `python-qa/references/type-annotation-guide.md` | B | [x] |
| T12-06 | Create `python-qa/templates/test_module.py` | C | [x] |
| T12-07 | Create `python-qa/templates/ruff.toml` | C | [x] |
| T12-08 | Create `python-qa/templates/mypy.ini` | C | [x] |
| T12-09 | Create `python-qa/templates/pre-commit-config.yaml` | C | [x] |
| T12-10 | Create `python-qa/scripts/bootstrap_qa.sh` | D | [x] |
| T12-11 | Create `python-qa/scripts/run_checks.sh` | D | [x] |
| T12-12 | Create `agents/python-qa-runner.yaml` | E | [x] |
| T12-13 | Create `python-qa/evals/evals.json` | F | [x] |
| T12-14 | Create `python-qa/evals/train.json` | F | [x] |
| T12-15 | Copy eval-viewer into `python-qa/eval-viewer/` | F | [x] |
| T12-16 | Create `python-qa/scripts/validate_skill.py` | F | [x] |
| T12-17 | Update `scripts/ci-validate.sh` to include `python-qa` | F | [x] |
| T12-18 | Update SDD docs (decisions, risks, validation, spec-index) | G | [x] |
| T12-19 | Snapshot Phase 11 and rotate root files | G | [x] |
| T12-20 | Cut Release `v1.12.0` | G | [ ] |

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

## Workstream A — SKILL.md Rewrite

### T12-01 — Rewrite `python-qa/SKILL.md` (≤ 500 lines, version 1.12.0)

**Workstream:** A
**Depends on:** —
**Skill consultation:** Activate `skill-creator` before starting (§7.5)

**Description:**
Rewrite `python-qa/SKILL.md` to ≤ 500 lines. Move full ruff config blocks, mypy/pyright config,
CI YAML templates, and pre-commit hook config to reference files created in Workstreams B and C.
Keep the core decision logic, patterns, and tool command reference inline. Bump frontmatter
`version` to `"1.12.0"`.

**Acceptance criteria:**
- `python-qa/SKILL.md` exists and `wc -l python-qa/SKILL.md` ≤ 500
- Frontmatter `version` field is `"1.12.0"`
- `./scripts/ci-validate.sh` passes on `python-qa/SKILL.md`
- File references companion files in `references/` and `templates/`

---

## Workstream B — Reference Files

### T12-02 — Create `python-qa/references/testing-patterns.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `python-qa/references/testing-patterns.md` covering parametrized tests, fixture scopes,
mock patterns (unittest.mock, pytest-mock), async testing with anyio/asyncio, and snapshot
testing patterns with full annotated examples.

**Acceptance criteria:**
- File exists and is non-empty
- Contains ≥ 5 distinct sections (one per pattern area)
- Includes annotated code examples for each pattern

---

### T12-03 — Create `python-qa/references/linting-config.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `python-qa/references/linting-config.md` — full `ruff.toml` and `mypy.ini` configuration
reference with rule category explanations and known false-positive suppression patterns.

**Acceptance criteria:**
- File exists and is non-empty
- Contains annotated `ruff.toml` block with rule category explanations
- Contains annotated `mypy.ini` block with per-module override examples
- Documents known false-positive suppression patterns

---

### T12-04 — Create `python-qa/references/ci-templates.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `python-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
`pytest`, `ruff check`, `ruff format --check`, and `mypy`; includes matrix strategy examples
for multiple Python versions.

**Acceptance criteria:**
- File exists and is non-empty
- Contains at least one GitHub Actions workflow snippet
- Contains at least one GitLab CI snippet
- Includes a matrix strategy example

---

### T12-05 — Create `python-qa/references/type-annotation-guide.md`

**Workstream:** B
**Depends on:** —

**Description:**
Create `python-qa/references/type-annotation-guide.md` — common annotation patterns, Protocol
usage, TypeVar, overload, and `typing_extensions` backward-compat guide.

**Acceptance criteria:**
- File exists and is non-empty
- Contains sections for Protocol, TypeVar, and overload
- Includes `typing_extensions` backward-compatibility guidance
- Includes annotated code examples for each pattern

---

## Workstream C — Templates

### T12-06 — Create `python-qa/templates/test_module.py`

**Workstream:** C
**Depends on:** —

**Description:**
Annotated pytest test file with parametrize, fixtures, mock, and exception-testing examples.

**Acceptance criteria:**
- File exists and is valid Python
- Contains `@pytest.mark.parametrize` example
- Contains fixture usage example
- Contains `unittest.mock` or `pytest-mock` usage
- Contains exception-testing example using `pytest.raises`

---

### T12-07 — Create `python-qa/templates/ruff.toml`

**Workstream:** C
**Depends on:** —

**Description:**
Opinionated ruff config with commented rationale for each enabled rule set and key settings.

**Acceptance criteria:**
- File exists and is valid TOML
- Contains commented rationale blocks for rule selections
- Includes `target-version` field with a comment explaining its purpose

---

### T12-08 — Create `python-qa/templates/mypy.ini`

**Workstream:** C
**Depends on:** —

**Description:**
Strict mypy config with common per-module overrides for third-party libraries lacking stubs.

**Acceptance criteria:**
- File exists and is valid INI format
- Includes `strict = True` or equivalent strict-mode flags
- Includes at least one `[[mypy.overrides]]` / `[mypy-<module>]` example with rationale comment

---

### T12-09 — Create `python-qa/templates/pre-commit-config.yaml`

**Workstream:** C
**Depends on:** —

**Description:**
Pre-commit config combining ruff, mypy, and pytest hooks for local dev enforcement.

**Acceptance criteria:**
- File exists and is valid YAML
- Contains ruff hook entry
- Contains mypy hook entry
- Contains pytest hook entry

---

## Workstream D — Scripts

### T12-10 — Create `python-qa/scripts/bootstrap_qa.sh`

**Workstream:** D
**Depends on:** T12-07, T12-08

**Description:**
Idempotent script that installs ruff, mypy, and pytest into the active virtual environment
(or creates one at `.venv`); writes template config files if absent; installs pre-commit hooks.
Must be cross-platform (macOS + Linux). Implements the interface defined in
[`plan.md §bootstrap_qa.sh Interface`](plan.md:1970).

**Virtual environment handling:**
The script must check the `VIRTUAL_ENV` environment variable before creating a new venv.
If `VIRTUAL_ENV` is set, install packages into the already-active venv instead of creating `.venv`.
Only create `.venv` when no venv is active and `--venv` is not supplied. This avoids the
path-conflict risk documented as R-15 in `specs/risk-register.md`.

**Acceptance criteria:**
- File exists and is executable (`chmod +x`)
- Accepts `--project-dir <path>` and `--venv <path>` flags
- Accepts `--dry-run` flag; prints `[DRY RUN]` lines without writing
- Accepts `--force` flag; allows overwriting existing `ruff.toml`/`mypy.ini` (without `--force` those writes are skipped)
- If `VIRTUAL_ENV` is set, installs into the active venv — does **not** create `.venv`
- Exits 0 when venv is active and packages are installed
- Skips existing `ruff.toml`/`mypy.ini` with `[SKIP]` message; never overwrites without `--force`
- Exits 1 if `python3` not found
- Exits 2 on venv creation or pip install failure

---

### T12-11 — Create `python-qa/scripts/run_checks.sh`

**Workstream:** D
**Depends on:** T12-10

**Description:**
Runs `ruff check .`, `ruff format --check .`, `mypy .`, and `pytest --tb=short`; exits non-zero
on any failure with a `[PASS]` / `[FAIL]` per-check summary. Implements the interface defined in
[`plan.md §run_checks.sh Interface`](plan.md:1988).

**Virtual environment note:**
This script does not manage venv activation — it expects `ruff`, `mypy`, and `pytest` to be
available on `PATH` (i.e. the caller has already activated a venv or installed tools system-wide).
If a required tool is missing, print `ERROR: <tool> not found — run bootstrap_qa.sh first, or
activate your venv` and exit 1. Do **not** invoke `python3 -m venv` or `pip install` from within
this script.

**Acceptance criteria:**
- File exists and is executable
- Accepts `--project-dir <path>` flag
- Accepts `--scope unit|lint|types|all` flag
- Outputs `[PASS]` or `[FAIL]` prefix for each check
- Exits 0 only when all checks in scope pass
- Exits 1 with summary when one or more checks fail
- Exits 1 with a clear `ERROR: <tool> not found` message if `ruff`, `mypy`, or `pytest` is absent from `PATH`

---

## Workstream E — Agent Persona

### T12-12 — Create `agents/python-qa-runner.yaml`

**Workstream:** E
**Depends on:** T12-11
**Skill consultation:** Activate `persona-creator` before starting (§7.6)

**Description:**
Headless agent that accepts a Python project root and a scope (unit / lint / types / all); runs
`run_checks.sh`; returns a structured report with sections: Test Results, Ruff Findings, Type
Errors, Format Issues, Coverage, and Blocking Issues. Record disposition in `specs/decisions.md`
as DEC-024.

**Acceptance criteria:**
- `agents/python-qa-runner.yaml` exists
- Input schema defines: `project_root`, `scope`
- Output schema defines: `test_results`, `ruff_findings`, `type_errors`, `format_issues`, `coverage`, `blocking_issues`
- Agent constrains against destructive operations (no file deletion, no venv destruction)
- `scripts/validate_agent.py` exits 0

---

## Workstream F — Eval Infrastructure

### T12-13 — Create `python-qa/evals/evals.json`

**Workstream:** F
**Depends on:** T12-01

**Description:**
6 execution-quality eval prompts covering: (1) write pytest tests with fixtures and parametrize,
(2) set up ruff linting from scratch, (3) add type hints and configure mypy,
(4) configure pre-commit hooks for Python, (5) interpret a mypy type error and apply the fix,
(6) create parametrized test cases for an edge-case-heavy function.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains **exactly 6** prompt entries
- All 6 required scenarios are covered (one entry per scenario listed above)
- `./scripts/ci-validate.sh` (or grader) exits 0 for all 6 eval entries

---

### T12-14 — Create `python-qa/evals/train.json`

**Workstream:** F
**Depends on:** T12-01

**Description:**
Trigger-training eval set for the `python-qa` skill.

**Acceptance criteria:**
- File exists and is valid JSON
- Contains **≥ 20 entries**

---

### T12-15 — Copy eval-viewer into `python-qa/eval-viewer/`

**Workstream:** F
**Depends on:** —

**Description:**
Copy the shared eval-viewer pattern from `scripts/eval-viewer/` into `python-qa/eval-viewer/`.

**Acceptance criteria:**
- `python-qa/eval-viewer/` directory exists
- Contains the same files as `scripts/eval-viewer/`

---

### T12-16 — Create `python-qa/scripts/validate_skill.py`

**Workstream:** F
**Depends on:** T12-01

**Description:**
Per-skill validation wrapper matching the pattern in `sdd-docs/scripts/validate_skill.py`.
This script delegates to `scripts/validate-skill.sh` (which handles its own temporary venv
for `pyyaml` internally). `validate_skill.py` itself must use **stdlib only** (`json`, `re`,
`subprocess`, `sys`, `pathlib`) — no third-party imports, no venv required to run it.

**Acceptance criteria:**
- File exists
- Uses stdlib only — no `import yaml`, no third-party dependencies
- `python3 python-qa/scripts/validate_skill.py` exits 0 without any venv activation

---

### T12-17 — Update `scripts/ci-validate.sh` to include `python-qa`

**Workstream:** F
**Depends on:** T12-16

**Description:**
Add `python-qa` to the `sdd_skills` array in `scripts/ci-validate.sh` so it is included in the
structure validation pass (`validate-skill.sh`). The CI script already manages its own temporary
venv for `pyyaml` — no additional venv wiring is needed.

**Acceptance criteria:**
- `python-qa` appears in the `sdd_skills` array in `scripts/ci-validate.sh` (not just any line — use `grep 'sdd_skills' -A 20 scripts/ci-validate.sh | grep 'python-qa'` to confirm)
- `./scripts/ci-validate.sh` exits 0 after the update

---

## Workstream G — SDD Docs & Phase Close

### T12-18 — Update SDD docs (decisions, risks, validation, spec-index)

**Workstream:** G
**Depends on:** T12-01 through T12-17

**Description:**
Update all SDD documentation to reflect Phase 12 work:
- `specs/spec-index.md` — add SPEC-063 through SPEC-067
- `specs/decisions.md` — add DEC-024 (python-qa-runner disposition)
- `specs/risk-register.md` — add R-15 (venv path conflict) and R-16 (ruff target-version compat)
- `specs/validation.md` — update with Phase 12 validation gates
- `specs/tasks.md` — confirm Phase 12 task list is complete (self-referential)

**Acceptance criteria:**
- `specs/spec-index.md` contains SPEC-063 through SPEC-067
- `specs/decisions.md` contains DEC-024
- `specs/risk-register.md` contains R-15 and R-16
- `specs/validation.md` reflects Phase 12 validation gates

---

### T12-19 — Snapshot Phase 11 and rotate root files

**Workstream:** G
**Depends on:** T12-18

**Description:**
Freeze Phase 11 execution artifacts into `specs/phases/phase-11/` and rotate root files for
Phase 12:
- Confirm `specs/phases/phase-11/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- Update `specs/phases/README.md` with a Phase 11 row marked frozen
- Rotate root `tasks.md` to a Phase 13 stub (this file will contain the Phase 12 archive notice)
- Rotate root `validation.md` to a fresh Phase 13 stub

**Acceptance criteria:**
- `specs/phases/phase-11/` contains `plan.md`, `tasks.md`, `validation.md`, and `notes.md`
- `specs/phases/README.md` has a row for Phase 11 marked frozen
- Root `tasks.md` is rotated to a Phase 13 stub after snapshot
- Root `validation.md` is rotated to a Phase 13 stub

---

### T12-20 — Cut Release `v1.12.0`

**Workstream:** G
**Depends on:** T12-19

**Description:**
Cut the v1.12.0 release following the standard release workflow:
- Run `scripts/sync-skill-versions.sh` to propagate `"1.12.0"` to all managed skill frontmatter
- Update `VERSION` file to `1.12.0`
- Update `CHANGELOG.md` with Phase 12 entries
- Create and push git tag `v1.12.0`
- Publish GitHub release with release notes

**Acceptance criteria:**
- `git tag --list v1.12.0` returns `v1.12.0`
- GitHub release `v1.12.0` is published with release notes
- `cat VERSION` returns `1.12.0`
- `python-qa/SKILL.md` frontmatter shows `version: "1.12.0"` after sync
