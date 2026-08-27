# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---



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
