# SDD Workflow Skills — Phase 3 Roadmap Snapshot

> **Frozen snapshot** — extracted from `specs/plan.md` at Phase 3 close (2026-08-26).
> Do not modify this file; corrections go in `notes.md` or the next phase.

## Roadmap Overview (at Phase 3 close)

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | 📋 Planned | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | 📋 Planned | v1.4.0 → v1.5.0 |

---

## Phase 3 — Script Modernization & Skill Enhancement

### Objectives

1. **Replace `scripts/ci-release.sh`** with a modular script suite matching the
   `external-references/scripts/` patterns: separate concerns for lint-validation,
   cleanup, and orchestration.
2. **Enhance the three core SDD skills** (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`)
   using the `skill-creator` skill to add reference files, templates, subagent guidance,
   and cross-skill links — while keeping each SKILL.md ≤ 500 lines.
3. **Create supporting file structures** for each skill (modelled on `persona-creator/`):
   `references/`, `templates/`, validation scripts, and optional eval stubs.
4. **Document new doc conventions** driven by insights from `external-references/docs/`.
5. **Update SDD spec documents** for Phase 3 and close Phase 2.

### Deliverables

#### Workstream A — Script Modernization

| Script | Description |
|--------|-------------|
| `scripts/cleanup.sh` | Post-release: prepend RELEASE_NOTES.md into CHANGELOG.md. Modelled on `external-references/scripts/cleanup.sh` but adapted to skill repo (no dist/ or release/ dirs). |
| `scripts/ci-validate.sh` | Validate-only pass: YAML lint + metadata completeness check; no side effects. Split from ci-release.sh for composability. |
| `scripts/ci-release.sh` | **Refactored** orchestrator calling `ci-validate.sh` → `sync-skill-versions.sh` → commit → tag → push → gh release. Replaces the Phase 2 monolith with a cleaner delegation model. |

#### Workstream B — Skill SKILL.md Rewrite

- Rewrite `sdd-docs/SKILL.md` (≤ 500 lines) — add cross-skill references, subagent usage guidance, and links to new `sdd-docs/references/` files.
- Rewrite `rotate-phase-sdd/SKILL.md` (≤ 500 lines) — add subagent guidance, cross-skill references, and links to `rotate-phase-sdd/references/`.
- Rewrite `status-sdd/SKILL.md` (≤ 500 lines) — add cross-skill references, subagent usage guidance.

#### Workstream C — Reference & Template Files

- `sdd-docs/references/doc-conventions.md` — folder and file naming conventions from external references
- `sdd-docs/references/cross-skill-map.md` — which skills complement sdd-docs in a full SDD workflow
- `sdd-docs/references/subagent-guide.md` — when and how to use subagents in SDD workflows
- `sdd-docs/templates/` — `requirements.md.template`, `plan.md.template`, `tasks.md.template`, `validation.md.template`, `constitution.md.template`
- `rotate-phase-sdd/references/phase-rotation-patterns.md` — common rotation scenarios with examples
- `rotate-phase-sdd/references/subagent-guide.md` — delegating snapshot creation to subagents
- `status-sdd/references/commit-patterns.md` — commit message conventions and examples
- `status-sdd/references/subagent-guide.md` — delegating status analysis to subagents

#### Workstream D — Agent Personas (optional stubs)

- `agents/sdd-snapshot-agent.yaml` — subagent for parallel snapshot file creation
- `agents/sdd-status-analyzer.yaml` — subagent for analyzing task progress across large task lists

#### Workstream E — SDD Docs Phase 3

- Update `specs/plan.md` with Phase 3–5 (this document)
- Replace `specs/tasks.md` with Phase 3 task list
- Replace `specs/validation.md` with Phase 3 validation gates
- Snapshot Phase 2 into `specs/phases/phase-02/`
- Update `specs/spec-index.md` with Phase 3 entries
- Append new decisions (DEC-012+) to `specs/decisions.md`

### Non-Goals for Phase 3

- No binary compilation — this is still a skill-only repository.
- No new skills authored in Phase 3 (deferred to Phase 5).
- No eval runner infrastructure (deferred to Phase 4).
- The `docs/` reference documents (`ARCHITECTURE.md`, `OPERATIONS.md`, `TOOLS.md`, etc.) are informational references only; no analogues are created in Phase 3.

### Dependencies

- Phase 2 complete (v1.2.0 released, CI workflows active, install scripts working).
- `skill-creator` skill available to guide SKILL.md rewrites.
- `persona-creator` skill available to guide agent persona authoring.

### Interfaces

#### `scripts/cleanup.sh` Interface

```
Usage:
  ./scripts/cleanup.sh [--dry-run]

Purpose:
  Prepend release-notes/RELEASE_NOTES.md into CHANGELOG.md (before first ## entry).
  Unlike the jira-mcp reference, does NOT remove dist/ or release/ (no such dirs here).

Exit codes:
  0  — success or dry-run preview complete
  1  — CHANGELOG.md or RELEASE_NOTES.md not found
```

#### `scripts/ci-validate.sh` Interface

```
Usage:
  ./scripts/ci-validate.sh [--fix]

Purpose:
  Run YAML validity and metadata completeness lint only.
  With --fix: run sync-skill-versions.sh after a version-only mismatch.

Exit codes:
  0  — all SKILL.md files pass
  1  — one or more SKILL.md files fail metadata check
  2  — VERSION file not found
```

### Exit Criteria

- [x] `scripts/cleanup.sh` exists, is executable, dry-run mode works, and correctly prepends RELEASE_NOTES.md into CHANGELOG.md.
- [x] `scripts/ci-validate.sh` exists, passes on clean repo, fails on corrupted SKILL.md.
- [x] `scripts/ci-release.sh` delegates to `ci-validate.sh` (calls it rather than reimplementing lint logic).
- [x] All three SKILL.md files (`sdd-docs`, `rotate-phase-sdd`, `status-sdd`) are ≤ 500 lines.
- [x] All three SKILL.md files contain cross-skill references and subagent guidance.
- [x] Each skill directory has a `references/` subfolder with at least two reference documents.
- [x] `sdd-docs/templates/` contains template stubs for all five core SDD documents.
- [x] `agents/sdd-snapshot-agent.yaml` and `agents/sdd-status-analyzer.yaml` exist and are valid agent YAML.
- [x] `specs/phases/phase-02/` snapshot created (plan.md, tasks.md, validation.md, notes.md).
- [x] `specs/spec-index.md` updated with Phase 3 entries.
- [x] Git tag `v1.3.0` created and pushed; GitHub release published.
