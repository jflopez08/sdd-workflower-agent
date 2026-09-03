# Phase 12 Plan Snapshot — `python-qa` Skill Enhancement

> **Snapshot:** This is a point-in-time copy of the Phase 12 section from [`specs/plan.md`](../../plan.md),
> taken at phase close. The full living roadmap is at [`specs/plan.md`](../../plan.md).

---

## Phase 12 — `python-qa` Skill Enhancement

**Target Release:** v1.12.0
**Status:** ✅ Complete
**Depends On:** Phase 11 complete (v1.11.0 released)

### Objectives

- Slim `python-qa/SKILL.md` to ≤ 500 lines by extracting heavy reference content into
  companion files under `references/`, `templates/`, and `scripts/`.
- Provide Python-specific scaffolding for pytest, ruff, mypy, and pre-commit.
- Introduce a headless `python-qa-runner` agent persona for CI-quality reporting.
- Add eval infrastructure so `python-qa` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite

- **A1** — Rewrite `python-qa/SKILL.md` (activate `skill-creator` first — §7.5) to ≤ 500 lines.
  Move full ruff config blocks, mypy/pyright config, CI YAML templates, and pre-commit hook
  config to reference files. Version bumped to `"1.12.0"` in frontmatter; run
  `scripts/sync-skill-versions.sh` at release time.

#### Workstream B — Reference Files

- **B1** — `python-qa/references/testing-patterns.md` — parametrized tests, fixture scopes,
  mock patterns (unittest.mock, pytest-mock), async testing with anyio/asyncio, and snapshot
  testing patterns with full annotated examples.
- **B2** — `python-qa/references/linting-config.md` — full `ruff.toml` and `mypy.ini`
  configuration reference with rule category explanations and known false-positive suppression.
- **B3** — `python-qa/references/ci-templates.md` — GitHub Actions and GitLab CI templates for
  `pytest`, `ruff check`, `ruff format --check`, and `mypy`; matrix strategy examples.
- **B4** — `python-qa/references/type-annotation-guide.md` — common annotation patterns,
  Protocol usage, TypeVar, overload, and `typing_extensions` backward-compat guide.

#### Workstream C — Templates

- **C1** — `python-qa/templates/test_module.py` — annotated pytest test file with parametrize,
  fixtures, mock, and exception-testing examples.
- **C2** — `python-qa/templates/ruff.toml` — opinionated ruff config with commented rationale.
- **C3** — `python-qa/templates/mypy.ini` — strict mypy config with common per-module overrides.
- **C4** — `python-qa/templates/pre-commit-config.yaml` — pre-commit config combining ruff,
  mypy, and pytest for local dev enforcement.

#### Workstream D — Scripts

- **D1** — `python-qa/scripts/bootstrap_qa.sh` — idempotent script that installs ruff, mypy,
  and pytest into the active virtual environment (or creates one at `.venv`); writes template
  config files if absent; installs pre-commit hooks. Must be cross-platform (macOS + Linux).
  Checks `VIRTUAL_ENV` first — if set, installs into the active venv rather than creating `.venv`
  (R-15 mitigation). Accepts `--force` to overwrite existing config files.
- **D2** — `python-qa/scripts/run_checks.sh` — runs `ruff check .`, `ruff format --check .`,
  `mypy .`, and `pytest --tb=short`; exits non-zero on any failure with a per-check summary.
  Does **not** manage venv activation; expects tools on `PATH`. Exits 1 with a clear
  `ERROR: <tool> not found` message when a required tool is absent.

#### Workstream E — Agent Persona

- **E1** — `agents/python-qa-runner.yaml` — headless agent that accepts a Python project root
  and a scope (unit / lint / types / all); runs `run_checks.sh`; returns a structured report
  with sections: Test Results, Ruff Findings, Type Errors, Format Issues, Coverage, and
  Blocking Issues. Activate `persona-creator` skill before authoring (§7.6). Agent disposition
  recorded in `specs/decisions.md` as DEC-024.

#### Workstream F — Eval Infrastructure

- **F1** — `python-qa/evals/evals.json` — 6 execution-quality eval prompts covering:
  (1) write pytest tests with fixtures and parametrize, (2) set up ruff linting from scratch,
  (3) add type hints and configure mypy, (4) configure pre-commit hooks for Python,
  (5) interpret a mypy type error and apply the fix, (6) create parametrized test cases for
  an edge-case-heavy function.
- **F2** — `python-qa/evals/train.json` — trigger-training eval set (≥ 20 entries).
- **F3** — `python-qa/eval-viewer/` — copy shared eval-viewer pattern.
- **F4** — `python-qa/scripts/validate_skill.py` — per-skill validation wrapper; stdlib-only
  (`json`, `re`, `subprocess`, `sys`, `pathlib`) — no third-party deps, no venv required.
  Delegates to `scripts/validate-skill.sh`, which manages its own temporary venv for `pyyaml`.
- **F5** — Update `scripts/ci-validate.sh` to add `python-qa` to the `sdd_skills` array so
  `validate-skill.sh` runs against it. The CI script already owns its temporary venv — no
  additional venv wiring is needed.

#### Workstream G — SDD Docs Phase 12

- Update `specs/spec-index.md` with SPEC-063–SPEC-067.
- Update `specs/tasks.md` with Phase 12 tasks.
- Update `specs/validation.md` with Phase 12 validation gates.
- Update `specs/decisions.md` with DEC-024 (python-qa-runner disposition).
- Update `specs/risk-register.md` with risks R-15 and R-16 (see Risks below).
- Snapshot Phase 11 → `specs/phases/phase-11/` and rotate root files.
- Cut `v1.12.0` release.

### Interfaces

#### `python-qa/scripts/bootstrap_qa.sh` Interface

```bash
# Usage
bash python-qa/scripts/bootstrap_qa.sh [--project-dir <path>] [--venv <path>] [--dry-run] [--force]

# Venv resolution order (first match wins):
#   1. $VIRTUAL_ENV is set      → install into the active venv
#   2. --venv <path> supplied   → use (or create) the specified path
#   3. default                  → create/use <project-dir>/.venv

# Exit codes
0   Bootstrap complete (or already up-to-date)
1   python3 not found
2   venv creation failed or pip install failed

# Dry-run output format
[DRY RUN] Would create venv: <project-dir>/.venv
[DRY RUN] Would install: ruff mypy pytest pytest-cov
[DRY RUN] Would write: <project-dir>/ruff.toml (template)
[SKIP] ruff.toml already exists — not overwriting (use --force to overwrite)
```

#### `python-qa/scripts/run_checks.sh` Interface

```bash
# Usage
bash python-qa/scripts/run_checks.sh [--project-dir <path>] [--scope unit|lint|types|all]

# Exit codes
0   All checks passed
1   One or more checks failed — summary printed to stdout

# Output format
[PASS] ruff check .
[FAIL] ruff format --check .: 3 files would be reformatted
[PASS] mypy .
[FAIL] pytest --tb=short: 2 tests failed
```

### Failure Modes

| Scenario | Behaviour |
|----------|-----------|
| `bootstrap_qa.sh` run with no active venv and `python3` not on PATH | Exits 1 with message: `ERROR: python3 not found; install Python 3.9 or later` |
| `bootstrap_qa.sh` detects existing `ruff.toml` or `mypy.ini` | Skips write, prints `[SKIP] <file> already exists — not overwriting (use --force to overwrite)`; never overwrites without `--force` |
| `bootstrap_qa.sh` run while `VIRTUAL_ENV` is set | Installs packages into the active venv; does not create `.venv`; prints `[INFO] Using active venv: $VIRTUAL_ENV` |
| `run_checks.sh` invoked when `ruff`, `mypy`, or `pytest` is not on PATH | Exits 1 with message: `ERROR: <tool> not found — run bootstrap_qa.sh first, or activate your venv` |
| `mypy` reports errors in a third-party library with missing stubs | Prints note pointing to `references/linting-config.md` for the `[[mypy.overrides]]` pattern; does not suppress errors automatically |
| `validate_skill.py` run without a venv | Runs successfully — stdlib only, no third-party deps required |

### Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-15 | `bootstrap_qa.sh` creates a venv at `.venv` that conflicts with an existing project venv at a different path | M | M | Script checks `VIRTUAL_ENV` env var first; if set, installs into the active venv rather than creating `.venv`. `--venv <path>` gives explicit override. |
| R-16 | `ruff.toml` template rules are incompatible with legacy Python 2-era code in the project | L | L | Template documents the `target-version` field; `references/linting-config.md` covers per-file ignore patterns for legacy files |
| R-17 | Developer runs `run_checks.sh` without activating a venv, causing silent tool-not-found errors | L | M | `run_checks.sh` pre-flight checks each required tool (`ruff`, `mypy`, `pytest`) with `command -v`; exits 1 with an actionable message before running any checks |

### Non-Goals for Phase 12

- Do **not** add Bandit or security-scanning tooling in this phase.
- Do **not** add hypothesis (property-based) test integration.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 11 must be complete.
- `skill-creator` must be activated before modifying `python-qa/SKILL.md` (§7.5).
- `persona-creator` must be activated before authoring `agents/python-qa-runner.yaml` (§7.6).
- `scripts/ci-validate.sh` must be passing for `python-qa` before adding it to the CI eval gate.

### Exit Criteria

- [ ] `python-qa/SKILL.md` is ≤ 500 lines and passes `./scripts/ci-validate.sh`.
- [ ] `python-qa/references/testing-patterns.md`, `linting-config.md`, `ci-templates.md`, and `type-annotation-guide.md` exist.
- [ ] `python-qa/templates/test_module.py`, `ruff.toml`, `mypy.ini`, and `pre-commit-config.yaml` exist.
- [ ] `python-qa/scripts/bootstrap_qa.sh` exits 0 on a fresh Python project and skips existing configs.
- [ ] `python-qa/scripts/run_checks.sh` exits 0 on a passing project and non-zero on failures.
- [ ] `agents/python-qa-runner.yaml` exists and passes `scripts/validate_agent.py`.
- [ ] `python-qa/evals/evals.json` contains 6 prompts and all pass the grader.
- [ ] `python-qa/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `python-qa` in its eval pass.
- [ ] `specs/decisions.md` contains DEC-024.
- [ ] `specs/risk-register.md` contains R-15 and R-16.
- [ ] `specs/spec-index.md` updated with SPEC-063–SPEC-067.
- [ ] `v1.12.0` tag published and GitHub release visible.

