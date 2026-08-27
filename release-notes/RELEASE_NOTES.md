## [v1.5.0] - 2025-01-27

### Added
- **`sdd-validate/SKILL.md`** — new skill that validates all SDD documents in a `specs/` folder against the structural rules in `specs/constitution.md`; reports gaps, missing required sections, and policy violations (T5-01).
- **`sdd-validate/references/quick-reference.md`** — validation checklist reference for the `sdd-validate` skill (T5-01).
- **`sdd-plan-next-phase/SKILL.md`** — new skill that guides drafting the next phase section in `specs/plan.md` based on current phase exit status from `specs/tasks.md` and `specs/validation.md` (T5-02).
- **`sdd-plan-next-phase/references/quick-reference.md`** — phase-planning checklist reference for the `sdd-plan-next-phase` skill (T5-02).
- **`specs/new-skill-candidates.md`** — gap analysis document identifying new skill candidates from Phase 4 survey (pre-cursor to T5-01/T5-02).

### Changed
- **`rotate-phase-sdd/SKILL.md`** — activated `spawn_subagent` call delegating parallel snapshot file creation to the `sdd-snapshot-agent` persona; replaced placeholder comment with production-ready subagent invocation (T5-03).
- **`rotate-phase-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for snapshot delegation (T5-03).
- **`status-sdd/SKILL.md`** — activated `spawn_subagent` call delegating large task list progress analysis to the `sdd-status-analyzer` persona; replaced placeholder comment with production-ready subagent invocation (T5-04).
- **`status-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for status analysis delegation (T5-04).
- **`install.sh`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array, bringing the total managed skill count to 19 (T5-05).
- **`install.ps1`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array (T5-05).
- **`docs/INSTALL.md`** — updated skills table and count to reflect 19 managed skills (T5-05).
- **`specs/`** — updated for Phase 5 close: `spec-index.md` (SPEC-030+), `decisions.md` (DEC-016+), Phase 4 snapshot in `specs/phases/phase-04/` (T5-06, T5-07, T5-08).
