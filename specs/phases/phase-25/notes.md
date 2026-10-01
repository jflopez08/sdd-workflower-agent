# Phase 25 Notes — Repository Restructure, Architecture Documentation & `sdd-workflower` Mode

> Snapshot created at phase close: 2026-10-01.

## Summary

Phase 25 delivered a large-scale repository restructuring of `sdd-workflower-agent` (formerly `sdd-workflow`), accompanied by comprehensive architecture documentation and the creation of a new `sdd-workflower` Bob mode. The phase comprised 57 tasks across 7 workstreams (G, A, B, C, D, E, F).

Key deliverables:

- **Goal 1 (Repository Rename):** Repository renamed from `sdd-workflow` to `sdd-workflower-agent` on GitHub; local remote updated; all active file references updated (README, CONTRIBUTING, docs/INSTALL.md, install scripts, specs, CI workflows). DEC-041 recorded.
- **Goal 2 (Agent Personas Rename):** `agents/` directory renamed to `agent_personas/` via `git mv`; all references updated across install scripts, specs, constitution, and companion-skills files. DEC-042 recorded.
- **Goal 3 (Skills Directory Consolidation):** Root `skills/` directory created; all 19 skill directories moved inside it via `git mv`; install scripts, CI scripts, GitHub Actions workflows, and all spec/doc path references updated to use `skills/` prefix.
- **Goal 4 (Architecture Documentation):** `docs/ARCHITECTURE.md` authored covering the complete repository layout, all 17 skills (post-deprecation), all 10 agent personas, the `sdd-workflower` mode, workflow diagrams, and directory structure.
- **Goal 5 (`sdd-workflower` Mode):** `modes/sdd-workflower.yaml` authored and committed; documents the task pipeline (implement → verify → commit → PR) and release pipeline (prepare → publish), absorbing the orchestration roles of `task-run` and `release-run`. README updated to document the mode.
- **Goal 6 (Deprecation):** `skills/task-run/` and `skills/release-run/` removed via `git rm`; removed from `install.sh`, `install.ps1`, and `scripts/ci-validate.sh`; SPEC-008 and SPEC-011 marked Removed in `specs/spec-index.md`; `companion-skills.md` references migrated; `README.md` and `docs/INSTALL.md` updated. DEC-043 recorded.
- **Phase governance:** `specs/phases/phase-25/` snapshot created; `v1.19.0` tagged and published as GitHub release.

## Deviations

- T25-54 (update `companion-skills.md` files referencing `agents/`) and T25-55 (remove `task-run`/`release-run` sections from `README.md` and `docs/INSTALL.md`) were added mid-phase as discovered work items not in the original task index. Both were completed before their respective workstream CI lint gates (T25-16 and T25-52).

## Lessons Learned

### What Went Well

- The strict workstream dependency ordering (Goal 1 + 2 → Goal 3 → Goal 4 → Goal 5 → Goal 6) made the large blast-radius changes manageable and traceable.
- The CI lint gates after each goal (T25-06, T25-16, T25-30, T25-52) caught path inconsistencies early before they accumulated across workstreams.
- Breaking `agents/` → `agent_personas/` and `skills/` consolidation into separate workstreams reduced conflict risk compared to doing both simultaneously.

### What Could Improve

- The original task list (53 tasks) required two additions (T25-54, T25-55) because companion-skills.md files and README skill sections were not explicitly scoped in the initial task decomposition. Future restructuring phases should enumerate all file categories in the task definition, not just the primary files.

### Technical Insights

- The `git mv` approach for the `skills/` consolidation preserved full commit history for all skill directories while making the structural intent clear in the git log.
- The `sdd-workflower` mode YAML required careful scoping: it replaces `task-run` and `release-run` at the mode/workflow level, while the individual `task-implement`, `task-verify`, `task-commit`, `release-prepare`, and `release-publish` skills remain and continue to provide step-level instructions.

## Metrics

- Tasks completed: 57 (T25-00 through T25-55, excluding T25-53 which is this snapshot task)
- Workstreams: 7 (G, A, B, C, D, E, F)
- Skills after Phase 25: 17 (2 removed: `task-run`, `release-run`)
- Agent personas: 10 (unchanged from Phase 24)
- New files: `docs/ARCHITECTURE.md`, `modes/sdd-workflower.yaml`, `specs/phases/phase-25/` (4 files)
- Decisions recorded: DEC-041, DEC-042, DEC-043

## Follow-ups for Phase 26

- No specific deferred items from Phase 25.
- `docs/ARCHITECTURE.md` maintenance rule should be checked and codified in `specs/constitution.md` if not already present (R-25-05 mitigation follow-up).
- Next phase will be determined by backlog prioritization.
