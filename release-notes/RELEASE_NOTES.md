## [v1.20.0] - Unreleased

### Added
- **`rules/`** — root rules directory containing 4 topic-based rule files (`critical.md`, `code-style.md`, `testing.md`, `documentation.md`) establishing actionable, objectively testable operational constraints for Bob.
- **`modes/sdd-workflower.yaml` tool groups** — appended full 10-item `groups:` list matching Bob's custom mode schema (`read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, `mode`).
- **Structured SDD workflow definitions** — integrated 5 core SDD workflow blocks into `modes/sdd-workflower.yaml` (SDD Documentation & Setup, Task Planning & Population, Task Execution Pipeline, Release Pipeline, Phase Cadence & Rotation).
- **`specs/constitution.md` §2.4** — added mandatory Architecture Documentation Maintenance governance rule.
- **`specs/decisions.md`** — DEC-044 recorded for repository identity and terminology alignment.

### Changed
- **Repository bundle identity alignment** — standardized identity as **sdd-workflower agent for Bob** (bundle of custom mode, skills collection, and agent personas) across `README.md`, `docs/INSTALL.md`, `install.sh`, `install.ps1`, and active specifications.
- **Custom mode scope generalization** — updated `modes/sdd-workflower.yaml` identity to project-neutral orchestrator and replaced hardcoded path/toolchain assumptions with dynamic specification context derivation.
- **`docs/ARCHITECTURE.md`** — removed stale references to deleted skills (`task-run`, `release-run`) and updated pipeline descriptions to reflect mode-level orchestration.
- **Installation guides and scripts** — synchronized version examples and pinned version targets to `v1.20.0`.
- All `SKILL.md` files synchronized to `metadata.version: "1.20.0"` via `scripts/sync-skill-versions.sh`.
