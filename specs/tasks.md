# Current Tasks — SDD Workflow Skills

**Phase:** 4 — Eval Infrastructure & Skill Quality Validation

**Version:** v1.3.0 – v1.4.0

**Target Release:** `v1.4.0`

**Status:** 🔵 Active — Phase 3 complete (v1.3.0 released); Phase 4 execution in progress

---

> **Lifecycle notice**
>
> **At Phase 4 close:** This file will be snapshotted verbatim to `specs/phases/phase-04/tasks.md`
> before any changes are made to the root file.
>
> **Phase 3 tasks** are archived in [`specs/phases/phase-03/tasks.md`](phases/phase-03/tasks.md).

---

## Phase 4 — Eval Infrastructure & Skill Quality Validation

### Overview

Phase 4 builds the eval infrastructure that validates the quality of the three core SDD
skills (`sdd-docs`, `status-sdd`, `rotate-phase-sdd`) and creates a repeatable grading
pipeline modelled on `external-references/persona-creator/`.

**Eval sets:** Each skill gets `evals/evals.json` (6 execution-quality prompts) and
`evals/train.json` (24-query trigger/no-trigger set).

**Grading infrastructure:** A shared `scripts/grade-skill-evals.py` grades eval runs
deterministically. A portable `scripts/validate-skill.sh` validates any skill directory
for correct structure.

**CI integration:** `.github/workflows/skill-eval.yml` wires `validate-skill.sh` into CI
as an optional gate. `ci-validate.sh` is updated to call `validate-skill.sh`.

**Eval-loop reference docs:** Each of the three SDD skills gains `references/testing-workflow.md`
and `references/eval-schemas.md` so the evals directories are actionable in practice.

**Per-skill scripts:** Each skill gets a `scripts/validate_skill.py` thin wrapper. A shared
`scripts/eval-viewer/` provides an HTML review generator.

**New skill candidates survey:** At phase end, `specs/new-skill-candidates.md` documents
gaps found during eval runs and proposes ≥ 2 new skill candidates beyond the Phase 5 pair.

**Phase 4 drivers:**
- Phase 3 delivered SKILL.md rewrites and `references/` directories but no eval sets;
  skill quality is currently unvalidated.
- `scripts/ci-validate.sh` does not yet call a structure validator; per-skill directory
  compliance is checked manually.
- The `persona-creator` pattern (evals + grading + testing-workflow docs) is mature and
  ready to be replicated across SDD skills.

**Workstreams:**
- **A**: Eval Sets — 6 tasks
- **B**: Grading Infrastructure — 2 tasks
- **C**: CI Integration — 2 tasks
- **D**: SDD Docs Phase 4 — 4 tasks
- **E**: Eval-Loop Reference Docs & Per-Skill Eval Infrastructure — 8 tasks
- **F**: New Skill Candidates Survey — 1 task

### Task Index

| Task ID | Title | Workstream | Status |
|---------|-------|-----------|--------|
| T4-01 | Create `sdd-docs/evals/evals.json` | A | [ ] |
| T4-02 | Create `sdd-docs/evals/train.json` | A | [ ] |
| T4-03 | Create `rotate-phase-sdd/evals/evals.json` | A | [ ] |
| T4-04 | Create `rotate-phase-sdd/evals/train.json` | A | [ ] |
| T4-05 | Create `status-sdd/evals/evals.json` | A | [ ] |
| T4-06 | Create `status-sdd/evals/train.json` | A | [ ] |
| T4-07 | Write `scripts/grade-skill-evals.py` | B | [ ] |
| T4-08 | Write `scripts/validate-skill.sh` | B | [ ] |
| T4-09 | Create `.github/workflows/skill-eval.yml` | C | [ ] |
| T4-10 | Update `scripts/ci-validate.sh` to call `validate-skill.sh` | C | [ ] |
| T4-11 | Create `sdd-docs/references/testing-workflow.md` | E | [ ] |
| T4-12 | Create `sdd-docs/references/eval-schemas.md` | E | [ ] |
| T4-13 | Create `rotate-phase-sdd/references/testing-workflow.md` | E | [ ] |
| T4-14 | Create `rotate-phase-sdd/references/eval-schemas.md` | E | [ ] |
| T4-15 | Create `status-sdd/references/testing-workflow.md` | E | [ ] |
| T4-16 | Create `status-sdd/references/eval-schemas.md` | E | [ ] |
| T4-17 | Write per-skill `scripts/validate_skill.py` (all 3 skills) | E | [ ] |
| T4-18 | Write `scripts/eval-viewer/generate_review.py` and `viewer.html` | E | [ ] |
| T4-19 | Update SDD docs for Phase 4 | D | [ ] |
| T4-20 | Snapshot Phase 3 → `specs/phases/phase-03/` | D | [x] |
| T4-21 | Update `specs/spec-index.md` and `specs/decisions.md` | D | [ ] |
| T4-22 | Cut release `v1.4.0` | D | [ ] |
| T4-23 | Write `specs/new-skill-candidates.md` | F | [ ] |

> **T4-20 pre-completed:** Phase 3 snapshot was created during phase rotation on 2026-08-26.

---

## Workstream A — Eval Sets

### T4-01 — Create `sdd-docs/evals/evals.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** Author 6 execution-quality eval prompts for the `sdd-docs` skill, modelled
on `external-references/persona-creator/evals/evals.json`. Each prompt should exercise a
distinct skill trigger scenario (e.g., greenfield project setup, requirements update,
brownfield plan.md creation).

**Deliverables:**
- `sdd-docs/evals/evals.json` (6 prompts, correct schema)

**Verification:**
```bash
[ -s sdd-docs/evals/evals.json ] && echo OK || echo FAIL
python3 -c "import json; d=json.load(open('sdd-docs/evals/evals.json')); assert len(d)==6; print('OK')"
```

---

### T4-02 — Create `sdd-docs/evals/train.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** Author 24-query trigger/no-trigger training eval set for `sdd-docs`.
12 queries should trigger the skill; 12 should not.

**Deliverables:**
- `sdd-docs/evals/train.json` (24 entries, `trigger: true/false` per entry)

---

### T4-03 — Create `rotate-phase-sdd/evals/evals.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** Author 6 execution-quality eval prompts for `rotate-phase-sdd`.

**Deliverables:**
- `rotate-phase-sdd/evals/evals.json`

---

### T4-04 — Create `rotate-phase-sdd/evals/train.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** 24-query trigger/no-trigger eval set for `rotate-phase-sdd`.

**Deliverables:**
- `rotate-phase-sdd/evals/train.json`

---

### T4-05 — Create `status-sdd/evals/evals.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** Author 6 execution-quality eval prompts for `status-sdd`.

**Deliverables:**
- `status-sdd/evals/evals.json`

---

### T4-06 — Create `status-sdd/evals/train.json`

**Status:** [ ]
**Workstream:** A — Eval Sets
**Description:** 24-query trigger/no-trigger eval set for `status-sdd`.

**Deliverables:**
- `status-sdd/evals/train.json`

---

## Workstream B — Grading Infrastructure

### T4-07 — Write `scripts/grade-skill-evals.py`

**Status:** [ ]
**Workstream:** B — Grading Infrastructure
**Description:** Deterministic grader adapted from
`external-references/persona-creator/scripts/grade_run.py`. Reads an eval run JSON and
produces a `grading.json` with pass/fail per prompt plus a summary score.

**Deliverables:**
- `scripts/grade-skill-evals.py`

**Verification:**
```bash
[ -s scripts/grade-skill-evals.py ] && echo OK || echo FAIL
python3 scripts/grade-skill-evals.py --help
```

---

### T4-08 — Write `scripts/validate-skill.sh`

**Status:** [ ]
**Workstream:** B — Grading Infrastructure
**Description:** Portable validator for any skill directory. Checks: SKILL.md exists,
frontmatter YAML is valid, required metadata fields present, ≤ 500 lines, `references/`
subfolder exists. Passes on all 17 managed skills; fails on a deliberate test fixture.

**Deliverables:**
- `scripts/validate-skill.sh`

**Verification:**
```bash
chmod +x scripts/validate-skill.sh
./scripts/validate-skill.sh sdd-docs && echo PASS || echo FAIL
./scripts/validate-skill.sh /tmp/bad-skill-fixture && echo FAIL || echo PASS  # negative test
```

---

## Workstream C — CI Integration

### T4-09 — Create `.github/workflows/skill-eval.yml`

**Status:** [ ]
**Workstream:** C — CI Integration
**Description:** Optional CI workflow that runs `validate-skill.sh` for changed skill
directories on pull requests. Must be valid YAML and use `ubuntu-latest`.

**Deliverables:**
- `.github/workflows/skill-eval.yml`

---

### T4-10 — Update `scripts/ci-validate.sh` to call `validate-skill.sh`

**Status:** [ ]
**Workstream:** C — CI Integration
**Description:** Add a `validate-skill.sh` invocation loop to `scripts/ci-validate.sh`
so structure validation runs alongside YAML lint on every CI pass.

**Deliverables:**
- Updated `scripts/ci-validate.sh`

---

## Workstream E — Eval-Loop Reference Docs & Per-Skill Eval Infrastructure

### T4-11 — Create `sdd-docs/references/testing-workflow.md`
### T4-12 — Create `sdd-docs/references/eval-schemas.md`
### T4-13 — Create `rotate-phase-sdd/references/testing-workflow.md`
### T4-14 — Create `rotate-phase-sdd/references/eval-schemas.md`
### T4-15 — Create `status-sdd/references/testing-workflow.md`
### T4-16 — Create `status-sdd/references/eval-schemas.md`

**Status:** [ ] (all six)
**Workstream:** E — Eval-Loop Reference Docs
**Description:** One `testing-workflow.md` and one `eval-schemas.md` per skill, following
the patterns in `external-references/persona-creator/references/`. Each explains how to run
evals, grade results, interpret `grading.json`, and iterate on the SKILL.md.

---

### T4-17 — Write per-skill `scripts/validate_skill.py` (all 3 skills)

**Status:** [ ]
**Workstream:** E — Per-Skill Eval Infrastructure
**Description:** Thin Python wrapper for each skill's `scripts/` directory that calls
`scripts/validate-skill.sh` on its parent skill directory and produces machine-readable output.
Create: `sdd-docs/scripts/validate_skill.py`, `rotate-phase-sdd/scripts/validate_skill.py`,
`status-sdd/scripts/validate_skill.py`.

---

### T4-18 — Write `scripts/eval-viewer/generate_review.py` and `viewer.html`

**Status:** [ ]
**Workstream:** E — Shared Eval Viewer
**Description:** Shared eval-viewer generator adapted from
`external-references/persona-creator/eval-viewer/`. Scans a skill workspace eval run and
produces a self-contained HTML review page. Shared at `scripts/eval-viewer/`; each skill's
`testing-workflow.md` references it.

**Deliverables:**
- `scripts/eval-viewer/generate_review.py`
- `scripts/eval-viewer/viewer.html`

---

## Workstream D — SDD Docs & Phase Close

### T4-19 — Update SDD Docs for Phase 4

**Status:** [ ]
**Workstream:** D — SDD Docs & Phase Close
**Description:** Update `specs/plan.md` version history entry for Phase 4.
Update `specs/constitution.md` if any new invariants apply. Review `specs/requirements.md`
and `specs/risk-register.md` for Phase 4 relevance.

---

### T4-20 — Snapshot Phase 3 → `specs/phases/phase-03/` ✅

**Status:** [x]
**Workstream:** D — SDD Docs & Phase Close
**Description:** *(Pre-completed during phase rotation on 2026-08-26.)*
Snapshot files committed: `plan.md`, `tasks.md`, `validation.md`, `notes.md`.

---

### T4-21 — Update `specs/spec-index.md` and `specs/decisions.md`

**Status:** [ ]
**Workstream:** D — SDD Docs & Phase Close
**Description:** Add Phase 4 entries to `specs/spec-index.md` (SPEC-028+).
Append DEC-015+ to `specs/decisions.md` for any architectural decisions made in Phase 4
(e.g., shared vs per-skill eval viewer, grader schema choices).

---

### T4-22 — Cut Release `v1.4.0`

**Status:** [ ]
**Workstream:** D — SDD Docs & Phase Close
**Description:** Run `DRY_RUN=true ./scripts/ci-release.sh 1.4.0` first, then live.
Confirm all SKILL.md files carry `version: "1.4.0"`, `VERSION` = `1.4.0`, tag `v1.4.0`
created, GitHub release published.

---

## Workstream F — New Skill Candidates Survey

### T4-23 — Write `specs/new-skill-candidates.md`

**Status:** [ ]
**Workstream:** F — New Skill Candidates Survey
**Description:** After eval runs and gap analysis from Workstreams A–E, produce a structured
recommendation document. Must include:
- Gaps identified from eval runs and skill quality review
- Candidate skill names, descriptions, and trigger phrases
- Prioritised shortlist with ≥ 2 candidates beyond the Phase 5 pre-approved pair
  (`sdd-validate`, `sdd-plan-next-phase`)
- Go/no-go rationale for each candidate

**Deliverables:**
- `specs/new-skill-candidates.md`

**Note:** This document gates Phase 5 Workstream A.
