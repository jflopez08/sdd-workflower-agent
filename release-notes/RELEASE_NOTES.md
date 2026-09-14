## [v1.18.3] - 2026-09-14

### Added
- **`sdd-populate-tasks/SKILL.md`** — rewritten to v1.18.3; **Companion Skills** section added listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`; **Task Ordering Rule** section added enforcing dependency-order (leveled-BFS) for all generated task lists; frontmatter `version` updated to `"1.18.3"` (T21-13).
- **`sdd-populate-tasks/references/task-ordering-guide.md`** — authoritative guide to the dependency-order algorithm for task generation: deliverable-to-task mapping, explicit dependency edges, topological sort, and worked examples (T21-01).
- **`sdd-populate-tasks/references/companion-skills.md`** — concise catalogue of four companion skills and personas relevant to populate-tasks workflows, with invocation patterns (T21-02).
- **`sdd-populate-tasks/references/troubleshooting.md`** — troubleshooting reference covering common populate-tasks failure modes: missing plan.md, circular dependencies, ordering violations, eval failures (T21-03).
- **`sdd-populate-tasks/templates/task-block.md`** — annotated task-block template with dependency-order annotation showing expected field layout and inline guidance (T21-04).
- **`sdd-populate-tasks/templates/tasks-populated.md`** — full example of a populated `tasks.md` output demonstrating correct dependency-ordered task index and task block structure (T21-05).
- **`sdd-populate-tasks/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T21-06).
- **`sdd-populate-tasks/eval-viewer/`** — local eval result viewer added for `sdd-populate-tasks` (T21-07).
- **`sdd-populate-tasks/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-populate-tasks` (T21-08).
- **`sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-populate-tasks` pipeline (T21-14).
- **`specs/phases/phase-21/`** — Phase 21 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T21-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-populate-tasks` added to the skill eval validation loop so it participates in the CI eval gate (T21-16).
- **`specs/spec-index.md`** — SPEC-110 through SPEC-114 registered and marked Implemented covering Phase 21 deliverables (T21-17).
- **`specs/decisions.md`** — DEC-035 (`sdd-populate-tasks` persona reuse evaluation) recorded; T21-15 marked N/A per No-go verdict (T21-10, T21-11).
