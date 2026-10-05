## [v1.21.0] - 2026-10-05

### Added
- **`specs/phases/phase-27/`** — Phase 27 snapshot: `plan.md`, `tasks.md`, and `validation.md`.
- **Per-skill `subagent-guide.md` files** — created for `sdd-populate-tasks`, `release-publish`, `go-qa`, `rust-qa`, `python-qa`, `task-verify`, and `sdd-validate`; updated existing guides for `quick-commit`, `release-prepare`, `sdd-docs`, `sdd-rotate-phase`, and `sdd-status` to use the canonical `**Act as the <agent_persona> agent persona ... **` opener.
- **Per-skill `companion-skills.md` files** — created for `go-qa`, `rust-qa`, `python-qa`, `release-prepare`, `release-publish`, `git-workflows`, and `quick-commit`.

### Changed
- **Agent persona file extension migration** — all 10 files in `agent_personas/` renamed from `.yaml` to `.md` (`gh-workflows-runner.md`, `git-workflows-runner.md`, `go-qa-runner.md`, `python-qa-runner.md`, `quick-commit-agent.md`, `release-changelog-validator.md`, `release-qa-reviewer.md`, `rust-qa-runner.md`, `sdd-snapshot-agent.md`, `sdd-status-analyzer.md`). DEC-045 recorded.
- **`scripts/validate_agent.py`** — updated to accept `.md` as a valid persona file extension.
- **`README.md`** — all 10 agent-persona links updated from `.yaml` to `.md` targets.
- **`specs/spec-index.md`** and **`specs/tasks.md`** — persona path references updated to `agent_personas/*.md` convention.
- **`specs/decisions.md`** — forward-instruction `.yaml` references updated; historical decision records preserved.
- **All 17 `SKILL.md` files** — audited and normalized: detailed persona-usage instructions relocated to `subagent-guide.md`; canonical `## Companion Skills and Agent Personas` section with three required subsections (`### Companion Skills`, `### Delegatable Agent Personas`, `### Subagent Usage Patterns`) added or normalized across all skills.
- **`companion-skills.md` files** — all existing 10 files inspected; mixed subagent content removed where present.
- **`specs/plan.md`** — Phase 27 status updated to `✅ Complete`.
- All `SKILL.md` files synchronized to `metadata.version: "1.21.0"` via `scripts/sync-skill-versions.sh`.
