# Phase 19 Notes — `sdd-docs` Skill Enhancement

> Snapshot created at phase close.

## Summary

Phase 19 delivered the `sdd-docs` skill rewrite with companion references, dependency-order task
generation rule, templates, eval infrastructure, CI integration, and persona reuse evaluation
(DEC-033). The phase comprised 18 tasks across 6 workstreams (A–F).

Key deliverables:
- `sdd-docs/SKILL.md` rewritten (v1.18.1) with **Companion Skills** and **Task Ordering Rule** sections.
- Reference files: `task-ordering-guide.md`, `companion-skills.md`, `troubleshooting.md`.
- Templates: `tasks-ordered.md`, `phase-notes.md`.
- Eval suite: `evals/evals.json` (6 prompts), `evals/train.json` (≥ 20 entries).
- Shared eval-viewer pattern copied to `sdd-docs/eval-viewer/`.
- `sdd-docs/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to include `sdd-docs`.
- `specs/spec-index.md` updated with SPEC-100–SPEC-104.
- DEC-033 recorded in `specs/decisions.md`.

## Deviations

- T19-15 (author `agents/sdd-docs-coordinator.yaml`) was marked N/A per DEC-033: evaluation
  concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`) can be
  delegated to directly from `sdd-docs` workflows without a dedicated coordinator persona.

## Follow-ups for Phase 20

- Enhance `sdd-plan-next-phase` skill with references, templates, eval suite, companion skills
  (`git-workflows`, `github-cli`, `git-workflows-runner`, `gh-workflows-runner`), and DEC-034
  persona evaluation.
