## [v1.18.6] - 2026-09-22

### Added
- **`sdd-rotate-phase/SKILL.md`** — renamed from `rotate-phase-sdd` and rewritten to v1.18.6 with a **Companion Skills** section and expanded reference sections.
- **`sdd-rotate-phase/references/companion-skills.md`**, **`rotation-checklist.md`**, **`troubleshooting.md`**, and **`plan-md-trimming-guide.md`** — workflow guidance, rotation checklist, troubleshooting, and plan trimming references.
- **`sdd-rotate-phase/templates/rotation-commit-message.md`**, **`phase-snapshot-manifest.md`**, and **`plan-snapshot.md`** — reusable templates for rotation commits, snapshot manifests, and canonical plan snapshots.
- **`sdd-rotate-phase/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-rotate-phase/eval-viewer/`** and **`sdd-rotate-phase/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-24/`** — Phase 24 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`rotate-phase-sdd/` → `sdd-rotate-phase/`** — directory renamed to follow the `<domain>-<verb>` naming convention established in DEC-039.
- **`scripts/ci-validate.sh`** — updated to reference `sdd-rotate-phase` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-125 through SPEC-129 registered and marked Implemented for Phase 24 deliverables; SPEC-002 description corrected to reflect the `sdd-rotate-phase` rename.
- **`specs/decisions.md`** — DEC-039 records the `rotate-phase-sdd → sdd-rotate-phase` rename rationale; DEC-040 records the `sdd-rotate-phase` persona reuse evaluation; T24-18 marked N/A because no new persona is warranted.

---
