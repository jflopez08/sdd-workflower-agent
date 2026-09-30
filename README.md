# SDD Workflow Skills

A curated set of Bob skills for spec-driven development (SDD) — from project initialization and phase management through task execution, quality assurance, and release automation.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | v1.0.0 |
| **Status** | Production Ready |
| **Skills** | 16 |

## Skill Inventory

### Core SDD Cycle — Documentation & Phase Management

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`sdd-docs`](skills/sdd-docs/SKILL.md) | "set up SDD docs", "create plan.md" | Bootstrap the `specs/` folder with all 5 core documents and optional governance docs |
| [`sdd-rotate-phase`](skills/sdd-rotate-phase/SKILL.md) | `/sdd-rotate-phase` | Complete a phase, snapshot to `specs/phases/`, clear for next phase |
| [`sdd-status`](skills/sdd-status/SKILL.md) | `/sdd-status` | Sync `specs/tasks.md`, update `CHANGELOG.md`, commit progress |

### Core SDD Cycle — Task Execution

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`task-implement`](skills/task-implement/SKILL.md) | "implement T-01", "work on this task" | Read task from `specs/tasks.md`, execute step-by-step |
| [`task-verify`](skills/task-verify/SKILL.md) | "verify T-01", "run tests for task" | Run task verification block + full test suite |
| [`task-commit`](skills/task-commit/SKILL.md) | "commit the task", "push and open PR" | Stage, conventional commit, push, open PR |
| [`task-merge`](skills/task-merge/SKILL.md) | "merge the PR", "review and merge" | Code review across 5 dimensions, rebase merge |
| [`task-run`](skills/task-run/SKILL.md) | "run task T-01 end to end" | Orchestrates implement → verify → confirm → commit + PR |

### Core SDD Cycle — Release

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`release-prepare`](skills/release-prepare/SKILL.md) | "prepare a release", "draft release notes" | Analyze git log, propose version bump, write `release-notes/RELEASE_NOTES.md` |
| [`release-publish`](skills/release-publish/SKILL.md) | `/release-publish v1.9.0` | Run `build-release.sh` or manual pipeline: tag → build → package → GitHub release → cleanup |
| [`release-run`](skills/release-run/SKILL.md) | `/release-run` | Full end-to-end: prepare → review pause → publish |

### Complementary — Version Control

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`git-workflows`](skills/git-workflows/SKILL.md) | "create branch", "rebase", "resolve conflict" | Git operations with safe defaults |
| [`gh-workflows`](skills/gh-workflows/SKILL.md) | "create PR", "create GitHub release" | GitHub CLI operations for PRs, issues, releases |

### Complementary — Language QA

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`go-qa`](skills/go-qa/SKILL.md) | "write Go tests", "set up golangci-lint" | Go: `go test`, `golangci-lint`, `gofmt`, benchmarks |
| [`python-qa`](skills/python-qa/SKILL.md) | "write pytest tests", "set up ruff" | Python: `pytest`, `ruff`, `mypy`/`pyright`, fixtures |
| [`rust-qa`](skills/rust-qa/SKILL.md) | "write Rust tests", "run clippy" | Rust: `cargo test`, `clippy`, `rustfmt`, `criterion` |

## Bob Modes

The repository provides custom Bob modes located in `modes/`:

| Mode | File | Purpose |
|------|------|---------|
| **`sdd-workflower`** | [`modes/sdd-workflower.yaml`](modes/sdd-workflower.yaml) | Expert SDD orchestrator covering the entire lifecycle: specification setup, task execution pipelines (`task-run`), QA validation, phase rotation, and release automation (`release-run`) with mandatory confirmation gates. |

## Project Layout Conventions

These skills enforce a canonical project layout. See `specs/` for full documentation.

```text
.
├── README.md                # Project overview (this file pattern)
├── CONTRIBUTING.md          # Version policy and release checklist
├── VERSION                  # Single source of truth (e.g. "1.0.0")
├── CHANGELOG.md             # Keep a Changelog format
├── modes/                   # Custom Bob mode definitions
│   └── sdd-workflower.yaml  # SDD Workflower orchestrator mode
├── specs/                   # SDD specification documents
│   ├── requirements.md
│   ├── plan.md
│   ├── tasks.md
│   ├── validation.md
│   ├── constitution.md
│   ├── decisions.md         # optional
│   ├── risk-register.md     # optional
│   ├── spec-index.md        # optional
│   └── phases/
├── docs/                    # User-facing reference docs
│   ├── INSTALL.md
│   ├── ARCHITECTURE.md
│   └── ...
├── skills/                  # Bob skill definitions
│   ├── sdd-docs/
│   ├── sdd-rotate-phase/
│   ├── sdd-status/
│   ├── task-implement/
│   ├── task-verify/
│   ├── task-commit/
│   ├── task-merge/
│   ├── task-run/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── release-run/
│   ├── git-workflows/
│   ├── go-qa/
│   ├── python-qa/
│   └── rust-qa/
├── scripts/                 # Release automation
│   ├── build.sh
│   ├── release.sh
│   ├── build-release.sh
│   └── cleanup.sh
├── install.sh               # End-user installer (macOS/Linux)
└── install.ps1              # End-user installer (Windows)
```

## Specifications

See [`specs/`](specs/) for the normative conventions these skills follow:

| Spec | What It Governs |
|------|----------------|
| [`specs/skill-metadata-standard.md`](specs/skill-metadata-standard.md) | SKILL.md frontmatter fields and version policy |
| [`specs/specs-folder-conventions.md`](specs/specs-folder-conventions.md) | `specs/` layout — SDD documents and phase snapshots |
| [`specs/docs-folder-conventions.md`](specs/docs-folder-conventions.md) | `docs/` layout — user-facing reference documentation |
| [`specs/root-files-conventions.md`](specs/root-files-conventions.md) | README, CONTRIBUTING, VERSION, CHANGELOG standards |
| [`specs/release-scripts-conventions.md`](specs/release-scripts-conventions.md) | build.sh, release.sh, build-release.sh, cleanup.sh, install scripts |

## Version Policy

All skills in this workspace carry a `metadata.version` field. The initial version is `"1.0"`.
When a new git tag is created, `release-prepare` updates all skill metadata versions to match
the new MAJOR.MINOR before tagging. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the release checklist.

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
