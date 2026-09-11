## [v1.18.1] - 2026-09-11

### Added
- **`sdd-docs/SKILL.md`** — rewritten to ≤500 lines; simplified and restructured to align with companion-skill pattern; frontmatter `version` updated to `"1.18.1"` (T19-13).
- **`sdd-docs/references/task-ordering-guide.md`** — reference guide for leveled-BFS dependency sort when sequencing task lists (T19-01).
- **`sdd-docs/references/companion-skills.md`** — catalogue of companion skills across the SDD skill suite with invocation triggers (T19-02).
- **`sdd-docs/references/troubleshooting.md`** — troubleshooting reference covering 5 common SDD failure modes (T19-03).
- **`sdd-docs/templates/tasks-ordered.md`** — dependency-ordered task template using leveled-BFS ordering (T19-04).
- **`sdd-docs/templates/phase-notes.md`** — end-of-phase retrospective template for capturing what went well, blockers, and carryover items (T19-05).
- **`sdd-docs/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T19-06).
- **`sdd-docs/eval-viewer/`** — local eval result viewer added for `sdd-docs` (T19-07).
- **`sdd-docs/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-docs` (T19-08).
- **`sdd-docs/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-docs` pipeline (T19-14).
- **`specs/phases/phase-19/`** — Phase 19 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T19-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-docs` added to the skill eval validation loop so it participates in the CI eval gate (T19-16).
- **`specs/spec-index.md`** — SPEC-100 through SPEC-104 registered and marked Implemented covering Phase 19 deliverables (T19-17).
- **`specs/decisions.md`** — DEC-033 (`sdd-docs` persona reuse evaluation) recorded; T19-15 marked N/A per No-go verdict (T19-10, T19-11).