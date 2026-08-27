# Phase 4 Plan Snapshot — Eval Infrastructure & Skill Quality Validation

> **Frozen snapshot.** This file captures the Phase 4 section of `specs/plan.md` at
> phase-close. Do not modify; add corrections in `specs/phases/phase-05/notes.md`.

---

## Phase 4 — Eval Infrastructure & Skill Quality Validation

**Target Release:** `v1.4.0`

### Objectives

1. Build eval sets for the three core SDD skills (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`) modelled on the `persona-creator` eval structure.
2. Create grading scripts (adapted from `external-references/persona-creator/scripts/grade_run.py`).
3. Wire skill evals into CI as an optional gate.
4. Introduce `scripts/validate-skill.sh` — a portable YAML + schema + eval-structure validator for any skill directory.

### Deliverables

#### Workstream A — Eval Sets

- `sdd-docs/evals/evals.json` — 6 execution-quality eval prompts for sdd-docs skill
- `sdd-docs/evals/train.json` — 24-query trigger/no-trigger eval set
- `rotate-phase-sdd/evals/evals.json` — 6 eval prompts for rotate-phase-sdd
- `rotate-phase-sdd/evals/train.json` — 24-query trigger eval set
- `status-sdd/evals/evals.json` — 6 eval prompts for status-sdd
- `status-sdd/evals/train.json` — 24-query trigger eval set

#### Workstream B — Grading Infrastructure

- `scripts/grade-skill-evals.py` — deterministic grader for skill eval runs; adapted from `persona-creator/scripts/grade_run.py`
- `scripts/validate-skill.sh` — validates a skill directory for correct structure (SKILL.md frontmatter, required fields, ≤500 lines, references/ present)

#### Workstream C — CI Integration

- `.github/workflows/skill-eval.yml` — optional CI workflow that runs `validate-skill.sh` for changed skill directories
- Add `validate-skill.sh` call to `scripts/ci-validate.sh`

#### Workstream D — SDD Docs Phase 4

- Snapshot Phase 3 → `specs/phases/phase-03/`
- Update `specs/tasks.md` and `specs/validation.md` for Phase 4
- Update `specs/spec-index.md`
- Append DEC-013+ to `specs/decisions.md`

#### Workstream E — Eval-Loop Reference Docs & Per-Skill Eval Infrastructure

Modelled on `external-references/persona-creator/` — each skill needs reference docs that
explain *how to run and iterate on its evals*, not just the eval content itself. Without
these, the `evals/` directories created in Workstream A are unusable in practice.

**Eval-loop reference docs** (one set per skill, same role as `persona-creator/references/testing-workflow.md`,
`references/schemas.md`, and `references/platform-bob-*.md`):

- `sdd-docs/references/testing-workflow.md` — how to run `evals/evals.json`, grade with shared `scripts/grade-skill-evals.py`, interpret `grading.json`, and iterate on the SKILL.md
- `sdd-docs/references/eval-schemas.md` — exact field names/shapes for `evals.json`, `grading.json`, and `train.json` as they apply to the sdd-docs skill
- `rotate-phase-sdd/references/testing-workflow.md` — same pattern for rotate-phase-sdd
- `rotate-phase-sdd/references/eval-schemas.md` — eval schema reference for rotate-phase-sdd
- `status-sdd/references/testing-workflow.md` — same pattern for status-sdd
- `status-sdd/references/eval-schemas.md` — eval schema reference for status-sdd

**Per-skill eval runner scripts:**

- `sdd-docs/scripts/validate_skill.py` — thin wrapper around `scripts/validate-skill.sh` that validates `sdd-docs/` structure; produces a machine-readable result
- `rotate-phase-sdd/scripts/validate_skill.py` — same for rotate-phase-sdd
- `status-sdd/scripts/validate_skill.py` — same for status-sdd
- `scripts/eval-viewer/generate_review.py` — shared eval-viewer generator (adapted from `persona-creator/eval-viewer/`); scans a skill workspace eval run and produces a self-contained HTML review page
- `scripts/eval-viewer/viewer.html` — shared viewer template

> **Note:** The shared eval-viewer lives at `scripts/eval-viewer/` rather than being duplicated
> per skill. Each skill's `references/testing-workflow.md` references the shared viewer path.

#### Workstream F — New Skill Candidates Survey

Leveraging eval results and gap analysis from Workstreams A–E, produce a structured
recommendation document for new skills that would enhance the SDD workflow.

- `specs/new-skill-candidates.md` — authored at end of Phase 4; captures:
  - Gaps identified from eval runs and skill quality review
  - Candidate skill names, descriptions, and trigger phrases
  - Prioritised shortlist (≥ 2 candidates beyond the two already planned for Phase 5)
  - Go/no-go rationale for each candidate

> **Note:** This document gates Phase 5 Workstream A. The two skills already planned
> (`sdd-validate`, `sdd-plan-next-phase`) are pre-approved; this survey may surface
> additional candidates for Phase 5 or a later phase.

### Non-Goals for Phase 4

- No per-skill eval-viewer copies (one shared viewer at `scripts/eval-viewer/` is sufficient).
- No automated grade result publishing.
- No coverage requirements on eval pass rates (manual review only).

### Dependencies

- Phase 3 complete (v1.3.0 released, SKILL.md rewrites done).
- `skill-creator` skill for eval authoring guidance.
- Python 3.x available for grading scripts.
- `external-references/persona-creator/references/` as the reference model for testing-workflow and eval-schemas docs.

### Exit Criteria

- [x] All three skill `evals/` directories exist with `evals.json` and `train.json`.
- [x] `scripts/grade-skill-evals.py` produces a `grading.json` for a given eval run.
- [x] `scripts/validate-skill.sh` passes on all 17 managed skill directories.
- [x] `scripts/validate-skill.sh` fails on a deliberately malformed test fixture.
- [x] `.github/workflows/skill-eval.yml` exists and YAML is valid.
- [x] Each of the three SDD skills has `references/testing-workflow.md` and `references/eval-schemas.md`.
- [x] Each of the three SDD skills has a `scripts/validate_skill.py`.
- [x] `scripts/eval-viewer/generate_review.py` and `scripts/eval-viewer/viewer.html` exist and are non-empty.
- [ ] `specs/new-skill-candidates.md` exists with ≥ 2 new candidates beyond the Phase 5 pre-approved pair, each with a name, description, trigger phrases, and go/no-go rationale.
- [ ] Git tag `v1.4.0` created and pushed; GitHub release published.
