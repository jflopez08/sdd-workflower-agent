# Phase 23 Notes — `status-sdd` → `sdd-status` Rename & Enhancement

> Snapshot created at phase close.

## Summary

Phase 23 delivered the cosmetic rename of `status-sdd/` to `sdd-status/`, updated all
repository cross-references, and enriched the renamed skill with reference files, templates,
eval infrastructure, and persona reuse evaluation (DEC-038). The phase comprised 19 tasks
across 7 workstreams (A–G).

Key deliverables:
- `status-sdd/` renamed to `sdd-status/`; `SKILL.md` name updated to `sdd-status`; all
  active cross-references updated across `spec-index.md`, `plan.md`, `constitution.md`,
  `install.sh`, `install.ps1`, `README.md`, and `CONTRIBUTING.md`.
- `sdd-status/SKILL.md` rewritten (v1.18.5) with **Companion Skills** section listing
  `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- Reference files: `companion-skills.md`, `status-commit-guide.md`, `troubleshooting.md`.
- Templates: `status-commit-message.md`, `status-report.md`.
- Eval suite: `evals/evals.json` (6 prompts), `evals/train.json` (≥ 20 entries).
- Shared eval-viewer pattern copied to `sdd-status/eval-viewer/`.
- `sdd-status/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to reference `sdd-status` (replacing `status-sdd`).
- `specs/spec-index.md` updated with SPEC-120–SPEC-124 and SPEC-003 path corrected.
- DEC-037 (rename decision) and DEC-038 (persona evaluation) recorded in `specs/decisions.md`.

## Deviations

- T23-16 (author `agents/status-commit-agent.yaml`) was marked N/A per DEC-038:
  evaluation concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`)
  can be directly delegated to for the commit and push steps without a dedicated
  status-commit persona (fails all three DEC-017 criteria).

## Follow-ups for Phase 24

- Rename `rotate-phase-sdd/` to `sdd-rotate-phase/` and enhance with references, templates,
  eval suite, companion skills, and DEC-039/DEC-040 persona evaluation.
