## [v1.4.0] - 2026-08-27

### Added
- **`sdd-docs/evals/evals.json`** — 6 execution-quality eval prompts for the `sdd-docs` skill (T4-01).
- **`sdd-docs/evals/train.json`** — 24-entry trigger-training eval set for the `sdd-docs` skill (T4-02).
- **`rotate-phase-sdd/evals/evals.json`** — 6 execution-quality eval prompts for the `rotate-phase-sdd` skill (T4-03).
- **`rotate-phase-sdd/evals/train.json`** — trigger-training eval set for the `rotate-phase-sdd` skill (T4-04).
- **`status-sdd/evals/evals.json`** — execution-quality eval prompts for the `status-sdd` skill (T4-05).
- **`status-sdd/evals/train.json`** — trigger-training eval set for the `status-sdd` skill (T4-06).
- **`scripts/grade-skill-evals.py`** — deterministic grader producing `grading.json` output for all three SDD skill eval sets (T4-07).
- **`scripts/validate-skill.sh`** — skill directory validator enforcing required file structure and SKILL.md metadata rules (T4-08).
- **`.github/workflows/skill-eval.yml`** — GitHub Actions workflow running SKILL.md eval validation on pull requests (T4-09).
- **`sdd-docs/references/testing-workflow.md`** — eval-loop reference document for the `sdd-docs` skill (T4-11).
- **`sdd-docs/references/eval-schemas.md`** — `evals.json` and `train.json` schema reference for the `sdd-docs` skill (T4-12).
- **`rotate-phase-sdd/references/testing-workflow.md`** — eval-loop reference document for the `rotate-phase-sdd` skill (T4-13).
- **`rotate-phase-sdd/references/eval-schemas.md`** — eval schema reference for the `rotate-phase-sdd` skill (T4-14).
- **`status-sdd/references/testing-workflow.md`** — eval-loop reference document for the `status-sdd` skill (T4-15).
- **`status-sdd/references/eval-schemas.md`** — eval schema reference for the `status-sdd` skill (T4-16).
- **`scripts/validate_skill.py` (per-skill wrappers)** — Python validation wrappers for all three SDD skills (T4-17).
- **`scripts/eval-viewer/generate_review.py` and `viewer.html`** — eval review viewer for inspecting grading output (T4-18).

### Changed
- **`scripts/ci-validate.sh`** — updated to call `validate-skill.sh` for each skill directory (T4-10).
- **`specs/`** — updated for Phase 4 close: `spec-index.md` (SPEC-028+), `decisions.md` (DEC-015+), and Phase 3 snapshot in `specs/phases/phase-03/` (T4-19, T4-20, T4-21).
