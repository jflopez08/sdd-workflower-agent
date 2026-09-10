## [v1.17.0] - 2026-09-10

### Added
- **`task-implement/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.17.0"` (T17-14).
- **`task-implement/references/implementation-guide.md`** — tool-selection guide covering `apply_diff` vs `search_and_replace` vs `write_file`, minimal-change discipline, and deviation reporting (T17-01).
- **`task-implement/references/dependency-checking.md`** — guidance for evaluating task Dependencies fields, detecting incomplete predecessors, and escalation paths (T17-02).
- **`task-implement/references/companion-skills.md`** — catalogue of seven companion skills with invocation patterns for each implementation phase (T17-03).
- **`task-implement/references/troubleshooting.md`** — failure-recovery guidance covering five common failure patterns (T17-04).
- **`task-implement/templates/todo-list.md`** — annotated example of a task todo list with `[-]`/`[x]` conventions and inline transition guidance (T17-05).
- **`task-implement/templates/completion-report.md`** — template for the Step 6 completion report covering files, verification output, deviations, and next step (T17-11).
- **`task-implement/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-implement` pipeline (T17-15).
- **`task-implement/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T17-06).
- **`task-implement/eval-viewer/`** — local eval result viewer copied for `task-implement` (T17-07).
- **`task-implement/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-implement` (T17-08).
- **`specs/phases/phase-17/`** — Phase 17 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T17-19).

### Changed
- **`scripts/ci-validate.sh`** — `task-implement` added to the skill eval validation loop so it participates in the CI eval gate (T17-17).
- **`specs/spec-index.md`** — SPEC-090 through SPEC-094 registered and marked Implemented covering Phase 17 deliverables (T17-18).
- **`specs/decisions.md`** — DEC-031 (`task-implement` persona reuse evaluation) recorded; T17-16 marked N/A (T17-12).
