# Phase 26 Notes — `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction

> Snapshot created at phase close: 2026-11-01.

## Summary

Phase 26 matured and generalized the `sdd-workflower` agent from a repository-specific orchestrator into a project-neutral, spec-driven development orchestrator for any software project. The phase comprised 29 tasks across 7 workstreams (A, B, C, D, E, F, T, G).

Key deliverables:

- **Goal 1 (Repository Identity & Terminology Alignment):** Audited all active files for legacy names (`sdd-workflow`, `sdd-workflow-agent`); standardized identity as **sdd-workflower agent for Bob** across README, INSTALL.md, install scripts, and specs. DEC-044 recorded.
- **Goal 2 (Custom Mode Scope Generalization):** Replaced the hardcoded `sdd-workflower-agent` project identity clause in `modes/sdd-workflower.yaml` with a project-neutral statement; removed hardcoded directory path and toolchain assumptions; updated mode instructions to derive project context dynamically from the active repository's `specs/` documents.
- **Goal 3 (Version, Status & Release Synchronization):** Inventoried all version references; updated README badges and metrics table; synchronized `docs/INSTALL.md`, `install.sh`, and `install.ps1` to target `v1.20.0`; prepared draft `CHANGELOG.md` header and `release-notes/RELEASE_NOTES.md` for `v1.20.0`.
- **Goal 4 (Architecture Reconciliation):** Confirmed deletion of `task-run` and `release-run` from `skills/`; removed stale references from `docs/ARCHITECTURE.md`; rewrote Task Execution and Release Pipeline sections as mode-level orchestration descriptions; added §2.4 Architecture Documentation Maintenance to `specs/constitution.md`.
- **Goal 5 (`sdd-workflower` Mode Enhancement):** Performed whole-file comparison of `modes/sdd-workflower.yaml` against `external-references/custom_modes.yaml`; extracted advanced stage models, inputs/outputs, and decision boundaries while filtering all SRE/infrastructure concepts; integrated 5 structured SDD workflow blocks with explicit prerequisites, delegation syntax, error recovery, and completion criteria.
- **Goal 6 (Actionable Rule Extraction):** Inventoried all explicit and implied rules across mode YAML and specs; created `rules/` directory with 4 topic-based rule files (`critical.md`, `code-style.md`, `testing.md`, `documentation.md`), each formatted as a single heading followed exclusively by a flat unordered list; added rule-reading instructions to `modes/sdd-workflower.yaml`.
- **Goal 7 (Tool Groups):** Appended the complete 10-item `groups:` list to `modes/sdd-workflower.yaml` matching Bob's custom mode schema.
- **Phase governance:** Repository-wide consistency validated; `scripts/ci-lint.sh` and `scripts/ci-validate.sh` passed; `specs/phases/phase-26/` snapshot created; `v1.20.0` tagged and published as GitHub release.

## Deviations

- T26-28 (spec-driven folder structure validations) confirmed all earlier task deliverables were complete with no structural gaps; no remediation tasks were added.
- No tasks were added mid-phase beyond the original 29.

## Lessons Learned

### What Went Well

- The workstream dependency ordering (A → B, A → C, A → D, B → E, D+E → F, A–F → T, T → G) kept the phase tractable despite having 7 parallel workstreams with inter-dependencies.
- The rule extraction workstream (F) produced highly testable outputs because the flat-list formatting constraint made rule files easy to validate programmatically.
- Whole-file comparative mode analysis (E1) with explicit SRE filtering was more effective than incremental annotation because it forced a complete structural understanding before writing.

### What Could Improve

- The CI lint script does not yet validate `rules/*.md` formatting (single heading + flat list). A future phase should add a rule-format linter to `scripts/ci-validate.sh` so violations are caught automatically.
- The `modes/sdd-workflower.yaml` scope generalization (Goal 2) required re-reading multiple prior commits to distinguish mode-package-specific references from target-project-specific ones. A decision record (DEC-044) captured the final taxonomy, but the investigation work took longer than expected.

### Technical Insights

- Dynamic context derivation (reading `specs/*.md` at task time rather than hardcoding paths in mode instructions) makes the mode genuinely portable but places higher cognitive demands on the runtime. Clear "read these files first" instructions are essential.
- The 10-item `groups:` list in Bob's custom mode schema constrains tool access. Ensuring `skill`, `subagent`, and `mode` groups are present is critical for the SDD pipeline to work end-to-end.
- Rule extraction into `rules/*.md` creates a single authoritative home for governance constraints that would otherwise drift across mode YAML, specs, and constitution. This separation of concerns reduces duplication and makes cross-file consistency auditing easier.

## Metrics

- Tasks completed: 29 (T26-01 through T26-29)
- Workstreams: 7 (A, B, C, D, E, F, T, G) plus supporting tasks
- Skills: 17 (unchanged from Phase 25)
- Agent personas: 10 (unchanged from Phase 25)
- New files: `rules/critical.md`, `rules/code-style.md`, `rules/testing.md`, `rules/documentation.md`, `specs/phases/phase-26/` (4 snapshot files), `specs/audit-t26-01.md`, `specs/audit-t26-06.md`, `specs/t26-09-version-inventory.md`, `specs/t26-18-rule-inventory.md`, `release-notes/RELEASE_NOTES.md`, `modes/sdd-workflower.yaml` (enhanced)
- Decisions recorded: DEC-044

## Follow-ups for Phase 27

- Add a `rules/*.md` format linter to `scripts/ci-validate.sh` to enforce single-heading flat-list structure automatically.
- Consider adding eval sets for the `sdd-workflower` mode workflows (currently no automated prompt evals exist for mode-level orchestration).
- Review whether the `external-references/` directory can be archived or removed now that the comparative analysis is complete.
