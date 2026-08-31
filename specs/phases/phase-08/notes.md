# Phase 8 Notes

## Completion Date
2026-08-31

## Summary

Phase 8 delivered two major workstreams plus deferred candidate re-evaluations. Workstream A
evaluated three candidate subagent personas (`release-changelog-validator`,
`release-notes-formatter`, `release-qa-reviewer`) against the three-criterion framework from
DEC-017 and recorded verdicts in `specs/decisions.md` as DEC-020. Two personas received Go
verdicts (`release-changelog-validator`, `release-qa-reviewer`); one was Deferred
(`release-notes-formatter`). For each Go persona, an `agents/` YAML, a
`release-<skill>/references/subagent-guide.md`, and an updated parent SKILL.md with active
`spawn_subagent` calls were produced. No Conditional-Go verdicts were issued, making T8-03
a no-op. Workstream B delivered `sdd-populate-tasks`, the P1 deferred skill candidate: a
complete `SKILL.md`, `references/quick-reference.md`, `evals/evals.json` (6 prompts),
`evals/train.json` (30 entries), install script updates, and `docs/INSTALL.md` updates.
Workstream C re-evaluated the three remaining deferred candidates — `sdd-eval-runner`,
`sdd-review-pr`, and `sdd-risk-update` — all receiving Deferred verdicts with evidence
notes added to `specs/new-skill-candidates.md`. Workstream D updated `specs/spec-index.md`
with SPEC-043–SPEC-047 and closed the phase with the `v1.8.0` release.

## Deviations from Plan

- T8-03 was a no-op: DEC-020 yielded no Conditional-Go verdicts, so no `references/subagent-guide.md`
  files were created for Conditional-Go personas.
- Validation gates V8-07 and V8-08 were marked PASS (no-op) per the task definition language
  ("If no personas are assessed as Conditional Go, this task is a no-op").

## Lessons Learned

### What Went Well

- The three-criterion evaluation framework (DEC-017) made the Go/Deferred decisions clear
  and evidence-backed — no subjective judgment required.
- The `sdd-populate-tasks` skill had a well-scoped deliverable set from the plan, which
  made sequential delivery through T8-04 through T8-09 straightforward.
- Copying the `tasks.md` and `validation.md` snapshot verbatim at phase close preserved
  the full audit trail without any information loss.

### What Could Improve

- The Phase 8 plan listed T8-03 as an explicit task even though it has a no-op branch;
  future plans should add "(no-op if N/A)" directly in the task title to avoid ambiguity.
- validation.md had several `⬜ PENDING` gates that were not updated as tasks completed
  during the workstream phase. Future phases should update gates inline as each task closes.

### Technical Insights

- The `release-notes-formatter` Deferred verdict (DEC-020) established a reusable principle:
  when a subagent would require deep context re-injection from the parent and the parent
  must also re-integrate the output into its own write step, the isolation-benefit criterion
  fails by definition.
- `sdd-populate-tasks` train.json (30 entries, double the minimum 20) provides stronger
  trigger-activation signal because the skill name is ambiguous — "populate tasks" could be
  confused with generic task management skills.

## Risks Discovered

- The `sdd-populate-tasks` skill has no `evals/` grading run yet; the skill output was
  manually inspected against the eval expectations rather than auto-graded. Phase 9 should
  schedule an actual eval run to collect baseline scores.
- The deferred candidates (`sdd-eval-runner`, `sdd-review-pr`, `sdd-risk-update`) still have
  no promotion timelines. If the promotion conditions (eval corpus size, task-merge pass rate,
  risk-register row count) are never met, they will remain perpetually deferred.

## Follow-ups for Next Phase

- Run the CI eval gate against `sdd-populate-tasks/evals/evals.json` to collect baseline
  scores before Phase 9.
- Draft Phase 9 plan section (use `sdd-plan-next-phase` skill) once Phase 8 is tagged.

## Metrics

- Tasks completed: 15 / 15 (T8-03 counted as complete — no-op with evidence)
- Workstreams: 4 (A, B, C, D)
- New files created: 12 (`agents/` YAMLs ×2, subagent guides ×2, `sdd-populate-tasks/` skill files ×5, install script updates ×2, `docs/INSTALL.md`)
- Modified files: 6 (`release-prepare/SKILL.md`, `release-run/SKILL.md`, `install.sh`, `install.ps1`, `specs/decisions.md`, `specs/new-skill-candidates.md`, `specs/spec-index.md`)
- Target release: v1.8.0

## References

- [`specs/plan.md §Phase 8`](../../../specs/plan.md) — objectives and exit criteria
- [`specs/decisions.md DEC-020`](../../../specs/decisions.md) — subagent persona disposition table
- [`specs/new-skill-candidates.md`](../../../specs/new-skill-candidates.md) — Phase 8 deferred candidate dispositions
- [`specs/spec-index.md`](../../../specs/spec-index.md) — SPEC-043–SPEC-047
