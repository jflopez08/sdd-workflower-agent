# Phase 21 Notes — `sdd-populate-tasks` Skill Enhancement

> Snapshot created at phase close.

## Summary

Phase 21 delivered the `sdd-populate-tasks` skill rewrite with companion references, templates,
eval infrastructure, CI integration, and persona reuse evaluation (DEC-035). The phase comprised
18 tasks across 6 workstreams (A–F).

Key deliverables:
- `sdd-populate-tasks/SKILL.md` rewritten (v1.18.3) with **Companion Skills** and **Task Ordering Rule** sections.
- Reference files: `task-ordering-guide.md`, `companion-skills.md`, `troubleshooting.md`.
- Templates: `task-block.md`, `tasks-populated.md`.
- Eval suite: `evals/evals.json` (6 prompts), `evals/train.json` (≥ 20 entries).
- Shared eval-viewer pattern copied to `sdd-populate-tasks/eval-viewer/`.
- `sdd-populate-tasks/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to include `sdd-populate-tasks`.
- `specs/spec-index.md` updated with SPEC-110–SPEC-114.
- DEC-035 recorded in `specs/decisions.md`.

## Deviations

- T21-15 (author `agents/sdd-populate-tasks-populator.yaml`) was marked N/A per DEC-035:
  evaluation concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`)
  can be delegated to directly from `sdd-populate-tasks` workflows without a dedicated
  populator persona.

## Follow-ups for Phase 22

- Enhance `sdd-validate` skill with references, templates, eval suite, companion skills,
  and DEC-036 persona evaluation.
