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