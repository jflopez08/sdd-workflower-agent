## [v1.18.4] - 2026-09-15

### Added
- **`sdd-validate/SKILL.md`** — rewritten to v1.18.4 with a **Companion Skills** section for `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- **`sdd-validate/references/companion-skills.md`**, **`validation-rules.md`**, and **`troubleshooting.md`** — validation workflow guidance and troubleshooting references.
- **`sdd-validate/templates/validation-report.md`** and **`fix-checklist.md`** — reusable validation reporting and remediation templates.
- **`sdd-validate/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-validate/eval-viewer/`** and **`sdd-validate/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-22/`** — Phase 22 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`scripts/ci-validate.sh`** — includes `sdd-validate` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-115 through SPEC-119 registered and marked Implemented for Phase 22 deliverables.
- **`specs/decisions.md`** — DEC-036 records the `sdd-validate` persona reuse decision; T22-15 marked N/A because no new persona is warranted.
