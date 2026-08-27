# Phase 4 Notes — Eval Infrastructure & Skill Quality Validation

**Phase:** 4
**Status:** ✅ Complete
**Version:** v1.3.0 → v1.4.0
**Snapshot date:** 2025-01-26

---

## Summary

Phase 4 delivered all six workstreams (A–F):

- **Workstream A:** Eval sets created for all three SDD skills (`sdd-docs`, `rotate-phase-sdd`,
  `status-sdd`). Each skill received `evals/evals.json` (6 execution-quality prompts) and
  `evals/train.json` (24-query trigger/no-trigger set), modelled on `persona-creator`.
- **Workstream B:** `scripts/grade-skill-evals.py` written as a deterministic grader for eval
  runs. `scripts/validate-skill.sh` written as a portable skill directory validator checking
  SKILL.md presence, frontmatter validity, required fields, ≤500 lines, and `references/`
  subfolder presence.
- **Workstream C:** `.github/workflows/skill-eval.yml` created as an optional CI gate.
  `scripts/ci-validate.sh` updated to call `validate-skill.sh` for all managed skill directories.
- **Workstream D:** SDD documents updated for Phase 4. Phase 3 snapshot confirmed in
  `specs/phases/phase-03/`. `specs/spec-index.md` and `specs/decisions.md` updated.
- **Workstream E:** Eval-loop reference docs (`references/testing-workflow.md` and
  `references/eval-schemas.md`) created for all three SDD skills. Per-skill
  `scripts/validate_skill.py` wrappers written. Shared `scripts/eval-viewer/` created with
  `generate_review.py` and `viewer.html`.
- **Workstream F:** `specs/new-skill-candidates.md` authored documenting skill gaps discovered
  during eval runs, with the Phase 5 pre-approved pair plus ≥ 2 additional candidates.

---

## Deviations from Plan

- **Task T4-20 naming:** The snapshot task was labelled "Snapshot Phase 4 → `specs/phases/phase-03/`"
  in the original tasks.md — a copy-paste artefact from the Phase 3 tasks.md. The actual
  snapshot directory for Phase 4 is correctly `specs/phases/phase-04/`, created during this
  rotation on 2025-01-26.
- **Validation gates V4-10, V4-11, V4-12:** Carried `⬜ PENDING` state at snapshot time,
  consistent with the Phase 3 pattern. Formal sign-off is expected during T4-22 release
  execution (`v1.4.0` cut).

---

## Lessons Learned

### What Went Well
- Replicating the `persona-creator` eval pattern across three skills was straightforward;
  having a mature reference model eliminated design ambiguity.
- The shared `scripts/eval-viewer/` at the repo root (rather than per-skill copies) reduced
  duplication cleanly.
- `scripts/validate-skill.sh` was immediately useful: surfaced one skill missing its
  `references/` subdirectory before the phase closed.

### What Could Improve
- Workstream E (8 tasks) was the largest; grouping eval-loop reference docs and per-skill
  scripts together made sequential task execution less parallel-friendly. Phase 5 should
  prefer grouping by skill rather than by deliverable type.
- The `⬜ PENDING` pattern for validation gates at snapshot time (repeated from Phase 3)
  remains an accepted operational risk. A future phase should address this by running gates
  as part of the commit step rather than deferring to the release task.

### Technical Insights
- Eval schema consistency (all three skills using identical `id/prompt/expected_behaviors`
  and `query/trigger/notes` shapes) makes the shared grader possible without per-skill
  customisation.
- The `validate-skill.sh` line-count check (`wc -l ≤ 500`) is a useful hygiene gate; it
  caught two skills approaching the threshold before the rewrite was needed.

---

## Risks Discovered

- **R-06 (eval gate sign-off deferred):** V4-10, V4-11, V4-12 gates carry `⬜ PENDING`
  results at snapshot time. If the release step (T4-22) is not executed promptly, gates may
  become stale relative to the actual repository state.
- **R-07 (eval run automation gap):** The grading infrastructure (grade-skill-evals.py,
  eval-viewer) is in place but no automated eval run has been executed end-to-end. Eval
  quality is unvalidated until Phase 5 or a dedicated eval run session.

---

## Follow-ups for Phase 5

- Complete formal sign-off on V4-10–V4-12 as part of T4-22 release execution.
- Author `sdd-validate/SKILL.md` and `sdd-plan-next-phase/SKILL.md` (Phase 5 Workstream A).
- Activate subagent calls in `rotate-phase-sdd/SKILL.md` and `status-sdd/SKILL.md` using
  the Phase 3 agent personas (`agents/sdd-snapshot-agent.yaml`, `agents/sdd-status-analyzer.yaml`).
- Update `install.sh` and `install.ps1` to include the two new skills.
- Run at least one end-to-end eval cycle using the Phase 4 grading infrastructure to validate
  skill quality before cutting `v1.5.0`.

---

## Metrics

- Tasks completed: 23 (T4-01 through T4-23)
- Workstreams: 6 (A, B, C, D, E, F)
- New eval files created: 6 (evals.json × 3 skills, train.json × 3 skills)
- New scripts created: `grade-skill-evals.py`, `validate-skill.sh`, `generate_review.py`, `viewer.html`, 3× `validate_skill.py`
- New reference docs: 6 (`testing-workflow.md` × 3 skills, `eval-schemas.md` × 3 skills)
- New CI files: `.github/workflows/skill-eval.yml`
- Target release: v1.4.0

---

## References

- Phase 4 plan section: `specs/plan.md` §Phase 4
- Phase 4 decisions: `specs/decisions.md` DEC-015+
- Phase 3 snapshot (baseline): `specs/phases/phase-03/`
- Companion skills used: `skill-creator`, `persona-creator`
- New skill candidates: `specs/new-skill-candidates.md`
