## [v1.14.0] - 2026-09-04

### Added
- **`task-run/SKILL.md`** — rewritten end-to-end task pipeline skill with confirmation pause between implementation and publishing phases; frontmatter `version` bumped to `"1.14.0"` (T14-01).
- **`task-run/references/pipeline-overview.md`** — documents the full implement → verify → confirm → commit + PR pipeline (T14-02).
- **`task-run/references/companion-skills.md`** — cross-references to `task-implement`, `task-verify`, `task-commit`, and `task-merge` companion skills (T14-03).
- **`task-run/references/verification-guide.md`** — verification guidance covering lint, test, typecheck, and build checks (T14-04).
- **`task-run/references/troubleshooting.md`** — failure-recovery guidance for common pipeline failure modes (T14-05).
- **`task-run/templates/confirmation-pause.md`** — reusable template for the confirmation gate between implementation and publishing (T14-06).
- **`task-run/templates/final-report.md`** — reusable template for the final task completion report (T14-07).
- **`task-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-run` pipeline (T14-08).
- **`task-run/evals/train.json`** — 30 trigger-training entries for `task-run` skill activation (T14-08).
- **`task-run/eval-viewer/`** — local eval result viewer with path references updated for `task-run/evals/` (T14-10).
- **`task-run/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-run` (T14-11).

### Changed
- **`scripts/ci-validate.sh`** — `task-run` added to the skill eval validation loop so it participates in the CI eval gate (T14-14).
- **`specs/spec-index.md`** — SPEC-075 through SPEC-079 registered covering Phase 14 deliverables: `task-run` SKILL.md rewrite, reference files, templates, eval infrastructure, and per-skill validation (T14-15).
- **`specs/decisions.md`** — DEC-028 (`task-run` persona reuse evaluation: T14-09 marked not applicable; existing agent personas provide sufficient focused delegation) recorded (T14-16).
- **`specs/validation.md`** — Phase 14 validation gates documented (T14-17).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 15 stubs; Phase 14 tasks archived to `specs/phases/phase-14/` (T14-19).
