## [v1.16.0] - 2026-09-08

### Added
- **`task-commit/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.16.0"` (T16-14).
- **`task-commit/references/commit-message-guide.md`** — conventional commit format reference, type taxonomy, scope guidelines, and subject-line rules (T16-01).
- **`task-commit/references/pr-creation-guide.md`** — PR body structure, base branch detection, and tool usage reference (T16-02).
- **`task-commit/references/companion-skills.md`** — concise catalogue of companion skills with invocation patterns (T16-03).
- **`task-commit/references/troubleshooting.md`** — failure-recovery guidance covering 4 common failure patterns (T16-04).
- **`task-commit/templates/pr-body.md`** — template for the pull request body with all required fields (T16-05).
- **`task-commit/templates/commit-message.md`** — annotated commit message template aligned with conventional commits (T16-11).
- **`task-commit/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-commit` pipeline (T16-15).
- **`task-commit/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T16-06).
- **`task-commit/eval-viewer/`** — local eval result viewer updated for `task-commit` (T16-07).
- **`task-commit/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-commit` (T16-08).

### Changed
- **`scripts/ci-validate.sh`** — `task-commit` added to the skill eval validation loop so it participates in the CI eval gate (T16-17).
- **`specs/spec-index.md`** — SPEC-085 through SPEC-089 registered and marked Implemented covering Phase 16 deliverables (T16-18).
- **`specs/decisions.md`** — DEC-030 (`task-commit` persona reuse evaluation) recorded (T16-12).
