# Phase 24 Notes — `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement

> Snapshot created at phase close.

## Summary

Phase 24 delivered the cosmetic rename of `rotate-phase-sdd/` to `sdd-rotate-phase/`,
updated all repository cross-references, and enriched the renamed skill with reference
files, templates, eval infrastructure, and persona reuse evaluation (DEC-040). The phase
comprised 21 tasks across 7 workstreams (A–G).

Key deliverables:
- `rotate-phase-sdd/` renamed to `sdd-rotate-phase/`; `SKILL.md` name updated to
  `sdd-rotate-phase`; all active cross-references updated across `spec-index.md`,
  `plan.md`, `constitution.md`, `install.sh`, `install.ps1`, `README.md`, and
  `CONTRIBUTING.md`.
- `sdd-rotate-phase/SKILL.md` rewritten (v1.18.6) with **Companion Skills** section listing
  `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`; added
  **Phase plan.md Snapshot Format Rule** and **Root plan.md Trimming Rule** sections.
- Step 2 updated with explicit sub-step to remove completed phase detail from root
  `specs/plan.md` after marking phase ✅ Complete.
- Step 3 updated with explicit sub-step to compose `specs/phases/phase-XX/plan.md` using
  the canonical format (completed-phases-only Roadmap Overview, arch sections verbatim,
  executed phase detail only).
- Reference files: `companion-skills.md`, `rotation-checklist.md`, `troubleshooting.md`,
  `plan-md-trimming-guide.md`.
- Templates: `rotation-commit-message.md`, `phase-snapshot-manifest.md`, `plan-snapshot.md`.
- Eval suite: `evals/evals.json` (6 prompts including plan.md format and root trimming
  verification), `evals/train.json` (30 entries).
- Shared eval-viewer pattern copied to `sdd-rotate-phase/eval-viewer/`.
- `sdd-rotate-phase/scripts/validate_skill.py` added.
- `scripts/ci-validate.sh` updated to reference `sdd-rotate-phase` (replacing
  `rotate-phase-sdd`).
- `specs/spec-index.md` updated with SPEC-125–SPEC-129 and SPEC-002 path corrected to
  `sdd-rotate-phase/SKILL.md`.
- DEC-039 (rename decision) and DEC-040 (persona evaluation) recorded in
  `specs/decisions.md`.

## Deviations

- T24-18 (author `agents/sdd-rotate-phase-agent.yaml`) was marked N/A per DEC-040:
  evaluation concluded that existing personas (`git-workflows-runner`, `gh-workflows-runner`)
  can be directly delegated to for the snapshot commit and PR steps without a dedicated
  phase-rotation agent persona (fails all three DEC-017 criteria).

## Follow-ups for Phase 25

- No specific deferred items from Phase 24. Next phase will be determined by backlog
  prioritization.
