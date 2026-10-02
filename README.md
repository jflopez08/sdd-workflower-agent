# sdd-workflower agent for Bob

The **sdd-workflower agent for Bob** is a coherent bundle of a custom mode, a skills collection, and agent personas for subagents — delivering a complete spec-driven development (SDD) workflow from project initialization and phase management through task execution, quality assurance, and release automation.

## Quick Reference

| Metric | Value |
|--------|-------|
| **Current Version** | 1.19.0 (targeting 1.20.0) |
| **Status** | In Progress (Phase 26) |
| **Skills** | 17 |
| **Agent Personas** | 10 |

## Skill Inventory

### Core SDD Cycle — Documentation & Phase Management

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`sdd-docs`](skills/sdd-docs/SKILL.md) | "set up SDD docs", "create plan.md" | Bootstrap the `specs/` folder with all 5 core documents and optional governance docs |
| [`sdd-plan-next-phase`](skills/sdd-plan-next-phase/SKILL.md) | "plan the next phase", "draft phase N+1 in plan.md" | Guided workflow for drafting the next phase section in `specs/plan.md` |
| [`sdd-populate-tasks`](skills/sdd-populate-tasks/SKILL.md) | "populate tasks from plan", "generate tasks.md from plan" | Translates a completed `plan.md` phase section into a fully populated `specs/tasks.md` |
| [`sdd-rotate-phase`](skills/sdd-rotate-phase/SKILL.md) | `/sdd-rotate-phase` | Complete a phase, snapshot to `specs/phases/`, clear for next phase |
| [`sdd-status`](skills/sdd-status/SKILL.md) | `/sdd-status` | Sync `specs/tasks.md`, update `CHANGELOG.md`, commit progress |
| [`sdd-validate`](skills/sdd-validate/SKILL.md) | "sdd-validate", "validate my SDD docs" | Validate all SDD documents in `specs/` against `constitution.md` |

### Core SDD Cycle — Task Execution

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`task-implement`](skills/task-implement/SKILL.md) | "implement T-01", "work on this task" | Read task from `specs/tasks.md`, execute step-by-step |
| [`task-verify`](skills/task-verify/SKILL.md) | "verify T-01", "run tests for task" | Run task verification block + full test suite |
| [`task-commit`](skills/task-commit/SKILL.md) | "commit the task", "push and open PR" | Stage, conventional commit, push, open PR |
| [`task-merge`](skills/task-merge/SKILL.md) | "merge the PR", "review and merge" | Code review across 5 dimensions, rebase merge |

### Core SDD Cycle — Release

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`release-prepare`](skills/release-prepare/SKILL.md) | "prepare a release", "draft release notes" | Analyze git log, propose version bump, write `release-notes/RELEASE_NOTES.md` |
| [`release-publish`](skills/release-publish/SKILL.md) | `/release-publish v1.9.0` | Run `build-release.sh` or manual pipeline: tag → build → package → GitHub release → cleanup |

### Complementary — Version Control

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`git-workflows`](skills/git-workflows/SKILL.md) | "create branch", "rebase", "resolve conflict" | Git operations with safe defaults |
| [`quick-commit`](skills/quick-commit/SKILL.md) | "/quick-commit", "quick commit these changes" | Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch |

### Complementary — Language QA

| Skill | Trigger | Purpose |
|-------|---------|---------|
| [`go-qa`](skills/go-qa/SKILL.md) | "write Go tests", "set up golangci-lint" | Go: `go test`, `golangci-lint`, `gofmt`, benchmarks |
| [`python-qa`](skills/python-qa/SKILL.md) | "write pytest tests", "set up ruff" | Python: `pytest`, `ruff`, `mypy`/`pyright`, fixtures |
| [`rust-qa`](skills/rust-qa/SKILL.md) | "write Rust tests", "run clippy" | Rust: `cargo test`, `clippy`, `rustfmt`, `criterion` |

## Custom Mode

The bundle includes a custom Bob mode (`modes/sdd-workflower.yaml`) that activates SDD orchestration behaviours:

| Mode | File | Purpose |
|------|------|---------|
| **`sdd-workflower`** | [`modes/sdd-workflower.yaml`](modes/sdd-workflower.yaml) | Expert SDD orchestrator covering the entire lifecycle: specification setup, task execution pipelines, QA validation, phase rotation, and release automation with mandatory confirmation gates. |

## Agent Personas

The bundle includes agent personas for subagents (`agent_personas/`) — declarative YAML persona specs that Bob spawns to handle focused sub-tasks:

| Persona | Purpose |
|---------|---------|
| [`gh-workflows-runner`](agent_personas/gh-workflows-runner.yaml) | GitHub CLI operations subagent |
| [`git-workflows-runner`](agent_personas/git-workflows-runner.yaml) | Git operations subagent |
| [`go-qa-runner`](agent_personas/go-qa-runner.yaml) | Go test, vet, and lint subagent |
| [`python-qa-runner`](agent_personas/python-qa-runner.yaml) | Python pytest, ruff, and type-check subagent |
| [`rust-qa-runner`](agent_personas/rust-qa-runner.yaml) | Rust cargo test, clippy, and fmt subagent |
| [`quick-commit-agent`](agent_personas/quick-commit-agent.yaml) | Miscellaneous quick-commit subagent |
| [`release-changelog-validator`](agent_personas/release-changelog-validator.yaml) | CHANGELOG format validation subagent |
| [`release-qa-reviewer`](agent_personas/release-qa-reviewer.yaml) | Release QA review subagent |
| [`sdd-snapshot-agent`](agent_personas/sdd-snapshot-agent.yaml) | Phase snapshot subagent |
| [`sdd-status-analyzer`](agent_personas/sdd-status-analyzer.yaml) | Project status analysis subagent |

## Project Layout Conventions

The sdd-workflower agent enforces a canonical project layout. See `specs/` for full documentation.

```text
.
├── README.md                # Project overview (this file pattern)
├── CONTRIBUTING.md          # Version policy and release checklist
├── VERSION                  # Single source of truth (e.g. "1.0.0")
├── CHANGELOG.md             # Keep a Changelog format
├── modes/                   # Custom Bob mode definitions
│   └── sdd-workflower.yaml  # SDD Workflower orchestrator mode
├── rules/                   # Reusable rule files (installed to ~/.bob/rules-sdd-workflower/)
│   ├── critical.md
│   ├── code-style.md
│   ├── testing.md
│   └── documentation.md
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
│   └── ARCHITECTURE.md
├── skills/                  # Skills collection (Bob skill definitions)
│   ├── sdd-docs/
│   ├── sdd-plan-next-phase/
│   ├── sdd-populate-tasks/
│   ├── sdd-rotate-phase/
│   ├── sdd-status/
│   ├── sdd-validate/
│   ├── task-implement/
│   ├── task-verify/
│   ├── task-commit/
│   ├── task-merge/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── git-workflows/
│   ├── go-qa/
│   ├── python-qa/
│   ├── rust-qa/
│   └── quick-commit/
├── agent_personas/          # Agent personas for subagents
├── scripts/                 # Release automation and CI helpers
│   ├── release.sh
│   ├── ci-lint.sh
│   ├── ci-validate.sh
│   ├── ci-release.sh
│   ├── ci-test.sh
│   ├── cleanup.sh
│   └── sync-skill-versions.sh
├── install.sh               # End-user installer (macOS/Linux)
└── install.ps1              # End-user installer (Windows)
```

## Specifications

See [`specs/`](specs/) for the normative conventions these skills follow:

| Spec | What It Governs |
|------|----------------|
| [`specs/constitution.md`](specs/constitution.md) | Overarching project principles, managed directories, and policy constraints |
| [`specs/requirements.md`](specs/requirements.md) | Functional and non-functional requirements for the skill collection |
| [`specs/decisions.md`](specs/decisions.md) | Architectural decisions with rationale and alternatives |
| [`specs/validation.md`](specs/validation.md) | Per-phase acceptance gates and verification commands |
| [`specs/plan.md`](specs/plan.md) | Multi-phase roadmap with status and phase dependencies |

## Version Policy

All skills in this workspace carry a `metadata.version` field. The initial version is `"1.0"`.
When a new git tag is created, `release-prepare` updates all skill metadata versions to match
the new MAJOR.MINOR before tagging. See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the release checklist.

## Support

See [CHANGELOG.md](CHANGELOG.md) for release notes and version history.
