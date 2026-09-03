## [v1.12.0] - 2026-09-03

### Added
- **`python-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.12.0"` (T12-01).
- **`python-qa/references/testing-patterns.md`** — parametrized tests, fixture scopes, mock patterns (unittest.mock, pytest-mock), async testing with anyio/asyncio, and snapshot testing patterns with annotated examples (T12-02).
- **`python-qa/references/linting-config.md`** — full `ruff.toml` and `mypy.ini` configuration reference with rule category explanations and known false-positive suppression patterns (T12-03).
- **`python-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI templates for `pytest`, `ruff check`, `ruff format --check`, and `mypy`; includes matrix strategy examples for multiple Python versions (T12-04).
- **`python-qa/references/type-annotation-guide.md`** — common annotation patterns, Protocol usage, TypeVar, overload, and `typing_extensions` backward-compat guide (T12-05).
- **`python-qa/templates/test_module.py`** — annotated pytest test file with `@pytest.mark.parametrize`, fixtures, `unittest.mock`/`pytest-mock`, and `pytest.raises` examples (T12-06).
- **`python-qa/templates/ruff.toml`** — opinionated ruff configuration with commented rationale for each enabled rule set (T12-07).
- **`python-qa/templates/mypy.ini`** — strict mypy configuration with common per-module overrides for third-party libraries lacking stubs (T12-08).
- **`python-qa/templates/pre-commit-config.yaml`** — pre-commit config combining ruff, mypy, and pytest hooks for local dev enforcement (T12-09).
- **`python-qa/scripts/bootstrap_qa.sh`** — idempotent setup script installing ruff, mypy, and pytest; writes template configs if absent; installs pre-commit hooks; respects `VIRTUAL_ENV`, `--dry-run`, `--force`, and `--venv` flags (T12-10).
- **`python-qa/scripts/run_checks.sh`** — runs `ruff check`, `ruff format --check`, `mypy`, and `pytest --tb=short`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|lint|types|all` and `--project-dir` flags (T12-11).
- **`agents/python-qa-runner.yaml`** — headless `python-qa-runner` agent persona: accepts a Python project root and scope, runs `run_checks.sh`, and returns a structured report covering test results, ruff findings, type errors, format issues, coverage, and blocking issues (T12-12, DEC-024).
- **`python-qa/evals/evals.json`** — 6 execution-quality eval prompts covering pytest fixtures and parametrize, ruff setup, mypy type hints, pre-commit hooks, type error interpretation, and parametrized edge-case testing (T12-13).
- **`python-qa/evals/train.json`** — ≥ 20 trigger-training entries for `python-qa` skill activation (T12-14).
- **`python-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `python-qa/evals/` (T12-15).
- **`python-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; uses stdlib only; validates `evals.json` and `train.json` for `python-qa` (T12-16).

### Changed
- **`scripts/ci-validate.sh`** — `python-qa` added to the skill eval validation loop so it participates in the CI eval gate (T12-17).
- **`specs/spec-index.md`** — SPEC-063 through SPEC-067 registered covering Phase 12 deliverables: `python-qa` SKILL.md rewrite, reference files, templates, scripts, and the `python-qa-runner` agent (T12-18).
- **`specs/decisions.md`** — DEC-024 (`python-qa-runner` disposition: Python) recorded (T12-18).
- **`specs/risk-register.md`** — R-15 (venv path conflict) and R-16 (ruff target-version compat) recorded with mitigations (T12-18).
- **`specs/validation.md`** — Phase 12 validation gates documented (T12-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 13 stubs; Phase 12 tasks archived to `specs/phases/phase-12/` (T12-19).
