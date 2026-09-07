## [v1.15.0] - 2026-09-07

### Added
- **`task-merge/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.15.0"` (T15-01).
- **`task-merge/references/companion-skills.md`** — cross-references to `task-implement`, `task-verify`, `task-commit`, and `task-run` companion skills (T15-03).
- **`task-merge/references/merge-strategies.md`** — merge strategy guidance covering rebase, squash, and merge-commit approaches (T15-04).
- **`task-merge/references/review-checklist.md`** — PR review checklist reference for quality, security, and architectural alignment checks (T15-05).
- **`task-merge/references/troubleshooting.md`** — failure-recovery guidance covering 6 common failure patterns (T15-06).
- **`task-merge/templates/review-report.md`** — reusable template for the per-PR review report (T15-07).
- **`task-merge/templates/final-report.md`** — reusable template for the final merge completion report (T15-08).
- **`task-merge/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-merge` pipeline (T15-10).
- **`task-merge/evals/train.json`** — 30 trigger-training entries for `task-merge` skill activation (T15-10).
- **`task-merge/eval-viewer/`** — local eval result viewer with path references updated for `task-merge/evals/` (T15-12).
- **`task-merge/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-merge` (T15-13).

### Changed
- **`scripts/ci-validate.sh`** — `task-merge` added to the skill eval validation loop so it participates in the CI eval gate (T15-16).
- **`specs/spec-index.md`** — SPEC-080 through SPEC-084 registered and marked Implemented covering Phase 15 deliverables: `task-merge` SKILL.md rewrite, reference files, templates, eval infrastructure, and per-skill validation (T15-17).
- **`specs/decisions.md`** — DEC-029 (`task-merge` persona reuse evaluation: existing agent personas provide sufficient focused delegation) recorded (T15-09).
- **`specs/validation.md`** — Phase 15 validation gates documented (T15-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 16 stubs; Phase 15 tasks archived to `specs/phases/phase-15/` (T15-20).
- **`specs/phases/README.md`** — Phase 15 marked Frozen in the phase history table (T15-20).

### Fixed
- **`task-merge/SKILL.md`** — guard added to local branch delete step to check branch existence before deletion, preventing errors on already-deleted branches (T15-02).

### Removed
- **`scripts/__pycache__/`** — stale Python bytecode artefact removed from repository; `__pycache__/` added to `.gitignore` to prevent recurrence.
