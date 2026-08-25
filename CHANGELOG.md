# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
