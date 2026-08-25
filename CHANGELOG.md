# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.1.0] - 2025-08-13

### Added
- `scripts/sync-skill-versions.sh` — version-sync script that patches `metadata.version` in
  all SKILL.md files from the `VERSION` file; supports `--dry-run` mode.
- `specs/` SDD documentation suite: `requirements.md`, `plan.md`, `tasks.md`,
  `validation.md`, `constitution.md`, `decisions.md`, `risk-register.md`, `spec-index.md`,
  `specs/phases/README.md`.
- Phase 1 snapshot committed to `specs/phases/phase-01/`.

### Changed
- All SKILL.md `metadata.version` fields updated to `"1.1.0"`.
- `release-publish/SKILL.md` — added `sync-skill-versions.sh` step to the release pipeline.
- `release-run/SKILL.md` — documented sync step in Phase 2 of the pipeline description.
- `VERSION` bumped from `1.0.0` to `1.1.0`.

### Phase 1 Summary
Phase 1 (Skill Metadata Audit & Version Automation) is complete. All 12 SKILL.md files
pass the metadata completeness audit; the version-sync script is proven correct and
idempotent; the release pipeline integrates the sync call; and the full SDD spec suite
is committed to `specs/`.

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
