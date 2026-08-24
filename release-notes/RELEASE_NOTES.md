# SDD Workflow Skills — Release Notes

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
- `git-workflows` — Git operations with safe defaults
- `gh-workflows` — GitHub CLI operations for PRs, issues, releases
- `go-qa`, `python-qa`, `rust-qa` — Language-specific QA skills
- `specs/` folder with normative conventions for skill metadata, project layout, root files, and release scripts

---
