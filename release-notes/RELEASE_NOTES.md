## [v1.18.5] - 2026-09-18

### Added
- **`sdd-status/SKILL.md`** — renamed from `status-sdd` and bumped to v1.18.5 with a **Companion Skills** section listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- **`sdd-status/references/companion-skills.md`**, **`status-commit-guide.md`**, and **`troubleshooting.md`** — workflow guidance, commit conventions, and troubleshooting references for `sdd-status`.
- **`sdd-status/templates/status-commit-message.md`** and **`status-report.md`** — reusable templates for structured status commit messages and status report output.
- **`sdd-status/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-status/eval-viewer/`** and **`sdd-status/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-23/`** — Phase 23 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`status-sdd/` → `sdd-status/`** — directory renamed to follow the `<domain>-<verb>` naming convention established in DEC-037.
- **`scripts/ci-validate.sh`** — updated to reference `sdd-status` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-120 through SPEC-124 registered and marked Implemented for Phase 23 deliverables; SPEC-003 description corrected to reflect the `sdd-status` rename.
- **`specs/decisions.md`** — DEC-037 records the `status-sdd → sdd-status` rename rationale; DEC-038 records the `sdd-status` persona reuse evaluation; T23-16 marked N/A because no new persona is warranted.

---
