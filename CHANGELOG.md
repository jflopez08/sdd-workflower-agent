# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.1.0] - 2025-08-13

**Phase 1: Skill Metadata Audit & Version Automation** — 5 workstreams, 22 tasks, all complete.

### Added

- **`scripts/sync-skill-versions.sh`** (Workstream B, T1-14)
  Portable shell script that reads the root `VERSION` file and patches `metadata.version`
  in every `SKILL.md`. Supports `--dry-run` mode; prints `Updated`/`Skipped` per file;
  idempotent; exits non-zero on missing VERSION or invalid post-patch YAML.

- **`specs/` SDD documentation suite** (Workstream D, T1-21)
  Full specification suite initialised for this repository:
  - `specs/requirements.md` — normative requirements (REQ-1, REQ-2, …)
  - `specs/plan.md` — phase roadmap and workstream breakdown
  - `specs/tasks.md` — task tracking with completion gates
  - `specs/validation.md` — validation criteria linked to each requirement
  - `specs/constitution.md` — governing conventions for metadata, layout, versioning
  - `specs/decisions.md` — architecture decision log (DEC-*)
  - `specs/risk-register.md` — risk register (R-*)
  - `specs/spec-index.md` — cross-reference index of all spec documents
  - `specs/phases/README.md` — phase lifecycle and snapshot instructions

- **`specs/phases/phase-01/`** — verbatim Phase 1 snapshot of all spec documents committed
  at phase close.

### Changed

- **Metadata audit** (Workstream A, T1-01 → T1-13)
  All 16 `SKILL.md` files audited for required frontmatter fields (`name`, `description`,
  `metadata.author`, `metadata.version`, `metadata.display_name`, `metadata.short_description`,
  `metadata.iconName`, `metadata.example_prompts`). Every file passed — no patches required.
  YAML validity confirmed with `pyyaml` for all files.

- **All `SKILL.md` `metadata.version` fields** updated to `"1.1.0"` via
  `scripts/sync-skill-versions.sh`. Idempotency verified (second run produces no diff).

- **`release-publish/SKILL.md`** (Workstream C, T1-18) — added `sync-skill-versions.sh`
  invocation step after VERSION is written and before the git tag push, so every release
  automatically stamps all skills with the correct version.

- **`release-run/SKILL.md`** (Workstream C, T1-19) — Phase 2 pipeline description updated
  to document the new sync step.

- **`VERSION`** bumped from `1.0.0` → `1.1.0` (Workstream E, T1-22).

### Phase 1 Completion Gate

| Task | Summary |
|---|---|
| T1-01 | Metadata audit findings table — all 16 skills pass |
| T1-02 – T1-12 | All 16 SKILL.md files validated (metadata completeness + YAML) |
| T1-13 | Workstream A commit |
| T1-14 | `scripts/sync-skill-versions.sh` written and executable |
| T1-15 | Dry-run confirmed — no files written |
| T1-16 | Live run updated all versions; YAML valid; idempotent |
| T1-17 | Workstream B commit |
| T1-18 | `release-publish/SKILL.md` includes sync script step |
| T1-19 | `release-run/SKILL.md` mentions sync step |
| T1-20 | Workstream C commit |
| T1-21 | All `specs/` documents committed |
| snapshot | `specs/phases/phase-01/` committed |
| T1-22 | `v1.1.0` tagged, pushed, GitHub release published |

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
