# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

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

## [v1.11.0] - 2026-09-03

### Added
- **`rust-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.11.0"` (T11-01).
- **`rust-qa/references/testing-patterns.md`** — unit, integration, doc, async, mocking, and property-based test patterns with annotated examples (T11-02).
- **`rust-qa/references/linting-config.md`** — full `clippy.toml` and `rustfmt.toml` configuration reference with rationale and known false-positive workarounds (T11-03).
- **`rust-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI YAML snippets for `cargo test`, `cargo clippy`, `cargo fmt --check`, and Criterion benchmark runs (T11-04).
- **`rust-qa/references/unsafe-guidelines.md`** — when `unsafe` is justified, required `// SAFETY:` comment conventions, ownership invariant documentation, and audit checklist (T11-05).
- **`rust-qa/templates/unit_test.rs`** — annotated unit test scaffold with AAA pattern and `#[cfg(test)]` block (T11-06).
- **`rust-qa/templates/clippy.toml`** — opinionated Clippy configuration with commented rationale for each lint (T11-07).
- **`rust-qa/templates/rustfmt.toml`** — opinionated rustfmt configuration with commented rationale (T11-08).
- **`rust-qa/templates/criterion_bench.rs`** — Criterion benchmark scaffold with `black_box` and throughput measurement (T11-09).
- **`rust-qa/scripts/bootstrap_qa.sh`** — idempotent setup script that installs `clippy` and `rustfmt` via `rustup`, writes template configs if absent, and configures pre-commit hooks; supports `--dry-run`, `--force`, and `--workspace` flags (T11-10).
- **`rust-qa/scripts/run_checks.sh`** — runs `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test`, and optional `cargo tarpaulin`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|clippy|all` and `--coverage` flags (T11-11).
- **`agents/rust-qa-runner.yaml`** — headless `rust-qa-runner` agent persona: accepts a Rust workspace path and scope, runs `run_checks.sh`, and returns a structured report covering test results, clippy findings, format issues, coverage, unsafe usage, and blocking issues (T11-12, DEC-023).
- **`rust-qa/evals/evals.json`** — 6 execution-quality eval prompts covering AAA unit tests, Clippy config, Criterion benchmarks, proptest property-based tests, pre-commit hooks, and clippy warning remediation (T11-13).
- **`rust-qa/evals/train.json`** — ≥ 20 trigger-training entries for `rust-qa` skill activation (T11-14).
- **`rust-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `rust-qa/evals/` (T11-15).
- **`rust-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates `evals.json` and `train.json` for `rust-qa` (T11-16).

### Changed
- **`scripts/ci-validate.sh`** — `rust-qa` added to the skill eval validation loop so it participates in the CI eval gate (T11-17).
- **`specs/spec-index.md`** — SPEC-058 through SPEC-062 registered covering Phase 11 deliverables: `rust-qa` SKILL.md rewrite, reference files, templates, scripts, and the `rust-qa-runner` agent (T11-18).
- **`specs/decisions.md`** — DEC-023 (`rust-qa-runner` disposition: Rust) recorded (T11-18).
- **`specs/risk-register.md`** — R-13 and R-14 recorded with mitigations (T11-18).
- **`specs/validation.md`** — Phase 11 validation gates documented (T11-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 12 stubs; Phase 11 tasks archived to `specs/phases/phase-11/` (T11-18).

## [v1.11.0] - 2026-09-03

### Added
- `rust-qa` skill: rewrote `SKILL.md` to ≤ 500 lines, bumped internal version to `"1.11.0"` (`rust-qa/SKILL.md`) (T11-01)
- `rust-qa` references: `testing-patterns.md` covering unit, integration, doc tests, async, mocking, and property-based testing (`rust-qa/references/testing-patterns.md`) (T11-02)
- `rust-qa` references: `linting-config.md` with annotated `clippy.toml` and `rustfmt.toml` reference configurations (`rust-qa/references/linting-config.md`) (T11-03)
- `rust-qa` references: `ci-templates.md` with GitHub Actions and GitLab CI YAML snippets for Rust projects (`rust-qa/references/ci-templates.md`) (T11-04)
- `rust-qa` references: `unsafe-guidelines.md` with `unsafe` Rust usage guidelines and audit checklist (`rust-qa/references/unsafe-guidelines.md`) (T11-05)
- `rust-qa` templates: `unit_test.rs` annotated test scaffold with common patterns (`rust-qa/templates/unit_test.rs`) (T11-06)
- `rust-qa` templates: opinionated `clippy.toml` with rationale comments (`rust-qa/templates/clippy.toml`) (T11-07)
- `rust-qa` templates: opinionated `rustfmt.toml` with rationale comments (`rust-qa/templates/rustfmt.toml`) (T11-08)
- `rust-qa` templates: `criterion_bench.rs` benchmark scaffold using the Criterion framework (`rust-qa/templates/criterion_bench.rs`) (T11-09)
- `rust-qa` scripts: `bootstrap_qa.sh` idempotent setup script for Rust QA environment (`rust-qa/scripts/bootstrap_qa.sh`) (T11-10)
- `rust-qa` scripts: `run_checks.sh` QA check runner for `cargo check`, `clippy`, `fmt`, `test`, and `audit` (`rust-qa/scripts/run_checks.sh`) (T11-11)
- `agents`: `rust-qa-runner` headless QA agent definition (`agents/rust-qa-runner.yaml`) (T11-12)
- `rust-qa` evals: `evals.json` with 6 execution-quality evaluation prompts (`rust-qa/evals/evals.json`) (T11-13)
- `rust-qa` evals: `train.json` trigger-training eval set (`rust-qa/evals/train.json`) (T11-14)
- `rust-qa` eval-viewer: `eval-viewer` UI copied into `rust-qa/eval-viewer/` (T11-15)
- `rust-qa` scripts: `validate_skill.py` per-skill validation script wrapper (`rust-qa/scripts/validate_skill.py`) (T11-16)
- `ci`: `rust-qa` validation step added to `scripts/ci-validate.sh` structure checks (T11-17)
- `docs`: SDD specs and spec-index updated for Phase 11 close (T11-18)


## [v1.10.0] - 2026-09-02

### Added
- `go-qa` skill: idempotent `bootstrap_qa.sh` QA environment setup script (`go-qa/bootstrap_qa.sh`)
- `go-qa` skill: `run_checks.sh` QA check runner script (`go-qa/run_checks.sh`)
- `go-qa` skill: `templates/Makefile` with standard Go QA targets (`go-qa/templates/Makefile`)
- `go-qa` skill: annotated `.golangci.yml` linter configuration template (`go-qa/templates/.golangci.yml`)
- `go-qa` skill: table-driven test scaffold template (`go-qa/templates/`)
- `go-qa` skill: `evals.json` with 6 execution-quality evaluation prompts (`go-qa/evals.json`)
- `go-qa` skill: trigger-training eval set (`go-qa/train.json`)
- `go-qa` skill: `eval-viewer` UI copied into `go-qa/eval-viewer/`
- `go-qa` skill: per-skill `validate_skill.py` validation script (`go-qa/validate_skill.py`)
- `agents`: `go-qa-runner` headless QA agent definition (`agents/go-qa-runner`)
- `ci`: `go-qa` validation step added to `ci-validate.sh` structure checks
- `docs`: SDD specs and spec-index updated for Phase 10 (T10-16)
- `docs`: `github-cli` external references added to `plan.md`
- `go-qa` references: `ci-templates.md` for GitHub Actions and GitLab CI (`go-qa/references/ci-templates.md`)
- `go-qa` references: `linting-config.md` with annotated `.golangci.yml` (`go-qa/references/linting-config.md`)
- `go-qa` references: `testing-patterns.md` for table-driven test patterns (`go-qa/references/testing-patterns.md`)

### Changed
- `go-qa` skill: rewrote `SKILL.md` to ≤500 lines, bumped internal version to v1.10.0
## [v1.10.0] - 2026-09-01

### Added
- **`go-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.10.0"` (T10-01).
- **`go-qa/references/testing-patterns.md`** — table-driven tests, golden files, async patterns, race detection, testify usage, and benchmark templates with full annotated examples (T10-02).
- **`go-qa/references/linting-config.md`** — full `.golangci.yml` configuration reference with all key linter explanations, severity levels, and rationale (T10-03).
- **`go-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI YAML snippets ready to copy-paste, parameterised for Go version and module path (T10-04).
- **`go-qa/templates/table_test.go`** — annotated table-driven test scaffold with subtests and error-case coverage (T10-05).
- **`go-qa/templates/.golangci.yml`** — production-ready golangci-lint config with commented rationale for each enabled linter (T10-06).
- **`go-qa/templates/Makefile`** — standard Go QA Makefile with `test`, `lint`, `vet`, `fmt`, and `coverage` targets (T10-07).
- **`go-qa/scripts/bootstrap_qa.sh`** — idempotent script that installs `golangci-lint` and `goimports`, writes the template `.golangci.yml` if absent, and adds pre-commit hooks; supports `--project-dir`, `--dry-run`, and `--force` flags (T10-08).
- **`go-qa/scripts/run_checks.sh`** — runs `go vet`, `golangci-lint run`, `gofmt -l`, and `go test ./... -race -cover`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|lint|all` (T10-09).
- **`agents/go-qa-runner.yaml`** — headless `go-qa-runner` agent persona: accepts `module_root` and `scope`; runs `run_checks.sh`; returns a structured QA report with Test Results, Lint Findings, Coverage, Recommendations, and Blocking Issues; constrained against destructive operations (T10-10, DEC-022).
- **`go-qa/evals/evals.json`** — 6 execution-quality eval prompts covering table-driven tests, golangci-lint setup, race detection, pre-commit hooks, lint failure interpretation, and benchmark authoring (T10-11).
- **`go-qa/evals/train.json`** — ≥ 20 trigger-training entries for `go-qa` skill activation (T10-12).
- **`go-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `go-qa/evals/` (T10-13).
- **`go-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates `evals.json` and `train.json` for `go-qa` (T10-14).

### Changed
- **`scripts/ci-validate.sh`** — `go-qa` added to the skill eval validation loop so it participates in the CI eval gate (T10-15).
- **`specs/spec-index.md`** — SPEC-053 through SPEC-057 registered covering Phase 10 deliverables: `go-qa` SKILL.md rewrite, reference files, templates, scripts, and the `go-qa-runner` agent (T10-16).
- **`specs/decisions.md`** — DEC-022 (`go-qa-runner` disposition: Go) recorded (T10-16).
- **`specs/risk-register.md`** — R-11 and R-12 recorded with mitigations (T10-16).
- **`specs/validation.md`** — Phase 10 validation gates documented (T10-16).

---



## [v1.9.0] - 2026-08-31

### Added
- **`quick-commit/SKILL.md`** — full rewrite to support any branch with dynamic branch auto-detection (`git branch --show-current`) and an advisory confirmation gate for protected branch patterns (`main`, `master`, `develop`) (T9-01, DEC-021).
- **`quick-commit/references/branch-strategy.md`** — documents safe-to-push-direct vs. PR-required branch patterns; explains the advisory-warning design from DEC-021; clarifies that remote branch protection is the authoritative gate (T9-02).
- **`quick-commit/references/conventional-commits.md`** — complete conventional commit type/scope reference, breaking-change syntax, multi-line body rules, and 10 annotated examples (T9-03).
- **`quick-commit/references/subagent-guide.md`** — delegation contract for `quick-commit-agent`: when to spawn, context to pass, expected output schema (T9-06).
- **`quick-commit/templates/commit-message.md`** — fill-in-the-blank commit message template with inline field annotations and pointer to the full conventional-commits reference (T9-04).
- **`quick-commit/scripts/validate_commit.py`** — cross-platform stdlib-only conventional commit message validator; exits non-zero on type/length violations; advisory-only for unknown scopes (T9-05, SPEC-050, R-08).
- **`quick-commit/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates evals.json and train.json for `quick-commit` (T9-10).
- **`quick-commit/evals/evals.json`** — 6 execution-quality eval prompts covering feature-branch happy path, main-branch advisory, advisory decline, validation failure, non-fast-forward push rejection, and partial staging (T9-07).
- **`quick-commit/evals/train.json`** — 20+ trigger-training entries covering direct invocations and task-adjacent phrasings for `quick-commit` activation (T9-08).
- **`quick-commit/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `quick-commit/evals/` (T9-09).
- **`agents/quick-commit-agent.yaml`** — headless `quick-commit-agent` persona: accepts branch, staged file list, and change summary; generates a conventional commit message; runs `git commit` and `git push`; returns a structured result; refuses main/master pushes unless `confirmed_main_push: true` is set (T9-06, SPEC-051, DEC-022).

### Changed
- **`scripts/ci-validate.sh`** — `quick-commit` added to the skill eval validation loop so it participates in the CI eval gate (T9-11).
- **`specs/spec-index.md`** — SPEC-048–SPEC-052 registered covering the `quick-commit` rewrite, reference files, templates, `validate_commit.py`, `quick-commit-agent`, and eval infrastructure (T9-12).
- **`specs/decisions.md`** — DEC-021 (advisory warning design for protected branches) and DEC-022 (`quick-commit-agent` disposition: Go) recorded (T9-12).
- **`specs/risk-register.md`** — R-08 (scope validation advisory-only) and R-09 (protected-branch advisory vs. hard-stop) recorded with mitigations verified (T9-12).
- **`install.sh`** and **`install.ps1`** — `quick-commit` eval infrastructure files added to both install scripts so the full skill bundle is included in fresh installs and upgrades (T9-11).

## [v1.8.0] - 2026-08-31

### Added
- **`agents/release-changelog-validator.yaml`** — subagent persona for validating `RELEASE_NOTES.md` format against `changelog-format.md`; activated by `release-prepare` (T8-02).
- **`agents/release-qa-reviewer.yaml`** — subagent persona for post-publish QA checks (tag visible on GitHub, `CHANGELOG.md` updated, install scripts reference new version); activated by `release-run` (T8-02).
- **`release-prepare/references/subagent-guide.md`** — delegation contract for `release-changelog-validator`: when to spawn, context to pass, expected output schema (T8-02).
- **`release-run/references/subagent-guide.md`** — delegation contract for `release-qa-reviewer`: when to spawn, context to pass, expected output schema (T8-02).
- **`sdd-populate-tasks/SKILL.md`** — new skill that reads a completed `## Phase N` section from `specs/plan.md` and generates a fully populated `specs/tasks.md` task list with IDs, steps, validation blocks, expected file changes, and dependency fields (T8-04).
- **`sdd-populate-tasks/references/quick-reference.md`** — decomposition algorithm reference for the `sdd-populate-tasks` skill (T8-05).
- **`sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-populate-tasks` workflow (T8-06).
- **`sdd-populate-tasks/evals/train.json`** — trigger-training eval set for `sdd-populate-tasks` skill activation (T8-07).
- **`specs/phases/phase-06/`** — restored missing Phase 6 snapshot (originally produced at the v1.6.0 tag) (T8-00 / chore).

### Changed
- **`install.sh`** and **`install.ps1`** — `sdd-populate-tasks` added to both install scripts so the skill is included in fresh installs and upgrades (T8-08).
- **`docs/INSTALL.md`** — skill count and skill table updated to include `sdd-populate-tasks` (T8-09).
- **`specs/decisions.md`** — DEC-020 disposition table added recording Go verdicts for `release-changelog-validator` and `release-qa-reviewer`, and Deferred for `release-notes-formatter`, with supporting evidence from Phase 7 eval runs (T8-01).
- **`specs/new-skill-candidates.md`** — Phase 8 re-evaluation results recorded for `sdd-eval-runner` (Deferred), `sdd-review-pr` (Deferred), and `sdd-risk-update` (Deferred); evidence notes added for all three (T8-10–T8-13).
- **`specs/spec-index.md`** — SPEC-043–SPEC-047 registered covering Phase 8 deliverables: `sdd-populate-tasks` skill, persona agents, `release-prepare` and `release-run` subagent guides, and Phase 8 candidate re-evaluations (T8-14).

## [v1.7.0] - 2026-08-28

### Added
- **`release-prepare/references/changelog-format.md`** — canonical Keep a Changelog format reference, used by `validate-changelog.sh` and as an authoritative guide for release notes authors (T7-01).
- **`scripts/validate-changelog.sh`** — validates `release-notes/RELEASE_NOTES.md` for correct Keep a Changelog structure before prepending to `CHANGELOG.md`; called automatically by `cleanup.sh` (T7-02).
- **`release-prepare/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-prepare workflow (T7-05).
- **`release-prepare/evals/train.json`** — trigger-training eval set for release-prepare skill activation (T7-06).
- **`release-publish/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-publish workflow (T7-07).
- **`release-publish/evals/train.json`** — trigger-training eval set for release-publish skill activation (T7-08).
- **`release-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-run orchestration workflow (T7-09).
- **`release-run/evals/train.json`** — trigger-training eval set for release-run skill activation (T7-10).
- **`*/eval-viewer/`** — interactive eval result viewer added to all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`) (T7-11).
- **`*/scripts/validate_skill.py`** — skill validation script added to all three release skill directories (T7-12).
- **`release-prepare/references/testing-workflow.md`** — eval testing workflow reference for release-prepare (T7-14).
- **`release-prepare/references/eval-schemas.md`** — eval schema reference for release-prepare (T7-15).
- **`release-publish/references/testing-workflow.md`** — eval testing workflow reference for release-publish (T7-16).
- **`release-publish/references/eval-schemas.md`** — eval schema reference for release-publish (T7-17).
- **`release-run/references/testing-workflow.md`** — eval testing workflow reference for release-run (T7-18).
- **`release-run/references/eval-schemas.md`** — eval schema reference for release-run (T7-19).
- **`specs/spec-index.md`** — SPEC-038–SPEC-042 registered covering eval infrastructure and CHANGELOG format enforcement (T7-20).

### Changed
- **`scripts/cleanup.sh`** — now calls `validate-changelog.sh` as a pre-flight check before prepending `release-notes/RELEASE_NOTES.md` to `CHANGELOG.md`; aborts with a non-zero exit code if validation fails (T7-03).
- **`release-prepare/SKILL.md`** — `## Format Requirements` section added documenting the mandatory Keep a Changelog structure, valid section headings, and linking to `changelog-format.md` (T7-04).
- **`scripts/ci-validate.sh`** — structure validation extended to cover all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`), including their `evals/`, `eval-viewer/`, and `scripts/` sub-directories (T7-13).

## [v1.7.0] - 2026-08-28

### Added
- **`release-prepare/references/changelog-format.md`** — canonical Keep a Changelog format reference, used by `validate-changelog.sh` and as an authoritative guide for release notes authors (T7-01).
- **`scripts/validate-changelog.sh`** — validates `release-notes/RELEASE_NOTES.md` for correct Keep a Changelog structure before prepending to `CHANGELOG.md`; called automatically by `cleanup.sh` (T7-02).
- **`release-prepare/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-prepare workflow (T7-05).
- **`release-prepare/evals/train.json`** — trigger-training eval set for release-prepare skill activation (T7-06).
- **`release-publish/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-publish workflow (T7-07).
- **`release-publish/evals/train.json`** — trigger-training eval set for release-publish skill activation (T7-08).
- **`release-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-run orchestration workflow (T7-09).
- **`release-run/evals/train.json`** — trigger-training eval set for release-run skill activation (T7-10).
- **`*/eval-viewer/`** — interactive eval result viewer added to all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`) (T7-11).
- **`*/scripts/validate_skill.py`** — skill validation script added to all three release skill directories (T7-12).
- **`release-prepare/references/testing-workflow.md`** — eval testing workflow reference for release-prepare (T7-14).
- **`release-prepare/references/eval-schemas.md`** — eval schema reference for release-prepare (T7-15).
- **`release-publish/references/testing-workflow.md`** — eval testing workflow reference for release-publish (T7-16).
- **`release-publish/references/eval-schemas.md`** — eval schema reference for release-publish (T7-17).
- **`release-run/references/testing-workflow.md`** — eval testing workflow reference for release-run (T7-18).
- **`release-run/references/eval-schemas.md`** — eval schema reference for release-run (T7-19).
- **`specs/spec-index.md`** — SPEC-038–SPEC-042 registered covering eval infrastructure and CHANGELOG format enforcement (T7-20).

### Changed
- **`scripts/cleanup.sh`** — now calls `validate-changelog.sh` as a pre-flight check before prepending `release-notes/RELEASE_NOTES.md` to `CHANGELOG.md`; aborts with a non-zero exit code if validation fails (T7-03).
- **`release-prepare/SKILL.md`** — `## Format Requirements` section added documenting the mandatory Keep a Changelog structure, valid section headings, and linking to `changelog-format.md` (T7-04).
- **`scripts/ci-validate.sh`** — structure validation extended to cover all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`), including their `evals/`, `eval-viewer/`, and `scripts/` sub-directories (T7-13).

## [v1.6.0] - 2026-08-28

### Added
- **`release-prepare/references/script-reference.md`** — catalogs all 8 `scripts/` scripts with usage, arguments, environment variables, exit codes, pipeline execution order, a script-presence matrix for 5 project types, and `VERSION`/`release-notes/` conventions (T6-01).
- **`release-publish/references/script-reference.md`** — documents the Path A / Path B execution-path decision tree, per-script interfaces for `release.sh`, `cleanup.sh`, `ci-validate.sh`, and `sync-skill-versions.sh`, and a project-type adaptation table; explicitly records that `cleanup.sh` does not remove `dist/` or `release/` in this repo (T6-04).
- **`release-publish/references/install-script-guide.md`** — documents both canonical installer patterns (binary model and file/skill model) with configurable variable tables, placement rules, per-project-type adaptation table, and a "when no install scripts exist" section (T6-05).
- **`release-run/references/script-reference.md`** — documents the orchestration model, Phase 0 detection commands (including `install.sh`/`install.ps1` presence checks), subagent context templates for Phase 1 (prepare) and Phase 2 (publish), a project-type detection rules table covering all five project types, and a script quick-reference table (T6-07).
- **`release-prepare/references/project-detection.md`** — restored reference doc for project-type detection logic (T6-03).

### Changed
- **`release-prepare/SKILL.md`** — Step 0 rewritten with a first-match project detection algorithm that assigns `PROJECT_TYPE` (`skill-repo` / `go` / `node` / `python` / `docs-only`) and carries it through Steps 3, 6, 7, and 8 where behavior differs by project type; `## References` section added linking `project-detection.md` and `script-reference.md` (T6-03).
- **`release-publish/SKILL.md`** — Path B build fallback replaced with a project-type adaptive table covering Binary (Go/Rust/C), Python, Node.js, and Docs/Skill repos; Install Script Awareness section rewritten to detect `install.sh`/`install.ps1`, distinguish binary vs. file/skill patterns, verify archive naming alignment, and suggest creation from template when absent; broken `specs/release-scripts-conventions.md` reference removed; `## References` section added (T6-05, T6-06).
- **`release-run/SKILL.md`** — Phase 0 expanded with project-type detection (SKILL.md glob, `go.mod`, `package.json`, `pyproject.toml`) and install script presence check; "Record for subagents" block added to assemble full context in Phase 0 and pass it verbatim to Phase 1 and Phase 2 subagent messages; `## References` section added (T6-08).
- **`specs/`** — Phase 6 tasks and roadmap populated; Phase 5 snapshot rotated to `specs/phases/phase-05/`; Phase 6 validation gates V6-01–V6-35 set to ✅ PASS; Phase 6 snapshot committed to `specs/phases/phase-06/` (T6-09, T6-10).

---


## [v1.5.0] - 2026-08-27

### Added
- **`sdd-validate/SKILL.md`** — new skill that validates all SDD documents in a `specs/` folder against the structural rules in `specs/constitution.md`; reports gaps, missing required sections, and policy violations (`sdd-validate/`, T5-01).
- **`sdd-validate/references/quick-reference.md`** — validation checklist reference for the `sdd-validate` skill (`sdd-validate/references/`, T5-01).
- **`sdd-plan-next-phase/SKILL.md`** — new skill that guides drafting the next phase section in `specs/plan.md` based on current phase exit status from `specs/tasks.md` and `specs/validation.md` (`sdd-plan-next-phase/`, T5-02).
- **`sdd-plan-next-phase/references/quick-reference.md`** — phase-planning checklist reference for the `sdd-plan-next-phase` skill (`sdd-plan-next-phase/references/`, T5-02).
- **`specs/new-skill-candidates.md`** — gap analysis document identifying new skill candidates from Phase 4 survey (pre-cursor to T5-01/T5-02).

### Changed
- **`rotate-phase-sdd/SKILL.md`** — activated `spawn_subagent` call delegating parallel snapshot file creation to the `sdd-snapshot-agent` persona; replaced placeholder stub with production-ready subagent invocation including inline source content, variable table, post-call verification block, and JSON output schema (`rotate-phase-sdd/`, T5-03).
- **`agents/sdd-snapshot-agent.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema to match the activated skill call (`agents/`, T5-03).
- **`rotate-phase-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for snapshot delegation (`rotate-phase-sdd/references/`, T5-03).
- **`status-sdd/SKILL.md`** — activated `spawn_subagent` call delegating large task list progress analysis to the `sdd-status-analyzer` persona; replaced placeholder stub with production-ready call including explicit persona reference and JSON array + plain-text summary output contract (`status-sdd/`, T5-04).
- **`agents/sdd-status-analyzer.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema (`agents/`, T5-04).
- **`status-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for status analysis delegation (`status-sdd/references/`, T5-04).
- **`install.sh`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array, bringing the total managed skill count to 19 (`install.sh`, T5-05).
- **`install.ps1`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array (`install.ps1`, T5-05).
- **`docs/INSTALL.md`** — updated skills table and count to reflect 19 managed skills (`docs/INSTALL.md`, T5-05).
- **`specs/`** — updated for Phase 5 close: `plan.md` advances Phase 5 to Active and marks exit criteria met, `validation.md` gates V5-01 through V5-05 set to PASS, `spec-index.md` promotes SPEC-032 and SPEC-033 to Implemented, `decisions.md` adds DEC-017 (subagent delegation strategy) and DEC-018 (scope boundaries for new skills), Phase 4 snapshot archived to `specs/phases/phase-04/` (`specs/`, T5-06–T5-08).

## [v1.4.0] - 2026-08-27

### Added
- **`sdd-docs/evals/evals.json`** — 6 execution-quality eval prompts for the `sdd-docs` skill (T4-01).
- **`sdd-docs/evals/train.json`** — 24-entry trigger-training eval set for the `sdd-docs` skill (T4-02).
- **`rotate-phase-sdd/evals/evals.json`** — 6 execution-quality eval prompts for the `rotate-phase-sdd` skill (T4-03).
- **`rotate-phase-sdd/evals/train.json`** — trigger-training eval set for the `rotate-phase-sdd` skill (T4-04).
- **`status-sdd/evals/evals.json`** — execution-quality eval prompts for the `status-sdd` skill (T4-05).
- **`status-sdd/evals/train.json`** — trigger-training eval set for the `status-sdd` skill (T4-06).
- **`scripts/grade-skill-evals.py`** — deterministic grader producing `grading.json` output for all three SDD skill eval sets (T4-07).
- **`scripts/validate-skill.sh`** — skill directory validator enforcing required file structure and SKILL.md metadata rules (T4-08).
- **`.github/workflows/skill-eval.yml`** — GitHub Actions workflow running SKILL.md eval validation on pull requests (T4-09).
- **`sdd-docs/references/testing-workflow.md`** — eval-loop reference document for the `sdd-docs` skill (T4-11).
- **`sdd-docs/references/eval-schemas.md`** — `evals.json` and `train.json` schema reference for the `sdd-docs` skill (T4-12).
- **`rotate-phase-sdd/references/testing-workflow.md`** — eval-loop reference document for the `rotate-phase-sdd` skill (T4-13).
- **`rotate-phase-sdd/references/eval-schemas.md`** — eval schema reference for the `rotate-phase-sdd` skill (T4-14).
- **`status-sdd/references/testing-workflow.md`** — eval-loop reference document for the `status-sdd` skill (T4-15).
- **`status-sdd/references/eval-schemas.md`** — eval schema reference for the `status-sdd` skill (T4-16).
- **`scripts/validate_skill.py` (per-skill wrappers)** — Python validation wrappers for all three SDD skills (T4-17).
- **`scripts/eval-viewer/generate_review.py` and `viewer.html`** — eval review viewer for inspecting grading output (T4-18).

### Changed
- **`scripts/ci-validate.sh`** — updated to call `validate-skill.sh` for each skill directory (T4-10).
- **`specs/`** — updated for Phase 4 close: `spec-index.md` (SPEC-028+), `decisions.md` (DEC-015+), and Phase 3 snapshot in `specs/phases/phase-03/` (T4-19, T4-20, T4-21).

## [v1.3.0] - 2026-08-26

### Added
- **`scripts/cleanup.sh`** — post-release cleanup script to prepend release notes to `CHANGELOG.md` (T3-01).
- **`scripts/ci-validate.sh`** — metadata linter for all skill and persona directories (T3-02).
- **`scripts/release.sh`** — composable release runner extracted from `ci-release.sh` (T3-03).
- **`scripts/ci-test.sh`** — CI test runner script for the test suite (T3-04).
- **`sdd-docs/` core and supplemental templates** — core templates (plan.md, requirements.md, tasks.md, validation.md, decisions.md) and reference guides (T3-08, T3-09, T3-10).
- **`rotate-phase-sdd/` and `status-sdd/` templates and references** — template stubs, references, and `notes.md.template` for phase transitions and updates (T3-11, T3-12, T3-13).
- **`agents/sdd-snapshot-agent.yaml`** — subagent persona for automating phase snapshots (T3-14).
- **`agents/sdd-status-analyzer.yaml`** — subagent persona for automating status analysis (T3-15).

### Changed
- **`sdd-docs/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-05).
- **`rotate-phase-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-06).
- **`status-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-07).
- **`specs/` SDD documentation** — updated specification files, created `specs/phases/phase-02/` snapshot, and updated decisions/index (T3-16, T3-17, T3-18).
- **Installer configurations** — removed `release-notes` from the managed installer list in `install.sh` and `install.ps1`.

## [v1.2.0] - 2025-08-14

### Added

- **`scripts/ci-lint.sh`** — standalone skill metadata linter for local and CI environments. Validates required frontmatter fields and YAML syntax across all skills using a temporary pyyaml virtual environment. (T2-01)
- **`scripts/ci-release.sh`** — release pipeline orchestrator supporting dry runs, preflight checks, metadata linting, version synchronization, tag creation, push, and GitHub release generation. (T2-02)
- **`.github/workflows/skill-lint.yml`** — GitHub Actions workflow running `scripts/ci-lint.sh` on pull requests to `main`. (T2-03)
- **`.github/workflows/release.yml`** — GitHub Actions workflow triggering on `v*` tags to automate GitHub release publication. (T2-04)
- **`install.sh`** — one-command installer for macOS and Linux supporting automatic version resolution, directory overrides, PAT/GH_TOKEN authentication, and clean idempotent installation of all 17 skills. (T2-05)
- **`install.ps1`** — PowerShell installer for Windows (PowerShell 5.1+) mirroring `install.sh` functionality and directory structures. (T2-06)
- **`docs/INSTALL.md`** — comprehensive user installation guide covering prerequisites, quick start, version pinning, authentication, upgrade, uninstall, and troubleshooting. (T2-07)
- **`specs/phases/phase-02/`** — phase snapshot containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md` documenting Phase 2 completion and lessons learned. (T2-10)

### Changed

- **`VERSION`** — updated from `1.1.0` to `1.2.0`. (T2-11)
- **All `SKILL.md` files** — synchronized `metadata.version` to `1.2.0` across all 17 managed skills via `scripts/sync-skill-versions.sh`. (T2-11)
- **`specs/plan.md`**, **`specs/requirements.md`**, **`specs/tasks.md`**, **`specs/validation.md`** — updated for Phase 2 scope, deliverables, and validation criteria. (T2-08, T2-09)
- **`install.ps1`** — hardened Windows environment-variable handling; corrected `GH_HOST` default and added `GH_TOKEN` auth support.
- **`docs/INSTALL.md`** — expanded PAT permissions table, dual token options (fine-grained vs classic), and operational tips.

---

## [v1.1.0] - 2025-08-13

### Added

- **`scripts/sync-skill-versions.sh`** — portable shell script that reads the root `VERSION`
  file and patches `metadata.version` in every `SKILL.md`. Supports `--dry-run` mode;
  prints `Updated`/`Skipped` per file; idempotent; exits non-zero on a missing `VERSION`
  file or invalid post-patch YAML. (`scripts/sync-skill-versions.sh`, T1-14)
- **`specs/requirements.md`** — normative requirements for skill metadata completeness and
  version synchronisation. (`specs/requirements.md`, T1-21)
- **`specs/plan.md`** — phase roadmap and workstream breakdown. (`specs/plan.md`, T1-21)
- **`specs/tasks.md`** — task tracking file with per-task verification blocks and a
  completion gate. (`specs/tasks.md`, T1-21)
- **`specs/validation.md`** — validation criteria linked to each requirement.
  (`specs/validation.md`, T1-21)
- **`specs/constitution.md`** — governing conventions for skill metadata, project layout,
  and versioning. (`specs/constitution.md`, T1-21)
- **`specs/decisions.md`** — architecture decision log (DEC-*). (`specs/decisions.md`, T1-21)
- **`specs/risk-register.md`** — risk register (R-*). (`specs/risk-register.md`, T1-21)
- **`specs/spec-index.md`** — cross-reference index of all spec documents.
  (`specs/spec-index.md`, T1-21)
- **`specs/phases/README.md`** — phase lifecycle and snapshot instructions.
  (`specs/phases/README.md`, T1-21)
- **`specs/phases/phase-01/`** — verbatim Phase 1 snapshot of all spec documents at phase
  close. (`specs/phases/phase-01/`, T1-22)

### Changed

- **Metadata audit** — all 16 `SKILL.md` files audited for required frontmatter fields
  (`name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
  `metadata.short_description`, `metadata.iconName`, `metadata.example_prompts`); every
  file passed with no patches required. YAML validity confirmed via `pyyaml`. (T1-01 → T1-12)
- **All `SKILL.md` `metadata.version` fields** updated from `1.0.0` to `1.1.0` via
  `scripts/sync-skill-versions.sh`; idempotency verified. (`*/SKILL.md`, T1-16)
- **`release-publish/SKILL.md`** — added `sync-skill-versions.sh` invocation step after
  the `VERSION` file is written and before the git tag push, so every release automatically
  stamps all skills with the correct version. (`release-publish/SKILL.md`, T1-18)
- **`release-run/SKILL.md`** — Phase 2 pipeline description updated to document the new
  sync step. (`release-run/SKILL.md`, T1-19)
- **`VERSION`** bumped from `1.0.0` to `1.1.0`. (`VERSION`, T1-22)

---

## [v1.0.0] - 2026-08-13

### Added
- Initial release of the SDD Workflow skill set (16 skills)
- `sdd-docs` — Bootstrap and maintain the `specs/` folder with 5 core SDD documents plus optional governance docs (decisions.md, risk-register.md, spec-index.md)
- `rotate-phase-sdd` — Complete a phase, snapshot artifacts into `specs/phases/phase-XX/`, and prepare for the next phase
- `status-sdd` — Sync `specs/tasks.md`, update `CHANGELOG.md`, and commit progress
- `task-implement` — Execute tasks from `specs/tasks.md` step-by-step with todo tracking
- `task-verify` — Run task verification blocks and the full test suite to catch regressions
- `task-commit` — Stage, write conventional commit, push, and open a PR on a feature branch
- `task-merge` — Review PR across 5 quality dimensions and rebase-merge into main
- `task-run` — Orchestrate the full implement → verify → confirm → commit + PR pipeline
- `release-prepare` — Analyze git history, propose version bump, draft `release-notes/RELEASE_NOTES.md`
- `release-publish` — Full release pipeline using `scripts/build-release.sh` when available
- `release-run` — End-to-end release orchestration with a review pause between prepare and publish
- `git-workflows` — Git operations with safe defaults (branching, commits, rebase, conflict resolution)
- `gh-workflows` — GitHub CLI operations (PRs, issues, releases, GitHub Actions)
- `go-qa` — Go quality assurance (go test, golangci-lint, gofmt, benchmarks)
- `python-qa` — Python quality assurance (pytest, ruff, mypy/pyright, fixtures)
- `rust-qa` — Rust quality assurance (cargo test, clippy, rustfmt, criterion)
- `specs/` folder with 5 normative specification documents governing skill conventions, project layout, root files, and release script standards

---
