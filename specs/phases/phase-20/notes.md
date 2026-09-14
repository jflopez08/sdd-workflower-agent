# Phase 20 Notes — `sdd-plan-next-phase` Skill Enhancement

> Snapshot created at phase close.

## Summary

Phase 20 delivered the `sdd-plan-next-phase` skill rewrite with companion references, templates,
eval infrastructure, CI integration, and persona reuse evaluation (DEC-034). The phase comprised
18 tasks across 6 workstreams (A–F).

Key deliverables:
- `sdd-plan-next-phase/SKILL.md` rewritten (v1.18.2) with **Companion Skills** section.
- Reference files: `companion-skills.md`, `phase-structure-guide.md`, `troubleshooting.md`.
- Templates: `phase-section.md`, `exit-criteria-checklist.md`.
- Eval suite: `evals/evals.json` (6 prompts), `evals/train.json` (≥ 20 entries).
- Shared eval-viewer pattern copied to `sdd-plan-next-phase/eval-viewer/`.
- `sdd-plan-next-phase/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to include `sdd-plan-next-phase`.
- `specs/spec-index.md` updated with SPEC-105–SPEC-109.
- DEC-034 recorded in `specs/decisions.md`.

## Deviations

- T20-15 (author `agents/sdd-plan-next-phase-drafter.yaml`) was marked N/A per DEC-034:
  evaluation concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`)
  can be delegated to directly from `sdd-plan-next-phase` workflows without a dedicated
  drafter persona.

## Follow-ups for Phase 21

- Enhance `sdd-populate-tasks` skill with references, templates, eval suite, companion skills
  (`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`), task-ordering
  rule enforcement, and DEC-035 persona evaluation.
