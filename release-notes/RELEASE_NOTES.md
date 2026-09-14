## [v1.18.2] - 2025-07-15

### Added
- **`sdd-plan-next-phase/SKILL.md`** — rewritten to align with companion-skill pattern; **Companion Skills** section added listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`; frontmatter `version` updated to `"1.18.2"` (T20-13).
- **`sdd-plan-next-phase/references/companion-skills.md`** — concise catalogue of companion skills and personas relevant to plan-next-phase workflows, with invocation patterns (T20-01).
- **`sdd-plan-next-phase/references/phase-structure-guide.md`** — authoritative guide to the required phase section structure in `plan.md`: mandatory headings, what belongs in each, common omissions, and quality checklist (T20-02).
- **`sdd-plan-next-phase/references/troubleshooting.md`** — troubleshooting reference covering common failures: plan.md not found, exit criteria incomplete, deferred tasks missing, version conflicts (T20-03).
- **`sdd-plan-next-phase/templates/phase-section.md`** — annotated template for a complete `plan.md` phase section with all required headings and inline guidance (T20-04).
- **`sdd-plan-next-phase/templates/exit-criteria-checklist.md`** — template for the Exit Criteria block with checkbox format, traceability to deliverables, and merge-readiness gates (T20-05).
- **`sdd-plan-next-phase/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T20-06).
- **`sdd-plan-next-phase/eval-viewer/`** — local eval result viewer added for `sdd-plan-next-phase` (T20-07).
- **`sdd-plan-next-phase/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-plan-next-phase` (T20-08).
- **`sdd-plan-next-phase/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-plan-next-phase` pipeline (T20-14).
- **`specs/phases/phase-20/`** — Phase 20 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T20-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-plan-next-phase` added to the skill eval validation loop so it participates in the CI eval gate (T20-16).
- **`specs/spec-index.md`** — SPEC-105 through SPEC-109 registered and marked Implemented covering Phase 20 deliverables (T20-17).
- **`specs/decisions.md`** — DEC-034 (`sdd-plan-next-phase` persona reuse evaluation) recorded; T20-15 marked N/A per No-go verdict (T20-10, T20-11).
