## [v1.5.0] - 2026-08-27

### Added
- **`sdd-validate/SKILL.md`** — new skill that validates all SDD documents in a `specs/` folder against the structural rules in `specs/constitution.md`; reports gaps, missing required sections, and policy violations (`sdd-validate/`, T5-01).
- **`sdd-validate/references/quick-reference.md`** — validation checklist reference for the `sdd-validate` skill (`sdd-validate/references/`, T5-01).
- **`sdd-plan-next-phase/SKILL.md`** — new skill that guides drafting the next phase section in `specs/plan.md` based on current phase exit status from `specs/tasks.md` and `specs/validation.md` (`sdd-plan-next-phase/`, T5-02).
- **`sdd-plan-next-phase/references/quick-reference.md`** — phase-planning checklist reference for the `sdd-plan-next-phase` skill (`sdd-plan-next-phase/references/`, T5-02).
- **`specs/new-skill-candidates.md`** — gap analysis document identifying new skill candidates from Phase 4 survey (pre-cursor to T5-01/T5-02).

### Changed
- **`rotate-phase-sdd/SKILL.md`** — activated `spawn_subagent` call delegating parallel snapshot file creation to the `sdd-snapshot-agent` persona; replaced placeholder stub with production-ready subagent invocation including inline source content, variable table, post-call verification block, and JSON output schema (`rotate-phase-sdd/`, T5-03).
- **`agents/sdd-snapshot-agent.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema to match the activated skill call (`agents/`, T5-03).
- **`rotate-phase-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for snapshot delegation (`rotate-phase-sdd/references/`, T5-03).
- **`status-sdd/SKILL.md`** — activated `spawn_subagent` call delegating large task list progress analysis to the `sdd-status-analyzer` persona; replaced placeholder stub with production-ready call including explicit persona reference and JSON array + plain-text summary output contract (`status-sdd/`, T5-04).
- **`agents/sdd-status-analyzer.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema (`agents/`, T5-04).
- **`status-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for status analysis delegation (`status-sdd/references/`, T5-04).
- **`install.sh`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array, bringing the total managed skill count to 19 (`install.sh`, T5-05).
- **`install.ps1`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array (`install.ps1`, T5-05).
- **`docs/INSTALL.md`** — updated skills table and count to reflect 19 managed skills (`docs/INSTALL.md`, T5-05).
- **`specs/`** — updated for Phase 5 close: `plan.md` advances Phase 5 to Active and marks exit criteria met, `validation.md` gates V5-01 through V5-05 set to PASS, `spec-index.md` promotes SPEC-032 and SPEC-033 to Implemented, `decisions.md` adds DEC-017 (subagent delegation strategy) and DEC-018 (scope boundaries for new skills), Phase 4 snapshot archived to `specs/phases/phase-04/` (`specs/`, T5-06–T5-08).
