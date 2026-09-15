# Phase 22 Notes — `sdd-validate` Skill Enhancement

> Snapshot created at phase close.

## Summary

Phase 22 delivered the `sdd-validate` skill rewrite with companion references, templates,
eval infrastructure, CI integration, and persona reuse evaluation (DEC-036). The phase comprised
18 tasks across 6 workstreams (A–F).

Key deliverables:
- `sdd-validate/SKILL.md` rewritten (v1.18.4) with **Companion Skills** section listing
  `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- Reference files: `companion-skills.md`, `validation-rules.md`, `troubleshooting.md`.
- Templates: `validation-report.md`, `fix-checklist.md`.
- Eval suite: `evals/evals.json` (6 prompts), `evals/train.json` (≥ 20 entries).
- Shared eval-viewer pattern copied to `sdd-validate/eval-viewer/`.
- `sdd-validate/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to include `sdd-validate`.
- `specs/spec-index.md` updated with SPEC-115–SPEC-119.
- DEC-036 recorded in `specs/decisions.md`.

## Deviations

- T22-15 (author `agents/sdd-validate-reporter.yaml`) was marked N/A per DEC-036:
  evaluation concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`)
  can be delegated to directly from `sdd-validate` workflows without a dedicated
  validation-reporter persona (fails all three DEC-017 criteria).

## Follow-ups for Phase 23

- Rename `status-sdd/` to `sdd-status/` and enhance with references, templates, eval suite,
  companion skills, and DEC-037/DEC-038 persona evaluation.
