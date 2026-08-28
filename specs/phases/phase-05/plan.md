# Phase 5 — New Skills, Subagent Personas & Workflow Completion
# (Extracted from specs/plan.md — frozen at phase close)

## Phase 5 — New Skills, Subagent Personas & Workflow Completion

**Target Release:** `v1.5.0`

### Objectives

1. Author two new skills identified as high-value additions to the SDD workflow:
   - **`sdd-validate`** — runs structural validation on all SDD documents in a `specs/` folder; reports gaps, missing sections, and policy violations against the constitution.
   - **`sdd-plan-next-phase`** — guided workflow for drafting the next phase section in `specs/plan.md` based on `requirements.md` and current phase exit status.
2. Enhance three existing skills with real subagent integration (using personas from Phase 3 `agents/`):
   - `rotate-phase-sdd` — use `sdd-snapshot-agent` for parallel snapshot file creation.
   - `status-sdd` — use `sdd-status-analyzer` for large task list progress analysis.
3. Wire the new skills into the install scripts (`install.sh`, `install.ps1`).
4. Cut final release `v1.5.0`.

### Deliverables

#### Workstream A — New Skills

- `sdd-validate/SKILL.md` — validates `specs/` document structure
- `sdd-plan-next-phase/SKILL.md` — guided next-phase planning workflow

#### Workstream B — Subagent Enhancement

- Activate subagent calls in `rotate-phase-sdd/SKILL.md` and `status-sdd/SKILL.md`
- Update `agents/sdd-snapshot-agent.yaml` and `agents/sdd-status-analyzer.yaml` with final production-ready personas

#### Workstream C — Install Script Updates

- Update `install.sh` skills list: add `sdd-validate`, `sdd-plan-next-phase`
- Update `install.ps1` skills list accordingly
- Update `docs/INSTALL.md` skills table

#### Workstream D — SDD Docs Phase 5

- Snapshot Phase 4 → `specs/phases/phase-04/`
- Update all SDD docs for Phase 5
- Final `specs/spec-index.md` update
- Cut `v1.5.0`

### Non-Goals for Phase 5

- No eval viewer UI.
- No registry publishing.

### Exit Criteria

- [x] `sdd-validate/SKILL.md` exists with correct frontmatter and ≤ 500 lines.
- [x] `sdd-plan-next-phase/SKILL.md` exists with correct frontmatter and ≤ 500 lines.
- [x] Subagent calls work end-to-end for `rotate-phase-sdd` and `status-sdd`.
- [x] Install scripts updated with all 19 skill names.
- [x] Git tag `v1.5.0` published.
