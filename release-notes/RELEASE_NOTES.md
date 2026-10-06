## [v1.22.0] - 2026-10-06

### Added
- **`specs/phases/phase-28/`** — Phase 28 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- **`uses_subagents` metadata boolean** — added native YAML boolean to frontmatter `metadata` in all 17 `SKILL.md` files.
- **`scripts/ci-validate-openers.sh`** — CI opener validation script ensuring `subagent-guide.md` files follow canonical `**Act as the <agent_persona> agent persona ... **` opener convention.
- **Skill `README.md` files** — created comprehensive `README.md` files for all 12 skills previously missing one (`git-workflows`, `go-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-merge`).
- **Scoped `AGENT.md` files** — generated 6 scoped `AGENT.md` files across repository roots and subdirectories.
- **Mode Enhancements** — added **SDD LIFECYCLE AGENT PERSONAS** section and subagent opener requirements to `modes/sdd-workflower.yaml`. Clarified agent persona resolution path (`~/.bob/agents` / `$HOME\.bob\agents`) and `uses_subagents` checks.

### Changed
- **Rule File Ordering** — renamed rule files in `rules/` with zero-padded numeric prefixes (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`) and documented naming conventions across `specs/constitution.md`, `docs/ARCHITECTURE.md`, and `README.md`.
- **Normalized Companion Skills References** — cleaned Companion Skills tables across all 17 `SKILL.md` files to plain skill names.
- **Installer Redesign** — redesigned `install.sh` and `install.ps1` with dynamic skill discovery, YAML merge for modes, and `--version`, `--help`, `--dry-run`, and `--clean` flags.
- **Validation Scripts** — updated `scripts/validate-skill.sh` to enforce `uses_subagents` boolean presence and type.
- **Synchronized version** — all 17 `SKILL.md` files updated to `metadata.version: "1.22.0"`.
