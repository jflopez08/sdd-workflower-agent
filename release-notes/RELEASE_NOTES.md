## [v1.19.0] - 2026-10-01

### Added
- **`docs/ARCHITECTURE.md`** — complete repository architecture reference covering all 17 skills, 10 agent personas, the `sdd-workflower` mode, workflow diagrams, and the post-Phase-25 directory layout.
- **`modes/sdd-workflower.yaml`** — new Bob mode that orchestrates the end-to-end SDD task pipeline (implement → verify → commit → PR) and release pipeline (prepare → publish), superseding the deprecated `task-run` and `release-run` skills.
- **`agent_personas/`** — directory renamed from `agents/`; all 10 persona YAML files moved and all references updated. DEC-042 recorded.
- **`skills/`** — root skills directory consolidating all 17 skill directories; no skill directories remain at repository root. All install scripts, CI scripts, GitHub Actions workflows, and documentation updated to use `skills/` prefix.
- **`specs/phases/phase-25/`** — Phase 25 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **Repository renamed** from `sdd-workflow` to `sdd-workflower-agent` on GitHub; local remote updated; all active file references updated (README.md, CONTRIBUTING.md, docs/INSTALL.md, install.sh, install.ps1, specs/\*, .github/workflows/\*). DEC-041 recorded.
- **`install.sh`** — updated to source skills from `skills/<name>/` and agent personas from `agent_personas/`.
- **`install.ps1`** — updated to source skills from `skills/<name>/` and agent personas from `agent_personas/`.
- **`scripts/ci-lint.sh`**, **`scripts/ci-validate.sh`**, **`scripts/sync-skill-versions.sh`** — updated for `skills/` layout.
- **`.github/workflows/skill-lint.yml`**, **`.github/workflows/release.yml`** — updated for `skills/` layout.
- **`specs/plan.md`** Architecture Overview — updated to reflect post-Phase-25 layout (`skills/`, `agent_personas/`, `modes/`); deprecated skills noted.
- **`specs/spec-index.md`** — SPEC-008 (`task-run`) and SPEC-011 (`release-run`) marked Removed.
- **`specs/constitution.md`** — managed-directories list and `agent_personas/` references updated.
- **`specs/decisions.md`** — DEC-041, DEC-042, DEC-043 recorded.
- All SKILL.md files bumped to `metadata.version: "1.19.0"`.

### Removed
- **`skills/task-run/`** — deprecated and removed; orchestration superseded by `sdd-workflower` mode. DEC-043 recorded.
- **`skills/release-run/`** — deprecated and removed; orchestration superseded by `sdd-workflower` mode. DEC-043 recorded.

### Migration Notes

> **Repository rename:** The repository is now `sdd-workflower-agent`. Update any local remotes:
> ```bash
> git remote set-url origin git@github.ibm.com:jfls/sdd-workflower-agent.git
> ```

> **`agents/` → `agent_personas/`:** The install scripts copy agent personas to `~/.bob/agents/` (unchanged). Only the in-repo source directory was renamed. Users with local scripts referencing `agents/` in the repo path must update to `agent_personas/`.

> **`skills/` consolidation:** Skills are now installed from `skills/<name>/SKILL.md`. The install target (`~/.bob/skills/<name>/`) is unchanged.

> **`task-run` and `release-run` removal:** These skills are no longer shipped. Use the `sdd-workflower` mode in Bob instead. The mode provides equivalent `task-run` and `release-run` pipelines via `modes/sdd-workflower.yaml`. Individual step skills (`task-implement`, `task-verify`, `task-commit`, `release-prepare`, `release-publish`) remain available.
